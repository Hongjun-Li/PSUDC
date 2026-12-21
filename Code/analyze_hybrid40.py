"""Hybrid40 sequential control comparison. Dependencies: numpy, scipy, matplotlib, openpyxl."""
import argparse
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from openpyxl import Workbook
from openpyxl.styles import Font, PatternFill, Alignment
from openpyxl.utils import get_column_letter

from analyze_baseline import Result, MONTH_END_H, MONTHS

ROOT = Path(__file__).resolve().parent
FILES = ["Rule", "_step1Reset", "_step2WSE", ""]
STEPS = ["Rule-based control", "+ CHW reset", "+ Waterside economizer", "+ Pump VFDs (fully optimized)"]
LABELS = ["Rule", "+ Reset", "+ WSE", "+ VFD"]
COLORS = ["#667381", "#3c83ae", "#118673", "#d48727"]
FLAGS = {
    "useCHWReset": "0111", "useWSE": "0011", "useRecycle": "0011",
    "usePrimaryVFD": "0001", "useCWVFD": "0001", "useLiftCorrection": "1111",
    "hybridWetFC": "1111", "wetFCAllowed": "0011",
}
HOURS = "H_dryReject H_dryOnly H_directDry H_economizer H_fullFC H_partialFC H_wetReject H_mechanical H_FWHigh".split()
ENERGY = "IT cooling chiller pump fan facility".split()
TOTALS = ("potable_m3 evaporation_m3 drift_m3 blowdown_m3 energyCost_USD demandCost_USD "
          "waterSewerCost_USD totalCost_USD carbon_t coolingCarbon_t").split()


def read_case(path, i):
    r = Result(str(path))
    check = {"File": path.name}
    for key, pattern in FLAGS.items():
        actual = r.get(key)
        if not np.all(actual == int(pattern[i])):
            raise ValueError(f"{path.name} {key} expected {pattern[i]}, found  {np.unique(actual)}")
        check[key] = int(pattern[i])
    for key, expected in [("TFWSet", 40), ("TCHWSet", 17 if i else 20/3)]:
        temp = r.get(key) - 273.15
        if not np.allclose(temp, expected, atol=.001):
            raise ValueError(f"{path.name} {key} expected {expected:.3f} °C, found  {temp[0]:.3f}")
        check[key + "_C"] = temp[0]
    t = r.time / 3600
    if len(t) != 8761 or not np.allclose(t, np.arange(8761), atol=.001, rtol=0):
        raise ValueError(f"{path.name} failed the annual hourly check. Range {t[0]}–{t[-1]} h across {len(t)} samples")
    print(path.name, "Control settings and annual hourly coverage verified.")
    data = {k: r.get(k) for k in HOURS + ["T_FWS_degC", "QUnmet"]}
    for k in TOTALS + [e + "_kWh" for e in ENERGY] + [
            "WI_grid", "waterRate", "sewerRate", "potable_kgal", "sewer_kgal",
            "hourCool_kW", "hourFac_kW"]:
        data[k] = r.get("meters." + k)
    for key, series in data.items():
        if not np.isfinite(series).all():
            raise ValueError(f"{path.name} {key} contains nonfinite values")
    data["time"] = t
    return check, data


def period(d, a, b):
    def delta(k):
        return float(d[k][b] - d[k][a])

    m = {k + "_MWh": delta(k + "_kWh") / 1000 for k in ENERGY}
    m.update({k: delta(k) for k in TOTALS + HOURS})
    it = m["IT_MWh"]
    if it <= 0:
        raise ValueError(f"IT energy <= 0 over hours {a}–{b}")
    m["PUE"] = m["facility_MWh"] / it
    m["WUE_site_L_per_kWh"] = m["potable_m3"] / it
    m["WUE_source_L_per_kWh"] = m["WUE_site_L_per_kWh"] + d["WI_grid"][0] * m["PUE"]
    m["peakCool_kW"] = max(d["hourCool_kW"][a+1:b+1])
    m["peakFac_kW"] = max(d["hourFac_kW"][a+1:b+1])
    m["electricity_USD"] = m["energyCost_USD"] + m["demandCost_USD"]
    m["water_USD"] = delta("potable_kgal") * d["waterRate"][0]
    m["sewer_USD"] = delta("sewer_kgal") * d["sewerRate"][0]
    m["FWS_max_C"] = max(d["T_FWS_degC"][a:b+1])
    q = d["QUnmet"][a:b+1]
    m["unmet_MWh"] = np.dot((q[:-1] + q[1:]) / 2, np.diff(d["time"][a:b+1])) / 1e6
    m["unmet_pct_IT"] = 100 * m["unmet_MWh"] / it
    return m


