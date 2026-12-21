#!/usr/bin/env python3
"""
ASHRAE data-center design competition - post-processing of PSUDC annual results.

Compare Dry, Evap and Hybrid at 30 and 40 °C under optimized control.
Run python Code/analyze_baseline.py --plots from the project root.
Default input: Code/Data. Output: Code/Reports/v28/six_cases.

Requirements: numpy, scipy (pandas/openpyxl/matplotlib optional).
"""
import argparse, os, re, sys
import numpy as np
from scipy.io import loadmat

HOURS_YEAR = 8760
MONTH_END_H = [744, 1416, 2160, 2880, 3624, 4344, 5088, 5832, 6552, 7296, 8016, 8760]
MONTHS = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
FW_TOL_K = 0.5          # FWS above setpoint + 0.5 K counts as an exceedance (same as H_FWHigh)


# ----------------------------------------------------------------------------- reading
class Result:
    """Minimal reader for the Dymola/OpenModelica MAT v4 trajectory format."""

    def __init__(self, path):
        m = loadmat(path, chars_as_strings=False)
        names = m["name"]
        info = m["dataInfo"]
        nvar = info.shape[1] if info.shape[0] == 4 else info.shape[0]
        names = names.T if names.shape[0] != nvar else names
        self.names = ["".join(r).rstrip("\x00 ").strip() for r in names]
        self.info = info.T if info.shape[0] == 4 and info.shape[1] == len(self.names) else info
        self.index = {n: i for i, n in enumerate(self.names)}
        self.blocks = {}
        for k in (1, 2):
            key = "data_%d" % k
            if key not in m:
                continue
            a = np.asarray(m[key], dtype=float)
            cols = [abs(int(self.info[i][1])) for i in range(len(self.names))
                    if int(self.info[i][0]) == k or (k == 2 and int(self.info[i][0]) == 0)]
            nv = max(cols) if cols else 1
            # orient as (variables, samples)
            if a.shape[0] != nv and a.shape[1] == nv:
                a = a.T
            elif a.shape[0] == nv and a.shape[1] == nv:
                pass
            elif a.shape[0] > a.shape[1] and k == 2:
                a = a.T
            self.blocks[k] = a
        self.time = self.first("Time", "time")
        if self.time is None:
            raise KeyError("Missing time variable (expected 'Time' or 'time')")

    def has(self, n):
        return n in self.index

    def get(self, n):
        i = self.index[n]
        k, c = int(self.info[i][0]), int(self.info[i][1])
        k = 2 if k == 0 else k
        s, c = np.sign(c), abs(c) - 1
        row = s * self.blocks[k][c]
        if k == 1:                     # parameter / constant: 2 values
            n_t = self.blocks[2].shape[1] if 2 in self.blocks else len(row)
            return np.full(n_t, row[0])
        return row

    def first(self, *cands, default=None):
        for n in cands:
            if self.has(n):
                return self.get(n)
        return default


# ----------------------------------------------------------------------------- helpers
def case_name(path):
    b = os.path.splitext(os.path.basename(path))[0]
    m = re.search(r"(Evap|Dry|Hybrid)\w*?(30|40)", b, re.I)
    return (m.group(1).capitalize() + m.group(2)) if m else b


def technology(case):
    for t in ("Evap", "Dry", "Hybrid"):
        if case.lower().startswith(t.lower()):
            return t
    return "?"


def end(x):
    return float(x[-1])


def at_hours(t_h, x, hours):
    """Cumulative quantity x sampled at given hours (linear interpolation)."""
    return np.interp(hours, t_h, x)


def hours_where(t_h, mask):
    """Hours for which mask is true (left-rectangle on the output grid)."""
    dt = np.diff(t_h, append=t_h[-1])
    return float(np.sum(dt[mask]))


