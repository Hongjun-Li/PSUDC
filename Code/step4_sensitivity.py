"""Annual Hybrid40 wet-assist sensitivity and concentration-cycle post-processing."""
import argparse
from pathlib import Path
import warnings

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from scipy.io import loadmat

WI, WATER, SEWER, KGAL = 4.52, 4.35, 9.88, 3.785
ON, OFF = "Hybrid40", "Hybrid40_dryFC"
BLUE, ORANGE = "#1965a5", "#d97722"
MONTHS = "Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec".split()
MONTH = np.repeat(MONTHS, np.array([31,28,31,30,31,30,31,31,30,31,30,31])*24)
HOURS = "H_fullFC H_partialFC H_mechanical H_wetReject H_dryOnly H_FWHigh".split()
METERS = ("cooling_kWh chiller_kWh pump_kWh fan_kWh facility_kWh IT_kWh potable_m3 "
          "evaporation_m3 blowdown_m3 drift_m3 energyCost_USD demandCost_USD waterSewerCost_USD "
          "totalCost_USD carbon_t peakCool_kW PUE_annual WUE_site WUE_source").split()
SERIES = "T_FWS_degC wetBulb_degC dryBulb_degC coolingMode nRun nWet".split()
NAN = np.nan


def div(x, y):
    return x / y if np.isfinite(y) and y != 0 else NAN


def read(path, detailed, plot_data=None):
    mat = loadmat(path, chars_as_strings=False, variable_names=["Aclass", "dataInfo", "name", "data_1", "data_2"])
    trans = "".join(mat["Aclass"][3]).strip(" \x00") == "binTrans"
    def orient(k):
        return mat[k].T if trans else mat[k]
    names = np.ascontiguousarray(orient("name"))
    labels = names.view("U"+str(names.shape[1])).ravel()
    lookup = {v.strip(" \x00"): i for i, v in enumerate(labels)}
    info = orient("dataInfo")
    blocks = {i: orient("data_"+str(i)) for i in [1, 2]}
    t = blocks[2][:, 0].astype(float) / 3600
    idx = np.argsort(t, kind="stable")
    idx = idx[np.r_[np.diff(t[idx]) > 0, True]]
    t = t[idx]
    if abs(t[0]) > .001 or abs(t[-1]-8760) > .001:
        print(f"Skipping nonannual {path.name} ({t[0]:g}–{t[-1]:g} h)")
        return None

    def get(k):
        if k not in lookup:
            return np.full(len(t), NAN)
        block, col = map(int, info[lookup[k], :2])
        v = blocks[block or 2][:, abs(col)-1].astype(float) * np.sign(col)
        return np.full(len(t), v[0]) if block == 1 else v[idx]

    annual = {k: get("meters."+k)[-1] for k in METERS}
    for k in ("IT_kWh", "facility_kWh", "drift_m3", "evaporation_m3"):
        if np.isnan(annual[k]):
            annual[k] = get(k)[-1]
    if plot_data is not None:
        # Plot-only diagnostics. Keep the annual and CoC records unchanged.
        q = get("QUnmet")
        unmet_mwh = np.sum((q[1:]+q[:-1])*.5*np.diff(t))/1e6
        plot_data[path.stem] = {**annual, **{k: get(k)[-1] for k in HOURS},
                                "unmet_pct": div(100*unmet_mwh, annual["IT_kWh"]/1000)}
    if not detailed:
        return annual, None
    annual.update({k: get(k)[-1] for k in HOURS})
    annual["hybridWetFC"] = get("hybridWetFC")[-1]
    annual["EF_grid"] = get("meters.EF_grid")[-1]
    data = {k: get(k) for k in SERIES}
    annual["FWS_max_C"] = np.max(data["T_FWS_degC"])
    annual["cooling_MWh"] = annual["cooling_kWh"]/1000
    # Integrate each calendar hour by differencing interpolated meter boundaries.
    grid = np.arange(8761)
    hourly = {}
    for k in ["cooling_kWh", "potable_m3", "totalCost_USD", "H_fullFC"]:
        hourly[k] = np.diff(np.interp(grid, t, get(k if k in HOURS else "meters."+k)))
    wb = np.interp(grid, t, data["wetBulb_degC"])
    hourly["wb"] = (wb[:-1]+wb[1:])/2
    return annual, hourly


