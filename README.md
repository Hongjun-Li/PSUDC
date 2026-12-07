# PSUDC – Data Center Cooling System Modeling and Control

## 1. Project Overview

This repository supports the **PSUDC ASHRAE Data Center Design Competition** and the **Modelica course final project**. It provides a Modelica/Dymola framework for evaluating energy, water, carbon emissions, and thermal performance of a 15 MW immersion-cooled data center under annual weather conditions.

The current release retains one integrated hybrid dry/wet cooling example with event-driven supervisory control and continuous cooling-tower fan PI control. Dry-only operation remains available as an operating stage within the hybrid plant, not as a separate example. The system integrates a waterside economizer (WSE) and mechanical chiller and supports equipment sizing, control, and energy–water–carbon sensitivity studies. Thermal energy storage (TES) is not included.

## 2. Team Responsibilities

| Team member | Responsibilities |
|---|---|
| Hongjun | Integrated system modeling, IT thermal performance, equipment sizing, and dry/hybrid configuration development. |
| JJ | Hybrid cooling modeling, supervisory control, cooling tower staging, and operating sequence development. |
| Bowen | Energy–water nexus, onsite/offsite water accounting, and electricity-related carbon emissions modeling. |

## 3. Software and Getting Started

| Software / library | Target version |
|---|---|
| Dymola | 2026x Refresh 1 |
| Modelica Standard Library | 4.1.0 |
| Modelica Buildings Library | 14.0.0 |

Buildings 14.0.0 is the declared target dependency; translation and numerical compatibility must be verified in the installed environment.

```bash
git clone https://github.com/Hongjun-Li/PSUDC.git
```

Load the required libraries in Dymola. Open `PSUDC.mo` for the supplied single-file package, or `package.mo` at the repository root if the library is stored in directory format. Do not load both representations simultaneously. Select `PSUDC.Example.DryWetMea`, then run **Check**, **Translate**, and **Simulate**. The current source renames the previous `DryWetMeaPI` example to `DryWetMea`.

## 4. Package Structure

The supplied source is a self-contained Modelica package with the following logical hierarchy (also suitable for directory-style storage):

```text
PSUDC
├── Medium
│   ├── Oil
│   └── MediumW
├── Control
│   ├── TowerPressureSet
│   ├── CHWSupplySupervisorEvent
│   └── TowerStagingPIEvent
├── Measure
│   ├── Onsite
│   └── Offsite
└── Example
    └── DryWetMea
```

`Medium` defines dielectric oil properties and the water medium alias. `Control` contains the three active supervisory and pressure-control blocks. `Measure` provides signal-only water and carbon accounting. `Example.DryWetMea` is the sole integrated plant example. The legacy standalone dry-only and sampled-control hybrid examples and their unused controllers have been removed.

All equipment ratings below are preliminary nominal ratings, not guaranteed simultaneous heat rejection capacities.

## 5. System Architecture and Design Parameters

### 5.1 IT immersion cooling loop

The IT system represents 1,000 equivalent parallel racks aggregated into one hydraulic and thermal circuit. A lumped CPU thermal capacitance transfers heat to circulating dielectric oil, which rejects heat through a liquid-to-liquid heat exchanger to the facility-water loop.

| Parameter | Symbol / Modelica name | Default |
|---|---|---:|
| Constant IT electrical/thermal load | `P_IT_average` | 15 MW |
| Equivalent rack count | `nRacks` | 1,000 |
| Average load per rack | derived | 15 kW |
| Oil density | `d_const` | 796 kg/m³ |
| Oil specific heat | `cpOil` | 2,260 J/(kg·K) |
| Oil dynamic viscosity | `eta_const` | 0.00406 Pa·s |
| Oil thermal conductivity | `lambda_const` | 0.14 W/(m·K) |
| Total oil volume | `VOil` | 860 m³ |
| Nominal aggregate oil flow | `mOil_nominal` | 1,658.3 kg/s |
| Aggregate CPU thermal capacitance | `CCPU` | 308.46 MJ/K |
| Aggregate CPU-to-oil conductance | `GCPU` | 514.094 kW/K |
| Oil-to-water heat exchanger UA | `UAHX` | 6.667 MW/K |

