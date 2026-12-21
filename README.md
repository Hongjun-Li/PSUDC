# PSUDC | Liquid cooling for data centers

PSUDC is a Modelica model of a liquid-cooled data center in Northern Virginia. It compares dry, evaporative and hybrid heat rejection at facility water supply temperatures of 30 °C and 40 °C. The project supports the ASHRAE Data Center Design Competition and a Modelica course project at Penn State.

The central question is how much electricity a plant can save by using water when outdoor air alone cannot provide enough cooling. The annual study uses the same weather and IT load across all six designs. IT demand averages **15 MW** over **8,760 hours**.

<p align="center">
  <a href="./Plant.svg"><img src="./Plant.svg" width="720" alt="PSUDC Modelica diagram showing the tower bank, chillers, waterside economizer, pumps, facility heat exchanger, IT load, controller and meters"></a>
</p>

*PSUDC plant in Modelica. Solid lines show the water circuits. Dashed lines carry measurements and control signals. Select the diagram to view the full SVG.*

## Quick start

1. Install Dymola and make **Modelica Standard Library 4.1.0** and **Buildings 14.0.0** available.
2. Clone the [repository](https://github.com/Hongjun-Li/PSUDC) or download and extract the source archive.
3. Open the root `package.mo` in Dymola for the directory-based package. If you have the single-file competition distribution, open `PSUDC.mo` instead. Load only one copy of the package.
4. Select `PSUDC.Example.Hybrid40`, check the model and run **Simulate**. The competition model embeds the hourly IT load and IAD weather tables in `PSUDC.Data`.

For a one-day check, run this command in Dymola after loading the package.

```modelica
simulateModel("PSUDC.Example.Hybrid40",
  startTime=0, stopTime=86400, numberOfIntervals=24,
  method="Dassl", tolerance=1e-4, resultFile="Hybrid40_day");
```

For the full year, use the following settings. The 8,760 hourly intervals have 8,761 grid points including time zero. The solver takes shorter internal steps as needed.

```modelica
simulateModel("PSUDC.Example.Hybrid40",
  startTime=0, stopTime=31536000, numberOfIntervals=8760,
  method="Dassl", tolerance=1e-4, resultFile="Hybrid40_annual");
```

## Choosing an example

All examples are under `PSUDC.Example`. The suffix gives the **facility water supply** setpoint in °C. The chilled water loop has a separate setpoint.

| Heat rejection | 30 °C | 40 °C | Operating principle |
|---|---|---|---|
| Dry | `Dry30` | `Dry40` | Dry coolers reject heat to outdoor air. |
| Evaporative | `Evap30` | `Evap40` | Open cooling towers reject heat through evaporation and sensible cooling. |
| Hybrid | `Hybrid30` | `Hybrid40` | Dry coolers run first. Wet cells take over selected positions as needed. |

**Compare controls on identical equipment** by running `Hybrid40Rule` and `Hybrid40`. The rule-based case fixes chilled water supply at 6.67 °C and disables economization, condenser recirculation and primary and condenser pump speed control. The separate `Baseline30` and `Baseline40` examples use conventional wet towers.

**Test equipment and water restrictions** with `Hybrid40RuleStress` and `Hybrid40Stress`. The preset simulation covers hours 4,680–4,800. During hours 4,704–4,776, one duty chiller is unavailable and at most two wet cells can operate. Use only those 72 hours for event totals. The surrounding 24 hours on each side show entry and recovery. For a 30 °C test, use `Hybrid30Stress`.

## Plant and controls

A plate heat exchanger separates facility water from the primary and secondary chilled water circuits. The waterside economizer (WSE) sits upstream of the chiller evaporators. On the condenser water side, the WSE and chillers operate in parallel.

- **Free cooling.** The controller resets the chilled water target and checks whether the WSE can carry the full load. In partial free cooling, chillers supply the remaining cooling.
- **Condenser recirculation.** A local pump mixes warm condenser discharge into the chiller inlet while the WSE retains access to colder tower water.
- **Pump control.** Variable-speed primary and condenser pumps adjust flow as demand changes. This control is separate from recirculation.
- **Equipment staging.** Four duty chillers and one standby chiller each provide 1,175 refrigeration tons. The hybrid controller assigns each of five active positions to either dry or wet rejection, so `nDry + nWet <= 5`.

## Reading the results

| Model output | Interpretation |
|---|---|
| `P_IT`, `PCoolingElectrical` | IT and cooling power in W |
| `P_Chiller`, `P_Pumps`, `P_Fans` | Cooling power breakdown in W. Pump power already includes recirculation. |
| `T_FWS_degC`, `T_CHWS_degC` | Facility and chilled water supply temperatures in °C |
| `nRun`, `nDry`, `nWet` | Active chillers, dry coolers and wet cells |
| `H_fullFC`, `H_partialFC`, `H_mechanical` | Cumulative operating hours. Partial free cooling and mechanical cooling can overlap. |
| `meters.cooling_kWh`, `meters.potable_m3` | Cumulative cooling electricity and potable makeup water |

For any reporting window, subtract the initial meter readings from the final readings. Integrate IT power over time in seconds and divide by 3,600,000 to obtain IT electricity in kWh. Within the modeled boundary, PUE equals 1 plus cooling electricity divided by IT electricity. Site WUE equals potable makeup in liters divided by IT electricity in kWh.

## Annual study results

The competition study reported the following values under the proposed control strategy.

| Case | Cooling electricity (MWh) | Potable water (m³) | PUE | Full free cooling (h) |
|---|---:|---:|---:|---:|
| Dry30 | 16,126 | 0 | 1.123 | 4,749 |
| Dry40 | 9,678 | 0 | 1.074 | 7,116 |
| Evap30 | 13,449 | 217,792 | 1.102 | 5,416 |
| Evap40 | 5,117 | 206,488 | 1.039 | 8,727 |
| Hybrid30 | 14,186 | 48,380 | 1.108 | 5,452 |
| Hybrid40 | 4,962 | 37,583 | 1.038 | 8,727 |

Hybrid40 matched Evap40’s full free-cooling hours while using **81.8% less potable water**. Dry40 eliminated on-site cooling water use but required 4,716 MWh more electricity than Hybrid40.

These results depend on the supplied weather and workload. A 40 °C facility supply requires compatible IT equipment. Four duty chillers provide about 16.5 MW of nominal cooling, so the annual study does not establish N+1 capacity at a sustained 20 MW load.

## Team

Hongjun Li, Jong Joo Kim and Bowen Yang  
Faculty advisor: Wangda Zuo  
Department of Architectural Engineering, The Pennsylvania State University