def compare(a, b):
    rows = []
    for k in a:
        x, y = a[k], b[k]
        rows.append(dict(metric=k, ON=x, OFF=y, ON_minus_OFF=x-y, change_pct=div(100*(x-y), y)))
    def status(r):
        return "PASS" if r["FWS_max_C"] <= 41 and r["H_FWHigh"] <= 10 else "WARN"
    rows.append(dict(metric="FWS checks", ON=status(a), OFF=status(b)))
    print("FWS checks:", status(a), "(ON),", status(b), "(OFF)")
    de = b["cooling_MWh"]-a["cooling_MWh"]
    dw = a["potable_m3"]-b["potable_m3"]
    db = a["blowdown_m3"]-b["blowdown_m3"]
    ce = sum(b[k]-a[k] for k in ("energyCost_USD", "demandCost_USD"))
    cw = a["waterSewerCost_USD"]-b["waterSewerCost_USD"]
    grid = (b["facility_kWh"]-a["facility_kWh"])*a["EF_grid"]/1000
    water = (1.74*dw + 1.44*db)/KGAL/1000
    trade = dict(electricity_saved_MWh=de, extra_water_m3=dw, ratio_L_per_kWh=div(dw,de),
                 upstream_water_saved_L=1000*WI*de, net_source_water_saved_m3=WI*de-dw,
                 delta_WUE_source=a["WUE_source"]-b["WUE_source"],
                 electricity_savings_USD=ce, extra_water_sewer_USD=cw, net_savings_USD=ce-cw,
                 current_water_USD_m3=WATER/KGAL, fixed_sewer_USD_m3=SEWER/KGAL,
                 break_even_water_USD_m3=div(ce-SEWER*db/KGAL, dw),
                 grid_carbon_saved_t=grid, extra_water_carbon_t=water, net_carbon_saved_t=grid-water)
    rows.extend(dict(metric=k, tradeoff_value=v) for k, v in trade.items())
    return pd.DataFrame(rows), trade


def aggregate(x, y):
    wb = x["wb"]
    if not np.allclose(wb, y["wb"], equal_nan=True, atol=.01):
        warnings.warn("Weather differs. Bins use the ON wet bulb for paired hours.")
    frame = pd.DataFrame(dict(month=MONTH, wetbulb_low_C=np.floor(wb),
        ON_kW=x["cooling_kWh"], OFF_kW=y["cooling_kWh"],
        saved_MWh=(y["cooling_kWh"]-x["cooling_kWh"])/1000,
        extra_m3=x["potable_m3"]-y["potable_m3"],
        extra_fullFC_h=x["H_fullFC"]-y["H_fullFC"],
        net_savings_USD=y["totalCost_USD"]-x["totalCost_USD"]))
    cols = ["saved_MWh", "extra_m3", "extra_fullFC_h", "net_savings_USD"]
    monthly = frame.groupby("month")[cols].sum(min_count=1).reindex(MONTHS).reset_index()
    bins = frame.groupby("wetbulb_low_C").agg(hours=("month","size"), ON_kW=("ON_kW","mean"),
        OFF_kW=("OFF_kW","mean"), extra_m3_per_h=("extra_m3","mean"),
        saved_MWh=("saved_MWh",lambda v:v.sum(min_count=1)),
        extra_m3=("extra_m3",lambda v:v.sum(min_count=1))).reset_index()
    for table in (monthly, bins):
        table["r_L_per_kWh"] = table.extra_m3 / table.saved_MWh.where(table.saved_MWh > 0)
        table["source_saved_m3"] = WI*table.saved_MWh-table.extra_m3
    return monthly, bins


