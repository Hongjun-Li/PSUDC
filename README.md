# PSUDC – Data Center Cooling System Modeling and Control

## Project Overview

This repository supports the **PSUDC ASHRAE Data Center Design Competition** and serves as the foundation for the **Modelica course final project**.

The project focuses on the modeling, simulation, control, and optimization of data center cooling systems using **Modelica and Dymola**. The primary objective is to investigate energy-efficient cooling strategies, evaluate system performance under different operating conditions, and explore opportunities to reduce cooling energy consumption and water usage.

The models incorporate cooling equipment such as dry coolers, cooling towers, chillers, and waterside economizers (WSE), with an emphasis on integrated system operation and control.

## Related Links

- [ASHRAE Data Center Design Competition](https://www.ashrae.org/communities/student-zone/competitions/ashrae-topical-data-center-conference-design-competition)


## Team Responsibilities

### Hongjun – System Modeling and IT Cooling Response

- Develop baseline Modelica models for dry coolers, cooling towers, chillers, and waterside economizers (WSE).
- Explore the potential integration of thermal energy storage (TES) to improve system efficiency and operational flexibility.

### JJ – Dry Cooler Control Strategies

- Develop and evaluate control sequences for dry coolers and cooling towers.
- Develop a dedicated Modelica package for control on Dry/Wet modes control.

### Bowen – Energy–Water Nexus

- Conduct a literature review to identify and collect equations and methodologies for estimating water consumption in data center cooling systems, prioritizing onsite water usage and including offsite water usage where feasible.
- Develop a dedicated Modelica package for water consumption calculations that uses outputs from the integrated cooling system model to estimate water usage under different operating conditions.


## Software Requirements

The project is developed using the following software and libraries:

| Software / Library | Version |
|---|---|
| Dymola | 2026 |
| Modelica Standard Library (MSL) | 4.1.0 |
| Modelica Buildings Library | 13.0.0 |

## Getting Started

### 1. Clone the Repository

Clone the repository to your local machine using Git, or download it as a ZIP file from GitHub.

```bash
git clone <repository-url>
```

Replace `<repository-url>` with the actual GitHub repository URL.

### 2. Load the Required Libraries

Open **Dymola 2026** and load the libraries in the following order:

1. **Modelica Standard Library 4.1.0**
2. **Modelica Buildings Library 13.0.0**
3. **PSUDC**

For the PSUDC Library, navigate to the downloaded repository and open:

```text
PSUDC/package.mo
```

Dymola should then recognize the PSUDC package and its subpackages.

### 3. Open the Cooling System Model

In the Dymola Package Browser, navigate to:

```text
PSUDC → Example → CoolingSystem
```

Open the model, run **Check**, and configure the simulation settings before running the simulation.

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
    └── CoolingSystem.mo
```

### Package Descriptions

| Package | Description |
|---|---|
| `Medium` | Defines thermophysical properties of the dielectric cooling oil used in the immersion cooling loop. |
| `Control` | Contains supervisory control logic for free cooling (FC) and mechanical cooling operation. |
| `Example` | Contains the integrated data center cooling system model for simulation and performance evaluation. |

## Current Model Features (Updated on Nov 15,2026)

The baseline cooling system includes:

- A **15 MW IT thermal load** with an aggregated immersion cooling loop.
- Two facility-water supply temperature design cases: **30°C and 40°C**.
- An integrated waterside economizer (WSE) and chiller system.
- Dry cooler operation with freeze-protection bypass control.
- PI-based water and oil pump flow control.
- Supervisory switching between free cooling (FC) and mechanical cooling operation.
- Embedded hourly outdoor temperature data for an annual simulation.
- Performance indicators such as cooling electrical power, PUE, and chilled-water temperature compliance.

