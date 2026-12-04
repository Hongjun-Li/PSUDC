# PSUDC – Data Center Cooling System Modeling and Control

## Project Overview

This repository supports the **PSUDC ASHRAE Data Center Design Competition** and serves as the foundation for the **Modelica course final project**.

The project focuses on the modeling, simulation, control, and performance optimization of data center cooling systems using **Modelica and Dymola**. The primary objective is to investigate energy-efficient and water-efficient cooling strategies while maintaining acceptable thermal operating conditions for IT equipment.

The current modeling framework incorporates immersion cooling, liquid-to-liquid heat exchangers, dry coolers, cooling towers, chillers, and waterside economizers (WSE).

Particular emphasis is placed on:

- High-temperature liquid cooling for data centers.
- Hybrid dry and evaporative heat rejection.
- Integrated free cooling and mechanical cooling operation.
- Supervisory control and equipment staging.
- Annual energy, water, and thermal performance evaluation.
- Evaluation against applicable ASHRAE liquid cooling temperature classes.

## Related Links

- [ASHRAE Data Center Design Competition](https://www.ashrae.org/communities/student-zone/competitions/ashrae-topical-data-center-conference-design-competition)
- [Modelica Buildings Library](https://simulationresearch.lbl.gov/modelica/)
- [Modelica Association](https://modelica.org/)

## Team Responsibilities

### Hongjun – Integrated System Modeling and IT Thermal Performance

- Develop integrated Modelica models for immersion cooling, heat exchangers, dry coolers, cooling towers, chillers, and waterside economizers.
- Develop and evaluate baseline dry cooling and hybrid dry/wet cooling system configurations.

### JJ – Hybrid Cooling and Supervisory Control Strategies

- Develop model and supervisory control strategies for dry-only and wet-assisted cooling operation.

### Bowen – Energy–Water Nexus and Water Consumption Modeling

- Develop water/carbon consumption models for cooling tower evaporation, drift, blowdown, and makeup water.

## Software Requirements

The project is developed using the following software and libraries:

| Software / Library | Version |
|---|---|
| Dymola | 2026 |
| Modelica Standard Library (MSL) | 4.1.0 |
| Modelica Buildings Library (MBL) | 14.0.0 |

Users should ensure that compatible library versions are loaded before translating or simulating the PSUDC models.

## Getting Started

### 1. Clone the Repository

Clone the repository to your local machine using Git, or download it as a ZIP file from GitHub.

```bash
git clone <repository-url>
```

Replace `<repository-url>` with the actual GitHub repository URL.

### 2. Load the Required Libraries

Open **Dymola 2026** and load the following libraries:

1. **Modelica Standard Library 4.1.0**
2. **Modelica Buildings Library 14.0.0**
3. **PSUDC**

For the PSUDC library, navigate to the downloaded repository and open:

```text
PSUDC/package.mo
```

Dymola should then recognize the PSUDC package and its subpackages.

### 3. Select a Cooling System Configuration

In the Dymola Package Browser, navigate to:

```text
PSUDC → Example
```

The primary cooling system models include:

| Model | Description |
|---|---|
| `CoolingSystem` | Baseline integrated cooling system with dry cooler heat rejection. |
| `HybridCondensor` | Integrated cooling system with hybrid dry cooler and cooling tower heat rejection. |

Open the desired model, run **Check** and **Translate**, and configure the simulation settings before running the simulation.

### 4. Select the Facility-Water Temperature Case

The integrated models investigate two high-temperature facility-water cooling scenarios:

| Parameter | Case 1 | Case 2 |
|---|---:|---:|
| Facility-water supply temperature | 30°C | 40°C |
| Design return temperature | 42.22°C | 52.22°C |
| Design temperature rise | 12.22 K | 12.22 K |
| Nominal IT thermal load | 15 MW | 15 MW |
| Target ASHRAE liquid cooling class | W32 | W40 |

The temperature cases can be selected using the model parameter:

```modelica
waterTemperatureCase = 1
```

or:

```modelica
waterTemperatureCase = 2
```

The ASHRAE temperature classes are used as evaluation references. Actual compliance depends on simulated operating temperatures and IT equipment compatibility.

### 5. Configure the Simulation

Recommended simulation settings for annual performance evaluation:

| Simulation Parameter | Recommended Value |
|---|---|
| Start Time | 0 s |
| Stop Time | 31,536,000 s |
| Simulation Duration | 8,760 hours |
| Integration Method | DASSL |
| Output Interval | 300–3,600 s |
| Tolerance | 1e-6 |

Shorter simulation periods and output intervals are recommended when evaluating control transitions, equipment staging, and transient thermal responses.

## Repository Structure

```text
PSUDC/
│
├── package.mo
├── package.order
│
├── Medium/
│   ├── package.mo
│   └── Oil.mo
│
├── Control/
│   ├── package.mo
│   └── CHWSupplySupervisor.mo
│
└── Example/
    ├── package.mo
    ├── CoolingSystem.mo
    └── HybridCondensor.mo
```

### Package Descriptions

| Package | Description |
|---|---|
| `Medium` | Defines the thermophysical properties of dielectric cooling oil used in the immersion cooling loop. |
| `Control` | Contains supervisory control logic for free cooling and mechanical cooling operation. |
| `Example` | Contains integrated cooling system configurations for system simulation, control development, and performance evaluation. |

## Cooling System Architecture

The integrated cooling system consists of four major subsystems.

### 1. IT Immersion Cooling Loop

- Aggregated 15 MW IT thermal load.
- Equivalent hydraulic representation of 1,000 IT racks.
- Lumped CPU thermal capacitance and heat transfer model.
- Dielectric cooling oil circulation.
- Liquid-to-liquid heat exchange between the immersion oil and facility-water loops.
- PI-based oil circulation pump control.

### 2. Facility-Water Cooling Loop

- High-temperature facility-water supply at 30°C or 40°C.
- Design facility-water temperature rise of 22°F (12.22 K).
- Integrated waterside economizer and mechanical chiller.
- Supervisory control based on facility-water supply temperature.
- Automatic switching between free cooling (FC) and full mechanical cooling (FMC).

### 3. Primary Condenser Water Loop

- Dry cooler as the primary heat rejection equipment.
- Variable-speed dry cooler fan control.
- Freeze-protection bypass and valve control.
- Condenser water circulation pump.
- Plate heat exchanger for supplemental evaporative heat rejection.

### 4. Independent Cooling Tower Water Loop

- Two parallel Merkel cooling tower models.
- Independent cooling tower circulation pump.
- Individual cooling tower isolation valves.
- Separate hydraulic pressure reference.
- Cooling tower supply and return temperature sensors.
- Plate heat exchanger providing hydraulic separation from the primary condenser water loop.
- Pressure-controlled circulation pump operation.

The independent cooling tower loop allows supplemental evaporative heat rejection without directly mixing cooling tower water with the primary condenser water circuit.

## Hybrid Dry/Wet Cooling Strategy

The hybrid heat rejection system prioritizes dry cooling to reduce onsite water consumption. Cooling towers provide supplemental heat rejection when dry cooling alone is insufficient.

The cooling tower staging controller supports three operating stages:

| Operating Stage | Dry Cooler | Cooling Tower 1 | Cooling Tower 2 |
|---|---|---|---|
| Stage 0 – Dry Only | Enabled | Off | Off |
| Stage 1 – Wet Assist | Enabled | On | Off |
| Stage 2 – Full Wet Assist | Enabled | On | On |

The control framework incorporates:

- Temperature-based cooling tower staging.
- Temperature deadbands and minimum stage holding times.
- Low outdoor temperature lockout.
- Cooling tower fan and isolation valve coordination.
- Stage-dependent cooling tower pump differential pressure control.
- Dry cooler freeze protection.
- PI-based temperature and circulation flow control.

The FC/FMC operating mode and dry/wet heat rejection stage represent two separate supervisory control functions.

## Weather Data

The integrated cooling system includes embedded hourly weather data for **Washington Dulles International Airport (IAD)**.

The weather dataset contains:

- 8,760 hourly outdoor dry-bulb temperature observations.
- 8,760 hourly outdoor wet-bulb temperature observations.
- Periodic extrapolation for annual simulation.
- Linear interpolation between hourly observations.

Dry-bulb temperature is used for dry cooler performance calculations, while wet-bulb temperature is used for cooling tower performance calculations.

The embedded weather table allows annual simulations without requiring external weather files.

## Performance Evaluation

### Energy Performance

The model evaluates cooling energy consumption associated with:

- Mechanical chillers.
- Dry cooler fans.
- Cooling tower fans.
- Facility-water and condenser water pumps.
- Cooling tower circulation pumps.
- Immersion oil circulation pumps.

Power Usage Effectiveness (PUE) is estimated as:

$$
PUE = 1 + \frac{P_{\mathrm{cooling}}}{P_{\mathrm{IT}}}
$$

Annual PUE is calculated using cumulative cooling and IT electrical energy consumption:

$$
PUE_{\mathrm{annual}}
= 1 + \frac{E_{\mathrm{cooling}}}{E_{\mathrm{IT}}}
$$

These indicators represent modeled cooling-related PUE and do not include unmodeled facility electrical loads.

### Water Performance

Cooling tower water consumption is estimated using:

- Evaporation.
- Drift.
- Blowdown.
- Makeup water.

Total cooling tower makeup water is calculated as:

$$
\dot{m}_{\mathrm{makeup}}
=
\dot{m}_{\mathrm{evaporation}}
+
\dot{m}_{\mathrm{drift}}
+
\dot{m}_{\mathrm{blowdown}}
$$

Water Usage Effectiveness (WUE) is evaluated using annual onsite cooling water consumption and IT electrical energy consumption:

$$
WUE =
\frac{V_{\mathrm{water}}}{E_{\mathrm{IT}}}
$$

where WUE is expressed in L/kWh.

### Thermal Performance

Thermal performance is evaluated using:

- Facility-water supply and return temperatures.
- Facility-water temperature setpoint tracking.
- Temperature excursions relative to the target ASHRAE liquid cooling class.
- CPU and immersion oil temperatures.
- Facility-water temperature rise.
- IT heat removal capacity.
- Dry cooler and cooling tower heat rejection rates.
- Thermal response during cooling mode transitions.

The thermal evaluation framework references the following ASHRAE liquid cooling temperature classes:

| Design Case | Reference Class | Upper Supply Temperature |
|---|---|---:|
| 30°C facility-water supply | W32 | 32°C |
| 40°C facility-water supply | W40 | 40°C |

Equipment-specific CPU and dielectric fluid temperature limits must be established using manufacturer specifications.

### Operational Performance

Additional operational indicators include:

- Free cooling and mechanical cooling operating hours.
- Dry-only cooling operating hours.
- Wet-assisted cooling operating hours.
- Single and dual cooling tower operating hours.
- Cooling tower staging transitions.
- Pump flow rates and differential pressures.
- Temperature control stability.

## Current Model Features

*Updated December 4, 2026*

- Migration to Modelica Buildings Library 14.0.0 as the target development library.
- Integrated 15 MW immersion-cooled IT thermal model.
- Two facility-water temperature design cases: 30°C and 40°C.
- Baseline dry cooling and hybrid dry/wet cooling configurations.
- Integrated waterside economizer and mechanical chiller.
- FC/FMC supervisory control.
- Dry cooler with variable-speed fan and freeze-protection bypass.
- Two parallel Merkel cooling towers.
- Independent cooling tower hydraulic loop.
- Plate heat exchanger for hydraulic separation.
- Three-stage cooling tower supervisory control.
- Differential pressure-controlled cooling tower circulation pump.
- Embedded annual dry-bulb and wet-bulb weather data.
- Cooling energy consumption and PUE calculations.
- Cooling tower water consumption and WUE calculations.
- Thermal performance monitoring and ASHRAE temperature-class evaluation.
- Diagram-based modeling with explicit hydraulic and control connectors.

## Ongoing Development

The following activities are part of ongoing model development and validation:

- Full-year simulation and numerical stability verification.
- Cooling tower staging and pump control optimization.
- Thermal performance validation for W32 and W40 operating scenarios.
- Equipment sizing and manufacturer performance data calibration.
- Comparative evaluation of baseline dry cooling and hybrid dry/wet cooling.
- Sensitivity analysis of facility-water temperature, IT load, and outdoor weather conditions.
- Evaluation of energy–water trade-offs.
- Investigation of thermal energy storage integration.

## Research Objectives

The long-term objective of this project is to develop an integrated simulation framework for evaluating sustainable data center cooling strategies through the combined assessment of:

- **Energy efficiency — PUE**
- **Water efficiency — WUE**
- **Thermal performance — temperature compliance and heat removal**
- **Operational flexibility — cooling modes and equipment staging**

The framework supports the identification of cooling system configurations and control strategies that reduce energy and water consumption while maintaining acceptable IT thermal operating conditions.