def cycles(system, r):
    evap, drift = r["evaporation_m3"], r["drift_m3"]
    rows = []
    for n in [5, 3, 4, 6, 8]:
        makeup = evap*n/(n-1)
        blow = max(0., evap/(n-1)-drift) if np.isfinite(evap+drift) else NAN
        cost = (WATER*makeup+SEWER*blow)/KGAL
        row = dict(system=system, CoC=n, makeup_m3=makeup, blowdown_m3=blow,
                   waterSewerCost_USD=cost, totalCost_USD=r["totalCost_USD"]-r["waterSewerCost_USD"]+cost,
                   WUE_site=div(1000*makeup,r["IT_kWh"]),
                   WUE_source=div(1000*makeup+WI*r["facility_kWh"],r["IT_kWh"]),
                   water_carbon_t=(1.74*makeup+1.44*blow)/KGAL/1000)
        if n == 5:
            for key, val in [("potable_m3",makeup), ("waterSewerCost_USD",cost)]:
                orig = r[key]
                err = 0. if val == orig == 0 else abs(div(100*(val-orig),orig))
                row[key+"_error_pct"] = err
                if not err < 1:
                    warnings.warn(f"{system} N=5 {key} error {err:.3g}% (NaN = meter unavailable)")
        rows.append(row)
    return sorted(rows, key=lambda v:v["CoC"])

DRY, EVAP, HYBRID = "#3474B3", "#1A9C76", "#E8892B"
EDGE, LIGHT = "#333333", "#cfd8e3"
CAP_NAMES = ["No assist", "1 cell", "2 cells", "3 cells", "5 cells"]
CAP_COLORS = ["#FBE3C8", "#F6C08A", "#F0A050", HYBRID, "#B85F0E"]
CAP_STEMS = [OFF, "Hybrid40_wet1", "Hybrid40_wet2", "Hybrid40_wet3", ON]
CAPTIONS = {
    "wetcap_kpis": "Annual cooling electricity, potable water and operating cost for five Hybrid40 wet-assist limits.",
    "wetcap_curve": "Marginal water use per kWh saved between adjacent Hybrid40 cases, with hollow markers where H_FWHigh exceeds 10 h or estimated unmet cooling exceeds 0.1% of IT energy.",
    "wetcap_modes": "Annual hours by cooling mode and heat rejection strategy for each wet-cell limit, with partial free cooling excluded from mechanical-only hours.",
    "wetbulb_bins": "Cooling power and additional water use with wet assist by outdoor wet-bulb temperature, with hourly sample counts in each 1 °C bin.",
    "coc": "Site water use effectiveness, water and sewer charges, and the water required per kWh saved by wet assist as cycles of concentration increase.",
}


def apply_report_style():
    plt.rcParams.update({
        "font.family": "serif", "font.serif": ["Times New Roman", "DejaVu Serif"],
        "mathtext.fontset": "stix", "font.size": 9, "axes.titlesize": 12,
        "axes.labelsize": 10, "xtick.labelsize": 9, "ytick.labelsize": 9,
        "axes.spines.top": False, "axes.spines.right": False, "axes.axisbelow": True,
        "axes.grid": True, "axes.grid.axis": "y", "grid.linestyle": "--",
        "grid.color": "#d9d9d9", "grid.linewidth": .6, "legend.frameon": False,
        "legend.fontsize": 9, "hatch.color": EDGE, "hatch.linewidth": .65,
        "pdf.fonttype": 42, "savefig.dpi": 300,
    })


def report_canvas(n=1, size=None):
    apply_report_style()
    return plt.subplots(1, n, figsize=size or ((13, 3.6) if n == 3 else (6.5, 4)),
                        constrained_layout=True)