The nominal oil flow is calculated from 7.5 m³/h per equivalent rack, oil density, and rack count. The heat exchanger effectiveness is calculated from nominal heat capacity rates and the counterflow effectiveness–NTU relationship.

### 5.2 Facility-water loop

| Parameter | Case 1 (default) | Case 2 |
|---|---:|---:|
| `waterTemperatureCase` | 1 | 2 |
| Facility-water supply setpoint | 30°C | 40°C |
| Design return temperature | 40°C | 50°C |
| Design water temperature rise | 12.222 K (22°F) | 12.222 K |
| Nominal water mass flow | 358.0 kg/s | 358.0 kg/s |
| ASHRAE evaluation reference | W32 | W40 |

The nominal flow is calculated as

$$
\dot m_{w,nom}=\frac{P_{IT,nom}}{c_{p,w}\Delta T_{facility}},\qquad c_{p,w}=4190\ \mathrm{J/(kg\,K)}.
$$

The actual return temperature and temperature rise are simulated outcomes, not independently imposed temperatures. ASHRAE classes are evaluation references, not a certification of equipment compliance.

### 5.3 Waterside economizer and mechanical chiller

| Parameter | Default |
|---|---:|
| Aggregated chiller count | 1 |
| Chiller capacity factor | 1.25 |
| Nominal evaporator cooling capacity | 18.75 MW |
| Nominal COP | 5.0 |
| Nominal evaporator/condenser flow | 358.0 kg/s each |
| Chiller nominal pressure drop | 15 kPa per side |
| WSE nominal pressure drop | 10 kPa per side |

Chiller capacity is defined as `chillerCapacityFactor * P_IT_average`. The condenser entering-water reference is fixed at 35°C; the evaporator leaving-water reference follows the selected facility-water setpoint. Capacity and EIR correction curves are constant placeholders (`capFunT`, `EIRFunT`, `EIRFunPLR`); they do not represent manufacturer-calibrated temperature or part-load performance. The chiller has internal continuous PI control.

### 5.4 Dry cooler and primary condenser-water loop

The primary heat rejection path contains a dry cooler, freeze-protection bypass, condenser-water circulation, and a downstream plate heat exchanger for supplemental wet cooling. The plate exchanger hydraulically separates the primary loop from cooling tower water.

| Parameter | Default in `DryWetMea` |
|---|---:|
| `QDryCooler_nominal` | 12 MW |
| Dry cooler nominal entering water | 38°C |
| Dry cooler nominal leaving water | 30°C |
| Nominal outdoor dry-bulb | 18.9°C |
| Nominal dry cooler approach | 11.1 K |
| Nominal cooling range | 8 K |
| Nominal water flow | 358.0 kg/s |
| Full-speed fan power | 480 kW (4% of rating) |
| Dry cooler nominal pressure drop | 6 kPa |
| Freeze-protection temperature setpoint | 8°C |
| Minimum dry-branch valve command | 0.02 |
| Wet-assist plate HX nominal effectiveness | 0.80 |
| Plate HX nominal primary/secondary pressure drop | 10 / 2.5 kPa |

The dry cooler rating is specified directly in watts. Its nominal leaving-water temperature and approach are fixed across both facility-water cases. The nominal range is calculated as `QDryCooler_nominal/(cpWater*mWater_nominal)` so that the nominal flow matches the design condenser-loop flow. Its actual heat rejection depends on air temperature, water temperatures, water flow, and fan command; it is not a fixed heat sink.

### 5.5 Independent cooling tower loop

Two parallel Buildings Merkel cooling tower cells have independent isolation valves and continuous fan speed commands. The secondary circuit has its own pressure-controlled circulation pump and pressure reference.

