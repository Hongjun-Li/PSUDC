"""Hybrid40 combined stress analysis. Run with --dir Code/Data from the project root."""
import argparse
from pathlib import Path
import warnings

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Patch
import numpy as np
import pandas as pd
from scipy.io import loadmat

GRID = np.arange(4680*3600, 4800*3600+1, 600)
X = GRID / 3600
START, STOP = 4704, 4776
PERIODS = {"Stress window": (4704, 4776), "Before": (4680, 4704), "After": (4776, 4800)}
RN, RS, PN, PS = "Rule - normal", "Rule - stress", "Proposed - normal", "Proposed - stress"
FILES = {RN: "Hybrid40Rule", RS: "Hybrid40RuleStress", PN: "Hybrid40", PS: "Hybrid40Stress"}
COLORS = {RN: "#a4a8ae", RS: "#353940", PN: "#79b6e3", PS: "#07579c"}
STRESSED = (RS, PS)
MODES = ["Idle", "Mechanical", "Partial free cooling", "Full free cooling"]
PALETTE = ["#d5dae0", "#d98049", "#339c94", "#265c98"]
ENERGY = "cooling chiller pump fan facility IT".split()
TOTALS = ("potable_m3 evaporation_m3 blowdown_m3 energyCost_USD waterSewerCost_USD carbon_t").split()
HOURS = "H_fullFC H_partialFC H_mechanical H_wetReject H_dryOnly H_FWHigh H_dryReject".split()
STATES = "nRun nWet nDry coolingMode stress".split()
INSTANT = ("T_FWS_degC T_CHWS_degC T_CWS_degC wetBulb_degC dryBulb_degC QUnmet P_IT "
           "Q_WSE Q_Chiller towers.QDry towers.QWet meters.hourCool_kW").split()
PARAMS = "stressStart stressStop nWetStress nChillerOutStress TFWSet".split()
NAN = np.nan


def strings(a):
    return ["".join(row).strip(" \x00") for row in a]


def read(path):
    m = loadmat(path, chars_as_strings=False)
    trans = strings(m["Aclass"])[3] == "binTrans"
    names = strings(m["name"].T if trans else m["name"])
    info = m["dataInfo"].T if trans else m["dataInfo"]
    lookup = dict(zip(names, info))
    blocks = {i: (m[f"data_{i}"] if trans else m[f"data_{i}"].T) for i in [1, 2]}
    t = blocks[2][0].astype(float)
    # The last record at an event contains the post-event state.
    idx = np.flatnonzero((t >= GRID[0]) & (t <= GRID[-1]))
    idx = idx[np.argsort(t[idx], kind="stable")]
    if not idx.size:
        raise ValueError("no data in the requested time interval")
    idx = idx[np.r_[np.diff(t[idx]) > 0, True]]
    ts = t[idx]
    if ts[0] > GRID[0] or ts[-1] < GRID[-1]:
        raise ValueError("incomplete coverage of hours 4680–4800")
    held = np.searchsorted(ts, GRID, side="right") - 1
    missing = []

    def series(key):
        if key not in lookup:
            missing.append(key)
            return np.full(len(X), NAN)
        block, col = map(int, lookup[key][:2])
        v = blocks[block or 2][abs(col)-1].astype(float) * np.sign(col)
        if block == 1:
            return np.full(len(X), v[0])
        return v[idx][held] if key in STATES else np.interp(GRID, ts, v[idx])

    d = {k: series(k) for k in STATES + INSTANT + HOURS + PARAMS}
    for k in TOTALS + [e + "_kWh" for e in ENERGY]:
        d[k] = series("meters." + k)
    d["sample_min"] = np.median(np.diff(ts)) / 60
    if missing:
        warnings.warn(f"{path.name} missing variables: {', '.join(missing)}")
    # Non-overlapping hourly means, from cumulative electricity at clock hours.
    hourly = np.diff(d["cooling_kWh"][::6])
    if not np.isfinite(hourly).all():
        hourly = d["meters.hourCool_kW"][6::6]
    d["power"] = np.repeat(hourly, 6)
    return d


def ratio(n, d):
    return n/d if d > 0 else NAN


def integral(v, hours=1/6):
    return ((v[:-1] + v[1:]) * .5).sum() * hours / 1e6