# ----------------------------------------------------------------------------- analysis
def analyze(path):
    r = Result(path)
    case = case_name(path)
    t_h = r.time / 3600.0
    span = t_h[-1] - t_h[0]
    g = lambda n, d=np.nan: end(r.get(n)) if r.has(n) else d
    M = lambda n: "meters." + n

    fws = r.first("T_FWS_degC")
    fws_set = 40.0 if case.endswith("40") else 30.0
    if fws is not None and not case[-2:] in ("30", "40"):
        fws_set = 40.0 if np.median(fws) > 35 else 30.0
    nrun = r.first("nRun", "chillers.nRun")
    qunmet = r.first("QUnmet")
    pit = r.first("P_IT")
    mode = r.first("coolingMode")

    row = {"case": case, "technology": technology(case), "FWS_set_C": fws_set,
           "file": os.path.basename(path), "simulated_h": round(span, 1)}

    # --- energy and PUE
    row["IT_MWh"] = g(M("IT_kWh")) / 1e3
    row["cooling_MWh"] = g(M("cooling_kWh")) / 1e3
    row["chiller_MWh"] = g(M("chiller_kWh")) / 1e3
    row["pump_MWh"] = g(M("pump_kWh")) / 1e3
    row["fan_MWh"] = g(M("fan_kWh")) / 1e3
    row["facility_MWh"] = g(M("facility_kWh")) / 1e3
    row["PUE_annual"] = g(M("PUE_annual"))
    row["peakCool_kW"] = g(M("peakCool_kW"))
    row["peakFac_kW"] = g(M("peakFac_kW"))
    if r.has(M("PUE")):
        row["PUE_max_instant"] = float(np.max(r.get(M("PUE"))[t_h - t_h[0] > 2]))

    # --- water
    row["evaporation_m3"] = g(M("evaporation_m3"))
    row["drift_m3"] = g(M("drift_m3"))
    row["blowdown_m3"] = g(M("blowdown_m3"))
    row["potable_m3"] = g(M("potable_m3"))
    row["WUE_site_L_per_kWh"] = g(M("WUE_site"))
    row["WUE_source_L_per_kWh"] = g(M("WUE_source"))

    # --- carbon and cost
    row["carbon_t"] = g(M("carbon_t"))
    row["coolingCarbon_t"] = g(M("coolingCarbon_t"))
    row["energyCost_USD"] = g(M("energyCost_USD"))
    row["demandCost_USD"] = g(M("demandCost_USD"))
    row["waterSewerCost_USD"] = g(M("waterSewerCost_USD"))
    row["totalCost_USD"] = g(M("totalCost_USD"))
    row["coolingEnergyCost_USD"] = g(M("coolingEnergyCost_USD"))
    row["control"] = "Optimized"
    row["electricity_USD"] = row["energyCost_USD"] + row["demandCost_USD"]
    row["water_USD"] = g(M("waterRate")) * g(M("potable_kgal"))
    row["sewer_USD"] = g(M("sewerRate")) * g(M("sewer_kgal"))

    # --- operating hours
    for h in ("H_fullFC", "H_partialFC", "H_economizer", "H_mechanical", "H_wetReject",
              "H_dryReject", "H_dryOnly", "H_directDry", "H_FWHigh"):
        row[h] = g(h)

    # --- compliance / robustness checks from trajectories
    if fws is not None:
        skip = t_h - t_h[0] > 1.0                      # ignore the first hour (initialisation)
        row["FWS_max_C"] = float(np.max(fws[skip]))
        row["FWS_mean_C"] = float(np.mean(fws[skip]))
        row["h_FWS_gt_set+0.5"] = hours_where(t_h, skip & (fws > fws_set + FW_TOL_K))
        row["h_FWS_gt_set+2"] = hours_where(t_h, skip & (fws > fws_set + 2))
    if qunmet is not None and pit is not None:
        e_unmet = np.trapezoid(qunmet, r.time) if hasattr(np, "trapezoid") else np.trapz(qunmet, r.time)
        row["unmet_MWh"] = e_unmet / 3.6e9
        row["unmet_pct_of_IT"] = 100 * row["unmet_MWh"] / max(1e-9, row["IT_MWh"])
    if nrun is not None:
        row["nRun_max"] = int(np.max(nrun))
        row["h_standby_CH5_running"] = hours_where(t_h, nrun >= 5)   # N+1 reserve in use
    if mode is not None:
        row["h_mode_idle(-1)"] = hours_where(t_h, mode < -0.5)
        row["mode_switches"] = int(np.sum(np.abs(np.diff(np.round(mode))) > 0))

    # --- checks summary
    issues = []
    if span < HOURS_YEAR - 1:
        issues.append("not a full year (%.0f h)" % span)
    if row.get("h_FWS_gt_set+0.5", 0) > 10:
        issues.append("FWS > set+0.5 K for %.1f h" % row["h_FWS_gt_set+0.5"])
    if row.get("unmet_pct_of_IT", 0) > 0.1:
        issues.append("unmet load %.2f %% of IT" % row["unmet_pct_of_IT"])
    if row.get("h_standby_CH5_running", 0) > 0:
        issues.append("standby CH5 running %.0f h (no N+1 margin)" % row["h_standby_CH5_running"])
    row["checks"] = "OK" if not issues else "; ".join(issues)

    # --- monthly table
    monthly = []
    if span >= HOURS_YEAR - 1:
        edges = [0] + MONTH_END_H
        cum = {}
        for key, n in (("IT_kWh", M("IT_kWh")), ("cooling_kWh", M("cooling_kWh")),
                       ("chiller_kWh", M("chiller_kWh")), ("potable_m3", M("potable_m3")),
                       ("H_fullFC", "H_fullFC"), ("H_mechanical", "H_mechanical"),
                       ("H_wetReject", "H_wetReject"), ("H_FWHigh", "H_FWHigh")):
            if r.has(n):
                cum[key] = at_hours(t_h, r.get(n), edges)
        hc = r.first(M("hourCool_kW"))
        for i in range(12):
            d = {k: v[i + 1] - v[i] for k, v in cum.items()}
            mrow = {"case": case, "month": MONTHS[i]}
            mrow["IT_MWh"] = d.get("IT_kWh", np.nan) / 1e3
            mrow["cooling_MWh"] = d.get("cooling_kWh", np.nan) / 1e3
            mrow["chiller_MWh"] = d.get("chiller_kWh", np.nan) / 1e3
            mrow["PUE"] = 1 + d.get("cooling_kWh", np.nan) / max(1e-9, d.get("IT_kWh", np.nan))
            mrow["potable_m3"] = d.get("potable_m3", np.nan)
            mrow["WUE_site"] = 1000 * mrow["potable_m3"] / max(1e-9, d.get("IT_kWh", np.nan))
            for h in ("H_fullFC", "H_mechanical", "H_wetReject", "H_FWHigh"):
                mrow[h] = d.get(h, np.nan)
            if hc is not None:
                sel = (t_h > edges[i]) & (t_h <= edges[i + 1])
                mrow["peakCool_kW"] = float(np.max(hc[sel])) if sel.any() else np.nan
            if fws is not None:
                sel = (t_h > max(edges[i], 1)) & (t_h <= edges[i + 1])
                mrow["FWS_max_C"] = float(np.max(fws[sel])) if sel.any() else np.nan
            monthly.append(mrow)
    return row, monthly