| Parameter | Default |
|---|---:|
| `QTowerCell_nominal` | 7.5 MW per cell |
| Total nominal wet capacity | 15 MW |
| Nominal tower water range, `dTTower` | 6.1 K |
| Nominal water flow per cell | 293.4 kg/s |
| Nominal two-cell flow | 586.9 kg/s |
| Nominal leaving water | 25°C |
| Nominal entering water | 31.1°C |
| Nominal wet-bulb | 21°C |
| Nominal tower approach | 4 K |
| Nominal fan power per cell | 150 kW (2% of rating) |
| Nominal valve/tower pressure drop | 6 / 6 kPa per branch |
| Nominal pump pressure head | 30 kPa |
| Valve stroke time / pump rise time | 30 / 60 s |

$$
\dot m_{CT,nom}=\frac{Q_{CT,nom}}{c_{p,w}\Delta T_{CT}}.
$$

The nominal secondary flow of the plate HX and circulation pump is twice the single-cell design flow. Changing tower capacity therefore also changes hydraulic sizing. The 12 MW dry and 15 MW wet ratings total 27 MW at their respective rating conditions; actual combined capacity must be established at the relevant weather and water temperatures. The dry and wet rating points are independent, not a coincident weather condition. The tower rating temperatures remain fixed across both facility-water cases.

## 6. Sequence of Operations

The FC/FMC mode supervisor and dry/wet staging supervisor are separate but coupled through the condenser-water temperature setpoint. The current control strategy prioritizes dry heat rejection; it does not optimize total water or explicitly use wet-bulb temperature to determine FC eligibility.

### 6.1 Continuous pump and freeze-protection control

- Facility-water pump: PI control tracks `P_IT/(cpWater*dTFacilityWater)`, bounded to 10–120% of nominal flow.
- Oil pump: PI control tracks nominal oil flow.
- Both flow PI controllers use gain 0.8 and integral time 120 s.
- Dry cooler freeze bypass: PI control with gain 0.20 and integral time 300 s targets 8°C at the pre-wet-assist sensor `TPreWet` in the hybrid model. The dry-branch command is `noEvent(max(yDryValveMin, 1-freezeControl.y))`.
- Dry cooler fan: continuous temperature feedback via `conFan` uses dry cooler leaving temperature and the mode-dependent condenser setpoint (configured gains `k=1`, `Ti=60 s`, `Td=10 s`).

### 6.2 Free cooling and full mechanical cooling

`CHWSupplySupervisorEvent` starts in mechanical mode and uses measured facility-water supply temperature `TSup`, facility-water setpoint `TSet`, and outdoor dry-bulb temperature `TAmb`.

| Transition | Required conditions after minimum dwell |
|---|---|
| FC → FMC | `TSup >= TSet + 1 K` **or** `TAmb >= TSet - 9 K` |
| FMC → FC | `TSup <= TSet + 0.3 K` **and** `TAmb <= TSet - 12 K` |

Minimum mode dwell: **1,800 s (30 min)**. Threshold crossings and timer eligibility trigger events without fixed periodic sampling. In FC, the WSE and its flow path are enabled; in FMC, the mechanical chiller and its flow path are enabled.

| Setpoint / threshold | Case 1 (30°C) | Case 2 (40°C) |
|---|---:|---:|
| FC condenser-water target (`TWaterSet - 3 K`) | 27°C | 37°C |
| FMC condenser-water target (`TWaterSet + 5 K`) | 35°C | 45°C |
| Outdoor threshold requesting FMC | 21°C | 31°C |
| Outdoor threshold permitting FC | 18°C | 28°C |

The 8 K change in condenser target can affect tower staging and must be considered in control sensitivity studies.

### 6.3 Event-driven cooling tower staging

`TowerStagingPIEvent` uses `TDry` (primary water after dry/bypass mixing), `TCW` (primary water after wet assist), `TSet` (condenser target), and `TAmb` (outdoor dry-bulb).

| Stage | CT1 enable | CT2 enable | Pump head command |
|---|---:|---:|---:|
| 0 — Dry only | 0 | 0 | 0 kPa |
| 1 — Wet assist | 1 | 0 | 12.625 kPa |
| 2 — Two-cell wet assist | 1 | 1 | 14.5 kPa |

Dry cooling remains available in all stages. Enable commands open isolation valves; fan speeds are independently determined by the PI controller.

Let `e = TCW - TSet` and `uRaw` be the equivalent full-speed-cell demand. The stage transitions are:

| Transition | Conditions (in addition to dwell and cell timers) |
|---|---|
| 0 → 1 | `TDry > TSet + 1 K` |
| 1 → 2 | `e > 0.5 K` and `uRaw >= 0.95` |
| 2 → 1 | `e <= 0.2 K` and `uRaw <= 0.70` |
| 1 → 0 | `TDry < TSet - 1 K`, `e <= 0`, and `uRaw <= 0.10` |
| Any → 0 | Outdoor dry-bulb below 5°C; freeze lockout overrides timers |

Minimum stage dwell, individual cell minimum ON time, and individual cell minimum OFF time are each **900 s (15 min)**. These are preliminary controller parameters rather than manufacturer-certified operating limits.


### 6.4 Continuous Cooling Tower Fan Control

The cooling tower fans are controlled by a continuous PI controller using the measured condenser water supply temperature and its corresponding setpoint.

- When no cooling tower is enabled, both fans remain off, and the PI integral contribution gradually returns to zero.
- When one cooling tower is enabled, its fan speed is continuously modulated according to the cooling demand.
- When both cooling towers are enabled, the total cooling demand is distributed equally between the two fans.
- Fan speed is limited to the range of 0–100%.
- An anti-windup mechanism prevents excessive integral accumulation when the controller output reaches its operating limits.

The default proportional gain is 0.20 K⁻¹, the integral time is 300 s, and the anti-windup tracking time is 60 s.

This control strategy allows continuous adjustment of evaporative cooling capacity while maintaining discrete cooling tower staging and minimum equipment operating times.

### 6.5 Cooling Tower Pump Pressure Control

The cooling tower circulation pump is controlled using a stage-dependent differential pressure setpoint generated by `TowerPressureSet`.

| Operating Stage | Pump Operation | Differential Pressure Setpoint |
|---|---|---:|
| Stage 0 | Off | 0 Pa |
| Stage 1 | One cooling tower enabled | 12,625 Pa |
| Stage 2 | Two cooling towers enabled | 14,500 Pa |

The pressure setpoint accounts for the nominal pressure loss across the active cooling tower branch and the shared plate heat exchanger.

When additional cooling towers are enabled, the pump pressure setpoint increases to accommodate the higher total circulation flow. Actual water flow rates are determined by the hydraulic network, including pump operation, isolation valve positions, and component pressure losses.

This strategy coordinates cooling tower staging with circulation pump operation and reduces unnecessary pumping when evaporative cooling is not required.

## 7. Weather Data, Numerical Configuration and Simulation Performance

The model embeds hourly dry-bulb and wet-bulb observations for Washington Dulles International Airport (IAD). Source spreadsheet values are interpreted as °F and converted to kelvin. The 8,760 hourly observations plus the annual closing point use linear interpolation and periodic extrapolation, with no external weather file required.

| Simulation setting | Value / recommendation |
|---|---|
| Start / stop time | 0 / 31,536,000 s |
| Duration | 8,760 h (365 days) |
| Solver | DASSL |
| Source output interval | 3,600.00288 s (approximately hourly) |
| Recommended explicit tolerance | 1e-4 |
| Convergence comparison | 1e-5, same physical parameters |
| `reduceWeatherEvents` | `true` (default) |

The source experiment annotation does not explicitly specify tolerance; set it in Dymola before running. An hourly output interval is a recording interval, not a fixed integration step.

### 7.1 Event reduction

- The weather table uses `TimeEvents.AtDiscontinuities` by default rather than forcing events at every continuous hourly knot. Set `reduceWeatherEvents=false` to restore `TimeEvents.Always` for comparison.
- Selected continuous limits and heat-rejection accounting expressions use `noEvent()`: `uLimited`, `dryValveOpening`, `Q_CT`, `QDryCooler`, and `QWetAssist`. Their algebraic expressions are preserved.
- FC/FMC switching, tower staging, dwell timers, freeze lockout, and supply-temperature exceedance detection retain their event logic.
- Removing unused examples reduces source size and maintenance effort; it does not by itself accelerate integration of the active model.

### 7.2 Reported annual simulation reference