def recovery(d):
    y = d["T_FWS_degC"][X >= STOP]
    hits = np.flatnonzero(y <= 40.2)
    if not hits.size or not np.isfinite(y[:hits[0]+1]).all():
        return NAN
    i = hits[0]
    if i == 0:
        return 0.
    return (i-1 + (y[i-1]-40.2)/(y[i-1]-y[i]))/6


def summarize(label, d, period):
    start, end = PERIODS[period]
    a, b = (start-4680)*6, (end-4680)*6
    s = slice(a, b)
    closed = slice(a, b+1)
    def diff(k):
        return d[k][b] - d[k][a]

    r = {"case": label, "period": period, "start_h": start, "end_h": end,
         "native_interval_min": d["sample_min"]}
    r.update({k+"_MWh": diff(k+"_kWh")/1000 for k in ENERGY})
    r.update({k: diff(k) for k in TOTALS+HOURS})
    r["PUE"] = ratio(r["facility_MWh"], r["IT_MWh"])
    r["WUE_site_L_per_kWh"] = ratio(r["potable_m3"], r["IT_MWh"])
    r["peakCool_kW"] = np.max(d["power"][s])
    fws = d["T_FWS_degC"][closed]
    r["FWS_max_C"] = np.max(fws)
    for threshold in (40, 41):
        r[f"FWS_above_{threshold}_h"] = (np.sum(fws[:-1] > threshold)/6
                                         if np.isfinite(fws).all() else NAN)
    for k in ("QUnmet", "Q_WSE", "Q_Chiller", "towers.QDry", "towers.QWet"):
        r[k+"_MWh"] = integral(d[k][closed])
    r["unmet_pct_IT"] = ratio(100*r["QUnmet_MWh"], r["IT_MWh"])
    r["unmet_hourly_check_pct"] = ratio(100*integral(d["QUnmet"][a:b+1:6], hours=1), r["IT_MWh"])
    for k in ("nRun", "nWet", "nDry"):
        r[k+"_max"] = np.max(d[k][s])
        r[k+"_mean"] = np.mean(d[k][s])
    r["wet_over_2"] = bool(r["nWet_max"] > 2) if np.isfinite(r["nWet_max"]) else NAN
    for i, mode in enumerate(MODES):
        v = d["coolingMode"][s]
        r["mode_"+mode.replace(" ", "_")+"_h"] = np.sum(v == i-1)/6 if np.isfinite(v).all() else NAN
    active = label in STRESSED and period == "Stress window"
    r["available_chillers"] = 4 if active else 5
    r["recovery_h"] = recovery(d) if active else NAN
    reasons = []
    if not np.all(d["stress"][s] == int(active)):
        reasons.append("stress flag missing or inconsistent")
    if active:
        for k, val in zip(PARAMS[:4], (START*3600, STOP*3600, 2, 1)):
            if d[k][0] != val:
                reasons.append(k+" mismatch")
    if not np.isclose(d["TFWSet"][0], 313.15, atol=.01):
        reasons.append("FWS setpoint mismatch")
    for k, limit in [("FWS_above_41_h", 1), ("unmet_pct_IT", .1),
                     ("nRun_max", r["available_chillers"]), ("nWet_max", 2 if active else np.inf)]:
        if not np.isfinite(r[k]):
            reasons.append(k+" unavailable")
        elif r[k] > limit:
            reasons.append(f"{k} > {limit}")
    r["status"] = "WARN" if reasons else "PASS"
    r["reason"] = ", ".join(reasons)
    return r


def comparisons(main):
    rows = []
    for a, b in [(PS, RS), (RS, RN), (PS, PN)]:
        row = {"case": a, "reference": b, "available": a in main and b in main}
        if row["available"]:
            for key in list(main[a])[5:]:
                if key in ("status", "reason", "wet_over_2", "available_chillers"):
                    continue
                delta = main[a][key] - main[b][key]
                row[key+"_delta"] = delta
                if key in ("cooling_MWh", "peakCool_kW", "potable_m3", "PUE"):
                    row[key+"_change_pct"] = ratio(100*delta, main[b][key])
        rows.append(row)
    return pd.DataFrame(rows)


