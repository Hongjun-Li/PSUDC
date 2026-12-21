"""Export six optimized cases side by side. Hour 1 covers simulation hours 0–1."""
from pathlib import Path

import numpy as np
import pandas as pd

from analyze_baseline import CASES, Result

ROOT = Path(__file__).resolve().parent
OUT = ROOT / "Reports" / "v28" / "six_cases"
H = np.arange(1, 8761)


def main():
    ref = pd.read_csv(OUT / "ashrae_summary.csv").set_index("case")
    clock = pd.date_range("2001-01-01", periods=len(H), freq="h")
    columns = dict(Hour_of_year=H, Month=clock.month, Day=clock.day,
                   Hour_start=clock.hour, Hour_end=clock.hour+1)
    for case in CASES:
        r = Result(str(ROOT / "Data" / f"v28_{case}.mat"))
        np.testing.assert_array_equal(r.time, np.arange(8761)*3600)
        for key in ("dryBulb_degC", "wetBulb_degC"):
            v = r.get(key)[1:]
            np.testing.assert_allclose(columns.setdefault(key+"_end", v), v, atol=.001)
        d = {}
        for key in ("IT_kWh", "cooling_kWh", "facility_kWh", "chiller_kWh", "pump_kWh",
                    "fan_kWh", "potable_m3", "evaporation_m3", "blowdown_m3", "drift_m3",
                    "energyCost_USD", "demandCost_USD", "waterSewerCost_USD", "totalCost_USD", "carbon_t"):
            d[key] = np.diff(r.get("meters."+key))
        d["cooling_avg_kW"] = r.get("meters.hourCool_kW")[1:]
        d["facility_avg_kW"] = r.get("meters.hourFac_kW")[1:]
        d["PUE"] = d["facility_kWh"]/d["IT_kWh"]
        d["WUE_site_L_per_kWh"] = 1000*d["potable_m3"]/d["IT_kWh"]
        d["WUE_source_L_per_kWh"] = d["WUE_site_L_per_kWh"] + r.get("meters.WI_grid")[0]*d["PUE"]
        for key in ("T_FWS_degC", "T_FWR_degC", "T_CHWS_degC", "T_CWS_degC"):
            d[key+"_end"] = r.get(key)[1:]
        for key in ("nRun", "nWet", "nDry"):
            d[key+"_end"] = r.get(key)[1:].astype(int)
        d["mode_end"] = pd.Series(r.get("coolingMode")[1:]).map(
            {-1:"Idle", 0:"Mechanical", 1:"Partial free cooling", 2:"Full free cooling"})
        for key in ("H_fullFC", "H_partialFC", "H_mechanical", "H_economizer",
                    "H_dryReject", "H_wetReject", "H_dryOnly", "H_FWHigh"):
            d[key] = np.diff(r.get(key))
        d["QUnmet_end_kW"] = r.get("QUnmet")[1:]/1000
        columns.update({case+"_"+k: v for k,v in d.items()})
        print(case, "loaded")

    data = pd.DataFrame(columns)
    path = OUT / "ashrae_six_cases_8760.csv"
    temp = path.with_suffix(".csv.tmp")
    data.to_csv(temp, index=False, encoding="utf-8-sig", float_format="%.10g")
    check = pd.read_csv(temp)
    np.testing.assert_array_equal(check.Hour_of_year, H)
    if check.isna().any().any() or not np.isfinite(check.select_dtypes("number")).all().all():
        raise ValueError("Missing or nonfinite exported values")
    for case in CASES:
        c = check.filter(regex="^"+case+"_").rename(columns=lambda s:s[len(case)+1:])
        metrics = {k: c[k].sum() for k in c if k.endswith(("_m3","_USD","_t")) or k.startswith("H_")}
        metrics.update({k.replace("_kWh","_MWh"): c[k].sum()/1000 for k in c
                        if k.endswith("_kWh") and "WUE" not in k})
        metrics.update(peakCool_kW=c.cooling_avg_kW.max(), peakFac_kW=c.facility_avg_kW.max(),
                       PUE_annual=c.facility_kWh.sum()/c.IT_kWh.sum())
        for k,v in metrics.items():
            np.testing.assert_allclose(v, ref.loc[case,k], rtol=6e-6, atol=1e-6, err_msg=case+" "+k)
        print(case, len(metrics), "annual checks passed")
    temp.replace(path)
    print(path, check.shape, path.stat().st_size)


if __name__ == "__main__":
    main()