# ----------------------------------------------------------------------------- output
def write_csv(path, rows):
    if not rows:
        return
    keys = []
    for r in rows:
        for k in r:
            if k not in keys:
                keys.append(k)
    with open(path, "w", encoding="utf-8-sig") as f:
        f.write(",".join(keys) + "\n")
        for r in rows:
            vals = []
            for k in keys:
                v = r.get(k, "")
                if isinstance(v, float):
                    v = "" if np.isnan(v) else ("%.6g" % v)
                v = str(v)
                vals.append('"%s"' % v if ("," in v or ";" in v) else v)
            f.write(",".join(vals) + "\n")


CASES = [t + temp for t in ("Dry", "Evap", "Hybrid") for temp in ("30", "40")]
CRITERIA = ["cooling_MWh", "potable_m3", "totalCost_USD", "carbon_t"]
METRICS = CRITERIA + ["peakCool_kW", "H_dryReject", "H_economizer", "H_wetReject",
                      "H_mechanical", "electricity_USD", "water_USD", "sewer_USD",
                      "waterSewerCost_USD", "PUE_annual", "WUE_site_L_per_kWh",
                      "WUE_source_L_per_kWh"]


def comparison_rows(rows):
    by = {r["case"]: r for r in rows}
    out = []
    for t in ("Dry", "Evap", "Hybrid"):
        a, b = by[t + "30"], by[t + "40"]
        d = {"comparison": f"{t}40 vs {t}30"}
        for k in METRICS:
            d[k + "_30"], d[k + "_40"] = a[k], b[k]
            d[k + "_delta"] = b[k] - a[k]
        out.append(d)
    return out