The preceding `DryWetMeaPI` run (before the example was renamed in the supplied source) completed successfully with DASSL and a user-reported tolerance of 1e-4. The following are reported reference results, not a new run of the renamed file.

| Metric | Reported value |
|---|---:|
| Integration CPU time | 83.1 s |
| Accepted integration steps | 132,687 |
| Model time events | 490 |
| Input time events | 0 |
| State events | 713 |
| Step events | 0 |
| Jacobian evaluations | 67,002 |
| Annual onsite makeup water | 26,707 m³ |
| Annual IT electricity (15 MW constant) | 131.4 GWh |
| Calculated onsite WUE | 0.20325 L/kWh |

Runtime is hardware- and settings-dependent. Successful integration does not establish thermal compliance or numerical convergence. Compare annual water, energy, peak temperatures, exceedance hours and event counts at tighter tolerances and with the weather-event option switched off before attributing changes to the optimization.

## 8. Energy, Water and Carbon Accounting

### 8.1 Electricity and PUE

`PCoolingElectrical` sums dry cooler and cooling tower fan power, oil and water pump power, tower pump power, and internal chiller/WSE plant chiller and pump power. The modeled total electricity is `P_Total = P_IT + PCoolingElectrical`.

$$
E_{IT}=\int_0^t P_{IT}\,dt,\qquad E_{cool}=\int_0^t P_{cool}\,dt.
$$

$$
PUE=1+\frac{P_{cool}}{P_{IT}},\qquad PUE_{annual}=1+\frac{E_{cool}}{E_{IT}}.
$$

At 15 MW constant IT load, annual IT electricity is 131.4 GWh. Annual PUE can be calculated from `E_Cooling` and `E_IT`; the source model exposes instantaneous `PUE`. These are modeled cooling-related PUE values, excluding unmodeled electrical loads (e.g., UPS and distribution losses).

### 8.2 Onsite cooling tower water — `Measure.Onsite`

| Input / parameter | Default or source |
|---|---|
| `N_CoC_water` | 5 cycles of concentration |
| `eta_lat_water` | 0.85 latent heat fraction |
| `rho_water` | 997 kg/m³ |
| `Q_CT` | `noEvent(max(0,-(CT1.Q_flow+CT2.Q_flow)))` [W] |
| `T_CT_mean` | `(T_CW_Return.T+T_CW_Supply.T)/2` [K] |
| `h_fg_CT` | Temperature-dependent latent heat [J/kg] |

$$
h_{fg}=1000[2500.9-2.36(T_{CT,mean}-273.15)].
$$

$$
\dot V_{evap}=\frac{\eta_{lat}Q_{CT}}{\rho_w h_{fg}},\qquad
\dot V_{makeup}=\frac{N_{CoC}}{N_{CoC}-1}\dot V_{evap}.
$$

Both rates are in m³/s. Makeup includes evaporation and the aggregate non-evaporative loss implied by the concentration balance; drift and blowdown are not separately resolved in `Measure.Onsite`. Water volumes are integrated from zero:

$$
V_{evap}=\int_0^t\dot V_{evap}\,dt,\qquad V_{onsite}=\int_0^t\dot V_{makeup}\,dt.
$$

This is a post-processing water accounting model, not a dynamic tower basin or water chemistry model.

### 8.3 Offsite electricity-related water and carbon — `Measure.Offsite`

| Input | Default |
|---|---:|
| `WI_grid` — electricity water intensity | 4.52 L/kWh |
| `EF_grid` — electricity emission intensity | 0.34 kg CO₂/kWh |
| Power input | `P_Total` [W] |

For power in watts and time in seconds:

$$
\dot V_{offsite}=\frac{WI_{grid}P_{total}}{3.6\times10^9}\quad [\mathrm{m^3/s}],
$$

$$
\dot m_{CO_2}=\frac{EF_{grid}P_{total}}{3.6\times10^6}\quad [\mathrm{kg/s}].
$$

$$
V_{offsite}=\int_0^t\dot V_{offsite}\,dt,\qquad m_{CO_2}=\int_0^t\dot m_{CO_2}\,dt.
$$