def save_report(fig, out, name):
    try:
        for ext in ("png", "pdf"):
            path = out / f"step4_{name}.{ext}"
            fig.savefig(path, dpi=300, bbox_inches="tight")
            print("Saved", path)
    finally:
        plt.close(fig)


def axis_break(ax):
    ax.set_ylabel(ax.get_ylabel() + "\n(truncated axis)")
    for y in (.025, .049):
        ax.plot([-.018, .018], [y-.012, y+.012], transform=ax.transAxes,
                color="black", lw=1, clip_on=False, zorder=10)


def bar_labels(ax, bars, fmt):
    for bar in bars:
        val = bar.get_height()
        if not np.isfinite(val):
            continue
        xy = bar.get_x() + bar.get_width()/2, val
        ax.annotate(format(val, fmt), xy, xytext=(0, 3),
                    textcoords="offset points", va="bottom", ha="center", fontsize=9)


def wetcap_kpis(out, caps):
    fig, axes = report_canvas(3)
    for ax, (key, title, ylabel, fmt) in zip(axes, [
        ("energy", "(a) Cooling energy", "Cooling energy (MWh)", ",.0f"),
        ("water", "(b) Potable water", "Potable water (10³ m³)", ".1f"),
        ("cost", "(c) Annual operating cost", "Operating cost (million USD)", ".2f"),
    ]):
        vals = caps[key].to_numpy()
        bars = ax.bar(CAP_NAMES, vals, .32, color=CAP_COLORS, edgecolor=EDGE, linewidth=.8, hatch="////")
        bars[-1].set_linewidth(1.6)
        ax.set(title=title, ylabel=ylabel)
        ax.margins(x=.085)
        if key == "cost":
            ax.set_ylim(np.floor(vals.min()*10)/10-.05, vals.max()+.085)
            axis_break(ax)
        else:
            ax.set_ylim(0, vals.max()*1.19)
        bar_labels(ax, bars, fmt)
    print("Wet-cell KPIs (MWh, thousand m3, million USD) and marker checks")
    print(caps[["energy","water","cost","H_FWHigh","unmet_pct"]].round(4).to_string())
    save_report(fig, out, "wetcap_kpis")


def wetcap_curve(out, caps):
    fig, ax = report_canvas()
    order = np.argsort(caps.water.to_numpy())
    x = caps.water.to_numpy()[order]
    y = caps.energy.to_numpy()[order]
    ax.plot(x, y, color=EDGE, lw=.9)
    # With water on x, a saving of 1 MWh corresponds to WI/1000 thousand m3.
    ref = np.array([x.min()-.35, x.max()+.3])
    yref = y[0] - (ref-x[0])*1000/WI
    ax.plot(ref, yref, "--", color="#8b8b8b", lw=1, label="grid water intensity 4.52 L/kWh")
    offsets = [(10, 3), (-9, -16), (0, 11), (-8, -20), (10, 4)]
    for j, i in enumerate(order):
        row = caps.iloc[i]
        hollow = row.H_FWHigh > 10 or row.unmet_pct > .1
        ax.scatter(x[j], y[j], s=60, facecolors="white" if hollow else CAP_COLORS[i],
                   edgecolors=EDGE, linewidths=.9, zorder=4)
        if hollow:
            ax.scatter(x[j], y[j], s=37, facecolors="none", edgecolors=CAP_COLORS[i],
                       linewidths=1.6, zorder=5)
        ax.annotate(CAP_NAMES[i], (x[j],y[j]), xytext=offsets[j], textcoords="offset points",
                    ha="center" if j in (2,3) else "left")
    for j, (dx,dy) in enumerate([(10,0),(0,-15),(0,-19),(41,20)]):
        ratio = div(1000*(x[j+1]-x[j]), y[j]-y[j+1])
        print(f"{CAP_NAMES[order[j]]} to {CAP_NAMES[order[j+1]]}: r = {ratio:.3f} L/kWh")
        mid = (x[j]+x[j+1])/2, (y[j]+y[j+1])/2
        ax.annotate(f"r = {ratio:.2f} L/kWh", mid, xytext=(dx,dy), textcoords="offset points",
                    ha="left" if j==0 else "center", va="center", fontsize=8.5,
                    bbox=dict(facecolor="white", edgecolor="none", pad=.5, alpha=.93),
                    arrowprops=dict(arrowstyle="-", color=".45", lw=.6) if j>=2 else None)
    ax.set(xlabel="Potable water (10³ m³)", ylabel="Cooling energy (MWh)",
           xlim=(x.min()-1.8,x.max()+5), ylim=(min(y.min(),yref.min())-350,y.max()+420))
    ax.legend(loc="upper center", bbox_to_anchor=(.5,-.16))
    save_report(fig, out, "wetcap_curve")