def tables(cases, start):
    annual, monthly, changes = [], [], []
    edges = [0] + MONTH_END_H
    for i, (check, d) in enumerate(cases):
        m = period(d, 0, 8760)
        tests = {"Full year": True, "H_FWHigh ≤ 10 h": m["H_FWHigh"] <= 10,
                 "Unmet load < 0.1%": m["unmet_pct_IT"] < .1, "FWS ≤ 41°C": m["FWS_max_C"] <= 41}
        status = {k: "PASS" if ok else "FAIL" for k, ok in tests.items()}
        print(STEPS[i], status)
        annual.append({"Control step": STEPS[i], **status, **m, **check})
        if i:
            prev = annual[i-1]
            changes.append({"Added control": ["CHW reset", "WSE + recycle and wet assist", "Primary and CW pump VFDs"][i-1],
                            "cooling_savings_pct": 100 * (1 - m["cooling_MWh"]/prev["cooling_MWh"]),
                            **{k: v - prev[k] for k, v in m.items()}})
        for month, a, b in zip(MONTHS, edges, edges[1:]):
            monthly.append({"Month": month, "Control step": STEPS[i], **period(d, a, b)})
    a = MONTH_END_H[5] + 24 * (start - 1)
    week = [period(d, a, a+168) for _, d in cases]
    return annual, changes, monthly, week


def conclusion(annual, changes):
    first, last = annual[0], annual[-1]
    reset = changes[0]["cooling_savings_pct"]
    water = changes[1]["potable_m3"]
    failed = [r["Control step"] for r in annual if "FAIL" in r.values()]
    savings = first["cooling_MWh"] - last["cooling_MWh"]
    water_note = (f"Annual potable water use increased by {water:,.2f} m³."
                  if water > 0 else f"Wet assist can increase water use. Here the change was {water:+,.2f} m³.")
    checks = ("Steps with failed checks include " + ", ".join(failed) + "."
              if failed else "All four steps passed the performance checks.")
    reset_note = "close to zero" if abs(reset) < .1 else "outside the expected near-zero range"
    return (
        f"Compared with rule-based control, fully optimized Hybrid40 "
        f"{'saved' if savings >= 0 else 'used an additional'} {abs(savings):,.2f} MWh of cooling electricity annually. "
        f"PUE changed from {first['PUE']:.3f} to {last['PUE']:.3f} and site WUE from "
        f"{first['WUE_site_L_per_kWh']:.3f} to {last['WUE_site_L_per_kWh']:.3f} L/kWh. "
        f"Chilled-water (CHW) reset alone yielded {reset:.4f}% savings, {reset_note}. "
        "The chiller curves assume no efficiency gain from warmer CHW supply. This conservative "
        "assumption leaves high-temperature free cooling as the main benefit of reset. "
        f"Enabling the waterside economizer, recirculation and wet assist together yielded "
        f"{changes[1]['cooling_savings_pct']:.2f}% savings. {water_note} "
        f"Adding variable-frequency drives to both pump groups yielded {changes[2]['cooling_savings_pct']:.2f}% savings. "
        "Each percentage uses the preceding step's cooling electricity as its baseline. "
        "The contributions depend on the sequence of reset, economizer and pump speed control. "
        f"{checks}"
    )



def workbook(out, annual, changes, monthly, week, start, text):
    wb = Workbook()
    ws = wb.active
    ws.title = "Hybrid40"
    for col, width in zip("ABC", [46, 20, 25]):
        ws.column_dimensions[col].width = width
    for offset, title, rows in [(1, f"Hybrid40 July {start}–{start+6}", week),
                                (7, "Hybrid40 Full year", annual)]:
        for i in range(5):
            vals = [title, "PUE", "WUE (L/kWh)"] if not i else [
                STEPS[i-1], rows[i-1]["PUE"], rows[i-1]["WUE_site_L_per_kWh"]]
            ws.row_dimensions[offset+i].height = 30
            for j, value in enumerate(vals, 1):
                c = ws.cell(offset+i, j, value)
                c.font = Font(name="Calibri", size=13, bold=not i, color="FFFFFF")
                c.fill = PatternFill("solid", fgColor="192D36" if not i else ("1B1B1B" if i%2 else "252525"))
                c.alignment = Alignment(horizontal="left" if j == 1 else "center", vertical="center")
                if i and j > 1:
                    c.number_format = "0.000" if j == 2 else "0.00"
    ws.sheet_view.showGridLines = False
    for line, value, height in [
            (13, text, 310),
            (14, "Site WUE equals potable water use divided by IT electricity use. Changes are current minus previous values. Operating hours can overlap across modes.", 65),
            (15, "Unmet load is the trapezoidal integral of hourly QUnmet divided by IT energy. The annual FWS maximum may miss peaks between samples. H_FWHigh uses the model integral.", 65)]:
        ws.merge_cells(start_row=line, start_column=1, end_row=line, end_column=3)
        ws.cell(line, 1, value).alignment = Alignment(wrap_text=True, vertical="center")
        ws.row_dimensions[line].height = height
    for title, rows in [("Annual comparison", annual), ("Control increments", changes), ("Monthly comparison", monthly)]:
        sheet = wb.create_sheet(title)
        sheet.append(list(rows[0]))
        for row in rows:
            sheet.append([row[k] for k in rows[0]])
        sheet.freeze_panes = "C2"
        sheet.auto_filter.ref = sheet.dimensions
        for j, col in enumerate(sheet.columns, 1):
            sheet.column_dimensions[get_column_letter(j)].width = max(18, len(str(col[0].value))+4, 42 if j <= 2 else 0)
            col[0].font = Font(bold=True, color="FFFFFF")
            col[0].fill = PatternFill("solid", fgColor="215365")
            for c in col[1:]:
                if c.value == "FAIL":
                    c.fill = PatternFill("solid", fgColor="FFBBBB")
                if isinstance(c.value, (float, np.floating)):
                    c.number_format = "#,##0.0000"
    wb.save(out / "Hybrid40.xlsx")