def ranking(rows):
    ranks = []
    for r in rows:
        scores = {"rank_" + k: 1 + sum(other[k] < r[k] for other in rows) for k in CRITERIA}
        ranks.append({"case": r["case"], **scores, "rank_sum": sum(scores.values()),
                      "checks": r["checks"]})
    return sorted(ranks, key=lambda d: d["rank_sum"])


def findings(rows, rank):
    out = [{"item": "Control", "result": "All six cases use our optimized control strategy."},
           {"item": "Hours", "result": "Dry rejection, economizer, evaporative rejection and mechanical cooling can overlap."},
           {"item": "Electricity", "result": "Energy charges plus demand charges."}]
    for key in CRITERIA:
        best = min(r[key] for r in rows)
        names = ", ".join(r["case"] for r in rows if r[key] == best)
        out.append({"item": "Minimum " + key, "result": names, "value": best})
    out.append({"item": "Method", "result": "Equal rank weights for the four minima above. Ties share rank. Lowest sum wins."})
    winners = [r for r in rank if r["rank_sum"] == rank[0]["rank_sum"]]
    for r in winners:
        out.append({"item": "Preferred configuration" if r["checks"] == "OK" else "Provisional choice",
                    "result": r["case"], "checks": r["checks"], "rank_sum": r["rank_sum"]})
    return out


def print_table(rows):
    cols = [("case", "%-11s"), ("PUE_annual", "%6.3f"), ("cooling_MWh", "%9.0f"), ("peakCool_kW", "%8.0f"),
            ("potable_m3", "%9.0f"), ("WUE_site_L_per_kWh", "%6.2f"), ("WUE_source_L_per_kWh", "%6.2f"),
            ("carbon_t", "%8.0f"), ("totalCost_USD", "%11.0f"), ("H_fullFC", "%6.0f"),
            ("H_mechanical", "%6.0f"), ("H_wetReject", "%6.0f"), ("h_FWS_gt_set+0.5", "%6.1f"),
            ("h_standby_CH5_running", "%6.0f")]
    head = ["case", "PUE", "cool MWh", "peak kW", "water m3", "WUEs", "WUEsrc", "CO2 t",
            "cost USD", "fullFC", "mech", "wet", "FWhi h", "CH5 h"]
    w = [11, 6, 9, 8, 9, 6, 6, 8, 11, 6, 6, 6, 6, 6]
    print(" ".join(h.rjust(x) if i else h.ljust(x) for i, (h, x) in enumerate(zip(head, w))))
    for r in rows:
        out = []
        for (k, f), x in zip(cols, w):
            v = r.get(k, np.nan)
            try:
                s = f % v
            except TypeError:
                s = str(v)
            out.append(s.rjust(x) if k != "case" else s.ljust(x))
        print(" ".join(out))
    print()
    for r in rows:
        print("  %-11s %s" % (r["case"], r["checks"]))


def plots(rows, monthly, outdir):
    try:
        import matplotlib
        matplotlib.use("Agg")
        import matplotlib.pyplot as plt
    except ImportError:
        print("matplotlib not installed - skipping plots")
        return
    style = {
        "font.family": "serif", "font.serif": ["Times New Roman", "DejaVu Serif"],
        "font.size": 15, "axes.titlesize": 18, "axes.labelsize": 16,
        "legend.fontsize": 14, "hatch.linewidth": 1.1, "axes.linewidth": .75,
        "axes.spines.top": False, "axes.spines.right": False,
        "axes.grid": True, "axes.axisbelow": True, "grid.color": "#d6d6d6",
        "grid.linestyle": "--", "grid.linewidth": .45, "legend.frameon": False,
        "pdf.fonttype": 42,
    }
    with plt.rc_context(style):
        draw_figures(plt, rows, monthly, outdir)
    print("plots written to", outdir)