Both intensity values are fixed model assumptions, not verified IAD-specific hourly factors. Carbon accounting covers modeled electricity-related operational emissions only; refrigerant leakage, embodied carbon, and other emission sources are excluded.

### 8.4 Water usage effectiveness and combined accounting

Annual WUE is normalized by IT energy, not total facility electricity. With accumulated water in m³ and IT energy in J:

$$
WUE_{onsite}=\frac{3.6\times10^9 V_{onsite}}{E_{IT}},\qquad
WUE_{offsite}=\frac{3.6\times10^9 V_{offsite}}{E_{IT}}.
$$

$$
V_{total}=V_{onsite}+V_{offsite},\qquad WUE_{total}=WUE_{onsite}+WUE_{offsite}.
$$

All WUE values are in L/kWh of IT electricity. Instantaneous WUE uses corresponding volume flow and IT power instead of accumulated volume and energy. The code safeguards denominators with `max(1, ...)`. The combined indicator is a modeling metric: onsite makeup water and electricity-related water intensity must have compatible accounting boundaries for direct comparison with external water consumption statistics.

## 9. Key Simulation Outputs

| Metric | Modelica variable(s) in `DryWetMea` |
|---|---|
| IT/cooling electricity [J] | `E_IT`, `E_Cooling` |
| Instantaneous PUE | `PUE` |
| Onsite evaporation and makeup [m³] | `onsite.V_evap_acc`, `onsite.V_DCW_acc` |
| Offsite water [m³] | `offsite.V_acc` |
| Combined water [m³] | `V_Water_Total` |
| Electricity-related CO₂ [kg] | `offsite.m_CO2_acc` |
| Annual WUE [L/kWh] | `WUE_annual`, `WUE_offsite_annual`, `WUE_total_annual` |
| Facility supply/return temperature | `TWaterSupply`, `TWaterReturn` (or `TCHWSupply.T`, `TCHWReturn.T`) |
| Supply-temperature exceedance hours (> setpoint + 1 K) | `CHWOverTemperatureHours` |
| Supply-temperature compliance fraction (within upper 1 K threshold) | `CHWThermalComplianceFraction` |
| Dry and wet-assist heat rejection [W] | `QDryCooler`, `QWetAssist`, `QCondenser` |
| CPU/oil temperature | `TCPU`, `TOil` |
| Cooling tower heat rejection [W] | `Q_CT` |
| FC/FMC status | `chwSupplyController.onWSE`, `chwSupplyController.onChiller` |
| Tower stage and fan speed | `staging.stage`, `staging.yFan1`, `staging.yFan2` |
| Wet assist / dual-cell enabled hours | `Hours_WetAssist.y`, `Hours_2CT.y` |
| Tower pump flow and head | `towerPumpFlow`, `towerPumpHead` |

Evaluate maximum supply temperature, hours more than 1 K above the setpoint and, separately, the relevant ASHRAE class limit, annual heat balance, tower enabled hours, stage transitions, and solver runtime alongside energy and water metrics. Use consistent measurement boundaries across configurations.

## 10. Ongoing Development and Limitations

- Validate annual thermal compliance, numerical convergence, and energy balances for both temperature cases.
- Calibrate dry cooler, chiller, cooling tower, and heat exchanger ratings with manufacturer data.
- Compare capacity configurations without changing control settings simultaneously; investigate wet-bulb-aware FC/FMC control separately.
- Refine regional electricity water and carbon intensity assumptions and validate the simplified evaporation and makeup-water model.
- Evaluate energy–water–carbon trade-offs without forcing agreement with a particular benchmark WUE.
- Investigate TES integration as future work.

## 11. Related Links

- [ASHRAE Data Center Design Competition](https://www.ashrae.org/communities/student-zone/competitions/ashrae-topical-data-center-conference-design-competition)
- [Modelica Buildings Library](https://simulationresearch.lbl.gov/modelica/)
- [Modelica Association](https://modelica.org/)

*Model documentation updated December 7, 2026. Parameter values reflect the supplied PSUDC source snapshot; the simulation reference is from the user-reported preceding run. Buildings 14.0.0 is the target dependency. This documentation does not constitute equipment sizing certification or validation of simulation results.*