def wetcap_modes(out, caps):
    fig, axes = report_canvas(2, (10.5, 4.2))
    # Partial free cooling already contributes to H_mechanical.
    cooling = [caps.H_fullFC, caps.H_partialFC, caps.H_mechanical-caps.H_partialFC]
    rejection = [caps.H_wetReject, caps.H_dryOnly]
    for ax, title, data, labels, colors in [
        (axes[0], "Cooling modes (h)", cooling, ["Full free cooling","Partial","Mechanical"],
         [HYBRID, "#F6C08A", "#7f7f7f"]),
        (axes[1], "Heat rejection (h)", rejection, ["Wet","Dry only"], [EVAP, DRY]),
    ]:
        base = np.zeros(len(caps))
        for j, (v, name, color) in enumerate(zip(data, labels, colors)):
            vals = v.to_numpy()
            ax.barh(CAP_NAMES, vals, left=base, height=.42, color=color, label=name,
                    edgecolor=EDGE, linewidth=.8)
            for i, val in enumerate(vals):
                center = base[i]+val/2
                if not np.isfinite(val):
                    continue
                if val < .03*8760:
                    pos = (center-950 if j==1 else center+380, i-.37)
                    ax.annotate(f"{val:.2f}".rstrip("0").rstrip("."), (center,i-.17),
                                xytext=pos, ha="center", va="center",
                                arrowprops=dict(arrowstyle="-", color=EDGE, lw=.65))
                else:
                    ax.text(center,i,f"{val:,.0f}",ha="center",va="center",
                            color="black" if color==HYBRID else "white",
                            fontsize=9, rotation=90 if val<700 else 0)
            base += vals
        ax.set(title=title, xlim=(0,9700), ylim=(4.5,-.65), xticks=[0,2000,4000,6000,8000])
        ax.legend(loc="upper center",bbox_to_anchor=(.5,-.09),ncol=len(labels))
    print("Mode and heat rejection hours")
    print(caps[HOURS[:5]].round(2).to_string())
    save_report(fig,out,"wetcap_modes")