def draw_figures(plt, rows, monthly, outdir):
    def save(fig, name, formats=("png", "pdf")):
        for ext in formats:
            fig.savefig(os.path.join(outdir, name + "." + ext), dpi=400,
                        bbox_inches="tight", pad_inches=.1)
        plt.close(fig)

    colors = {"Evap": "#159778", "Dry": "#3876b4", "Hybrid": "#e38b32"}
    techs = list(dict.fromkeys(r["technology"] for r in rows))
    settings = [(30, "o"), (40, "^")]
    annual = {(r["technology"], r["FWS_set_C"]): r for r in rows}
    from matplotlib.patches import Patch
    fig, axes = plt.subplots(1, 3, figsize=(17, 4.1), constrained_layout=True)
    x = np.arange(len(techs))
    for ax, (key, title, unit, scale) in zip(axes, [
            ("PUE_annual", "Power usage effectiveness", "Annual PUE", 1),
            ("WUE_site_L_per_kWh", "Site water use", "WUE (L/kWh IT)", 1),
            ("totalCost_USD", "Annual operating cost", "Cost (million USD)", 1e6)]):
        ax.grid(False, axis="x")
        values = np.array([r[key] / scale for r in rows])
        low, high = values.min(), values.max()
        span = high - low
        # Zoom only when all values are close and well above zero.
        bottom = max(0., low - .35 * span) if 0 < span < .4 * high else 0.
        ax.set_ylim(bottom, high + .24 * (high - bottom) if high > 0 else 1.)
        ax.ticklabel_format(axis="y", useOffset=False, style="plain")
        if bottom > 0:
            for y in (.015, .035):
                ax.plot([-.013, .013], [y - .009, y + .009], transform=ax.transAxes,
                        color="black", lw=1.5, clip_on=False, zorder=5)
            unit += "\n(truncated axis)"
        for temp, shift, hatch in [(30, -.19, ""), (40, .19, "///")]:
            vals = [annual[t, temp][key] / scale for t in techs]
            bars = ax.bar(x + shift, vals, .22, color=[colors[t] for t in techs],
                          hatch=hatch, edgecolor="#273748", linewidth=.65)
            for bar, val in zip(bars, vals):
                ax.annotate(f"{val:.2f}", (bar.get_x() + bar.get_width()/2, val),
                            xytext=(0, 4), textcoords="offset points", rotation=0,
                            ha="center", va="bottom", fontsize=14)
        ax.set_xlim(-.47, len(techs) - .53)
        ax.set_xticks(x)
        ax.set_xticklabels(techs)
        ax.set(title=title, ylabel=unit)
    handles = [Patch(facecolor="#cbd4dc", edgecolor="#273748", hatch=h, label=label)
               for h, label in [("", "30 °C"), ("///", "40 °C")]]
    fig.legend(handles=handles, ncol=2, loc="upper center", bbox_to_anchor=(.5, 0))
    save(fig, "ashrae_annual")

    def line_style(t, temp, marker):
        return dict(color=colors[t], marker=marker, ms=6, lw=2,
                    ls="-" if temp == 30 else "--", label=f"{t} {temp} °C",
                    markerfacecolor=colors[t] if temp == 30 else "white",
                    markeredgewidth=1.4)

    if monthly:
        fig, axes = plt.subplots(1, 2, figsize=(15, 5), constrained_layout=True)
        for t in techs:
            for temp, marker in settings:
                case = annual[t, temp]["case"]
                data = {m["month"]: m for m in monthly if m["case"] == case}
                for ax, key in zip(axes, ["PUE", "H_fullFC"]):
                    ax.plot(MONTHS, [data.get(mon, {}).get(key, np.nan) for mon in MONTHS],
                            **line_style(t, temp, marker))
        axes[0].set(title="Monthly power usage effectiveness", ylabel="PUE")
        axes[1].set(title="Full free cooling", ylabel="Operating hours (h)")
        for ax in axes:
            ax.tick_params(axis="x", labelrotation=35)
            ax.margins(x=.035)
        handles, labels = axes[0].get_legend_handles_labels()
        fig.legend(handles, labels, ncol=6, loc="upper center", bbox_to_anchor=(.5, 0),
                   columnspacing=1.3)
        save(fig, "ashrae_monthly")

    metrics = [("PUE_annual", "PUE"), ("peakCool_kW", "Peak\npower"),
               ("WUE_site_L_per_kWh", "Site\nWUE"), ("totalCost_USD", "Operating cost"),
               ("WUE_source_L_per_kWh", "Source\nWUE"), ("carbon_t", "Carbon\nemissions")]
    values = np.array([[r[k] for k, _ in metrics] for r in rows])
    spread = np.ptp(values, axis=0)
    # All six criteria are minimized. Constant axes give every case the same score.
    scores = np.divide(values.max(axis=0) - values, spread,
                       out=np.ones_like(values, dtype=float), where=spread > 0)
    angles = np.linspace(0, 2 * np.pi, len(metrics), endpoint=False)
    fig, axes = plt.subplots(2, 3, figsize=(15, 9.5), subplot_kw={"projection": "polar"})
    fig.subplots_adjust(left=.075, right=.925, top=.90, bottom=.055, wspace=.44, hspace=.40)
    closed = np.r_[angles, angles[0]]
    by_case = {r["case"]: score for r, score in zip(rows, scores)}
    labels = [label for _, label in metrics]
    for i, (temp, marker) in enumerate(settings):
        for j, t in enumerate(techs):
            ax = axes[i, j]
            score = by_case[annual[t, temp]["case"]]
            radii = np.r_[score, score[0]]
            ax.set_theta_offset(np.pi / 2)
            ax.set_theta_direction(-1)
            ax.set_xticks(angles)
            ax.set_xticklabels(labels, fontsize=15)
            for label, angle in zip(ax.get_xticklabels(), angles):
                if abs(np.sin(angle)) > .1:
                    label.set_ha("left" if np.sin(angle) > 0 else "right")
            ax.tick_params(axis="x", pad=5)
            # Keep the same cross-case normalization, with zero on a visible inner ring.
            ax.set_ylim(-.22, 1.04)
            ax.set_yticks([0, .25, .5, .75, 1])
            ax.set_yticklabels(["0", "25", "50", "75", "100"], color="#425363", fontsize=12)
            ax.set_rlabel_position(28)
            ax.spines["polar"].set_visible(False)
            ax.grid(color="#9baab5", linewidth=.85, linestyle="--", alpha=.85)
            ax.fill(closed, radii, color=colors[t], alpha=.18, linewidth=0)
            ax.plot(closed, radii, color=colors[t], alpha=1, lw=3, marker=marker,
                    ms=8, markeredgecolor="white", markeredgewidth=1, zorder=4)
            ax.set_title(f"{t}  {temp} °C", pad=32, fontweight="bold")
    save(fig, "ashrae_pue_wue")

    save(energy_water_figure(plt, rows), "ashrae_energy_water", formats=("pdf",))


