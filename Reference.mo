within PSUDC;
package Reference
  extends Modelica.Icons.ExamplesPackage;
  model DryWetMea
    "ASHRAE 30/40 degC CHW supply with explicit FC/FMC controller"
    extends Modelica.Icons.Example;
    import SI = Modelica.Units.SI;

    // Cooling-system example in PSUDC package. Targets Buildings 14.0.0 / Modelica 4.1.0 (compatibility not yet tested).
    // No TES; integrated WSE/chiller with explicit two-mode supervisory control.
    // IAD DB and WB weather is stored in PSUDC.Data.Weather (8760 hourly observations).
    // Spreadsheet DB and WB are interpreted as degrees Fahrenheit and converted to Kelvin.

    parameter SI.Power P_IT_average=15e6 "Reference annual mean IT load for equipment sizing [W]";
    parameter SI.Power P_IT_design=20e6 "Competition installed IT capacity [W]";
    parameter Boolean useHourlyITLoad=true annotation(Evaluate=true);
    parameter Integer nRacks(min=1)=1000
      "Equivalent parallel racks aggregated into a single hydraulic circuit";
    // Facility-water design cases: fixed 22 degF (12.222 K) rise.
    // case 1: 30 C supply / 42.222 C design return;
    // case 2: 40 C supply / 52.222 C design return.
    parameter Integer waterTemperatureCase(min=1,max=2)=1
      "1 = 30 degC CHW supply, 2 = 40 degC CHW supply";
    parameter SI.TemperatureDifference dTFacilityWater=22*5/9
      "Competition facility-water temperature rise: 22 degF";
    final parameter SI.Temperature TWaterSet=273.15 +
      (if waterTemperatureCase == 1 then 30 else 40)
      "ASHRAE facility-water supply setpoint, 30 or 40 degC";
    final parameter SI.Temperature TWaterReturnSet=TWaterSet+dTFacilityWater
      "Nominal CHW return, 42.222 or 52.222 degC";
    parameter SI.SpecificHeatCapacity cpWater=4190;
    parameter SI.MassFlowRate mWater_nominal=P_IT_average/(cpWater*dTFacilityWater)
      "Nominal water flow based on reference IT load and design delta T";
    parameter SI.MassFlowRate mOil_nominal=796*7.5/3600*nRacks;
    parameter SI.Volume VOil=0.860*nRacks;
    parameter SI.HeatCapacity CCPU=(139560+168900)*nRacks;
    parameter SI.ThermalConductance GCPU=(232.601+281.493)*nRacks;
    parameter SI.Temperature TCPU_start=330.15;
    parameter SI.Temperature TOil_start=318.15;
    parameter SI.Temperature TWater_nominal=TWaterReturnSet;
    parameter SI.Power QDryCooler_nominal=12e6
      "Nominal dry cooler heat rejection capacity [W]; preliminary sizing";
    parameter SI.Temperature TDryOut_nominal=303.15
      "Dry cooler rated outlet (30 degC), fixed across CHW cases";
    parameter SI.TemperatureDifference dryCoolerApproach=11.1
      "Rated leaving water minus entering dry-bulb temperature";
    final parameter SI.Temperature TDryAir_nominal=TDryOut_nominal-dryCoolerApproach;
    final parameter SI.TemperatureDifference dTDry_nominal=QDryCooler_nominal/(cpWater*mWater_nominal)
      "Rated range selected to match the design condenser-loop flow";
    parameter Real dryFanPowerRatio(min=0)=0.04
      "Assumed full-speed fan electric power / rated heat rejection";
    parameter SI.PressureDifference dpWater_nominal=40000;
    parameter SI.PressureDifference dpOil_nominal=35000;
    // CHW supply supervisory feedback is implemented in PSUDC.Control.CHWSupplySupervisorEvent.
    parameter SI.Time modeMinTime=1800 "Minimum time between mode switches";
    parameter SI.TemperatureDifference condenserApproachSet=5
      "Condenser-water setpoint offset above CHW supply in FMC";
    parameter SI.TemperatureDifference freeCoolCondenserOffset=3
      "Condenser-water setpoint below CHW supply in FC";
    parameter Real chillerCapacityFactor(min=1)=1.25
      "Preliminary mechanical-cooling capacity margin, subject to manufacturer data";
    parameter Integer numChi=1 "One aggregated chiller (minimal staging)";
    parameter SI.MassFlowRate m1_flow_chi_nominal=mWater_nominal;
    parameter SI.MassFlowRate m2_flow_chi_nominal=mWater_nominal;
    parameter SI.MassFlowRate m1_flow_wse_nominal=mWater_nominal;
    parameter SI.MassFlowRate m2_flow_wse_nominal=mWater_nominal;
    parameter SI.PressureDifference dp1_chi_nominal=15000;
    parameter SI.PressureDifference dp2_chi_nominal=15000;
    parameter SI.PressureDifference dp1_wse_nominal=10000;
    parameter SI.PressureDifference dp2_wse_nominal=10000;
    parameter Buildings.Fluid.Movers.Data.Generic perPumPri[1](each
      pressure=Buildings.Fluid.Movers.BaseClasses.Characteristics.flowParameters(
        V_flow=mWater_nominal/1000*{0.2,0.6,1.0,1.2},
        dp=50000*{1.2,1.1,1.0,0.6}))
      "Internal chilled-water pump performance curve";

    // PI pump control and dry-cooler freeze protection.
    parameter SI.Time TiWaterPump=120 "Water pump flow PI integral time [s]";
    parameter Real kWaterPump=0.8 "Water mass-flow PI proportional gain";
    parameter SI.Time TiOilPump=120 "Oil pump flow PI integral time [s]";
    parameter Real kOilPump=0.8 "Oil mass-flow PI proportional gain";
    parameter SI.Temperature TFreezeSet=281.15
      "Minimum dry-cooler outlet temperature, 8 degC";
    parameter Real kFreeze=0.20 "Freeze bypass PI gain [1/K]";
    parameter SI.Time TiFreeze=300 "Freeze bypass PI integral time [s]";
    parameter Real yDryValveMin(min=0,max=1)=0.02
      "Small minimum opening for dry-cooler branch";

    parameter SI.ThermalConductance UAHX=24000*1000/3600*nRacks;
    parameter SI.SpecificHeatCapacity cpOil=2260;
    final parameter SI.ThermalConductance CWater=mWater_nominal*cpWater;
    final parameter SI.ThermalConductance COil=mOil_nominal*cpOil;
    final parameter SI.ThermalConductance CMin=min(CWater,COil);
    final parameter SI.ThermalConductance CMax=max(CWater,COil);
    final parameter Real Cr=CMin/CMax;
    final parameter Real NTU=UAHX/CMin;
    final parameter Real epsHX=if abs(1-Cr)<1e-6 then NTU/(1+NTU)
      else (1-exp(-NTU*(1-Cr)))/(1-Cr*exp(-NTU*(1-Cr)));

    parameter Boolean reduceWeatherEvents=true
      "Suppress time events at continuous hourly weather knots; false restores original behavior"
      annotation(Evaluate=true);

    // Weather data is stored in PSUDC.Data; no external runtime file dependency.
    Modelica.Blocks.Sources.CombiTimeTable weather(
      tableOnFile=false, tableName="NoName", columns={2,3},
      smoothness=Modelica.Blocks.Types.Smoothness.LinearSegments,
      timeEvents=if reduceWeatherEvents then Modelica.Blocks.Types.TimeEvents.AtDiscontinuities
        else Modelica.Blocks.Types.TimeEvents.Always,
      extrapolation=Modelica.Blocks.Types.Extrapolation.Periodic,
      table=PSUDC.Data.Weather.table)
         "IAD dry-bulb and wet-bulb temperatures [K], Excel 8760 hours"
      annotation(Placement(transformation(extent={{-238,198},{-218,218}})));

    // The 8760-hour outdoor weather table includes aligned DB and WB data.
    // Spreadsheet Hour index defines consecutive 3600 s intervals (no DST).
    // Zero-order hold preserves each spreadsheet hourly energy exactly.
    Modelica.Blocks.Sources.CombiTimeTable ITLoadTable(
      tableOnFile=false, columns={2},
      smoothness=Modelica.Blocks.Types.Smoothness.ConstantSegments,
      extrapolation=Modelica.Blocks.Types.Extrapolation.HoldLastPoint,
      table=PSUDC.Data.ITLoad.table)
      "Traditional Cloud hourly IT load [W]";
    Modelica.Blocks.Sources.RealExpression ITPower(
      y=if useHourlyITLoad then ITLoadTable.y[1] else P_IT_average)
      annotation(Placement(transformation(extent={{-158,-226},{-138,-206}})));

    // Fan temperature control.

    // Both circulating pumps use measured mass flow with real PI feedback.
    Modelica.Blocks.Sources.RealExpression waterFlowSet(
      y=min(1.20*mWater_nominal,
        max(0.10*mWater_nominal, ITPower.y/(cpWater*dTFacilityWater))))
      "Load-following water flow reference for selected design delta T"
      annotation(Placement(transformation(extent={{-197,-2},{-177,18}})));
    Buildings.Controls.Continuous.LimPID waterPumpPI(
      controllerType=Modelica.Blocks.Types.SimpleController.PI,
      k=kWaterPump, Ti=TiWaterPump, reverseActing=true,
      yMin=0.10*mWater_nominal, yMax=1.20*mWater_nominal,
      y_start=mWater_nominal,
      initType=Modelica.Blocks.Types.Init.InitialOutput)
      annotation(Placement(transformation(extent={{-162,-2},{-142,18}})));
    Modelica.Blocks.Sources.Constant oilFlowSet(k=mOil_nominal)
      annotation(Placement(transformation(extent={{-201,-168},{-181,-148}})));
    Buildings.Controls.Continuous.LimPID oilPumpPI(
      controllerType=Modelica.Blocks.Types.SimpleController.PI,
      k=kOilPump, Ti=TiOilPump, reverseActing=true,
      yMin=0.10*mOil_nominal, yMax=1.20*mOil_nominal,
      y_start=mOil_nominal,
      initType=Modelica.Blocks.Types.Init.InitialOutput)
      annotation(Placement(transformation(extent={{-160,-168},{-140,-148}})));

    // Freeze bypass: lower supply temperature opens the bypass and closes
    // the dry-cooler branch. Neither valve is an FMU connector.
    Modelica.Blocks.Sources.Constant freezeSet(k=TFreezeSet)
      annotation(Placement(transformation(extent={{-197,30},{-177,50}})));
    Buildings.Controls.Continuous.LimPID freezeControl(
      controllerType=Modelica.Blocks.Types.SimpleController.PI,
      k=kFreeze, Ti=TiFreeze, reverseActing=true,
      yMin=0, yMax=1, y_start=0,
      initType=Modelica.Blocks.Types.Init.InitialOutput)
      annotation(Placement(transformation(extent={{-161,50},{-141,30}})));
    Modelica.Blocks.Sources.RealExpression dryValveOpening(
      y=noEvent(max(yDryValveMin,1-freezeControl.y)))
      annotation(Placement(transformation(extent={{-199,60},{-179,80}})));

    parameter SI.Power QTowerCell_nominal=7.5e6
      "Nominal heat rejection capacity per cooling tower [W]";
    parameter SI.TemperatureDifference dTTower=6.1;
    parameter SI.MassFlowRate mTowerCell_nominal=QTowerCell_nominal/(cpWater*dTTower);
    parameter SI.Temperature TTowerOut_nominal=298.15
      "Tower rated outlet (25 degC), fixed across CHW cases";
    parameter SI.TemperatureDifference towerApproach=4
      "Rated leaving water minus entering wet-bulb temperature";
    final parameter SI.Temperature TTowerWB_nominal=TTowerOut_nominal-towerApproach;
    parameter Real towerFanPowerRatio(min=0)=0.02
      "Assumed full-speed fan electric power / rated heat rejection";
    Control.TowerStagingPIEvent staging(
      minDwell=900,
      minOnTime=900,
      minOffTime=900)
      annotation (Placement(transformation(extent={{-188,154},{-168,173}})));
    Buildings.Fluid.HeatExchangers.PlateHeatExchangerEffectivenessNTU Plate_HX(
      redeclare package Medium1 = Medium.MediumW,
      redeclare package Medium2 = Medium.MediumW,
      m1_flow_nominal=mWater_nominal,
      m2_flow_nominal=2*mTowerCell_nominal,
      dp1_nominal=10000,
      dp2_nominal=2500,
      configuration=Buildings.Fluid.Types.HeatExchangerConfiguration.CounterFlow,
      use_Q_flow_nominal=false,
      eps_nominal=0.8) annotation (Placement(transformation(extent={{10,10},{-10,-10}},
            origin={26,56})));
    Buildings.Fluid.Sensors.TemperatureTwoPort TPreWet(redeclare package Medium
        = Medium.MediumW, m_flow_nominal=mWater_nominal) annotation (Placement(
          transformation(
          extent={{10,-10},{-10,10}},
          origin={56,50},
          rotation=0)));
    Buildings.Fluid.Sensors.TemperatureTwoPort T_CW_Return(redeclare package
        Medium = Medium.MediumW, m_flow_nominal=2*mTowerCell_nominal) annotation
      (Placement(transformation(
          extent={{-10,-10},{10,10}},
          origin={162,75},
          rotation=90)));
    Buildings.Fluid.Sensors.TemperatureTwoPort T_CW_Supply(redeclare package
        Medium = Medium.MediumW, m_flow_nominal=2*mTowerCell_nominal) annotation
      (Placement(transformation(
          extent={{-10,10},{10,-10}},
          origin={-18,76},
          rotation=-90)));
    Buildings.Fluid.Actuators.Valves.TwoWayLinear Valve_CT1(
      redeclare package Medium = Medium.MediumW,
      m_flow_nominal=mTowerCell_nominal,
      dpValve_nominal=6000,
      strokeTime=30,
      y_start=0) annotation (Placement(transformation(extent={{10,-10},{-10,10}},
            origin={126,89})));
    Buildings.Fluid.Actuators.Valves.TwoWayLinear Valve_CT2(
      redeclare package Medium = Medium.MediumW,
      m_flow_nominal=mTowerCell_nominal,
      dpValve_nominal=6000,
      strokeTime=30,
      y_start=0) annotation (Placement(transformation(extent={{10,-10},{-10,10}},
            origin={126,112})));
    Buildings.Fluid.HeatExchangers.CoolingTowers.Merkel CT1(redeclare package
        Medium = Medium.MediumW, dat(
        Q_flow_nominal=-QTowerCell_nominal,
        TCooIn_nominal=TTowerOut_nominal + dTTower,
        TCooOut_nominal=TTowerOut_nominal,
        dp_nominal=6000,
        PFan_Q_flow_nominal=-towerFanPowerRatio,
        TAirInWB_nominal=TTowerWB_nominal)) annotation (Placement(transformation(
            extent={{10,-10},{-10,10}}, origin={90,89})));
    Buildings.Fluid.HeatExchangers.CoolingTowers.Merkel CT2(redeclare package
        Medium = Medium.MediumW, dat(
        Q_flow_nominal=-QTowerCell_nominal,
        TCooIn_nominal=TTowerOut_nominal + dTTower,
        TCooOut_nominal=TTowerOut_nominal,
        dp_nominal=6000,
        PFan_Q_flow_nominal=-towerFanPowerRatio,
        TAirInWB_nominal=TTowerWB_nominal)) annotation (Placement(transformation(
            extent={{10,-10},{-10,10}}, origin={90,112})));
    Buildings.Fluid.Movers.FlowControlled_dp Pump_CW(
      redeclare package Medium = Medium.MediumW,
      m_flow_nominal=2*mTowerCell_nominal,
      dp_nominal=30000,
      nominalValuesDefineDefaultPressureCurve=true,
      use_riseTime=true,
      riseTime=60) annotation (Placement(transformation(extent={{10,-10},{-10,10}},
            origin={12,100})));
    Buildings.Fluid.Sources.Boundary_pT PressureRef_CW(
      redeclare package Medium = Medium.MediumW,
      nPorts=1,
      p=300000,
      T=TTowerOut_nominal) annotation (Placement(transformation(
          extent={{10,-10},{-10,10}},
          origin={32,124},
          rotation=180)));
    Control.TowerPressureSet Pump_CW_dpSet(dpBranch=12000, dpHX=2500)
      annotation (Placement(transformation(extent={{-118,132},{-98,153}})));
    // Water and carbon accounting (signal-only, no hydraulic feedback).
    parameter Real N_CoC_water(min=1)=5 "Assumed cycles of concentration";
    parameter Real eta_lat_water(min=0,max=1)=0.85 "Latent fraction";
    parameter SI.Density rho_water=997 "Water density";
    parameter Real WI_grid=4.52 "Indirect water intensity [L/kWh]";
    parameter Real EF_grid=0.277 "Annual combined utility CO2 factor [kg CO2/kWh]; supplied workbook";
    parameter Real driftFraction(min=0,max=1)=1e-5 "Assumed drift fraction of circulating water; verify equipment data";
    parameter Real potableMakeupFraction(min=0,max=1)=1 "Assumed potable share of tower makeup";
    SI.VolumeFlowRate V_flow_drift=noEvent(min(max(0,onsite.V_flow_DCW-onsite.V_flow_evap),
      driftFraction*(abs(CT1.port_a.m_flow)+abs(CT2.port_a.m_flow))/rho_water));
    SI.VolumeFlowRate V_flow_blowdown=noEvent(max(0,onsite.V_flow_DCW-onsite.V_flow_evap-V_flow_drift));
    SI.Volume V_Drift(start=0,fixed=true);
    SI.Volume V_Blowdown(start=0,fixed=true);
    SI.Volume V_Potable(start=0,fixed=true);
    Real CUE=offsite.m_flow_CO2*3.6e6/max(1,P_IT) "kg CO2/kWh IT";
    Real CUE_annual=offsite.m_CO2_acc*3.6e6/max(1,E_IT) "kg CO2/kWh IT";
    Real PUE_annual=1+E_Cooling/max(1,E_IT);
    Real WUE_site_annual=V_Potable*3.6e9/max(1,E_IT) "Potable site water [L/kWh IT]";
    Real WUE_source_annual=WUE_site_annual+WUE_offsite_annual "Site potable plus upstream water [L/kWh IT]";
    Real Int_TFacilitySupply(start=0,fixed=true) "Integral of supply temperature in degC times seconds";
    Real Int_TFacilityReturn(start=0,fixed=true) "Integral of return temperature in degC times seconds";
    Real Int_TAir(start=0,fixed=true);
    Real Int_TAirWetBulb(start=0,fixed=true);
    Real Hours_FC(start=0,fixed=true);
    Real Hours_FMC(start=0,fixed=true);
    Real Hours_DryOnly(start=0,fixed=true) "Hours with no tower enabled";
    SI.Energy E_Chiller(start=0,fixed=true);
    SI.Energy E_Fans(start=0,fixed=true);
    SI.Energy E_Pumps(start=0,fixed=true);
    SI.Energy E_DryHeat(start=0,fixed=true);
    SI.Energy E_WetHeat(start=0,fixed=true);
    SI.HeatFlowRate Q_CT=noEvent(max(0,-(CT1.Q_flow+CT2.Q_flow)));
    SI.Temperature T_CT_mean=(T_CW_Return.T+T_CW_Supply.T)/2;
    SI.SpecificEnergy h_fg_CT=1000*(2500.9-2.36*(T_CT_mean-273.15));
    SI.Power P_Total=P_IT+PCoolingElectrical;

    PSUDC.Measure.Onsite onsite
      annotation(Placement(transformation(extent={{240,-24},{280,16}})));
    PSUDC.Measure.Offsite offsite
      annotation(Placement(transformation(extent={{240,-81},{280,-41}})));
    Modelica.Blocks.Sources.Constant cocWater(k=N_CoC_water)
      annotation(Placement(transformation(extent={{178,15},{198,25}})));
    Modelica.Blocks.Sources.Constant latentWater(k=eta_lat_water)
      annotation(Placement(transformation(extent={{178,-1},{198,9}})));
    Modelica.Blocks.Sources.RealExpression qCTWater(y=Q_CT)
      annotation(Placement(transformation(extent={{178,-17},{198,-7}})));
    Modelica.Blocks.Sources.Constant rhoWater(k=rho_water)
      annotation(Placement(transformation(extent={{178,-33},{198,-23}})));
    Modelica.Blocks.Sources.RealExpression hfgWater(y=h_fg_CT)
      annotation(Placement(transformation(extent={{178,-49},{198,-39}})));
    Modelica.Blocks.Sources.Constant wiWater(k=WI_grid)
      annotation(Placement(transformation(extent={{178,-73},{198,-63}})));
    Modelica.Blocks.Sources.Constant efWater(k=EF_grid)
      annotation(Placement(transformation(extent={{178,-89},{198,-79}})));
    Modelica.Blocks.Sources.RealExpression pTotalWater(y=P_Total)
      annotation(Placement(transformation(extent={{178,-105},{198,-95}})));
    SI.Volume V_Water_Total=onsite.V_DCW_acc+offsite.V_acc;
    SI.VolumeFlowRate V_flow_Total=onsite.V_flow_DCW+offsite.V_flow;
    // WUE denominator is IT energy, not total facility electricity.
    Real WUE_offsite=offsite.V_flow*3.6e9/max(1,P_IT) "Water usage effectiveness [L/kWh]";
    Real WUE_offsite_annual=offsite.V_acc*3.6e9/max(1,E_IT) "Water usage effectiveness [L/kWh]";
    Real WUE_total=V_flow_Total*3.6e9/max(1,P_IT) "Water usage effectiveness [L/kWh]";
    Real WUE_total_annual=V_Water_Total*3.6e9/max(1,E_IT) "Water usage effectiveness [L/kWh]";
    Modelica.Blocks.Continuous.Integrator Hours_WetAssist(k=1/3600)
      annotation(Placement(transformation(extent={{184,158},{204,178}})));
    Modelica.Blocks.Continuous.Integrator Hours_2CT(k=1/3600)
      annotation(Placement(transformation(extent={{182,121},{202,141}})));
    SI.PressureDifference towerPumpHead=-Pump_CW.dp;
    SI.MassFlowRate towerPumpFlow=Pump_CW.m_flow;
    Real towerValve1Actual=Valve_CT1.y_actual;
    Real towerValve2Actual=Valve_CT2.y_actual;
    Real WUE=onsite.V_flow_DCW*3.6e9/max(1,P_IT) "Onsite WUE [L/kWh]";
    Real WUE_annual=onsite.V_DCW_acc*3.6e9/max(1,E_IT) "Water usage effectiveness [L/kWh]";
    SI.HeatFlowRate QWetAssist=noEvent(max(0,Plate_HX.Q2_flow));

    // WATER LOOP (closed): pump -> plate HX -> hot sensor -> dry cooler
    // -> cold sensor -> pipe resistance -> pump.
    Buildings.Fluid.Movers.FlowControlled_m_flow pumWater(
      redeclare package Medium = Medium.MediumW,
      m_flow_nominal=mWater_nominal,
      dp_nominal=70000,
      nominalValuesDefineDefaultPressureCurve=true,
      use_riseTime=true,
      riseTime=60,
      energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) annotation (
        Placement(transformation(
          extent={{-10,10},{10,-10}},
          rotation=-90,
          origin={-18,8})));
    Buildings.Fluid.Sensors.MassFlowRate senWaterFlow(redeclare package Medium =
          Medium.MediumW)
      annotation (Placement(transformation(extent={{0,-102},{20,-82}})));
    Buildings.Fluid.Sensors.MassFlowRate senCondenserFlow(redeclare package
        Medium = Medium.MediumW)
      "Condenser/dry-cooler flow feedback for external pump PI" annotation (
        Placement(transformation(
          extent={{-10,10},{10,-10}},
          rotation=-90,
          origin={-18,-18})));
    Buildings.Fluid.Sensors.TemperatureTwoPort TCHWSupply(redeclare package
        Medium = Medium.MediumW, m_flow_nominal=mWater_nominal)
      "Actual facility-water supply after WSE/chiller" annotation (Placement(
          transformation(
          extent={{-10,10},{10,-10}},
          rotation=-90,
          origin={-18,-66})));
    Buildings.Fluid.Sensors.TemperatureTwoPort TCHWReturn(redeclare package
        Medium = Medium.MediumW, m_flow_nominal=mWater_nominal)
      "Actual facility-water return from CDU HX" annotation (Placement(
          transformation(
          extent={{-10,-10},{10,10}},
          rotation=90,
          origin={162,-72})));

    Buildings.Fluid.HeatExchangers.PlateHeatExchangerEffectivenessNTU HX(
      redeclare package Medium1 = Medium.MediumW,
      redeclare package Medium2 = PSUDC.Medium.Oil,
      configuration=Buildings.Fluid.Types.HeatExchangerConfiguration.CounterFlow,
      m1_flow_nominal=mWater_nominal,
      m2_flow_nominal=mOil_nominal,
      dp1_nominal=10000,
      dp2_nominal=25000,
      allowFlowReversal1=false,
      allowFlowReversal2=false,
      use_Q_flow_nominal=false,
      eps_nominal=epsHX)
      annotation (Placement(transformation(extent={{62,-108},{82,-88}})));
    Buildings.Fluid.Sensors.TemperatureTwoPort TWaterHot(redeclare package Medium
        = Medium.MediumW, m_flow_nominal=mWater_nominal)
      annotation (Placement(transformation(extent={{162,40},{142,60}})));
    Buildings.Fluid.Actuators.Valves.TwoWayLinear valDryCooler(
      redeclare package Medium = Medium.MediumW,
      m_flow_nominal=mWater_nominal,
      dpValve_nominal=6000)
      "Dry cooler branch valve; closes toward minimum on freeze risk"
      annotation (Placement(transformation(extent={{135,40},{115,60}})));
    Buildings.Fluid.Actuators.Valves.TwoWayLinear valFreezeBypass(
      redeclare package Medium = Medium.MediumW,
      m_flow_nominal=mWater_nominal,
      dpValve_nominal=6000) "Freeze protection bypass around dry cooler"
      annotation (Placement(transformation(extent={{81,2},{61,22}})));
    Buildings.Fluid.HeatExchangers.CoolingTowers.DryCooler dryCooler(redeclare
        package Medium = Medium.MediumW, dat=dat)
      annotation (Placement(transformation(extent={{100,40},{80,60}})));
    Buildings.Fluid.Sensors.TemperatureTwoPort TWaterCold(redeclare package
        Medium = Medium.MediumW, m_flow_nominal=mWater_nominal)
      annotation (Placement(transformation(extent={{8,40},{-12,60}})));
    Buildings.Fluid.FixedResistances.PressureDrop resWater(
      redeclare package Medium = Medium.MediumW,
      m_flow_nominal=mWater_nominal,
      dp_nominal=dpWater_nominal) annotation (Placement(transformation(
          extent={{10,-10},{-10,10}},
          rotation=-90,
          origin={162,12})));
    Buildings.Fluid.Sources.Boundary_pT waterPressureReference(
      redeclare package Medium = Medium.MediumW,
      nPorts=1,
      p=300000,
      T=TWater_nominal)
      annotation (Placement(transformation(extent={{-58,40},{-38,60}})));

    // The condenser-water and chilled-water circuits are hydraulically
    // separate. The latter requires its own absolute pressure reference.
    Buildings.Fluid.Sources.Boundary_pT chilledWaterPressureReference(
      redeclare package Medium = Medium.MediumW,
      nPorts=1,
      p=300000,
      T=TWaterSet) "Pressure anchor for the independent chilled-water / CDU loop"
      annotation (Placement(transformation(extent={{-8,-12},{12,8}}, origin={-54,-90})));

    // OIL LOOP: pump -> immersion bath -> hot sensor -> counterflow HX
    // -> cold sensor -> resistance -> pump.
    Buildings.Fluid.Movers.FlowControlled_m_flow pumOil(
      redeclare package Medium=PSUDC.Medium.Oil,
      m_flow_nominal=mOil_nominal,dp_nominal=75000,
      nominalValuesDefineDefaultPressureCurve=true,
      use_riseTime=true, riseTime=60,
      energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial)
      annotation(Placement(transformation(extent={{10,-10},{-10,10}},
          rotation=90,
          origin={-18,-158})));
    Buildings.Fluid.Sensors.MassFlowRate senOilFlow(
      redeclare package Medium=PSUDC.Medium.Oil)
      annotation(Placement(transformation(extent={{2,-166},{22,-186}})));
    Buildings.Fluid.MixingVolumes.MixingVolume rackOil(
      redeclare package Medium=PSUDC.Medium.Oil,
      V=VOil,nPorts=2,m_flow_nominal=mOil_nominal,
      energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
      massDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
      T_start=TOil_start,
      prescribedHeatFlowRate=true)
      "Aggregated immersion-tank oil thermal mass"
      annotation(Placement(transformation(extent={{84,-170},{64,-150}})));
    Buildings.Fluid.Sensors.TemperatureTwoPort TOilHot(
      redeclare package Medium=PSUDC.Medium.Oil,m_flow_nominal=mOil_nominal)
      annotation(Placement(transformation(extent={{144,-114},{124,-94}})));
    Buildings.Fluid.Sensors.TemperatureTwoPort TOilCold(
      redeclare package Medium=PSUDC.Medium.Oil,m_flow_nominal=mOil_nominal)
      annotation(Placement(transformation(extent={{8,-114},{-12,-94}})));
    Buildings.Fluid.FixedResistances.PressureDrop resOil(
      redeclare package Medium=PSUDC.Medium.Oil,
      m_flow_nominal=mOil_nominal,dp_nominal=dpOil_nominal)
      annotation(Placement(transformation(extent={{-10,-10},{10,10}},
          rotation=-90,
          origin={-18,-126})));
    Buildings.Fluid.Sources.Boundary_pT oilPressureReference(
      redeclare package Medium=PSUDC.Medium.Oil,nPorts=1,p=300000,T=TOil_start)
      annotation(Placement(transformation(extent={{-60,-156},{-40,-136}})));

    // Explicit CPU RC -> immersion oil heat transfer pathway.
    Modelica.Thermal.HeatTransfer.Sources.PrescribedHeatFlow ITHeat
      annotation(Placement(transformation(extent={{2,-226},{22,-206}})));
    Modelica.Thermal.HeatTransfer.Components.HeatCapacitor CPU(C=CCPU,
      T(start=TCPU_start,fixed=true))
      annotation(Placement(transformation(extent={{40,-210},{60,-190}})));
    Modelica.Thermal.HeatTransfer.Components.ThermalConductor CPUtoOil(G=GCPU)
      annotation(Placement(transformation(extent={{-10,-10},{10,10}},
          rotation=0,
          origin={80,-216})));

    // Local Northern Virginia reference rates; not a verified competition tariff.
    parameter Real electricityRate(min=0)=0.0949 "Effective electricity price [USD/kWh]; no separate demand charge";
    parameter Real potableWaterRate(min=0)=4.42/3.785411784 "Potable makeup price [USD/m3]; flat Tier 1 approximation";
    parameter Real sewerRate(min=0)=6.59/3.785411784 "Wastewater price [USD/m3]; assumes metered blowdown billing";
    parameter Real reclaimedWaterRate(min=0)=2.07/3.785411784 "Non-potable makeup price [USD/m3]; assumes reclaimed supply";
    parameter Real dryFanOperatingThreshold=0.01 "Fan command threshold for dry-active hours";
    Real Hours_DryActive(start=0,fixed=true);
    discrete Integer hourIndex(start=0,fixed=true);
    discrete Real prevIT(start=0,fixed=true);
    discrete Real prevCooling(start=0,fixed=true);
    discrete Real prevPotable(start=0,fixed=true);
    discrete Real prevUpstream(start=0,fixed=true);
    discrete Real prevCO2(start=0,fixed=true);
    discrete Real prevTSup(start=0,fixed=true);
    discrete Real prevTRet(start=0,fixed=true);
    discrete Real hourIT(start=0,fixed=true);
    discrete Real hourCooling(start=0,fixed=true);
    discrete Real hourPotable(start=0,fixed=true);
    discrete Real hourCO2(start=0,fixed=true);
    discrete Real hourTSup(start=0,fixed=true);
    discrete Real hourTRet(start=0,fixed=true);
    discrete Real hourPUE(start=0,fixed=true);
    discrete Real hourWUEsite(start=0,fixed=true);
    discrete Real hourWUEsource(start=0,fixed=true);
    discrete Real hourCUE(start=0,fixed=true);
    discrete Real peakCooling(start=0,fixed=true);
    discrete Real peakFacility(start=0,fixed=true);
    output Real T_facility_sup "Facility supply temperature [degC]";
    output Real T_facility_ret "Facility return temperature [degC]";
    output Real DeltaT_facility(unit="K") "Actual facility temperature rise [K]";
    output Real T_facility_sup_set "Facility supply target [degC]";
    output Real T_facility_ret_design "Design return temperature [degC]";
    output Real T_CPU_C "CPU temperature [degC]";
    output Real T_oil_C "Immersion oil temperature [degC]";
    output Real T_DB_C "Outdoor dry bulb [degC]";
    output Real T_WB_C "Outdoor wet bulb [degC]";
    output Real P_IT_kW "IT electrical load [kW]";
    output Real P_cooling_kW "Cooling electrical demand [kW]";
    output Real P_facility_kW "Modeled facility demand [kW]";
    output Real P_chiller_kW "Chiller electrical demand [kW]";
    output Real P_fans_kW "Fan demand [kW]";
    output Real P_pumps_kW "Pump demand [kW]";
    output Real Q_dry_kW "Dry heat rejection [kW]";
    output Real Q_wet_kW "Wet heat rejection [kW]";
    output Real PUE_YTD(unit="1") "Cumulative PUE";
    output Real WUE_site_YTD "Cumulative potable site WUE [L/kWh IT]";
    output Real WUE_source_YTD "Cumulative source WUE [L/kWh IT]";
    output Real CUE_YTD "Cumulative CUE [kg CO2/kWh IT]";
    output Real E_IT_kWh "Cumulative IT electricity [kWh]";
    output Real E_cooling_kWh "Cumulative cooling electricity [kWh]";
    output Real E_facility_kWh "Cumulative facility electricity [kWh]";
    output Real E_chiller_kWh "Cumulative chiller electricity [kWh]";
    output Real E_fans_kWh "Cumulative fan electricity [kWh]";
    output Real E_pumps_kWh "Cumulative pump electricity [kWh]";
    output Real Water_potable_m3(unit="m3") "Cumulative potable makeup [m3]";
    output Real Water_makeup_m3(unit="m3") "Cumulative tower makeup [m3]";
    output Real Water_evap_m3(unit="m3") "Cumulative evaporation [m3]";
    output Real Water_blowdown_m3(unit="m3") "Cumulative blowdown [m3]";
    output Real Water_drift_m3(unit="m3") "Cumulative drift [m3]";
    output Real Water_upstream_m3(unit="m3") "Cumulative electricity-related water [m3]";
    output Real CO2_tonnes "Cumulative operational CO2 [metric tonnes]";
    output Real H_dry_active "Dry cooler fan enabled hours; can overlap wet operation [h]";
    output Real H_dry_only "Hours with no cooling tower enabled [h]";
    output Real H_economizer "Waterside economizer enabled hours [h]";
    output Real H_mechanical "Mechanical mode enabled hours [h]";
    output Real H_evaporative "Wet assist enabled hours [h]";
    output Real H_two_CT "Two cooling towers enabled hours [h]";
    output Real H_supply_overtemp "Hours supply exceeds target plus 1 K [h]";
    output Real CT_stage(unit="1") "Enabled tower cell count";
    output Real Cost_energy_USD "Effective electricity charge; alias of Cost_electricity_USD [USD]";
    output Real Cost_water_sewer_USD "Potable and reclaimed makeup plus blowdown sewer cost [USD]";
    output Real Cost_total_USD "Facility electricity plus makeup and sewer cost [USD]";
    output Real CoC_out(unit="1") "Cycles of concentration";
    output Real EF_grid_out "Electricity carbon factor [kg CO2/kWh]";
    output Real WI_grid_out "Electricity upstream water intensity [L/kWh]";
    output Real Potable_rate_m3h "Instantaneous potable water flow [m3/h]";
    output Real CO2_rate_kgh "Instantaneous operational CO2 rate [kg/h]";
    output Real Cost_electricity_USD "Total facility electricity cost [USD]";
    output Real Cost_cooling_USD "Cooling electricity cost [USD]";
    output Real Cost_water_USD "Potable water cost [USD]";
    output Real Cost_reclaimed_USD "Reclaimed makeup cost [USD]";
    output Real Cost_sewer_USD "Blowdown discharge cost [USD]";
    output Real Cost_cooling_total_USD "Cooling electricity and water/sewer cost [USD]";
    output Real Hour_index(unit="1") "Completed reporting hour (0 before first hour)";
    output Real PUE_hour(unit="1") "Last completed hour PUE";
    output Real WUE_site_hour "Last completed hour potable WUE [L/kWh]";
    output Real WUE_source_hour "Last completed hour source WUE [L/kWh]";
    output Real CUE_hour "Last completed hour CUE [kg CO2/kWh]";
    output Real T_sup_hour_avg "Last completed hour average supply [degC]";
    output Real T_ret_hour_avg "Last completed hour average return [degC]";
    output Real IT_hour_kWh "Last completed hour IT electricity [kWh]";
    output Real Cooling_hour_kWh "Last completed hour cooling electricity [kWh]";
    output Real Facility_hour_kWh "Last completed hour facility electricity [kWh]";
    output Real Potable_hour_m3(unit="m3") "Last completed hour potable water [m3]";
    output Real CO2_hour_kg(unit="kg") "Last completed hour CO2 [kg]";
    output Real Peak_hourly_cooling_kW "Maximum completed hourly average cooling demand [kW]";
    output Real Peak_hourly_facility_kW "Maximum completed hourly average facility demand [kW]";

    // Internal result variables retained for MAT exporter compatibility.
    SI.Power P_IT=ITPower.y "Actual hourly IT electrical and heat load [W]";
    SI.Temperature TAir=weather.y[1];
    SI.Temperature TAirWetBulb=weather.y[2];
    SI.Temperature TCPU=CPU.T;
    SI.Temperature TOil=rackOil.heatPort.T;
    SI.Temperature TWaterSupply=TCHWSupply.T;
    SI.Temperature TWaterReturn=TCHWReturn.T;
    SI.TemperatureDifference dTWaterActual=TWaterReturn-TWaterSupply
      "Actual water-loop temperature rise; not constrained algebraically";
    SI.TemperatureDifference dTWaterTarget=dTFacilityWater;
    SI.TemperatureDifference dTWaterError=dTWaterActual-dTFacilityWater;
    SI.MassFlowRate mWaterSetpoint=waterFlowSet.y;
    SI.TemperatureDifference TReturnSetpointError=TWaterReturn-TWaterReturnSet;
    SI.HeatFlowRate QCondenser=senCondenserFlow.m_flow*cpWater*
      (TWaterHot.T-TWaterCold.T) "Total condenser-loop heat rejection estimate [W]";
    SI.HeatFlowRate QDryCooler=noEvent(max(0,-dryCooler.Q_flow)) "Actual dry cooler heat rejection [W]";
    Real freezeBypassOpening=freezeControl.y;
    Real dryCoolerValveOpening=dryValveOpening.y;
    SI.MassFlowRate mWaterActual=senWaterFlow.m_flow;
    SI.MassFlowRate mCondenserActual=senCondenserFlow.m_flow;
    SI.MassFlowRate mOilActual=senOilFlow.m_flow;
    SI.Power PCoolingElectrical=dryCooler.PFan+CT1.PFan+CT2.PFan+Pump_CW.P+pumWater.P+pumOil.P+
      sum(chiWSE.powChi)+sum(chiWSE.powPum);
    Real fanSpeed=conFan.y;
    Real PUE=1+PCoolingElectrical/max(1,P_IT);
    SI.Energy E_IT(start=0,fixed=true);
    SI.Energy E_Cooling(start=0,fixed=true);

    parameter PSUDC.Data.DryCoolerPerformance
      dat(
      Q_flow_nominal=-QDryCooler_nominal,
      TCooIn_nominal=TDryOut_nominal+dTDry_nominal,
      TCooOut_nominal=TDryOut_nominal,
      dp_nominal=6000,
      PFan_Q_flow_nominal=-dryFanPowerRatio,
      TAirIn_nominal=TDryAir_nominal) "Performance data for dry cooler";
    Buildings.Controls.Continuous.LimPID
                               conFan(
      k=1,
      Ti=60,
      Td=10,
      reverseActing=false,
      initType=Modelica.Blocks.Types.Init.InitialState)
      "Controller for tower fan"
      annotation (Placement(transformation(extent={{-102,100},{-82,120}})));
    Modelica.Blocks.Sources.Constant TSetLea(k=TWaterSet)
      "Facility chilled-water supply temperature setpoint"
      annotation (Placement(transformation(extent={{-198,-40},{-178,-20}})));
    Modelica.Blocks.Sources.RealExpression TCondenserSet(
      y=if chwSupplyController.onChiller then TWaterSet+condenserApproachSet
        else TWaterSet-freeCoolCondenserOffset)
      "Separate dry cooler / condenser water leaving-temperature setpoint"
      annotation (Placement(transformation(extent={{-154,100},{-134,120}})));
    PSUDC.Control.CHWSupplySupervisorEvent chwSupplyController(
      dTOn=1.0,
      dTOff=0.3,
      ambientMarginOn=12,
      ambientMarginOff=9,
      minimumDwell=modeMinTime)
      "Explicit temperature-driven economizer / mechanical-cooling supervisor"
      annotation(Placement(transformation(extent={{-76,-48},{-56,-28}})));
    SI.TemperatureDifference CHWSupplyError=TCHWSupply.T-TWaterSet
      "Positive if actual CHW supply exceeds ASHRAE target";
    SI.TemperatureDifference CHWReturnError=TCHWReturn.T-TWaterReturnSet;
    Boolean CHWSupplyAboveSet=TCHWSupply.T > TWaterSet+1;
    Real CHWOverTemperatureHours(start=0, fixed=true, unit="h")
      "Annual integrated hours CHW supply is more than 1 K above target";
    Real CHWThermalComplianceFraction=if time > 1 then
      max(0,1-CHWOverTemperatureHours*3600/time) else 1
      "Fraction of simulated time CHW supply has not exceeded target by 1 K";
    SI.HeatFlowRate QCHWActual=senWaterFlow.m_flow*cpWater*
      (TCHWReturn.T-TCHWSupply.T)
      "CHW cooling-side duty estimate";
    SI.HeatFlowRate QCHWRequired=P_IT;
    // Simplified placeholder chiller performance: 5.0 nominal COP and
    // constant temperature/PLR curves. NOT manufacturer-certified data.
    // Single aggregated chiller + waterside economizer. The built-in PI
    // tracks chilled-water supply temperature during mechanical operation.
    Buildings.Applications.DataCenters.ChillerCooled.Equipment.IntegratedPrimaryLoadSide
      chiWSE(
      redeclare package Medium1 = Medium.MediumW,
      redeclare package Medium2 = Medium.MediumW,
      numChi=numChi,
      m1_flow_chi_nominal=m1_flow_chi_nominal,
      m2_flow_chi_nominal=m2_flow_chi_nominal,
      m1_flow_wse_nominal=m1_flow_wse_nominal,
      m2_flow_wse_nominal=m2_flow_wse_nominal,
      dp1_chi_nominal=dp1_chi_nominal,
      dp2_chi_nominal=dp2_chi_nominal,
      dp1_wse_nominal=dp1_wse_nominal,
      dp2_wse_nominal=dp2_wse_nominal,
      perPum=perPumPri,
      redeclare
        Buildings.Fluid.Chillers.Data.ElectricEIR.ElectricEIRChiller_York_YT_1055kW_5_96COP_Vanes
        perChi(
        each QEva_flow_nominal=-chillerCapacityFactor*P_IT_average,
        each COP_nominal=5.0,
        each mEva_flow_nominal=m2_flow_chi_nominal,
        each mCon_flow_nominal=m1_flow_chi_nominal,
        each TEvaLvg_nominal=TWaterSet,
        each TEvaLvgMin=TWaterSet - 10,
        each TEvaLvgMax=TWaterSet + 10,
        each TConEnt_nominal=308.15,
        each TConEntMin=253.15,
        each TConEntMax=353.15,
        each capFunT={1,0,0,0,0,0},
        each EIRFunT={1,0,0,0,0,0},
        each EIRFunPLR={1,0,0}),
      use_controller=true,
      controllerType=Modelica.Blocks.Types.SimpleController.PI,
      k=0.4,
      Ti=80,
      addPowerToMedium=false,
      use_strokeTime=false,
      energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial)
      "Integrated WSE plus one aggregated chiller (FC/FMC only)"
      annotation (Placement(transformation(extent={{64,-50},{84,-30}})));

    Modelica.Blocks.Sources.Constant internalPumpSpeed(k=1)
      "Keep primary CHW pump running in both FC and FMC"
      annotation(Placement(transformation(extent={{-198,-76},{-178,-56}})));
  equation
    connect(cocWater.y,onsite.N_CoC) annotation(Line(points={{199,20},{220,20},{220,
            12},{238,12}},                                                                        color={0,0,127}));
    connect(latentWater.y,onsite.eta_lat) annotation(Line(points={{199,4},{238,4}},                    color={0,0,127}));
    connect(qCTWater.y,onsite.Q_CT) annotation(Line(points={{199,-12},{220,-12},{220,
            -4},{238,-4}},                                                                       color={0,0,127}));
    connect(rhoWater.y,onsite.rho_w) annotation(Line(points={{199,-28},{220,-28},{
            220,-12},{238,-12}},                                                                  color={0,0,127}));
    connect(hfgWater.y,onsite.h_fg) annotation(Line(points={{199,-44},{220,-44},{220,
            -20},{238,-20}},                                                                     color={0,0,127}));
    connect(wiWater.y,offsite.WI_L_per_kWh) annotation(Line(points={{199,-68},{220,
            -68},{220,-51},{238,-51}},                                                                   color={0,0,127}));
    connect(efWater.y,offsite.EF_kg_per_kWh) annotation(Line(points={{199,-84},{220,
            -84},{220,-61},{238,-61}},                                                                      color={0,0,127}));
    connect(pTotalWater.y,offsite.P) annotation(Line(points={{199,-100},{220,-100},
            {220,-71},{238,-71}},                                                                     color={0,0,127}));

    connect(TPreWet.port_b,Plate_HX.port_a1) annotation(Line(points={{46,50},{36,50}},         color={0,127,255}));
    connect(Plate_HX.port_b1,TWaterCold.port_a) annotation(Line(points={{16,50},{8,
            50}},                                                                                                        color={0,127,255}));
    connect(Plate_HX.port_b2,T_CW_Return.port_a) annotation(Line(points={{36,62},{
            162,62},{162,65}},                                                                                                    color={0,127,255},
        thickness=0.5));
    connect(T_CW_Return.port_b,Valve_CT1.port_a) annotation(Line(points={{162,85},
            {162,89},{136,89}},                                                                                             color={0,127,255},
        thickness=0.5));
    connect(T_CW_Return.port_b,Valve_CT2.port_a) annotation(Line(points={{162,85},
            {162,112},{136,112}},                                                                                 color={0,127,255},
        thickness=0.5));
    connect(Valve_CT1.port_b,CT1.port_a) annotation(Line(points={{116,89},{100,89}},
                                                                                   color={0,127,255},
        thickness=0.5));
    connect(Valve_CT2.port_b,CT2.port_a) annotation(Line(points={{116,112},{100,112}},
                                                                                   color={0,127,255},
        thickness=0.5));
    connect(CT1.port_b,Pump_CW.port_a) annotation(Line(points={{80,89},{50,89},{50,
            100},{22,100}},                                                                            color={0,127,255},
        thickness=0.5));
    connect(CT2.port_b,Pump_CW.port_a) annotation(Line(points={{80,112},{50,112},{
            50,100},{22,100}},                                                                         color={0,127,255},
        thickness=0.5));
    connect(PressureRef_CW.ports[1],Pump_CW.port_a) annotation(Line(points={{42,124},
            {50,124},{50,100},{22,100}},                                                         color={0,127,255},
        thickness=0.5));
    connect(Pump_CW.port_b,T_CW_Supply.port_a) annotation(Line(points={{2,100},{-18,
            100},{-18,86}},                                                                color={0,127,255},
        thickness=0.5));
    connect(T_CW_Supply.port_b,Plate_HX.port_a2) annotation(Line(points={{-18,66},
            {-18,62},{16,62}},                                                                                     color={0,127,255},
        thickness=0.5));
    connect(TPreWet.T,staging.TDry) annotation(Line(points={{56,61},{56,68},{62,68},
            {62,188},{-202,188},{-202,164},{-194,164},{-194,170.15},{-189,170.15}},                 color={0,0,127},
        thickness=0,
        pattern=LinePattern.Dash));
    connect(TWaterCold.T,staging.TCW) annotation(Line(points={{-2,61},{-2,68},{2,68},
            {2,84},{54,84},{54,184},{-198,184},{-198,166.35},{-189,166.35}},                          color={0,0,127},
        thickness=0,
        pattern=LinePattern.Dash));
    connect(TCondenserSet.y,staging.TSet) annotation(Line(points={{-133,110},{-126,
            110},{-126,180},{-189,180},{-189,162.55}},                                                    color={0,0,127},
        thickness=0,
        pattern=LinePattern.Dash));
    connect(weather.y[1],staging.TAmb) annotation(Line(points={{-217,208},{-206,208},
            {-206,158.75},{-189,158.75}},                                                                           color={244,125,
            35},
        thickness=0));
    connect(staging.yCT1,Valve_CT1.y) annotation(Line(points={{-167,169.2},{-144,169.2},
            {-144,170},{126,170},{126,101}},                                                                     color={0,0,127},
        thickness=0,
        pattern=LinePattern.Dash));
    connect(staging.yCT2,Valve_CT2.y) annotation(Line(points={{-167,164.45},{110,164.45},
            {110,132},{126,132},{126,124}},                                                                                color={0,0,127},
        thickness=0,
        pattern=LinePattern.Dash));
    connect(staging.yFan1,CT1.y) annotation(Line(points={{-167,157.61},{-150,157.61},
            {-150,170},{102,170},{102,97}},                                                              color={0,0,127},
        thickness=0,
        pattern=LinePattern.Dash));
    connect(staging.yFan2,CT2.y) annotation(Line(points={{-167,155.33},{110,155.33},
            {110,120},{102,120}},                                                                        color={0,0,127},
        thickness=0,
        pattern=LinePattern.Dash));
    connect(staging.yPump,Pump_CW_dpSet.u) annotation(Line(points={{-167,159.7},
            {-134,159.7},{-134,142.5},{-120,142.5}},                                                                              color={0,0,127},
        thickness=0,
        pattern=LinePattern.Dash));
    connect(Pump_CW_dpSet.y,Pump_CW.dp_in) annotation(Line(points={{-97,142.5},
            {-42,142.5},{-42,142},{12,142},{12,112}},                                                                       color={0,0,127},
        thickness=0,
        pattern=LinePattern.Dash));
    connect(staging.yCT1,Hours_WetAssist.u) annotation(Line(points={{-167,169.2},{
            174,169.2},{174,168},{182,168}},                                                       color={0,0,127},
        thickness=0,
        pattern=LinePattern.Dash));
    connect(staging.yCT2,Hours_2CT.u) annotation(Line(points={{-167,164.45},{110,164.45},
            {110,132},{168,132},{168,131},{180,131}},                                                  color={0,0,127},
        thickness=0,
        pattern=LinePattern.Dash));
    der(CHWOverTemperatureHours)=if CHWSupplyAboveSet then 1/3600 else 0;

    // Hour-end reporting: held values for the preceding complete hour.
    der(Hours_DryActive)=if conFan.y>dryFanOperatingThreshold then 1/3600 else 0;
    when sample(3600,3600) then
      hourIndex=pre(hourIndex)+1;
      hourIT=(E_IT-pre(prevIT))/3.6e6;
      hourCooling=(E_Cooling-pre(prevCooling))/3.6e6;
      hourPotable=V_Potable-pre(prevPotable);
      hourCO2=offsite.m_CO2_acc-pre(prevCO2);
      hourTSup=(Int_TFacilitySupply-pre(prevTSup))/3600;
      hourTRet=(Int_TFacilityReturn-pre(prevTRet))/3600;
      hourPUE=(hourIT+hourCooling)/max(1e-9,hourIT);
      hourWUEsite=1000*hourPotable/max(1e-9,hourIT);
      hourWUEsource=1000*(hourPotable+offsite.V_acc-pre(prevUpstream))/max(1e-9,hourIT);
      hourCUE=hourCO2/max(1e-9,hourIT);
      peakCooling=max(pre(peakCooling),hourCooling);
      peakFacility=max(pre(peakFacility),hourIT+hourCooling);
      prevIT=E_IT;
      prevCooling=E_Cooling;
      prevPotable=V_Potable;
      prevUpstream=offsite.V_acc;
      prevCO2=offsite.m_CO2_acc;
      prevTSup=Int_TFacilitySupply;
      prevTRet=Int_TFacilityReturn;
    end when;
    T_facility_sup=TWaterSupply-273.15;
    T_facility_ret=TWaterReturn-273.15;
    DeltaT_facility=dTWaterActual;
    T_facility_sup_set=TWaterSet-273.15;
    T_facility_ret_design=TWaterReturnSet-273.15;
    T_CPU_C=TCPU-273.15;
    T_oil_C=TOil-273.15;
    T_DB_C=TAir-273.15;
    T_WB_C=TAirWetBulb-273.15;
    P_IT_kW=P_IT/1000;
    P_cooling_kW=PCoolingElectrical/1000;
    P_facility_kW=P_Total/1000;
    P_chiller_kW=sum(chiWSE.powChi)/1000;
    P_fans_kW=(dryCooler.PFan+CT1.PFan+CT2.PFan)/1000;
    P_pumps_kW=(Pump_CW.P+pumWater.P+pumOil.P+sum(chiWSE.powPum))/1000;
    Q_dry_kW=QDryCooler/1000;
    Q_wet_kW=Q_CT/1000;
    PUE_YTD=PUE_annual;
    WUE_site_YTD=WUE_site_annual;
    WUE_source_YTD=WUE_source_annual;
    CUE_YTD=CUE_annual;
    E_IT_kWh=E_IT/3.6e6;
    E_cooling_kWh=E_Cooling/3.6e6;
    E_facility_kWh=(E_IT+E_Cooling)/3.6e6;
    E_chiller_kWh=E_Chiller/3.6e6;
    E_fans_kWh=E_Fans/3.6e6;
    E_pumps_kWh=E_Pumps/3.6e6;
    Water_potable_m3=V_Potable;
    Water_makeup_m3=onsite.V_DCW_acc;
    Water_evap_m3=onsite.V_evap_acc;
    Water_blowdown_m3=V_Blowdown;
    Water_drift_m3=V_Drift;
    Water_upstream_m3=offsite.V_acc;
    CO2_tonnes=offsite.m_CO2_acc/1000;
    H_dry_active=Hours_DryActive;
    H_dry_only=Hours_DryOnly;
    H_economizer=Hours_FC;
    H_mechanical=Hours_FMC;
    H_evaporative=Hours_WetAssist.y;
    H_two_CT=Hours_2CT.y;
    H_supply_overtemp=CHWOverTemperatureHours;
    CT_stage=staging.stage;
    Cost_electricity_USD=E_facility_kWh*electricityRate;
    Cost_energy_USD=Cost_electricity_USD;
    Cost_cooling_USD=E_cooling_kWh*electricityRate;
    Cost_water_USD=Water_potable_m3*potableWaterRate;
    Cost_reclaimed_USD=(1-potableMakeupFraction)*Water_makeup_m3*reclaimedWaterRate;
    Cost_sewer_USD=Water_blowdown_m3*sewerRate;
    Cost_water_sewer_USD=Cost_water_USD+Cost_reclaimed_USD+Cost_sewer_USD;
    Cost_total_USD=Cost_electricity_USD+Cost_water_sewer_USD;
    Cost_cooling_total_USD=Cost_cooling_USD+Cost_water_sewer_USD;
    CoC_out=N_CoC_water;
    EF_grid_out=EF_grid;
    WI_grid_out=WI_grid;
    Potable_rate_m3h=3600*potableMakeupFraction*onsite.V_flow_DCW;
    CO2_rate_kgh=3600*offsite.m_flow_CO2;
    Hour_index=hourIndex;
    PUE_hour=hourPUE;
    WUE_site_hour=hourWUEsite;
    WUE_source_hour=hourWUEsource;
    CUE_hour=hourCUE;
    T_sup_hour_avg=hourTSup;
    T_ret_hour_avg=hourTRet;
    IT_hour_kWh=hourIT;
    Cooling_hour_kWh=hourCooling;
    Facility_hour_kWh=hourIT+hourCooling;
    Potable_hour_m3=hourPotable;
    CO2_hour_kg=hourCO2;
    Peak_hourly_cooling_kW=peakCooling;
    Peak_hourly_facility_kW=peakFacility;

    der(E_IT)=P_IT;
    der(E_Cooling)=PCoolingElectrical;
    der(V_Drift)=V_flow_drift;
    der(V_Blowdown)=V_flow_blowdown;
    der(V_Potable)=potableMakeupFraction*onsite.V_flow_DCW;
    der(Int_TFacilitySupply)=TWaterSupply-273.15;
    der(Int_TFacilityReturn)=TWaterReturn-273.15;
    der(Int_TAir)=TAir-273.15;
    der(Int_TAirWetBulb)=TAirWetBulb-273.15;
    der(Hours_FC)=if chwSupplyController.onWSE then 1/3600 else 0;
    der(Hours_FMC)=if chwSupplyController.onChiller then 1/3600 else 0;
    der(Hours_DryOnly)=if staging.stage==0 then 1/3600 else 0;
    der(E_Chiller)=sum(chiWSE.powChi);
    der(E_Fans)=dryCooler.PFan+CT1.PFan+CT2.PFan;
    der(E_Pumps)=Pump_CW.P+pumWater.P+pumOil.P+sum(chiWSE.powPum);
    der(E_DryHeat)=QDryCooler;
    der(E_WetHeat)=Q_CT;

    // All physical and control links explicitly use connect() with diagram lines.
    connect(waterFlowSet.y,waterPumpPI.u_s)
      annotation(Line(points={{-176,8},{-164,8}},color={0,0,127},
        pattern=LinePattern.Dash,
        thickness=0));
    connect(senCondenserFlow.m_flow,waterPumpPI.u_m)
      annotation(Line(points={{-29,-18},{-152,-18},{-152,-4}},        color={0,0,127},
        pattern=LinePattern.Dash,
        thickness=0));
    connect(waterPumpPI.y,pumWater.m_flow_in)
      annotation(Line(points={{-141,8},{-30,8}}, color={0,0,127},
        pattern=LinePattern.Dash,
        thickness=0));
    connect(senWaterFlow.port_b,HX.port_a1)
      annotation(Line(points={{20,-92},{62,-92}},  color={0,127,255}));
    // Explicit split / merge junctions for dry cooler and freeze bypass.
    connect(TWaterHot.port_b,valDryCooler.port_a)
      annotation(Line(points={{142,50},{135,50}},
                                              color={0,127,255}));
    connect(TWaterHot.port_b,valFreezeBypass.port_a)
      annotation(Line(points={{142,50},{142,12},{81,12}},      color={0,127,255}));
    connect(valDryCooler.port_b,dryCooler.port_a)
      annotation(Line(points={{115,50},{100,50}},color={0,127,255}));
    connect(dryCooler.port_b,TPreWet.port_a) annotation(Line(points={{80,50},{66,50}},                    color={0,127,255}));
    connect(waterPressureReference.ports[1],pumWater.port_a)
      annotation(Line(points={{-38,50},{-18,50},{-18,18}},             color={0,127,255},
        thickness=0.5));

    connect(oilFlowSet.y,oilPumpPI.u_s)
      annotation(Line(points={{-180,-158},{-162,-158}},
                                                     color={0,0,127},
        pattern=LinePattern.Dash,
        thickness=0));
    connect(senOilFlow.m_flow,oilPumpPI.u_m)
      annotation(Line(points={{12,-187},{12,-196},{-150,-196},{-150,-170}},
                                                                          color={0,0,127},
        pattern=LinePattern.Dash,
        thickness=0));
    connect(oilPumpPI.y,pumOil.m_flow_in)
      annotation(Line(points={{-139,-158},{-30,-158}},
                                                     color={0,0,127},
        pattern=LinePattern.Dash,
        thickness=0));
    connect(pumOil.port_b,senOilFlow.port_a)
      annotation(Line(points={{-18,-168},{-18,-176},{2,-176}},     color={0,127,255}));
    connect(senOilFlow.port_b,rackOil.ports[1])
      annotation(Line(points={{22,-176},{76,-176},{76,-174},{75,-174},{75,-170}},
                                                                         color={0,127,255}));
    connect(rackOil.ports[2],TOilHot.port_a)
      annotation(Line(points={{73,-170},{73,-176},{162,-176},{162,-104},{144,-104}},
                                                   color={0,127,255}));
    connect(TOilHot.port_b,HX.port_a2)
      annotation(Line(points={{124,-104},{82,-104}},           color={0,127,255}));
    connect(HX.port_b2,TOilCold.port_a)
      annotation(Line(points={{62,-104},{8,-104}},                                    color={0,127,255}));
    connect(TOilCold.port_b,resOil.port_a)
      annotation(Line(points={{-12,-104},{-18,-104},{-18,-116}},
                                                  color={0,127,255}));
    connect(resOil.port_b,pumOil.port_a)
      annotation(Line(points={{-18,-136},{-18,-148}},                                           color={0,127,255}));
    connect(oilPressureReference.ports[1],pumOil.port_a)
      annotation(Line(points={{-40,-146},{-18,-146},{-18,-148}},             color={0,127,255}));

    connect(ITPower.y,ITHeat.Q_flow)
      annotation(Line(points={{-137,-216},{2,-216}},   color={0,0,127},
        pattern=LinePattern.Dash,
        thickness=0));
    connect(ITHeat.port,CPU.port)
      annotation(Line(points={{22,-216},{50,-216},{50,-210}},
                                                     color={191,0,0}));
    connect(CPU.port,CPUtoOil.port_a)
      annotation(Line(points={{50,-210},{50,-216},{70,-216}},
                                                     color={191,0,0}));
    connect(CPUtoOil.port_b,rackOil.heatPort)
      annotation(Line(points={{90,-216},{98,-216},{98,-160},{84,-160}},          color={191,0,0}));

    connect(weather.y[1],dryCooler.TDryBul)
      annotation(Line(points={{-217,208},{106,208},{106,54},{102,54}},
                                                                   color={244,125,
            35},
        thickness=0));
    connect(freezeSet.y,freezeControl.u_s)
      annotation(Line(points={{-176,40},{-163,40}},
                                                  color={0,0,127},
        pattern=LinePattern.Dash,
        thickness=0));
    connect(TPreWet.T,freezeControl.u_m)
      annotation(Line(points={{56,61},{56,80},{-150,80},{-150,60},{-151,60},{-151,
            52}},                                                     color={0,0,127},
        pattern=LinePattern.Dash,
        thickness=0));
    connect(freezeControl.y,valFreezeBypass.y)
      annotation(Line(points={{-140,40},{-116,40},{-116,32},{71,32},{71,24}}, color={0,0,127},
        pattern=LinePattern.Dash,
        thickness=0));
    connect(dryValveOpening.y,valDryCooler.y)
      annotation(Line(points={{-178,70},{125,70},{125,62}},                 color={0,0,127},
        pattern=LinePattern.Dash,
        thickness=0));

    connect(resWater.port_b, TWaterHot.port_a)
      annotation (Line(points={{162,22},{162,50}},       color={0,127,255}));
    connect(TWaterCold.port_b, pumWater.port_a) annotation (Line(points={{-12,50},
            {-18,50},{-18,18}},   color={0,127,255},
        thickness=0.5));
    connect(dryCooler.TLvg, conFan.u_m) annotation (Line(points={{79,44},{-92,44},
            {-92,98}},                   color={0,0,127},
        pattern=LinePattern.Dash,
        thickness=0));
    connect(conFan.y, dryCooler.y)
      annotation (Line(points={{-81,110},{46,110},{46,80},{102,80},{102,58}},
                                                              color={0,0,127},
        pattern=LinePattern.Dash,
        thickness=0));
    connect(TCondenserSet.y,conFan.u_s)
      annotation (Line(points={{-133,110},{-104,110}},               color={0,0,127},
        pattern=LinePattern.Dash,
        thickness=0));
    connect(pumWater.port_b,senCondenserFlow.port_a)
      annotation(Line(points={{-18,-2},{-18,-8}},    color={0,127,255}));
    connect(senCondenserFlow.port_b,chiWSE.port_a1)
      annotation(Line(points={{-18,-28},{-18,-34},{64,-34}},           color={0,127,255}));
    connect(chiWSE.port_b2,TCHWSupply.port_a)
      annotation(Line(points={{64,-46},{-18,-46},{-18,-56}},              color={0,127,255}));
    connect(TCHWSupply.port_b,senWaterFlow.port_a)
      annotation(Line(points={{-18,-76},{-18,-92},{0,-92}},            color={0,127,255}));
    connect(chiWSE.port_b1, resWater.port_a)
      annotation (Line(points={{84,-34},{162,-34},{162,2}}, color={0,127,255},
        thickness=0.5));
    connect(HX.port_b1,TCHWReturn.port_a)
      annotation(Line(points={{82,-92},{162,-92},{162,-82}},          color={0,127,255}));
    // Anchor the closed chilled-water loop (separate from the condenser loop).
    connect(chilledWaterPressureReference.ports[1], TCHWSupply.port_b)
      annotation(Line(points={{-42,-92},{-18,-92},{-18,-76}},
                                                           color={0,127,255}));
    connect(TCHWReturn.port_b,chiWSE.port_a2)
      annotation(Line(points={{162,-62},{162,-46},{84,-46}},        color={0,127,255}));
    // Measured CHW supply + outdoor air + exact CHW setpoint feed explicit controller.
    connect(TSetLea.y,chwSupplyController.TSet)
      annotation(Line(points={{-177,-30},{-86,-30},{-86,-29.8},{-78,-29.8}},
                                                                       color={0,0,127},
        pattern=LinePattern.Dash,
        thickness=0));
    connect(TCHWSupply.T,chwSupplyController.TSup)
      annotation(Line(points={{-29,-66},{-86,-66},{-86,-37.8},{-78,-37.8}},
                                                                     color={0,0,127},
        pattern=LinePattern.Dash,
        thickness=0));
    connect(weather.y[1],chwSupplyController.TAmb)
      annotation(Line(points={{-217,208},{-206,208},{-206,-46},{-164,-46},{-164,-45.8},
            {-78,-45.8}},                                                                  color={244,125,
            35},
        thickness=0));
    connect(chwSupplyController.onChiller,chiWSE.on[1])
      annotation(Line(points={{-54,-30},{-48,-30},{-48,-32},{20,-32},{20,-32.4},{62.4,
            -32.4}},                                                  color={255,0,255},
        thickness=0,
        pattern=LinePattern.Dash));
    connect(chwSupplyController.onWSE,chiWSE.on[2])
      annotation(Line(points={{-54,-34.5},{-20,-34.5},{-20,-36},{18,-36},{18,-32.4},
            {62.4,-32.4}},                                            color={255,0,255},
        thickness=0,
        pattern=LinePattern.Dash));
    connect(TSetLea.y,chiWSE.TSet)
      annotation(Line(points={{-177,-30},{-106,-30},{-106,26},{18,26},{18,-29.2},{
            62.4,-29.2}},                                                 color={0,0,127},
        pattern=LinePattern.Dash,
        thickness=0));
    connect(chwSupplyController.yVal5,chiWSE.yVal5)
      annotation(Line(points={{-54,-40},{-48,-40},{-48,-42},{34,-42},{34,-37},{62.4,
            -37}},                                                                  color={0,0,127},
        thickness=0,
        pattern=LinePattern.Dash));
    connect(chwSupplyController.yVal6,chiWSE.yVal6)
      annotation(Line(points={{-54,-45.8},{-46,-45.8},{-46,-40.2},{62.4,-40.2}},
                                                                        color={0,0,127},
        thickness=0,
        pattern=LinePattern.Dash));
    connect(internalPumpSpeed.y,chiWSE.yPum[1])
      annotation(Line(points={{-177,-66},{-42,-66},{-42,-44.4},{62.4,-44.4}},
                                                                    color={0,0,127},
        thickness=0,
        pattern=LinePattern.Dash));
    connect(valFreezeBypass.port_b, TWaterCold.port_a) annotation (Line(
        points={{61,12},{14,12},{14,50},{8,50}},
        color={0,127,255},
        thickness=0.5));
    connect(weather.y[2], CT2.TWetBul) annotation (Line(
        points={{-217,208},{106,208},{106,116},{102,116}},
        color={244,125,35},
        thickness=0));
    connect(weather.y[2], CT1.TWetBul) annotation (Line(
        points={{-217,208},{106,208},{106,93},{102,93}},
        color={244,125,35},
        thickness=0));
    annotation(
      Diagram(coordinateSystem(preserveAspectRatio=false,extent={{-240,-240},{280,220}})),
      Icon(coordinateSystem(extent={{-240,-240},{280,220}}),
           graphics={
         Text(extent={{-102,108},{98,134}},textString="%name",textColor={0,0,255})}),
      experiment(
        StopTime=31536000,
        Interval=3600,
        Tolerance=0.0001,
        __Dymola_Algorithm="Dassl"),
      Documentation(info="<html><p>Integrated WSE/chiller with dry cooler and separate two-cell cooling-tower loop isolated by plate HX. Primary flow passes through the plate HX after dry cooler/bypass mixing; secondary flow is staged 0/1/2. Wet bulb is read from the embedded hourly IAD WB data; tower sizing and water use are preliminary. Water and oil pumps use measured-flow PI control. No TES; integrated WSE + one aggregated chiller using simple FC/FMC hysteresis. IAD climate 8760 hourly DB and WB data embedded in Kelvin; source spreadsheet DB and WB treated as Fahrenheit. Embedded 8760-hour IT load with 15 MW annual average; facility water design delta T defaults to 22 degF (12.222 K), with 30 or 40 degC supply and 42.222 or 52.222 degC nominal return. Competition metrics are public output Real variables for MAT/Python export; no reporting graphics are added to the Diagram. Hourly outputs update at hour end from cumulative differences; hourIndex=0 indicates no completed hour. Utility costs use Northern Virginia reference assumptions: effective electricity 0.0949 USD/kWh, potable water 4.42 USD/1000 US gal, reclaimed water 2.07 USD/1000 US gal, sewer 6.59 USD/1000 US gal. Sewer is charged on blowdown assuming approved discharge metering or credit. Non-potable makeup is assumed reclaimed. Rates are flat screening assumptions, not verified site or competition tariffs; separate demand charges, tiered billing and fixed fees are excluded. Hourly peak demand is distinct from instantaneous recorded peak. Dry-active hours use the fan command threshold. Hourly electricity, water, carbon and temperatures are obtained from cumulative differences. The installed design IT capacity is 20 MW; equipment ratings retain the original preliminary sizing and require separate peak validation. Water pump flow reference tracks IT load divided by cpWater times delta T, and dry cooler fan tracks a separate condenser-side temperature setpoint. Supervisory two-mode FC/FMC switching uses measured chilled-water supply temperature and outdoor temperature, with event-driven CHWSupplySupervisorEvent and 1800 s minimum mode dwell. Actual temperature difference remains dependent on heat exchanger dynamics and equipment capacity. Chiller capacity factor 1.25 and COP 5.0 curve are unvalidated placeholders, not manufacturer-certified or validated for 30/40 C facility-water supply. Model is not numerically certified against Dymola or ASHRAE benchmark.</p></html>"));
  end DryWetMea;
end Reference;