def wetbulb_plot(out, bins):
    apply_report_style()
    fig, (ax, hist) = plt.subplots(2,1,figsize=(6.7,3.05),sharex=True,
                                    height_ratios=[1.65,1],constrained_layout=True)
    fig.get_layout_engine().set(h_pad=.018, w_pad=.025, hspace=.02)
    ax.tick_params(axis="x", bottom=False)
    x = bins.wetbulb_low_C.to_numpy()+.5
    sparse = bins.hours.to_numpy()<20
    positive = x[bins.extra_m3_per_h>0]
    groups = np.split(positive,np.where(np.diff(positive)>1)[0]+1)
    # Draw the shading and bars on the same axis so the shading stays behind them.
    right = ax.twinx()
    for group in groups:
        if len(group):
            right.axvspan(group[0]-.5,group[-1]+.5,color="#f1f1f1",zorder=-3)
    if positive.size:
        longest = max(groups,key=len)
        ax.text(longest.mean(),.96,"wet-assist window",transform=ax.get_xaxis_transform(),
                va="top",ha="center",color="#555555")
    right.grid(False)
    ax.set_zorder(right.get_zorder()+1)
    ax.patch.set_visible(False)
    bars = right.bar(x,bins.extra_m3_per_h,width=.82,color=EVAP,linewidth=0,label="Additional water")
    for bar, rare in zip(bars,sparse):
        bar.set_alpha(.15 if rare else .35)
    right.set_ylabel("Additional water (m³/h)")
    right.margins(y=.11)
    for k,c,name in [("OFF_kW",DRY,"No assist"),("ON_kW",HYBRID,"5 cells")]:
        ax.plot(x,bins[k],"-o",color=c,ms=4,mfc="white" if k=="OFF_kW" else c,lw=1.4,label=name)
        ax.scatter(x[sparse],bins[k].to_numpy()[sparse],s=16,facecolors="white",edgecolors=c,zorder=5)
    ax.set_ylabel("Mean cooling power (kW)")
    ax.margins(x=.006,y=.08)
    ax.set_ylim(bottom=0)
    hist.bar(x,bins.hours,width=.96,color=LIGHT,edgecolor=EDGE,linewidth=.8)
    hist.set(xlabel="Outdoor wet-bulb temperature (°C), 1 °C bins",ylabel="Hours")
    from matplotlib.patches import Patch
    ax.legend(handles=list(ax.lines[:2])+[Patch(facecolor=EVAP,alpha=.35,label="Additional water")],
              loc="upper left", ncol=3, columnspacing=1, handlelength=1.6, handletextpad=.45)
    print(f"Wet bulb: {bins.hours.sum()} hours, {sparse.sum()} bins below 20 h")
    print(bins[["wetbulb_low_C","hours","ON_kW","OFF_kW","extra_m3_per_h"]].round(3).to_string(index=False))
    save_report(fig,out,"wetbulb_bins")


def coc_plot(out, coc, prefix, energy_saved):
    fig, axes = report_canvas(3)
    n = np.array([3,4,5,6,8])
    def values(name, k):
        return coc.loc[coc.system==prefix+name].set_index("CoC")[k].reindex(n).to_numpy()
    for ax, k, title, unit, scale in [
        (axes[0],"WUE_site","(a) Site WUE","Site WUE (L/kWh)",1),
        (axes[1],"waterSewerCost_USD","(b) Water and sewer cost","Cost (thousand USD)",1000),
    ]:
        for name in ["Dry30","Dry40","Evap30","Evap40","Hybrid30","Hybrid40",OFF]:
            y = values(name,k)/scale
            if not np.isfinite(y).any():
                continue
            color = DRY if name.startswith("Dry") else EVAP if name.startswith("Evap") else HYBRID
            warm = "40" in name
            ax.plot(n,y,ls=":" if name==OFF else "--" if warm else "-",color=color,
                    marker="D" if name==OFF else "o",ms=4,mfc="white" if warm else color,lw=1.35)
            if warm and name!=OFF:
                ax.scatter(n,y,marker=(2,0,-45),s=12,color=color)
            if name=="Dry30":
                continue
            label = "Dry30/Dry40 = 0" if name=="Dry40" else name
            shift = {"Dry40":-1,OFF:5,"Hybrid40":13,"Hybrid30":21,"Evap30":5,"Evap40":-5}[name]
            ax.annotate(label,(8,y[-1]),xytext=(9,shift),textcoords="offset points",
                        va="center",fontsize=8,color=EDGE,
                        arrowprops=dict(arrowstyle="-",color=color,lw=.6,shrinkA=1,shrinkB=2))
        ax.set(title=title,ylabel=unit,xlim=(2.7,10.45))
        ax.margins(y=.12)
    ax=axes[2]
    water = values(ON,"makeup_m3")-values(OFF,"makeup_m3")
    r = water/energy_saved if energy_saved>0 else np.full(len(n),NAN)
    # The existing CoC model gives r(N) = K*N/(N-1).
    k = r[2]*4/5
    cross = div(WI,WI-k)
    dense = np.linspace(3,8,151)
    ax.plot(dense,k*dense/(dense-1),color=HYBRID,lw=1.5)
    ax.scatter(n,r,color=HYBRID,s=19,zorder=4)
    ax.axhline(WI,ls="--",color=".45",lw=.9)
    ax.text(3.05,WI+.05,"4.52 L/kWh",color=".35")
    if 3<=cross<=8:
        ax.scatter(cross,WI,color=EDGE,s=14,zorder=5)
        ax.annotate(f"N ≈ {cross:.1f}",(cross,WI),xytext=(8,24),textcoords="offset points",
                    arrowprops=dict(arrowstyle="-",color=EDGE,lw=.7))
    ax.set(title="(c) Water-for-energy ratio",ylabel="Water per kWh saved (L/kWh)",xlim=(2.7,8.3))
    for ax in axes:
        ax.set_xticks(n)
        ax.set_xlabel("Cycles of concentration")
        ax.axvline(5,ls="--",color=".55",lw=.8,zorder=0)
        ax.text(5.1,.96,"default",transform=ax.get_xaxis_transform(),va="top",color=".35")
    print("CoC, site WUE, water/sewer USD and water-for-energy ratio")
    plotted = [prefix+tech+temp for tech in ("Dry","Evap","Hybrid") for temp in ("30","40")]
    print(coc[coc.system.isin(plotted+[prefix+OFF])][["system","CoC","WUE_site","waterSewerCost_USD"]].to_string(index=False))
    print("r(N)", r.round(4), "crossing",round(cross,3))
    save_report(fig,out,"coc")