def energy_water_figure(plt, rows):
    colors = {"Dry": "#2475AB", "Evap": "#04896D", "Hybrid": "#D8790C"}
    font = {"family": ["Times New Roman", "DejaVu Serif"], "size": 12}
    fig, ax = plt.subplots(figsize=(8.5, 2.95), constrained_layout=True)
    ax.set(xlim=(4, 17), ylim=(-18, 249), xticks=np.arange(4, 17, 2),
           yticks=np.arange(0, 201, 50))
    ax.set_xlabel("Annual cooling electricity (GWh)", **font)
    ax.set_ylabel("Potable water (10³ m³)", **font)
    ax.spines[["top", "right"]].set_visible(False)
    ax.set_axisbelow(True)
    ax.grid(True, color="#dbe3eb", linewidth=.9, linestyle="-")
    for tick in ax.get_xticklabels() + ax.get_yticklabels():
        tick.set_fontfamily(font["family"])
        tick.set_fontsize(font["size"])
    for row in rows:
        name = row["case"]
        xy = float(row["cooling_MWh"])/1000, float(row["potable_m3"])/1000
        marker = "o" if name.endswith("30") else "D"
        ax.scatter(*xy, marker=marker, s=100, color=colors[name[:-2]],
                   edgecolors="none", zorder=3)
        offset = {"Dry30": (-11, 10), "Dry40": (11, 10)}.get(name, (11, 0))
        ax.annotate(name, xy, xytext=offset, textcoords="offset points",
                    ha="right" if name == "Dry30" else "left", va="center",
                    fontweight="bold" if name == "Hybrid40" else "normal", **font)
    return fig