def plots(out, annual, monthly):
    plt.rcParams.update({"font.family": "serif", "font.serif": ["Times New Roman", "DejaVu Serif"],
                         "font.size": 14, "axes.titlesize": 16, "axes.spines.top": False,
                         "axes.spines.right": False, "axes.axisbelow": True, "grid.color": "#d6dce0",
                         "grid.linestyle": "--", "grid.linewidth": .6, "pdf.fonttype": 42})

    def save(fig, name):
        for ext in ["pdf", "png"]:
            fig.savefig(out / f"{name}.{ext}", dpi=320, bbox_inches="tight")
        plt.close(fig)

    fig, axes = plt.subplots(1, 3, figsize=(16, 4.2), constrained_layout=True)
    for ax, (key, title, unit, scale) in zip(axes, [
            ("peakCool_kW", "Peak cooling power", "Power (MW)", 1000),
            ("WUE_site_L_per_kWh", "Site WUE", "WUE (L/kWh IT)", 1),
            ("carbon_t", "Carbon emissions", "Emissions (kt CO₂e)", 1000)]):
        bars = ax.bar(LABELS, [r[key]/scale for r in annual], color=COLORS, width=.52)
        ax.bar_label(bars, fmt="%.2f", padding=3, fontsize=13)
        ax.set(title=title, ylabel=unit)
        ax.margins(y=.2)
        ax.grid(axis="y")
    save(fig, "02_kpi")

    strategies = [
        "Rule-based control\nOriginal control",
        "Control Strategy 1\n+ CHW reset",
        "Control Strategy 2\n+ Waterside economizer",
        "Control Strategy 3\n+ Pump VFDs",
    ]
    fig, (components, pue) = plt.subplots(1, 2, figsize=(16, 5.2), constrained_layout=True)
    for i, step in enumerate(STEPS):
        values = {r["Month"]: r["PUE"] for r in monthly if r["Control step"] == step}
        pue.plot(MONTHS, [values[m] for m in MONTHS], color=COLORS[i], label=strategies[i].splitlines()[0],
                 lw=2, ls=["-", "--", "-.", ":"][i], marker=["o", "s", "^", "D"][i],
                 ms=6, markerfacecolor="white", markeredgewidth=1.4)
    pue.set(title="Monthly PUE", ylabel="PUE")
    pue.tick_params(axis="x", rotation=35)
    pue.grid(True)
    pue.legend(ncol=2, loc="upper center", bbox_to_anchor=(.5, -.22),
               columnspacing=1.1, fontsize=13, frameon=False)

    left = np.zeros(len(annual))
    for key, color in zip(["chiller", "pump", "fan"], COLORS[1:]):
        vals = np.array([r[key + "_MWh"] for r in annual])
        components.barh(strategies, vals, left=left, color=color, label=key.title(), height=.58)
        left += vals
    components.invert_yaxis()
    components.set(title="Annual cooling electricity by component", xlabel="Electricity (MWh)")
    components.legend(ncol=3, loc="upper center", bbox_to_anchor=(.5, -.22),
                      fontsize=13, frameon=False)
    components.grid(axis="x")
    save(fig, "03_monthly_pue_components")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--dir", type=Path, default=ROOT / "Data")
    parser.add_argument("--out", type=Path, default=ROOT / "Reports" / "v28" / "hybrid40_controls")
    parser.add_argument("--july-start", type=int, choices=range(1, 26), default=1)
    parser.add_argument("--plots", action="store_true", help="Also accepted for compatibility. Figures are enabled by default.")
    args = parser.parse_args()
    cases = []
    for i, suffix in enumerate(FILES):
        path = args.dir / f"v28_Hybrid40{suffix}.mat"
        try:
            cases.append(read_case(path, i))
        except (OSError, KeyError, ValueError) as exc:
            raise SystemExit(f"{path.name} failed validation. Comparison stopped. {exc}") from exc
    annual, changes, monthly, week = tables(cases, args.july_start)
    text = conclusion(annual, changes)
    args.out.mkdir(parents=True, exist_ok=True)
    workbook(args.out, annual, changes, monthly, week, args.july_start, text)
    (args.out / "conclusion.txt").write_text(text, encoding="utf-8-sig")
    plots(args.out, annual, monthly)
    print(text)
    print(args.out)


if __name__ == "__main__":
    main()