def figures(out, plot_data, bins, coc, prefix, trade):
    caps = pd.DataFrame([plot_data.get(prefix+s,{}) for s in CAP_STEMS],index=CAP_NAMES)
    caps["energy"] = caps.cooling_kWh/1000
    caps["water"] = caps.potable_m3/1000
    caps["cost"] = caps.totalCost_USD/1e6
    wetcap_kpis(out,caps)
    wetcap_curve(out,caps)
    wetcap_modes(out,caps)
    wetbulb_plot(out,bins)
    coc_plot(out,coc,prefix,trade["electricity_saved_MWh"])
    path=out/"step4_captions.md"
    path.write_text("\n\n".join(f"Figure X – {caption}" for caption in CAPTIONS.values())+"\n",encoding="utf-8")
    print("Saved",path)

def write_summary(a,b,t,m,coc,prefix):
    good=m[(m.saved_MWh>0)&(m.source_saved_m3>0)&(m.net_savings_USD>0)]
    months="、".join(str(i+1) for i in good.index)
    best=m.net_savings_USD.idxmax() if m.net_savings_USD.notna().any() else None
    sub=coc[coc.system==prefix+ON].set_index("CoC")
    net=t["net_source_water_saved_m3"]
    return (
        "# Hybrid40 湿式辅助敏感性分析\n\n"
        f"开启湿式辅助比关闭时全年节电 {t['electricity_saved_MWh']:,.1f} MWh"
        f"（{div(100*t['electricity_saved_MWh'],b['cooling_MWh']):.1f}%），多用饮用水 {t['extra_water_m3']:,.0f} m³"
        f"（{div(100*t['extra_water_m3'],b['potable_m3']):.1f}%）。每节电 1 kWh 增用现场水 {t['ratio_L_per_kWh']:.2f} L，"
        f"{'高于' if net<0 else '不高于'}发电用水假设 4.52 L/kWh，源头口径全年净{'增水' if net<0 else '节水'} {abs(net):,.0f} m³。"
        "关闭时冷机仍可湿式散热。\n\n"
        f"电量和需量费节省 {t['electricity_savings_USD']:,.0f} 美元，扣除新增水费和排污费后净省 {t['net_savings_USD']:,.0f} 美元。"
        f"排污单价不变时，供水盈亏平衡价为 {t['break_even_water_USD_m3']:.2f} 美元/m³。"
        f"计入供排水增碳后，净减排 {t['net_carbon_saved_t']:,.1f} 吨 CO₂e。"
        + (f"{best+1} 月净费用节省最多。" if best is not None else "")
        + "建议以干运行为主，"
        + (f"在 {months} 月优先考虑湿式辅助，这些月份同时节电、降低费用并减少源头用水。" if months else
           "仅在预计节电收益覆盖用水成本且水量允许时启动湿式辅助。")
        + "分月切换收益仍需仿真验证。"
        + "\n\n附录固定蒸发与漂水量，浓缩倍数只影响补水与排污，不改变能耗。开启辅助时，浓缩倍数从 3 提至 8，"
        f"现场 WUE 从 {sub.at[3,'WUE_site']:.3f} 降至 {sub.at[8,'WUE_site']:.3f} L/kWh，"
        f"年供排水费减少 {sub.at[3,'waterSewerCost_USD']-sub.at[8,'waterSewerCost_USD']:,.0f} 美元。"
        "蒸发量按 0.85·Q_wet/(ρ·h_fg) 估算。冷机曲线未计入冷冻水升温带来的效率提升，属保守假设。\n"
    )


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--dir",type=Path,default=Path("."))
    parser.add_argument("--prefix",default="v28_")
    parser.add_argument("--out",type=Path,default=Path("."))
    args=parser.parse_args()
    systems, hourly, results = {}, {}, []
    plot_data = {}
    plot_inputs = {args.prefix+s for s in CAP_STEMS}
    required=[args.prefix+ON,args.prefix+OFF]
    for path in sorted(args.dir.glob("*.mat")):
        detailed=path.stem in required
        try:
            data=read(path,detailed,plot_data if path.stem in plot_inputs else None)
        except (KeyError, ValueError, IndexError, OSError, NotImplementedError) as exc:
            if detailed:
                raise
            warnings.warn(f"Skipping {path.name}: {exc}")
            continue
        if data is None:
            continue
        r,h=data
        systems[path.stem]=r
        if detailed:
            hourly[path.stem]=h
            if r["hybridWetFC"] != int(path.stem==required[0]):
                warnings.warn(f"{path.name}: hybridWetFC mismatch or missing")
        results.extend(cycles(path.stem,r))
    for name in required:
        if name not in hourly:
            raise SystemExit(f"Annual file required: {name}.mat")
    a,b=[systems[k] for k in required]
    annual,t=compare(a,b)
    m,bins=aggregate(*[hourly[k] for k in required])
    coc=pd.DataFrame(results)
    print(t)
    print(m.round(3).to_string(index=False))
    out=args.out
    out.mkdir(parents=True,exist_ok=True)
    frames={"wetassist_annual":annual,"wetassist_monthly":m,"wetassist_wetbulb":bins,"coc":coc}
    for name,frame in frames.items():
        frame.to_csv(out/f"step4_{name}.csv",index=False,encoding="utf-8-sig")
    try:
        from openpyxl.utils import get_column_letter
    except ImportError:
        print("openpyxl unavailable, skipping workbook")
    else:
        with pd.ExcelWriter(out/"step4_sensitivity.xlsx",engine="openpyxl") as writer:
            for name,frame in frames.items():
                frame.to_excel(writer,sheet_name=name,index=False)
                ws=writer.sheets[name]
                ws.freeze_panes="B2"
                ws.auto_filter.ref=ws.dimensions
                for i,k in enumerate(frame.columns,1):
                    ws.column_dimensions[get_column_letter(i)].width=max(21,len(k)+4,36 if i==1 else 0)
    text=write_summary(a,b,t,m,coc,args.prefix)
    (out/"step4_summary.md").write_text(text,encoding="utf-8")
    figures(out,plot_data,bins,coc,args.prefix,t)
    print(out.resolve())


if __name__=="__main__":
    main()