def figures(out, cases, main):
    plt.rcParams.update({"font.family": "serif", "font.serif": ["Times New Roman", "DejaVu Serif"],
                         "font.size": 12, "axes.spines.top": False, "axes.spines.right": False,
                         "legend.frameon": False, "axes.axisbelow": True, "grid.linewidth": .5,
                         "grid.color": "#d5dce1", "grid.linestyle": "--"})
    def save(fig, name):
        fig.savefig(out / ("stress_"+name+".png"), dpi=150, bbox_inches="tight")
        plt.close(fig)

    def time_axes(axes):
        for ax in axes:
            ax.axvspan(START, STOP, color="#ffe8e6", zorder=-3)
            ax.set_xlim(4680, 4800)
            ax.set_xticks(np.arange(4680, 4801, 12))
            ax.grid(True)
        axes[-1].set_xlabel("Hour of year")

    def plot(ax, label, v, step=False):
        ax.plot(X, v, color=COLORS[label], lw=1.8, label=label,
                linestyle="-" if label in STRESSED else "--",
                drawstyle="steps-post" if step else "default")

    def legend(ax):
        ax.legend(loc="lower center", bbox_to_anchor=(.5, 1.01), ncol=4)

    sequence_colors = {RN: "#343B46", RS: "#70349C", PN: "#005CAB", PS: "#935500"}
    def case_panels(metrics, name):
        fig, panels = plt.subplots(4, 3, figsize=(19, 6.8), sharex=True, sharey="col")
        fig.subplots_adjust(left=.108, right=.98, top=.91, bottom=.21, hspace=.19, wspace=.21)
        for j, (key, title) in enumerate(metrics):
            column = panels[:, j]
            time_axes(column)
            column[0].set_title(title, fontsize=22, pad=10)
            column[-1].set_xlabel("Hour of year", fontsize=17)
            column[-1].set_xticks(np.arange(4680, 4801, 24))
            for i, label in enumerate(FILES):
                ax = column[i]
                ax.set_facecolor("#eff9ed")
                if key in STATES:
                    ax.set_ylim(-.35, 5.35)
                    ax.set_yticks([0, 2, 4])
                    ax.set_yticks([1, 3, 5], minor=True)
                else:
                    from matplotlib.ticker import MaxNLocator
                    ax.yaxis.set_major_locator(MaxNLocator(nbins=3, min_n_ticks=2))
                    ax.ticklabel_format(axis="y", useOffset=False, style="plain")
                    ax.margins(y=.12)
                    if key == "T_FWS_degC":
                        from matplotlib.ticker import MultipleLocator
                        ax.yaxis.set_major_locator(MultipleLocator(.5))
                        ax.axhline(40, color="#747474", ls=":", lw=1.2)
                ax.tick_params(axis="y", labelleft=True, labelsize=14, length=2)
                ax.tick_params(axis="x", labelsize=15)
                if j == 0:
                    ax.text(-.16, .5, label.replace(" - ", "\n"), transform=ax.transAxes,
                            ha="right", va="center", fontsize=18)
                if label in cases and np.isfinite(cases[label][key]).any():
                    v = cases[label][key]
                    if key == "power":
                        v = np.r_[v, v[-1]]
                    ax.plot(X, v, color=sequence_colors[label], linewidth=2.2,
                            drawstyle="steps-post" if key in STATES or key == "power" else "default")
                else:
                    ax.text(.5, .5, "No data", ha="center", va="center", transform=ax.transAxes)
        fig.legend(handles=[Patch(facecolor="#eff9ed", edgecolor="#b6dbaf", label="Outside stress window"),
                            Patch(facecolor="#ffe8e6", edgecolor="#edb7b4", label="Stress window (4704–4776 h)")],
                   loc="lower center", bbox_to_anchor=(.545, 0), ncol=2, fontsize=16, frameon=False)
        save(fig, name)

    case_panels([("nRun", "Chillers"), ("nWet", "Wet cells"), ("nDry", "Dry cells")], "sequences")
    case_panels([("T_FWS_degC", "FWS (°C)"), ("T_CHWS_degC", "CHWS (°C)"),
                 ("power", "Cooling power (kW)")], "temperatures_cooling")

    fig, axes = plt.subplots(8, 1, figsize=(13, 15), sharex=True, constrained_layout=True)
    time_axes(axes)
    weather = cases.get(RS, next(iter(cases.values())))
    for name, color, key in [("Dry bulb", "#bd6126", "dryBulb_degC"), ("Wet bulb", "#16867b", "wetBulb_degC")]:
        axes[0].plot(X, weather[key], color=color, label=name)
    axes[0].set_ylabel("Outdoor (°C)")
    legend(axes[0])
    for ax, (key, title) in zip(axes[1:], [
            ("T_FWS_degC", "FWS (°C)"), ("T_CHWS_degC", "CHWS (°C)"), ("power", "Cooling (kW)"),
            ("nRun", "Chillers"), ("nWet", "Wet cells"), ("nDry", "Dry cells"), ("QUnmet", "Unmet (kW)")]):
        for label, d in cases.items():
            v = d[key]
            if key == "power":
                v = np.r_[v, v[-1]]
            plot(ax, label, v/1000 if key == "QUnmet" else v, key in STATES or key == "power")
        ax.set_ylabel(title)
        if key in STATES:
            ax.set_ylim(-.25, 5.5)
            ax.set_yticks(range(6))
    legend(axes[1])
    for temp, color, note in [(40, "#16867b", "Setpoint"), (41, "#c04235", "Warning")]:
        axes[1].axhline(temp, color=color, ls=":", lw=1.4)
        axes[1].text(1.005, temp, note, transform=axes[1].get_yaxis_transform(), color=color, va="center")
    axes[5].hlines(2, START, STOP, color="#be4239", ls=":", lw=2)
    # Retain the startup spike without obscuring the much smaller in-window loads.
    if any(np.any(d["QUnmet"] > 1e6) for d in cases.values()):
        axes[-1].set_yscale("symlog", linthresh=200)
        axes[-1].set_yticks([0, 100, 200, 1000, 10000])
        axes[-1].set_yticklabels(["0", "100", "200", "1,000", "10,000"])
        axes[-1].set_ylabel("Unmet (kW)\nsymlog")
    save(fig, "timeseries")

    fig, ax = plt.subplots(figsize=(12, 3.4), constrained_layout=True)
    time_axes([ax])
    for i, label in enumerate(FILES):
        if label not in cases:
            ax.text(4740, i, "No input file", ha="center", va="center")
            continue
        for j, color in enumerate(PALETTE):
            mask = cases[label]["coolingMode"][:-1] == j-1
            ax.bar(X[:-1][mask], .68, width=1/6, bottom=i-.34, color=color, align="edge", linewidth=0)
    ax.set_yticks(range(4))
    ax.set_yticklabels(FILES.keys())
    ax.set_ylim(3.55, -.55)
    ax.grid(False, axis="y")
    ax.legend(handles=[Patch(color=c, label=l) for c, l in zip(PALETTE, MODES)],
              loc="lower center", bbox_to_anchor=(.5, 1), ncol=4)
    save(fig, "modes")

    fig, axes = plt.subplots(2, 3, figsize=(14, 7), constrained_layout=True)
    for ax, (key, name, fmt) in zip(axes.flat, [
            ("cooling_MWh", "Cooling electricity (MWh)", ".2f"), ("peakCool_kW", "Peak cooling power (kW)", ".0f"),
            ("potable_m3", "Potable water (m³)", ".1f"), ("PUE", "PUE", ".3f"),
            ("FWS_max_C", "Maximum FWS (°C)", ".2f"), ("QUnmet_MWh", "Unmet load (MWh)", ".4g")]):
        for i, label in enumerate(FILES):
            val = main.get(label, {}).get(key, NAN)
            x = i//2 + (i%2-.5)*.36
            if np.isfinite(val):
                ax.bar(x, val, .33, color=COLORS[label])
                ax.annotate(format(val, fmt), (x, val), xytext=(0, 4), textcoords="offset points",
                            ha="center", fontsize=11)
            else:
                ax.text(x, .05, "N/A", transform=ax.get_xaxis_transform(), ha="center")
        ax.set_xticks([0, 1])
        ax.set_xticklabels(["Rule", "Proposed"])
        ax.set_xlim(-.5, 1.5)
        ax.set_title(name)
        ax.set_ylim(0, max(.00001, ax.get_ylim()[1]*1.16))
        ax.grid(axis="y")
    fig.legend(handles=[Patch(color=c, label=k) for k, c in COLORS.items()],
               loc="upper center", bbox_to_anchor=(.5, 0), ncol=4)
    save(fig, "kpi_bars")

    fig, ax = plt.subplots(figsize=(9, 5), constrained_layout=True)
    pts = {}
    for label, r in main.items():
        pts[label] = (r["potable_m3"], r["cooling_MWh"])
        ax.scatter(*pts[label], color=COLORS[label], marker="^" if label in STRESSED else "o",
                   s=100, label=label, zorder=3)
    for a, b in [(RN, RS), (PN, PS)]:
        if a in pts and b in pts and np.isfinite([pts[a], pts[b]]).all():
            ax.annotate("", pts[b], pts[a], arrowprops=dict(arrowstyle="->", color=COLORS[b],
                                                          lw=1.7, shrinkA=6, shrinkB=7))
    ax.set(xlabel="Potable water (m³)", ylabel="Cooling electricity (MWh)")
    ax.margins(.14)
    ax.grid(True)
    legend(ax)
    save(fig, "energy_water")

    fig, axes = plt.subplots(2, 1, figsize=(12, 6), constrained_layout=True, sharex=True, sharey=True)
    time_axes(axes)
    for ax, label in zip(axes, STRESSED):
        ax.set_ylabel("Thermal load (MW)")
        ax.set_title(label, loc="left")
        if label not in cases:
            ax.text(.5, .5, "No input file", ha="center", transform=ax.transAxes)
            continue
        d = cases[label]
        ax.stackplot(X, d["Q_WSE"]/1e6, d["Q_Chiller"]/1e6, colors=["#16867b", COLORS[label]],
                     alpha=.8, labels=["Economizer", "Chillers"])
        ax.legend(ncol=2, loc="lower right", facecolor="white", frameon=True)
    save(fig, "load_split")

    fig, axes = plt.subplots(2, 1, figsize=(12, 6), constrained_layout=True, sharex=True)
    time_axes(axes)
    for ax, (key, unit, scale) in zip(axes, [("cooling_kWh", "Cooling (MWh)", 1000),
                                           ("potable_m3", "Water (m³)", 1)]):
        for label, d in cases.items():
            plot(ax, label, (d[key]-d[key][0])/scale)
        ax.set_ylabel(unit)
    legend(axes[0])
    save(fig, "cumulative")