def write_xlsx(path, rows, monthly, comp, rank, results):
    try:
        import pandas as pd
    except ImportError:
        print("pandas not installed - skipping xlsx (CSV files are written)")
        return
    try:
        with pd.ExcelWriter(path, engine="openpyxl") as xw:
            pd.DataFrame(results).to_excel(xw, sheet_name="Decision", index=False)
            pd.DataFrame(rows).to_excel(xw, sheet_name="Summary", index=False)
            pd.DataFrame(rank).to_excel(xw, sheet_name="Ranking", index=False)
            if comp:
                pd.DataFrame(comp).to_excel(xw, sheet_name="Comparison", index=False)
            if monthly:
                pd.DataFrame(monthly).to_excel(xw, sheet_name="Monthly", index=False)
            for sheet in xw.sheets.values():
                sheet.freeze_panes = "B2"
                for col in sheet.columns:
                    width = max(len(str(cell.value or "")) for cell in col)
                    sheet.column_dimensions[col[0].column_letter].width = max(14, width + 3)
        print("wrote", path)
    except Exception as e:  # openpyxl missing etc.
        print("xlsx not written (%s) - CSV files are available" % e)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    code_dir = os.path.dirname(os.path.abspath(__file__))
    ap.add_argument("--dir", default=os.path.join(code_dir, "Data"), help="input folder")
    ap.add_argument("--out", default=os.path.join(code_dir, "Reports", "v28", "six_cases"), help="output folder")
    ap.add_argument("--plots", action="store_true", help="write PNG and PDF charts (matplotlib)")
    a = ap.parse_args()

    files = [os.path.join(a.dir, f"v28_{case}.mat") for case in CASES]
    missing = [f for f in files if not os.path.isfile(f)]
    if missing:
        sys.exit("Missing required files: " + ", ".join(missing))
    rows, monthly = [], []
    for f in files:
        try:
            r, m = analyze(f)
        except Exception as e:
            sys.exit(f"Cannot analyze {f}: {e}")
        if abs(r["simulated_h"] - HOURS_YEAR) > 1:
            sys.exit(f"Expected annual results for {f}, got {r['simulated_h']} h")
        missing = [k for k in METRICS if not np.isfinite(r[k])]
        if missing:
            sys.exit(f"Missing metrics in {f}: {', '.join(missing)}")
        rows.append(r)
        monthly.extend(m)
    comp = comparison_rows(rows)
    rank = ranking(rows)
    results = findings(rows, rank)
    print_table(rows)
    for item in results:
        print(item["item"], item["result"], item.get("value", ""), item.get("checks", ""))

    out = a.out
    os.makedirs(out, exist_ok=True)
    write_csv(os.path.join(out, "ashrae_summary.csv"), rows)
    write_csv(os.path.join(out, "ashrae_monthly.csv"), monthly)
    write_csv(os.path.join(out, "ashrae_comparison.csv"), comp)
    print("\nwrote ashrae_summary.csv, ashrae_monthly.csv, ashrae_comparison.csv in", os.path.abspath(out))
    write_csv(os.path.join(out, "ashrae_decision.csv"), results)
    write_csv(os.path.join(out, "ashrae_ranking.csv"), rank)
    write_xlsx(os.path.join(out, "ashrae_report.xlsx"), rows, monthly, comp, rank, results)
    if a.plots:
        plots(rows, monthly, out)


if __name__ == "__main__":
    main()