def report(main, cases):
    lines = ["# Hybrid40 combined stress test", "Hours 4704–4776 | 72 hours | 40 °C FWS setpoint"]
    for k in FILES:
        if k not in main:
            lines.append(f"**{k} unavailable.** Comparisons requiring this case cannot be evaluated.")
    for k in STRESSED:
        if k not in main:
            continue
        r = main[k]
        h = r["recovery_h"]
        rec = (f"{h:.2f} h" if np.isfinite(h) else
               "not observed within 24 h or missing data")
        lines.append(f"**{k} ({r['status']})**. FWS peaked at {r['FWS_max_C']:.3f} °C, with "
                     f"{r['FWS_above_40_h']:.2f} h above 40 °C and {r['FWS_above_41_h']:.2f} h above 41 °C. "
                     f"Unmet cooling was {r['QUnmet_MWh']:.6g} MWh ({r['unmet_pct_IT']:.6g}% of IT energy). "
                     f"Peak counts were {r['nRun_max']:g} chillers and {r['nWet_max']:g} wet cells. "
                     f"Time to FWS ≤ 40.2 °C after release was {rec}."
                     + (f" Check {r['reason']}." if r["reason"] else ""))
    for k in (RN, PN):
        if k in main:
            r = main[k]
            lines.append(f"**{k} ({r['status']})**. Estimated unmet cooling was {r['unmet_pct_IT']:.4f}% of IT energy.")
    for k in STRESSED:
        if k in main and main[k]["native_interval_min"] < 60:
            r = main[k]
            lines.append(f"**Sampling sensitivity for {k}.** Using only hourly samples changes the estimated "
                         f"unmet fraction from {r['unmet_pct_IT']:.4f}% to {r['unmet_hourly_check_pct']:.4f}%. "
                         "Interpolating hourly samples can spread short spikes across adjacent hours. "
                         "The difference in warnings alone does not demonstrate a reliability improvement.")
    for a, b in [(PS, RS), (RS, RN), (PS, PN)]:
        if a not in main or b not in main:
            continue
        def diff(key):
            return main[a][key] - main[b][key]
        lines.append(f"**{a} relative to {b}**. Cooling electricity changed by {diff('cooling_MWh'):+.2f} MWh "
                     f"({ratio(100*diff('cooling_MWh'), main[b]['cooling_MWh']):+.2f}%), "
                     f"hourly peak by {diff('peakCool_kW'):+.1f} kW, PUE by {diff('PUE'):+.4f} "
                     f"and potable water by {diff('potable_m3'):+.2f} m³.")
        if b in (RN, PN):
            lines.append(f"The two-cell cap limits wet heat rejection. Relative to normal operation, "
                         f"wet heat rejection changed by {diff('towers.QWet_MWh'):+.2f} MWh thermal, "
                         f"dry rejection by {diff('towers.QDry_MWh'):+.2f} MWh thermal and chiller output "
                         f"by {diff('Q_Chiller_MWh'):+.2f} MWh thermal. The simultaneous outage prevents "
                         "attributing these changes to the water restriction alone.")
    lines.append("The grid emergency removes one of five chillers, leaving four available including the spare. "
                 "Electricity prices are unchanged. The wet-cell limit represents roughly 50% availability, "
                 "not a fixed water volume. The chiller curves conservatively omit efficiency gains from warmer CHW supply.")
    lines.append("Native sample intervals in minutes are " +
                 ", ".join(f"{k} {v['sample_min']:g}" for k, v in cases.items()) +
                 ". Continuous signals are interpolated to 10 minutes and discrete states are held. "
                 "Short transients between samples may be missed. Peaks use clock-hour energy differences. "
                 "Recovery is zero if FWS is already at or below 40.2 °C at release.")
    return "\n\n".join(lines).replace("nan", "N/A") + "\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--dir", type=Path, default=Path("."))
    parser.add_argument("--prefix", default="v28_")
    parser.add_argument("--out", type=Path, default=Path("."))
    args = parser.parse_args()
    cases = {}
    for label, stem in FILES.items():
        path = args.dir / f"{args.prefix}{stem}.mat"
        if not path.is_file():
            warnings.warn(f"Skipping missing {path}")
            continue
        try:
            cases[label] = read(path)
        except (ValueError, KeyError, IndexError) as exc:
            warnings.warn(f"Skipping {path}: {exc}")
    if not cases:
        raise SystemExit("No usable cases.")
    out = args.out
    out.mkdir(parents=True, exist_ok=True)
    rows = [summarize(k, d, p) for p in PERIODS for k, d in cases.items()]
    stress = {r["case"]: r for r in rows if r["period"] == "Stress window"}
    summary = pd.DataFrame(rows)
    comp = comparisons(stress)
    print(summary.iloc[:len(stress)][["case", "cooling_MWh", "peakCool_kW", "PUE", "potable_m3",
                                     "FWS_max_C", "unmet_pct_IT", "status", "reason"]].round(5).to_string(index=False))
    summary.to_csv(out/"step3_stress_summary.csv", index=False, encoding="utf-8-sig")
    comp.to_csv(out/"step3_stress_comparisons.csv", index=False, encoding="utf-8-sig")
    try:
        from openpyxl.utils import get_column_letter
    except ImportError:
        warnings.warn("openpyxl unavailable. CSV only.")
    else:
        with pd.ExcelWriter(out/"step3_stress.xlsx", engine="openpyxl") as writer:
            for name, frame in [("Periods", summary), ("Stress comparisons", comp)]:
                frame.to_excel(writer, sheet_name=name, index=False)
                sheet = writer.sheets[name]
                sheet.freeze_panes = "C2"
                sheet.auto_filter.ref = sheet.dimensions
                for i, key in enumerate(frame.columns, 1):
                    sheet.column_dimensions[get_column_letter(i)].width = max(22, len(key)+4)
    (out/"step3_stress_summary.md").write_text(report(stress, cases), encoding="utf-8")
    figures(out, cases, stress)
    print(out.resolve())


if __name__ == "__main__":
    main()
