within PSUDC;
package BaselineComponents
  extends Modelica.Icons.Package;
  model PumpBank
    replaceable package Medium=Buildings.Media.Water;
    parameter Integer n(min=1)=7;
    Modelica.Blocks.Interfaces.RealInput cmd[2*n+1] annotation(Placement(transformation(extent={{-120,51},
              {-100,71}}),                                                                                              iconTransformation(extent={{-120,51},
              {-100,71}})));
    parameter Real mUnit=1710*0.0000630901964*997, head=55*2989, eta=0.85*0.94;
    parameter Real T_start=286.4833333;
    parameter Boolean haveAux=false;
    parameter Real mAux=4000*0.0000630901964*997, headAux=55*2989, etaAux=0.85*0.94;
    Modelica.Fluid.Interfaces.FluidPort_a port_a(redeclare package Medium=Medium) annotation(Placement(transformation(extent={{-110,-10},{-90,10}}),iconTransformation(extent={{-110,-10},{-90,10}})));
    Modelica.Fluid.Interfaces.FluidPort_b port_b(redeclare package Medium=Medium) annotation(Placement(transformation(extent={{90,-10},{110,10}}),iconTransformation(extent={{90,-10},{110,10}})));
    Modelica.Blocks.Interfaces.RealOutput P annotation(Placement(transformation(extent={{106,79},
              {126,99}},                                                                                   rotation=0),iconTransformation(extent={{106,79},
              {126,99}},                                                                                                                                             rotation=0)));
    Buildings.Fluid.MixingVolumes.MixingVolume suction(redeclare package Medium=Medium,nPorts=n+1+(if haveAux then 1 else 0),m_flow_nominal=n*mUnit,V=1,T_start=T_start,energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) annotation(Placement(transformation(extent={{-78,20},
              {-58,40}})));
    Buildings.Fluid.MixingVolumes.MixingVolume discharge(redeclare package Medium=Medium,nPorts=n+1+(if haveAux then 1 else 0),m_flow_nominal=n*mUnit,V=1,T_start=T_start,energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) annotation(Placement(transformation(extent={{60,20},
              {80,40}})));
    Buildings.Fluid.Movers.SpeedControlled_y pum[n](redeclare each package Medium=Medium,each per(pressure(V_flow={0,mUnit/997,1.5*mUnit/997},dp={1.3*head,head,0}),etaHydMet=Buildings.Fluid.Movers.BaseClasses.Types.HydraulicEfficiencyMethod.Efficiency_VolumeFlowRate,powerOrEfficiencyIsHydraulic=false,efficiency(V_flow={0,mUnit/997,1.5*mUnit/997},eta={0.20,eta,0.25})),each addPowerToMedium=false) annotation(Placement(transformation(extent={{-39,-10},
              {-19,10}})));
    Buildings.Fluid.Actuators.Valves.TwoWayLinear iso[n](redeclare each package Medium=Medium,each m_flow_nominal=mUnit,each dpValve_nominal=10000,each strokeTime=15,each y_start=0,each l=0.0001) annotation(Placement(transformation(extent={{19,-10},
              {39,10}})));
    Buildings.Fluid.Movers.SpeedControlled_y aux(redeclare package Medium=Medium,per(pressure(V_flow={0,mAux/997,1.5*mAux/997},dp={1.3*headAux,headAux,0}),etaHydMet=Buildings.Fluid.Movers.BaseClasses.Types.HydraulicEfficiencyMethod.Efficiency_VolumeFlowRate,powerOrEfficiencyIsHydraulic=false,efficiency(V_flow={0,mAux/997,1.5*mAux/997},eta={0.20,etaAux,0.25})),addPowerToMedium=false) if haveAux annotation(Placement(transformation(extent={{-40,-60},
              {-21,-41}})));
    Buildings.Fluid.Actuators.Valves.TwoWayLinear auxIso(redeclare package Medium=Medium,m_flow_nominal=mAux,dpValve_nominal=10000,strokeTime=15,y_start=0,l=0.0001) if haveAux annotation(Placement(transformation(extent={{20,-60},
              {39,-41}})));
    Modelica.Blocks.Math.MultiSum powerSum(nu=n+(if haveAux then 1 else 0)) annotation(Placement(transformation(extent={{61,79},
              {81,99}})));
  equation
    connect(port_a,suction.ports[1]) annotation(Line(points={{-100,0},{-70,0},
            {-70,20},{-68,20}},                                                                    color={0,127,255}));
    connect(suction.ports[2:n+1],pum.port_a) annotation(Line(points={{-68,20},
            {-66,20},{-66,0},{-39,0}},                                                                    color={0,127,255}));
    connect(pum.port_b,iso.port_a) annotation(Line(points={{-19,0},{19,0}},color={0,127,255}));
    connect(iso.port_b,discharge.ports[2:n+1]) annotation(Line(points={{39,0},{
            68,0},{68,20},{70,20}},                                                                     color={0,127,255}));
    connect(discharge.ports[1],port_b) annotation(Line(points={{70,20},{72,20},
            {72,0},{100,0}},                                                                     color={0,127,255}));
    connect(cmd[1:n],pum.y) annotation(Line(points={{-110,61},{-26,61},{-26,12},
            {-29,12}},                                                            color={0,0,127}));
    connect(cmd[n+1:2*n],iso.y) annotation(Line(points={{-110,61},{-96,61},{-96,
            64},{29,64},{29,12}},                                                   color={0,0,127}));
    connect(pum.P,powerSum.u[1:n]) annotation(Line(points={{-18,9},{-8,9},{-8,
            89},{61,89}},                                                                  color={0,0,127}));
    connect(powerSum.y,P) annotation(Line(points={{82.7,89},{116,89}},
                                                                    color={0,0,127}));
    if haveAux then
    connect(suction.ports[n+2],aux.port_a) annotation(Line(points={{-68,20},{-68,
              -50.5},{-40,-50.5}},                                                                color={0,127,255}));
    connect(aux.port_b,auxIso.port_a) annotation(Line(points={{-21,-50.5},{20,
              -50.5}},                                                            color={0,127,255}));
    connect(auxIso.port_b,discharge.ports[n+2]) annotation(Line(points={{39,-50.5},
              {52,-50.5},{52,-50},{70,-50},{70,20}},                                                color={0,127,255}));
    connect(cmd[2*n+1],aux.y) annotation(Line(points={{-110,61},{-96,61},{-96,
              14},{-46,14},{-46,-34},{-26,-34},{-26,-39.1},{-30.5,-39.1}},                                color={0,0,127}));
    connect(cmd[2*n+1],auxIso.y) annotation(Line(points={{-110,61},{-96,61},{-96,
              14},{-46,14},{-46,-34},{29.5,-34},{29.5,-39.1}},                                         color={0,0,127}));
    connect(aux.P,powerSum.u[n+1]) annotation(Line(points={{-20.05,-41.95},{-8,
              -41.95},{-8,6},{10,6},{10,88},{56,88},{56,89},{61,89}},                          color={0,0,127}));
    end if;
    annotation(Icon(coordinateSystem(preserveAspectRatio=false,extent={{-100,-100},{100,100}}),
          graphics={
          Rectangle(
            extent={{-60,60},{60,40}},
            lineColor={0,0,0},
            fillColor={0,127,255},
            fillPattern=FillPattern.HorizontalCylinder),
          Rectangle(
            extent={{-60,-40},{60,-60}},
            lineColor={0,0,0},
            fillColor={0,127,255},
            fillPattern=FillPattern.HorizontalCylinder),
          Rectangle(
            extent={{-100,10},{-64,-10}},
            lineColor={0,0,0},
            fillColor={0,127,255},
            fillPattern=FillPattern.HorizontalCylinder),
          Ellipse(
            extent={{-30,80},{32,20}},
            lineColor={0,0,0},
            fillPattern=FillPattern.Sphere,
            fillColor={0,100,199}),
          Polygon(
            points={{0,80},{0,20},{32,52},{0,80}},
            lineColor={0,0,0},
            pattern=LinePattern.None,
            fillPattern=FillPattern.HorizontalCylinder,
            fillColor={255,255,255}),
          Ellipse(
            extent={{4,58},{20,42}},
            lineColor={0,0,0},
            fillPattern=FillPattern.Sphere,
            visible=energyDynamics <> Modelica.Fluid.Types.Dynamics.SteadyState,
            fillColor={0,100,199}),
          Ellipse(
            extent={{-30,-20},{32,-80}},
            lineColor={0,0,0},
            fillPattern=FillPattern.Sphere,
            fillColor={0,100,199}),
          Polygon(
            points={{0,-20},{0,-80},{32,-48},{0,-20}},
            lineColor={0,0,0},
            pattern=LinePattern.None,
            fillPattern=FillPattern.HorizontalCylinder,
            fillColor={255,255,255}),
          Ellipse(
            extent={{4,-42},{20,-58}},
            lineColor={0,0,0},
            fillPattern=FillPattern.Sphere,
            visible=energyDynamics <> Modelica.Fluid.Types.Dynamics.SteadyState,
            fillColor={0,100,199}),
          Rectangle(
            extent={{64,10},{100,-10}},
            lineColor={0,0,0},
            fillColor={0,127,255},
            fillPattern=FillPattern.HorizontalCylinder),
          Rectangle(
            extent={{-60,10},{60,-10}},
            lineColor={0,0,0},
            fillColor={0,127,255},
            fillPattern=FillPattern.HorizontalCylinder,
            origin={60,0},
            rotation=90),
          Rectangle(
            extent={{-60,10},{60,-10}},
            lineColor={0,0,0},
            fillColor={0,127,255},
            fillPattern=FillPattern.HorizontalCylinder,
            origin={-60,0},
            rotation=90),
          Text(
            extent={{-149,140},{151,100}},
            textColor={0,0,255},
            textString="%name")}),                                                                                                                                                                                                        Diagram(coordinateSystem(preserveAspectRatio=false,extent={{-100,-100},{100,100}})));
  end PumpBank;

  model DataCenter "Equivalent water-cooled IT load, input in W"
    replaceable package Medium=Buildings.Media.Water;
    parameter Modelica.Units.SI.MassFlowRate m_flow_nominal;
    parameter Modelica.Units.SI.PressureDifference dp_nominal;
    parameter Modelica.Units.SI.Power Q_flow_nominal=20e6;
    parameter Modelica.Units.SI.Temperature T_start;
    parameter Modelica.Units.SI.Time tau=30;
    parameter Modelica.Fluid.Types.Dynamics energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial;
    Modelica.Fluid.Interfaces.FluidPort_a port_a(redeclare package Medium=Medium) annotation(Placement(transformation(extent={{-110,-10},{-90,10}}),iconTransformation(extent={{-110,-10},{-90,10}})));
    Modelica.Fluid.Interfaces.FluidPort_b port_b(redeclare package Medium=Medium) annotation(Placement(transformation(extent={{90,-10},{110,10}}),iconTransformation(extent={{90,-10},{110,10}})));
    Modelica.Blocks.Interfaces.RealInput P_IT(unit="W") annotation(Placement(transformation(extent={{-110,50},{-90,70}}),iconTransformation(extent={{-140,40},{-100,80}})));
    Modelica.Blocks.Math.Gain fraction(k=1/Q_flow_nominal) annotation(Placement(transformation(extent={{-58,50},{-38,70}})));
    Buildings.Fluid.HeatExchangers.HeaterCooler_u heater(redeclare package Medium=Medium,m_flow_nominal=m_flow_nominal,dp_nominal=dp_nominal,Q_flow_nominal=Q_flow_nominal,energyDynamics=energyDynamics,T_start=T_start,tau=tau) annotation(Placement(transformation(extent={{-4,-20},{36,20}})));
    output Modelica.Units.SI.Power Q_flow=heater.Q_flow;
  equation
    connect(P_IT,fraction.u) annotation(Line(points={{-100,60},{-60,60}},color={0,0,127}));
    connect(fraction.y,heater.u) annotation(Line(points={{-37,60},{-20,60},{-20,12},{-8,12}},color={0,0,127}));
    connect(port_a,heater.port_a) annotation(Line(points={{-100,0},{-4,0}},color={0,127,255}));
    connect(heater.port_b,port_b) annotation(Line(points={{36,0},{100,0}},color={0,127,255}));
    annotation(Icon(coordinateSystem(extent={{-100,-100},{100,100}}),graphics={
      Rectangle(extent={{-80,80},{80,-80}},
                                         lineColor={0,0,0},    fillColor={170,213,
                255},                                                                fillPattern
              = FillPattern.Solid),
      Rectangle(extent={{-62,64},{62,40}},lineColor={25,76,111},fillColor={25,76,111},fillPattern=FillPattern.Solid),
      Rectangle(extent={{-62,30},{62,6}},lineColor={25,76,111},fillColor={25,76,111},fillPattern=FillPattern.Solid),
      Ellipse(extent={{38,58},{50,46}},fillColor={95,228,182},fillPattern=FillPattern.Solid,lineColor={95,228,182}),
      Ellipse(extent={{38,24},{50,12}},fillColor={95,228,182},fillPattern=FillPattern.Solid,lineColor={95,228,182}),
      Rectangle(extent={{-62,-8},{62,-32}},
                                          lineColor={25,76,111},fillColor={25,76,111},fillPattern=FillPattern.Solid),
      Ellipse(extent={{38,-14},{50,-26}},
                                       fillColor={95,228,182},fillPattern=FillPattern.Solid,lineColor={95,228,182}),
          Text(
            extent={{-157,138},{143,98}},
            textColor={0,0,255},
            textString="%name")}),
      Diagram(coordinateSystem(extent={{-100,-100},{100,100}})),Documentation(info="<html><p>IT electrical input is treated as heat delivered to the water. In the facility cases this includes the equivalent CDU thermal boundary. No separate TCS is simulated.</p></html>"));
  end DataCenter;

  model TemperedPrimaryPlant "Local condenser return injection on the chiller side of the CW split"
    extends Buildings.Applications.DataCenters.ChillerCooled.Equipment.IntegratedPrimaryPlantSide;
    parameter Boolean allowRecycle=true;
    parameter Boolean regularizeRecycle=true "Use filtered flow feedback and a finite recycle heat volume";
    parameter Real recycleFlowTau(unit="s",min=1)=10;
    parameter Real recycleHeatTau(unit="s",min=0.1)=2;
    parameter Real mixTarget(unit="K")=297.65;
    parameter Real basePower(unit="W")=767000;
    Modelica.Blocks.Interfaces.RealInput deltaPower(unit="W")
      annotation(Placement(transformation(extent={{90,88},{110,108}},rotation=0)));
    Buildings.Fluid.Movers.FlowControlled_m_flow recyclePump(
      redeclare package Medium=Medium1,m_flow_nominal=numChi*m1_flow_chi_nominal,
      dp_nominal=150000,dpMax=450000,nominalValuesDefineDefaultPressureCurve=true,
      use_riseTime=false,addPowerToMedium=false,energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState)
      annotation(Placement(transformation(extent={{50,116},{30,136}})));
    Buildings.Fluid.HeatExchangers.HeaterCooler_u recHeat(
      redeclare package Medium=Medium1,m_flow_nominal=numChi*m1_flow_chi_nominal,
      Q_flow_nominal=numChi*basePower,dp_nominal=0,
      energyDynamics=if regularizeRecycle then Modelica.Fluid.Types.Dynamics.FixedInitial
        else Modelica.Fluid.Types.Dynamics.SteadyState,
      tau=recycleHeatTau,T_start=T1_start)
      annotation(Placement(transformation(extent={{-18,116},{-38,136}})));
    output Real mixedK(unit="K")=Medium1.temperature(Medium1.setState_phX(chiPar.port_a1.p,
      inStream(chiPar.port_a1.h_outflow),inStream(chiPar.port_a1.Xi_outflow)));
    output Real sourceK(unit="K")=Medium1.temperature(Medium1.setState_phX(port_a1.p,
      inStream(port_a1.h_outflow),inStream(port_a1.Xi_outflow)));
    output Real flowChi(unit="kg/s")=chiPar.port_a1.m_flow;
    output Real recycleRatio(start=0,fixed=true);
    output Real filteredChiFlow(unit="kg/s",start=0,fixed=true);
    output Real recycleFlow(unit="kg/s")=if allowRecycle and active then
      (if regularizeRecycle then noEvent(min(recycleRatio*max(0,filteredChiFlow),
       0.96*max(0,flowChi))) else recycleRatio*noEvent(max(0,flowChi))) else 0;
    output Real freshFlow(unit="kg/s")=flowChi-recycleFlow;
    output Real recycleLimited(unit="1")=if regularizeRecycle and active and allowRecycle then
      noEvent(if recycleRatio*max(0,filteredChiFlow)>0.96*max(0,flowChi) then 1.0 else 0.0)
      else 0.0 "Diagnostic indicator, 1 when the flow cap is active";
    output Real recycleHead_kPa=(recyclePump.port_b.p-recyclePump.port_a.p)/1000;
    output Real returnedPower(unit="W")=deltaPower*recycleFlow/noEvent(max(0.1,flowChi));
    Boolean active=sum({if on[i] then 1 else 0 for i in 1:numChi})>0;
    Real desired;
    Modelica.Blocks.Sources.RealExpression command(y=recycleFlow)
      annotation(Placement(transformation(extent={{86,146},{66,166}})));
    Modelica.Blocks.Sources.RealExpression heatCommand(y=returnedPower/(numChi*basePower))
      annotation(Placement(transformation(extent={{12,144},{-8,164}})));
  equation
    // The main feedback uses a filtered measurement, with an instantaneous
    // upper guard to prevent excessive recycle when a chiller shuts down.
    // The guard is inactive at steady state if recycleRatio is below 0.96.
    der(filteredChiFlow)=(noEvent(max(0,flowChi))-filteredChiFlow)/recycleFlowTau;
    desired=if allowRecycle and active then noEvent(min(0.96,max(0,recycleRatio+
      0.08*(mixTarget-mixedK)))) else 0;
    der(recycleRatio)=(desired-recycleRatio)/4;
    connect(chiPar.port_b1,recyclePump.port_a) annotation(Line(points={{60,60},{92,60},{92,126},{50,126}},color={0,145,133}));
    connect(recyclePump.port_b,recHeat.port_a) annotation(Line(points={{30,126},{-18,126}},color={0,145,133}));
    connect(recHeat.port_b,chiPar.port_a1) annotation(Line(points={{-38,126},{-94,126},{-94,60},{-60,60}},color={0,145,133}));
    connect(command.y,recyclePump.m_flow_in) annotation(Line(points={{65,156},{40,156},{40,138}},color={0,0,127}));
    connect(heatCommand.y,recHeat.u) annotation(Line(points={{-9,154},{-12,154},{-12,132},{-16,132}},color={0,0,127}));
    annotation(Diagram(coordinateSystem(extent={{-120,-120},{120,180}})));
  end TemperedPrimaryPlant;

  model IntegratedCHWBank "MBL primary plant with external pumps and metered power correction"
    import SI=Modelica.Units.SI;
    replaceable package Medium=Buildings.Media.Water;
    parameter Integer n(min=1)=5;
    parameter Data.BaselineChillerData chiData;
    parameter Boolean normalizeExcelPower=true;
    parameter SI.Temperature TCHWSet=279.8166667, TCWSet=302.5944444;
    parameter SI.MassFlowRate mCW=650, mCHW=550;
    parameter Real epsWSE=0.83;
    Modelica.Fluid.Interfaces.FluidPort_a con_a(redeclare package Medium=Medium)
      annotation(Placement(transformation(extent={{-110,50},{-90,70}}),iconTransformation(extent={{90,-70},{110,-50}})));
    Modelica.Fluid.Interfaces.FluidPort_b con_b(redeclare package Medium=Medium)
      annotation(Placement(transformation(extent={{90,50},{110,70}}),iconTransformation(extent={{-110,-70},{-90,-50}})));
    Modelica.Fluid.Interfaces.FluidPort_a eva_a(redeclare package Medium=Medium)
      annotation(Placement(transformation(extent={{90,-50},{110,-30}}),iconTransformation(extent={{-110,45},{-90,65}})));
    Modelica.Fluid.Interfaces.FluidPort_b eva_b(redeclare package Medium=Medium)
      annotation(Placement(transformation(extent={{-110,-50},{-90,-30}}),iconTransformation(extent={{90,45},{110,65}})));
    Modelica.Blocks.Interfaces.BooleanInput cmd[2*n+1] "Requests, trips and WSE"
      annotation(Placement(transformation(extent={{-120,4},{-100,24}}),iconTransformation(extent={{-120,6},{-100,26}})));
    parameter Boolean allowRecycle=true;
    parameter Boolean regularizeRecycle=true;
    parameter SI.Temperature mixTarget=297.65;
    Modelica.Blocks.Sources.RealExpression deltaW(y=P-sum(plant.powChi))
      annotation(Placement(transformation(extent={{-18,68},{2,88}})));
    TemperedPrimaryPlant plant(allowRecycle=allowRecycle,regularizeRecycle=regularizeRecycle,mixTarget=mixTarget,basePower=Data.baselineReferencePower,
      redeclare package Medium1=Medium,redeclare package Medium2=Medium,
      numChi=n,perChi=fill(chiData,n),
      m1_flow_chi_nominal=chiData.mCon_flow_nominal,m2_flow_chi_nominal=chiData.mEva_flow_nominal,
      m1_flow_wse_nominal=mCW,m2_flow_wse_nominal=mCHW,
      dp1_chi_nominal=110000,dp2_chi_nominal=150000,
      dp1_wse_nominal=100000,dp2_wse_nominal=30000,
      dpValve_nominal={10000,10000,10000,8000,6000,6500},
      use_controller=true,controllerType=Modelica.Blocks.Types.SimpleController.PI,
      k=0.35,Ti=60,eta=epsWSE,use_strokeTime=true,strokeTime=15,
      T1_start=TCWSet,T2_start=TCHWSet+6.67,
      energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial)
      annotation(Placement(transformation(extent={{-32,-22},{32,42}})));
    Buildings.Fluid.HeatExchangers.HeaterCooler_u balance(
      redeclare package Medium=Medium,m_flow_nominal=n*chiData.mCon_flow_nominal+mCW,
      Q_flow_nominal=n*Data.baselineReferencePower,dp_nominal=0,
      energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState)
      annotation(Placement(transformation(extent={{50,50},{70,70}})));
    Modelica.Blocks.Sources.RealExpression correction(y=(P-sum(plant.powChi)-plant.returnedPower)/(n*Data.baselineReferencePower))
      annotation(Placement(transformation(extent={{14,80},{34,100}})));
    Modelica.Blocks.Sources.BooleanExpression enable[n+1](y=cat(1,running,{cmd[2*n+1]}))
      annotation(Placement(transformation(extent={{-80,4},{-60,24}})));
    Modelica.Blocks.Sources.RealExpression v5(y=if cmd[2*n+1] then 0 else 1)
      annotation(Placement(transformation(extent={{-80,-66},{-60,-46}})));
    Modelica.Blocks.Sources.RealExpression v6(y=if nRun==0 then 1 else 0)
      annotation(Placement(transformation(extent={{-80,-94},{-60,-74}})));
    Modelica.Blocks.Sources.Constant setpoint(k=TCHWSet)
      annotation(Placement(transformation(extent={{-80,70},{-60,90}})));
    final parameter Real a[5]=Data.baselineOriginalKWton;
    final parameter Real tons=-chiData.QEva_flow_nominal/3516.85284;
    final parameter Real scaleP=if normalizeExcelPower then Data.baselineReferencePower/(1000*tons*sum(a)) else 1;
    output Boolean running[n], fault[n](each start=false,each fixed=true);
    output Integer nRun=sum({if running[i] then 1 else 0 for i in 1:n});
    output Real enteringCW_C=(if nRun>0 then plant.mixedK else plant.sourceK)-273.15;
    output Real capacityFactor=chiData.capFunT[1]+chiData.capFunT[4]*enteringCW_C;
    output Real powerFactor[n],PLR[n],x[n],refC[n];
    output SI.Power rawW[n],machineW[n],P=sum(machineW);
    output SI.HeatFlowRate Q=sum({max(0,-plant.chiPar.chi[i].QEva_flow) for i in 1:n});
    output SI.MassFlowRate mWSE=plant.wse.port_a2.m_flow,mCWBranch=plant.wse.port_a1.m_flow;
    output SI.HeatFlowRate freeHeat=plant.wse.heaExc.hex.Q1_flow "Heat received by CW in the WSE core";
    Boolean flowOverdue[n](each start=false,each fixed=true);
    Modelica.Blocks.Logical.Timer lowFlow[n] annotation(Placement(transformation(extent={{58,-84},{78,-64}})));
  equation
    for i in 1:n loop
      running[i]=cmd[i] and not cmd[n+i] and not fault[i];
      lowFlow[i].u=running[i] and (plant.chiPar.chi[i].port_a1.m_flow<0.25*chiData.mCon_flow_nominal or
        plant.chiPar.chi[i].port_a2.m_flow<0.25*chiData.mEva_flow_nominal);
      // Threshold crossing triggers event iteration. Latch before closing the valves resets the timer.
      flowOverdue[i]=lowFlow[i].y>=30;
      fault[i]=pre(fault[i]) or pre(flowOverdue[i]);
      PLR[i]=noEvent(max(0,-plant.chiPar.chi[i].QEva_flow/(-chiData.QEva_flow_nominal)));
      x[i]=noEvent(min(1,max(0.1,PLR[i])));
      refC[i]=(65-32+40*noEvent(max(0,x[i]-0.5)))*5/9;
      powerFactor[i]=(chiData.EIRFunT[1]+chiData.EIRFunT[4]*enteringCW_C)/(chiData.EIRFunT[1]+chiData.EIRFunT[4]*refC[i]);
      rawW[i]=1000*tons*scaleP*PLR[i]*(a[1]+x[i]*(a[2]+x[i]*(a[3]+x[i]*(a[4]+x[i]*a[5]))));
      machineW[i]=rawW[i]*powerFactor[i];
    end for;
    connect(con_a,plant.port_a1) annotation(Line(points={{-100,60},{-42,60},{-42,29.2},{-32,29.2}},color={0,145,133}));
    connect(plant.port_b1,balance.port_a) annotation(Line(points={{32,29.2},{42,29.2},{42,60},{50,60}},color={0,145,133}));
    connect(balance.port_b,con_b) annotation(Line(points={{70,60},{100,60}},color={0,145,133}));
    connect(correction.y,balance.u) annotation(Line(points={{35,90},{44,90},{44,66},{48,66}},color={0,0,127}));
    connect(eva_a,plant.port_a2) annotation(Line(points={{100,-40},{44,-40},{44,-9.2},{32,-9.2}},color={0,127,255}));
    connect(plant.port_b2,eva_b) annotation(Line(points={{-32,-9.2},{-46,-9.2},{-46,-40},{-100,-40}},color={0,127,255}));
    connect(deltaW.y,plant.deltaPower) annotation(Line(points={{3,78},{32,78},{32,41.36}},color={0,0,127}));
    connect(enable.y,plant.on) annotation(Line(points={{-59,14},{-48,14},{-48,
            34.32},{-37.12,34.32}},                                       color={255,0,255}));
    connect(setpoint.y,plant.TSet) annotation(Line(points={{-59,80},{-50,80},{
            -50,44.56},{-37.12,44.56}},                                                         color={0,0,127}));
    connect(v5.y,plant.yVal5) annotation(Line(points={{-59,-56},{-37.12,-56},{
            -37.12,19.6}},                                                           color={0,0,127}));
    connect(v6.y,plant.yVal6) annotation(Line(points={{-59,-84},{-37.12,-84},{
            -37.12,9.36}},                                                         color={0,0,127}));
    annotation (Icon(graphics={
            Rectangle(
            extent={{-80,80},{80,-80}},
            lineColor={255,255,255},
            fillColor={95,95,95},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{24,2},{64,0}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{-72,2},{-24,-2}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Backward,
            radius=45),
          Rectangle(
            extent={{-66,14},{-62,2}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Polygon(
            points={{-70,14},{-58,14},{-64,20},{-70,14}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Polygon(
            points={{-70,26},{-58,26},{-64,20},{-70,26}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{-66,38},{-62,26}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Polygon(
            points={{-58,40},{-58,40}},
            lineColor={0,0,0},
            fillColor={0,0,0},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{-36,26},{-32,22}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.CrossDiag),
          Rectangle(
            extent={{-36,38},{-32,2}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Polygon(
            points={{-40,14},{-28,14},{-34,26},{-40,14}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.CrossDiag),
          Rectangle(
            extent={{-72,42},{-24,38}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Forward,
            radius=45),
          Rectangle(
            extent={{-36,26},{-32,22}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.CrossDiag),
          Rectangle(
            extent={{8,20},{14,6}},
            lineColor={0,0,0},
            fillColor={255,0,0},
            fillPattern=FillPattern.VerticalCylinder),
          Rectangle(
            extent={{24,40},{64,38}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{30,42},{32,36}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{32,42},{34,36}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{34,44},{38,-4}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{38,44},{42,-4}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{42,44},{46,-4}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{46,44},{50,-4}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{50,44},{54,-4}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{54,42},{56,36}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{56,42},{58,36}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{56,4},{58,-2}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{32,4},{34,-2}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{30,4},{32,-2}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{54,4},{56,-2}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Text(
            extent={{6,16},{16,8}},
            textColor={0,0,0},
            textStyle={TextStyle.Bold},
            textString="T"),
          Line(points={{-90,60},{-76,60},{-76,40},{-72,40}}, color={28,108,200}),
          Line(points={{-76,60},{20,60},{20,40}}, color={28,108,200}),
          Line(points={{20,40},{24,40}}, color={28,108,200}),
          Line(points={{64,40},{76,40},{76,60},{90,60}}, color={28,108,200}),
          Line(points={{-24,40},{6,40},{6,54},{76,54}}, color={28,108,200}),
          Line(points={{24,0},{12,0},{12,6}}, color={28,108,200}),
          Line(points={{12,20}}, color={28,108,200}),
          Rectangle(
            extent={{32,42},{34,36}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{30,42},{32,36}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{30,4},{32,-2}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{54,42},{56,36}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{56,42},{58,36}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Polygon(
            points={{-7,-6},{9,-6},{0,3},{-7,-6}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid,
            origin={-42,-45},
            rotation=90),
          Polygon(
            points={{-6,-7},{-6,9},{3,0},{-6,-7}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid,
            origin={-46,-45}),
          Polygon(
            points={{-7,-6},{9,-6},{0,3},{-7,-6}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid,
            origin={46,-45},
            rotation=90),
          Polygon(
            points={{-6,-7},{-6,9},{3,0},{-6,-7}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid,
            origin={42,-45}),
          Line(points={{90,-60},{78,-60},{78,-44},{52,-44}}, color={0,128,255}),
          Line(points={{36,-44},{12,-44}},color={0,128,255}),
          Line(points={{-18,-44},{-36,-44}}, color={0,128,255}),
          Line(points={{-94,-60},{-78,-60},{-78,-44},{-52,-44}}, color={0,128,255}),
          Line(points={{78,-44},{78,0},{64,0}}, color={0,128,255}),
          Line(points={{24,0},{14,0},{12,0},{12,-44}}, color={0,128,255}),
          Line(points={{12,6},{12,0}}, color={0,128,255}),
          Line(points={{-70,0}}, color={0,0,0}),
          Line(points={{-72,0},{-78,0},{-78,-54}}, color={0,128,255}),
          Line(points={{-24,0},{-18,0},{-18,-44}}, color={0,128,255}),
                            Line(points={{12,-44},{-18,-44}}, color={0,128,255}),
        Text(
            extent={{-153,155},{147,115}},
            textColor={0,0,255},
            textString="%name")}));
  end IntegratedCHWBank;

  model ChillerBank
    replaceable package Medium=Buildings.Media.Water;
    parameter Integer n(min=1)=5;
    Modelica.Blocks.Interfaces.BooleanInput cmd[2*n] annotation(Placement(transformation(extent={{-330,190},{-310,210}}),iconTransformation(extent={{-120,6},
              {-100,26}})));
    parameter Boolean normalizeExcelPower=true "True anchors full load to 767 kW. False uses the raw kW per ton curve";
    parameter Data.BaselineChillerData chiData;
    parameter Real TCHWSet=279.8166667, TCWSet=302.5944444;
    Modelica.Fluid.Interfaces.FluidPort_a eva_a(redeclare package Medium=Medium) annotation(Placement(transformation(extent={{310,-70},
              {330,-50}}),                                                                                                                         iconTransformation(extent={{-110,45},{-90,65}})));
    Modelica.Fluid.Interfaces.FluidPort_b eva_b(redeclare package Medium=Medium) annotation(Placement(transformation(extent={{-330,
              -70},{-310,-50}}),                                                                                                                 iconTransformation(extent={{90,45},{110,65}})));
    Modelica.Fluid.Interfaces.FluidPort_a con_a(redeclare package Medium=Medium) annotation(Placement(transformation(extent={{-332,6},
              {-312,26}}),                                                                                                                           iconTransformation(extent={{90,-71},
              {110,-51}})));
    Modelica.Fluid.Interfaces.FluidPort_b con_b(redeclare package Medium=Medium) annotation(Placement(transformation(extent={{314,4},
              {334,24}}),                                                                                                                          iconTransformation(extent={{-110,
              -69},{-90,-49}})));
    Modelica.Blocks.Interfaces.IntegerOutput nRun annotation(Placement(transformation(extent={{310,188},{330,208}}),iconTransformation(extent={{100,80},{120,100}},rotation=0)));
    Modelica.Blocks.Interfaces.IntegerOutput nPump annotation(Placement(transformation(extent={{310,158},
              {330,178}}),                                                                                           iconTransformation(extent={{100,66},
              {120,86}},                                                                                                                                                    rotation=0)));
    Modelica.Blocks.Interfaces.BooleanOutput pumpRequest[n] annotation(Placement(transformation(extent={{310,120},
              {330,140}}),                                                                                                    iconTransformation(extent={{100,-10},{120,10}},rotation=0)));
    Modelica.Blocks.Interfaces.RealOutput Q annotation(Placement(transformation(extent={{310,-132},{330,-112}}),iconTransformation(extent={{100,-90},
              {120,-70}},                                                                                                                                                rotation=0)));
    Modelica.Blocks.Interfaces.RealOutput P annotation(Placement(transformation(extent={{310,
              -190},{330,-170}}),                                                                               iconTransformation(extent={{100,
              -108},{120,-88}},                                                                                                                                            rotation=0)));

    record Readings "Result aliases only, all calculations are in the bank"
      Modelica.Units.SI.Power P;
      Modelica.Units.SI.HeatFlowRate QEva_flow;
      Real PLR;
      Real rawKWperTon;
      Real rawPower_kW;
    end Readings;
    Readings chi[n] "Preserve chi[i].P as calibrated power";
    final parameter Real a[5]=Data.baselineOriginalKWton;
    final parameter Real ratedTons=-chiData.QEva_flow_nominal/3516.85284;
    final parameter Real factor=if normalizeExcelPower then Data.baselineReferencePower/(1000*ratedTons*sum(a)) else 1;
    final parameter Real mEvaMin=0.25*chiData.mEva_flow_nominal, mConMin=0.25*chiData.mCon_flow_nominal;
    final parameter Real postRun=60;
    // Actual mixed water ahead of the parallel condensers. Isolation valves
    // are adiabatic. This is the common inlet, without sensor filter delay.
    output Real enteringCW_C=Medium.temperature(Medium.setState_phX(
      conIn.ports[1].p,conIn.ports[1].h_outflow,conIn.ports[1].Xi_outflow))-273.15;
    output Real capacityFactor=chiData.capFunT[1]+chiData.capFunT[4]*enteringCW_C;
    output Real eirAtInlet=chiData.EIRFunT[1]+chiData.EIRFunT[4]*enteringCW_C;
    // Excel reference path: 65 F through 50 percent, then +4 F per ten points.
    Modelica.Blocks.Sources.RealExpression excelCW_C[n](
      y={(65-32+40*noEvent(max(0,curveRange[i].y-0.5)))*5/9 for i in 1:n})
      annotation(Placement(transformation(extent={{122,-262},{144,-242}})));
    Modelica.Blocks.Math.Gain refDelta[n](each k=chiData.EIRFunT[4])
      annotation(Placement(transformation(extent={{158,-262},{178,-242}})));
    Modelica.Blocks.Sources.Constant eirOffset[n](each k=chiData.EIRFunT[1])
      annotation(Placement(transformation(extent={{158,-234},{178,-214}})));
    Modelica.Blocks.Math.Add refEIR[n]
      annotation(Placement(transformation(extent={{190,-262},{210,-242}})));
    Modelica.Blocks.Sources.RealExpression actualEIR[n](each y=eirAtInlet)
      annotation(Placement(transformation(extent={{189,-230},{209,-210}})));
    Modelica.Blocks.Math.Division liftRatio[n]
      annotation(Placement(transformation(extent={{226,-236},{246,-216}})));
    Modelica.Blocks.Math.Product adjustedW[n]
      annotation(Placement(transformation(extent={{233,-196},{253,-176}})));
    output Real powerFactor[n]=liftRatio.y;

    Boolean enabledNow[n](each start=false) "Scalar Boolean states for the flow-loss interlock";
    discrete Real stopTime[n](each start=-1e6,each fixed=true);
    output Boolean flowTrip[n](each start=false,each fixed=true) "Loss of proven flow during operation, latched until restart";

    Buildings.Fluid.MixingVolumes.MixingVolume evaIn(redeclare package Medium=Medium,nPorts=n+1,m_flow_nominal=n*chiData.mEva_flow_nominal,V=1,T_start=TCHWSet+12*5/9,energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) annotation(Placement(transformation(extent={{274,-34},
              {294,-14}})));
    Buildings.Fluid.MixingVolumes.MixingVolume evaOut(redeclare package Medium=Medium,nPorts=n+1,m_flow_nominal=n*chiData.mEva_flow_nominal,V=1,T_start=TCHWSet,energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) annotation(Placement(transformation(extent={{-290,
              -38},{-270,-18}})));
    Buildings.Fluid.MixingVolumes.MixingVolume conIn(redeclare package Medium=Medium,nPorts=n+1,m_flow_nominal=n*chiData.mCon_flow_nominal,V=1,T_start=TCWSet,energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) annotation(Placement(transformation(extent={{-288,22},
              {-268,42}})));
    Buildings.Fluid.MixingVolumes.MixingVolume conOut(redeclare package Medium=Medium,nPorts=n+1,m_flow_nominal=n*chiData.mCon_flow_nominal,V=1,T_start=TCWSet+10*5/9,energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) annotation(Placement(transformation(extent={{242,42},
              {262,62}})));
    Buildings.Fluid.Actuators.Valves.TwoWayLinear vEva[n](redeclare each package Medium=Medium,each m_flow_nominal=chiData.mEva_flow_nominal,each dpValve_nominal=10000,each strokeTime=15,each y_start=0,each l=0.0001) annotation(Placement(transformation(extent={{240,-70},
              {220,-50}})));
    Buildings.Fluid.Actuators.Valves.TwoWayLinear vCon[n](redeclare each package Medium=Medium,each m_flow_nominal=chiData.mCon_flow_nominal,each dpValve_nominal=10000,each strokeTime=15,each y_start=0,each l=0.0001) annotation(Placement(transformation(extent={{-226,6},
              {-206,26}})));
    Buildings.Fluid.Sensors.MassFlowRate mEva[n](redeclare each package Medium=Medium) annotation(Placement(transformation(extent={{182,-70},
              {162,-50}})));
    Buildings.Fluid.Sensors.MassFlowRate mCon[n](redeclare each package Medium=Medium) annotation(Placement(transformation(extent={{-160,6},
              {-140,26}})));
    Modelica.Blocks.Sources.BooleanExpression tripContact[n](each y=false) "Internal equipment contact, no synthetic trips" annotation(Placement(transformation(extent={{240,240},
              {260,260}})));
    Modelica.Blocks.Sources.BooleanExpression lostFlow[n](y=flowTrip) annotation(Placement(transformation(extent={{242,216},
              {262,236}})));
    Modelica.Blocks.Logical.Or fault[n] annotation(Placement(transformation(extent={{300,240},
              {320,260}})));
    Modelica.Blocks.Logical.Not noTrip[n] annotation(Placement(transformation(extent={{-282,144},{-262,164}})));
    Modelica.Blocks.Logical.And demand[n] annotation(Placement(transformation(extent={{-220,190},{-200,210}})));
    Modelica.Blocks.Logical.GreaterThreshold evaOK[n](each threshold=mEvaMin) annotation(Placement(transformation(extent={{-140,
              140},{-120,160}})));
    Modelica.Blocks.Logical.GreaterThreshold conOK[n](each threshold=mConMin) annotation(Placement(transformation(extent={{-128,52},
              {-108,72}})));
    Modelica.Blocks.Logical.And flows[n] annotation(Placement(transformation(extent={{-86,140},
              {-66,160}})));
    Modelica.Blocks.Logical.Timer flowTimer[n] annotation(Placement(transformation(extent={{-42,140},
              {-22,160}})));
    Modelica.Blocks.Logical.GreaterEqualThreshold proof[n](each threshold=30) annotation(Placement(transformation(extent={{0,140},
              {20,160}})));
    Modelica.Blocks.Logical.And ena[n] annotation(Placement(transformation(extent={{38,190},
              {58,210}})));
    Modelica.Blocks.Sources.BooleanExpression pumpCommand[n](y={demand[i].y or time<stopTime[i]+postRun for i in 1:n}) annotation(Placement(transformation(extent={{-320,
              100},{-300,120}})));
    Modelica.Blocks.Math.BooleanToReal valveSignal[n] annotation(Placement(transformation(extent={{-224,100},{-204,120}})));
    Modelica.Blocks.Sources.IntegerExpression runSum(y=sum({if ena[i].y then 1 else 0 for i in 1:n})) annotation(Placement(transformation(extent={{234,188},{254,208}})));
    Modelica.Blocks.Sources.IntegerExpression pumpSum(y=sum({if pumpCommand[i].y then 1 else 0 for i in 1:n})) annotation(Placement(transformation(extent={{234,158},
              {254,178}})));
    Modelica.Blocks.Sources.RealExpression setVector[n](each y=TCHWSet) annotation(Placement(transformation(extent={{-32,-10},{-12,10}})));
    Buildings.Fluid.Chillers.ElectricEIR core[n](redeclare each package Medium1=Medium,redeclare
        each                                                                                          package Medium2=Medium,each per=chiData,each dp1_nominal=110000,each dp2_nominal=150000,each energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) annotation(Placement(transformation(extent={{80,0},{
              100,18}})));
    Buildings.Fluid.HeatExchangers.HeaterCooler_u balance[n](redeclare each package Medium=Medium,each m_flow_nominal=chiData.mCon_flow_nominal,each dp_nominal=0,each Q_flow_nominal=Data.baselineReferencePower,each energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState) annotation(Placement(transformation(extent={{182,6},
              {202,26}})));
    Modelica.Blocks.Sources.RealExpression correctedHeat[n](y={(adjustedW[i].y-core[i].P)/Data.baselineReferencePower for i in 1:n}) annotation(Placement(transformation(extent={{150,32},{170,52}})));
    Modelica.Blocks.Sources.RealExpression ratio[n](y={noEvent(max(0,-core[i].QEva_flow/(-chiData.QEva_flow_nominal))) for i in 1:n}) annotation(Placement(transformation(extent={{-296,
              -118},{-276,-98}})));
    Modelica.Blocks.Nonlinear.Limiter curveRange[n](each uMin=0.1,each uMax=1) annotation(Placement(transformation(extent={{-251,
              -118},{-231,-98}})));
    Modelica.Blocks.Sources.Constant coef5[n](each k=a[5]) annotation(Placement(transformation(extent={{-247,
              -172},{-227,-152}})));
    Modelica.Blocks.Sources.Constant coef4[n](each k=a[4]) annotation(Placement(transformation(extent={{-187,
              -227},{-167,-207}})));
    Modelica.Blocks.Math.Product mul4[n] annotation(Placement(transformation(extent={{-203,
              -178},{-183,-158}})));
    Modelica.Blocks.Math.Add add4[n] annotation(Placement(transformation(extent={{-159,
              -184},{-139,-164}})));
    Modelica.Blocks.Sources.Constant coef3[n](each k=a[3]) annotation(Placement(transformation(extent={{-98,
              -227},{-78,-207}})));
    Modelica.Blocks.Math.Product mul3[n] annotation(Placement(transformation(extent={{-114,
              -178},{-94,-158}})));
    Modelica.Blocks.Math.Add add3[n] annotation(Placement(transformation(extent={{-70,
              -184},{-50,-164}})));
    Modelica.Blocks.Sources.Constant coef2[n](each k=a[2]) annotation(Placement(transformation(extent={{-9,-227},
              {11,-207}})));
    Modelica.Blocks.Math.Product mul2[n] annotation(Placement(transformation(extent={{-25,
              -178},{-5,-158}})));
    Modelica.Blocks.Math.Add add2[n] annotation(Placement(transformation(extent={{19,-184},
              {39,-164}})));
    Modelica.Blocks.Sources.Constant coef1[n](each k=a[1]) annotation(Placement(transformation(extent={{80,-227},
              {100,-207}})));
    Modelica.Blocks.Math.Product mul1[n] annotation(Placement(transformation(extent={{64,-178},
              {84,-158}})));
    Modelica.Blocks.Math.Add kwPerTon[n] annotation(Placement(transformation(extent={{108,
              -184},{128,-164}})));
    Modelica.Blocks.Math.Product multiply[n] annotation(Placement(transformation(extent={{151,
              -190},{171,-170}})));
    Modelica.Blocks.Math.Gain watts[n](each k=1000*ratedTons*factor) annotation(Placement(transformation(extent={{201,
              -190},{221,-170}})));
    Modelica.Blocks.Math.MultiSum pSum(nu=n) annotation(Placement(transformation(extent={{262,
              -190},{282,-170}})));
    Modelica.Blocks.Sources.RealExpression qSum(y=sum({max(0,-core[i].QEva_flow) for i in 1:n})) annotation(Placement(transformation(extent={{234,-132},{254,-112}})));
  equation
    for i in 1:n loop
      chi[i].P=adjustedW[i].y;
      chi[i].PLR=ratio[i].y;
      chi[i].QEva_flow=core[i].QEva_flow;
      chi[i].rawKWperTon=kwPerTon[i].y;
      chi[i].rawPower_kW=ratedTons*ratio[i].y*kwPerTon[i].y;
      enabledNow[i]=ena[i].y;
      // Record only the falling edge. A start must not reset the pump run-on clock.
      when not demand[i].y then
        stopTime[i]=time;
      end when;
      when not flows[i].y then
        flowTrip[i]=pre(flowTrip[i]) or pre(enabledNow[i]);
      end when;
    end for;
    connect(eva_a,evaIn.ports[1]) annotation(Line(points={{320,-60},{284,-60},{284,
            -34}},                                                             color={0,127,255}));
    connect(evaIn.ports[2:n+1],vEva.port_a) annotation(Line(points={{284,-34},{284,
            -60},{240,-60}},                                                             color={0,127,255}));
    connect(vEva.port_b,mEva.port_a) annotation(Line(points={{220,-60},{182,-60}},color={0,127,255}));
    connect(evaOut.ports[1],eva_b) annotation(Line(points={{-280,-38},{-280,-60},{
            -320,-60}},                                                       color={0,127,255}));
    connect(con_a,conIn.ports[1]) annotation(Line(points={{-322,16},{-280,16},{-280,
            22},{-278,22}},                                                      color={0,150,120}));
    connect(conIn.ports[2:n+1],vCon.port_a) annotation(Line(points={{-278,22},{-278,
            16},{-226,16}},                                                                color={0,150,120}));
    connect(vCon.port_b,mCon.port_a) annotation(Line(points={{-206,16},{-160,16}},  color={0,150,120}));
    connect(conOut.ports[1],con_b) annotation(Line(points={{252,42},{252,14},{324,
            14}},                                                               color={0,150,120}));
    connect(mEva.port_b,core.port_a2) annotation(Line(points={{162,-60},{112,-60},
            {112,3.6},{100,3.6}},                                                                                         color={0,127,255}));
    connect(core.port_b2,evaOut.ports[2:n+1]) annotation(Line(points={{80,3.6},{42,
            3.6},{42,-60},{-280,-60},{-280,-38}},                                                                  color={0,127,255}));
    connect(mCon.port_b,core.port_a1) annotation(Line(points={{-140,16},{68,16},{68,
            14.4},{80,14.4}},                                                                        color={0,150,120}));
    connect(core.port_b1,balance.port_a) annotation(Line(points={{100,14.4},{180,14.4},
            {180,16},{182,16}},                                                     color={0,150,120}));
    connect(balance.port_b,conOut.ports[2:n+1]) annotation(Line(points={{202,16},{
            252,16},{252,42}},                                                                                 color={0,150,120}));
    connect(correctedHeat.y,balance.u) annotation(Line(points={{171,42},{180,42},{
            180,22}},                                                                               color={0,0,127}));
    connect(setVector.y,core.TSet) annotation(Line(points={{-11,0},{72,0},{72,6.3},
            {78,6.3}},                                                     color={0,0,127}));
    connect(tripContact.y,fault.u1) annotation(Line(points={{261,250},{298,250}},                    color={255,0,255}));
    connect(lostFlow.y,fault.u2) annotation(Line(points={{263,226},{278,226},{278,
            242},{298,242}},                                                                      color={255,0,255}));
    connect(cmd[1:n],demand.u1) annotation(Line(points={{-320,200},{-222,200}},color={255,0,255}));
    connect(cmd[n+1:2*n],noTrip.u) annotation(Line(points={{-320,200},{-300,200},{-300,154},{-284,154}},color={255,0,255}));
    connect(noTrip.y,demand.u2) annotation(Line(points={{-261,154},{-244,154},{-244,192},{-222,192}},color={255,0,255}));
    connect(demand.y,ena.u1) annotation(Line(points={{-199,200},{36,200}},color={255,0,255}));
    connect(mEva.m_flow,evaOK.u) annotation(Line(points={{172,-49},{172,-32},{-40,
            -32},{-40,112},{-160,112},{-160,150},{-142,150}},                                       color={0,0,127}));
    connect(mCon.m_flow,conOK.u) annotation(Line(points={{-150,27},{-150,62},{-130,
            62}},                                                                                     color={0,0,127}));
    connect(evaOK.y,flows.u1) annotation(Line(points={{-119,150},{-88,150}},                      color={255,0,255}));
    connect(conOK.y,flows.u2) annotation(Line(points={{-107,62},{-100,62},{-100,142},
            {-88,142}},                                                                           color={255,0,255}));
    connect(flows.y,flowTimer.u) annotation(Line(points={{-65,150},{-44,150}},color={255,0,255}));
    connect(flowTimer.y,proof.u) annotation(Line(points={{-21,150},{-2,150}},color={0,0,127}));
    connect(proof.y,ena.u2) annotation(Line(points={{21,150},{26,150},{26,192},{36,
            192}},                                                                       color={255,0,255}));
    connect(ena.y,core.on) annotation(Line(points={{59,200},{68,200},{68,11.7},{78,
            11.7}},                                                                             color={255,0,255}));
    connect(pumpCommand.y,valveSignal.u) annotation(Line(points={{-299,110},{-226,
            110}},                                                                      color={255,0,255}));
    connect(pumpCommand.y,pumpRequest) annotation(Line(points={{-299,110},{-236,110},
            {-236,130},{320,130}},                                                                                           color={255,0,255}));
    connect(valveSignal.y,vEva.y) annotation(Line(points={{-203,110},{-196,110},{-196,
            -20},{230,-20},{230,-48}},                                                                         color={0,0,127}));
    connect(valveSignal.y,vCon.y) annotation(Line(points={{-203,110},{-196,110},{-196,
            36},{-216,36},{-216,28}},                                                                         color={0,0,127}));
    connect(runSum.y,nRun) annotation(Line(points={{255,198},{320,198}},color={255,127,0}));
    connect(pumpSum.y,nPump) annotation(Line(points={{255,168},{320,168}},color={255,127,0}));
    connect(ratio.y,curveRange.u) annotation(Line(points={{-275,-108},{-253,-108}},color={0,0,127}));
    connect(ratio.y,multiply.u2) annotation(Line(points={{-275,-108},{-265,-108},{
            -265,-248},{140,-248},{140,-186},{149,-186}},                                                                      color={0,0,127}));
    connect(coef5.y,mul4.u1) annotation(Line(points={{-226,-162},{-205,-162}},                        color={0,0,127}));
    connect(curveRange.y,mul4.u2) annotation(Line(points={{-230,-108},{-212,-108},
            {-212,-174},{-205,-174}},                                                                      color={0,0,127}));
    connect(mul4.y,add4.u1) annotation(Line(points={{-182,-168},{-161,-168}},color={0,0,127}));
    connect(coef4.y,add4.u2) annotation(Line(points={{-166,-217},{-164,-217},{-164,
            -180},{-161,-180}},                                                                       color={0,0,127}));
    connect(add4.y,mul3.u1) annotation(Line(points={{-138,-174},{-132,-174},{-132,
            -162},{-116,-162}},                                                                      color={0,0,127}));
    connect(curveRange.y,mul3.u2) annotation(Line(points={{-230,-108},{-123,-108},
            {-123,-174},{-116,-174}},                                                                      color={0,0,127}));
    connect(mul3.y,add3.u1) annotation(Line(points={{-93,-168},{-72,-168}},color={0,0,127}));
    connect(coef3.y,add3.u2) annotation(Line(points={{-77,-217},{-75,-217},{-75,-180},
            {-72,-180}},                                                                          color={0,0,127}));
    connect(add3.y,mul2.u1) annotation(Line(points={{-49,-174},{-43,-174},{-43,-162},
            {-27,-162}},                                                                         color={0,0,127}));
    connect(curveRange.y,mul2.u2) annotation(Line(points={{-230,-108},{-34,-108},{
            -34,-174},{-27,-174}},                                                                      color={0,0,127}));
    connect(mul2.y,add2.u1) annotation(Line(points={{-4,-168},{17,-168}},color={0,0,127}));
    connect(coef2.y,add2.u2) annotation(Line(points={{12,-217},{14,-217},{14,-180},
            {17,-180}},                                                                       color={0,0,127}));
    connect(add2.y,mul1.u1) annotation(Line(points={{40,-174},{46,-174},{46,-162},
            {62,-162}},                                                                      color={0,0,127}));
    connect(curveRange.y,mul1.u2) annotation(Line(points={{-230,-108},{55,-108},{55,
            -174},{62,-174}},                                                                        color={0,0,127}));
    connect(mul1.y,kwPerTon.u1) annotation(Line(points={{85,-168},{106,-168}},color={0,0,127}));
    connect(coef1.y,kwPerTon.u2) annotation(Line(points={{101,-217},{103,-217},{103,
            -180},{106,-180}},                                                                        color={0,0,127}));
    connect(kwPerTon.y,multiply.u1) annotation(Line(points={{129,-174},{149,-174}},color={0,0,127}));
    connect(multiply.y,watts.u) annotation(Line(points={{172,-180},{199,-180}},color={0,0,127}));
    connect(excelCW_C.y,refDelta.u) annotation(Line(points={{145.1,-252},{156,-252}},color={0,0,127}));
    connect(refDelta.y,refEIR.u2) annotation(Line(points={{179,-252},{182,-252},{182,-258},{188,-258}},color={0,0,127}));
    connect(eirOffset.y,refEIR.u1) annotation(Line(points={{179,-224},{184,-224},{184,-246},{188,-246}},color={0,0,127}));
    connect(refEIR.y,liftRatio.u2) annotation(Line(points={{211,-252},{218,-252},{218,-232},{224,-232}},color={0,0,127}));
    connect(actualEIR.y,liftRatio.u1) annotation(Line(points={{210,-220},{224,-220}},color={0,0,127}));
    connect(liftRatio.y,adjustedW.u2) annotation(Line(points={{247,-226},{255,-226},{255,-207},{228,-207},{228,-192},{231,-192}},color={0,0,127}));
    connect(watts.y,adjustedW.u1) annotation(Line(points={{222,-180},{231,-180}},color={0,0,127}));
    connect(adjustedW.y,pSum.u) annotation(Line(points={{254,-186},{258,-186},{258,-180},{262,-180}},color={0,0,127}));
    connect(pSum.y,P) annotation(Line(points={{283.7,-180},{320,-180}},
                                                                     color={0,0,127}));
    connect(qSum.y,Q) annotation(Line(points={{255,-122},{320,-122}},color={0,0,127}));
    annotation(Icon(coordinateSystem(preserveAspectRatio=false,extent={{-100,-100},
              {100,100}}), graphics={
        Text(
            extent={{-151,147},{149,107}},
            textColor={0,0,255},
            textString="%name"),
          Rectangle(
            extent={{-80,80},{80,-80}},
            lineColor={0,0,255},
            pattern=LinePattern.None,
            fillColor={95,95,95},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{-44,74},{-40,56}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{-56,76},{60,72}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid,
            radius=45),
          Rectangle(
            extent={{38,72},{42,20}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{-56,20},{60,16}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid,
            radius=45),
          Polygon(
            points={{-42,48},{-52,36},{-32,36},{-42,48}},
            lineColor={0,0,0},
            smooth=Smooth.None,
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{-44,36},{-40,20}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Polygon(
            points={{-42,46},{-52,58},{-32,58},{-42,46}},
            lineColor={0,0,0},
            smooth=Smooth.None,
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Ellipse(
            extent={{28,60},{52,36}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Polygon(
            points={{40,60},{30,42},{50,42},{40,60}},
            lineColor={0,0,0},
            smooth=Smooth.None,
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{-56,-58},{60,-62}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid,
            radius=45),
          Rectangle(
            extent={{38,-6},{42,-58}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Ellipse(
            extent={{28,-18},{52,-42}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Polygon(
            points={{40,-18},{30,-36},{50,-36},{40,-18}},
            lineColor={0,0,0},
            smooth=Smooth.None,
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{-56,-2},{60,-6}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid,
            radius=45),
          Rectangle(
            extent={{-44,-6},{-40,-22}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Polygon(
            points={{-42,-32},{-52,-20},{-32,-20},{-42,-32}},
            lineColor={0,0,0},
            smooth=Smooth.None,
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Polygon(
            points={{-42,-30},{-52,-42},{-32,-42},{-42,-30}},
            lineColor={0,0,0},
            smooth=Smooth.None,
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{-44,-42},{-40,-58}},
            lineColor={0,0,0},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid)}),
      Diagram(coordinateSystem(preserveAspectRatio=false,extent={{-320,-280},{320,
              260}})),
      Documentation(info="<html><p>Vectorized equipment, flow proof and power blocks share one diagram. The chi array contains only output aliases. Horner products and sums use all five supplied kW/ton coefficients. CH5 normally rests. It can cover a running duty unit that trips or loses proven flow, or join four healthy units after CHWS exceeds the setpoint by 2 degF for 300 s. Thermal recovery assumes stable supply and load below 95 percent of four machines for 1800 s. Normal downstaging stays at 65 percent. Weekly rotation covers duty units only. Use chi[i].P or watts[i].y for calibrated power. The core model uses a proportional reference. balance applies only the difference to condenser heat. After a running unit loses proven flow, the fault remains latched until the next simulation. The internal tripContact defaults to false until mapped to equipment data. CH5 follows the same flow and post-run rules.</p></html>"));
  end ChillerBank;

  model TowerBank
    replaceable package Medium=Buildings.Media.Water;
    parameter Integer n(min=1)=5;
    Modelica.Blocks.Interfaces.RealInput cmd[2*n+1] annotation(Placement(transformation(extent={{-120,
              -71},{-100,-51}}),                                                                                        iconTransformation(extent={{-120,
              -71},{-100,-51}})));
    parameter Real QCell=4.899e6, TCWSet=302.5944444, dTCW=10*5/9, approach=7*5/9, fanRatio=0.02;
    final parameter Real mCell=QCell/(4190*dTCW);
    Modelica.Fluid.Interfaces.FluidPort_a port_a(redeclare package Medium=Medium) annotation(Placement(transformation(extent={{-110,-10},{-90,10}}),iconTransformation(extent={{-110,-10},{-90,10}})));
    Modelica.Fluid.Interfaces.FluidPort_b port_b(redeclare package Medium=Medium) annotation(Placement(transformation(extent={{90,-10},{110,10}}),iconTransformation(extent={{90,-10},{110,10}})));
    Modelica.Blocks.Interfaces.RealOutput P annotation(Placement(transformation(extent={{100,71},
              {120,91}},                                                                                   rotation=0),iconTransformation(extent={{100,71},
              {120,91}},                                                                                                                                             rotation=0)));
    Modelica.Blocks.Interfaces.RealOutput Q annotation(Placement(transformation(extent={{100,-69},
              {120,-49}},                                                                                    rotation=0),iconTransformation(extent={{100,-69},
              {120,-49}},                                                                                                                                                rotation=0)));
    Buildings.Fluid.MixingVolumes.MixingVolume hot(redeclare package Medium=Medium,nPorts=n+1,m_flow_nominal=n*mCell,V=1,T_start=TCWSet+dTCW,energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) annotation(Placement(transformation(extent={{-80,8},
              {-60,28}})));
    Buildings.Fluid.MixingVolumes.MixingVolume cold(redeclare package Medium=Medium,nPorts=n+1,m_flow_nominal=n*mCell,V=1,T_start=TCWSet,energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) annotation(Placement(transformation(extent={{60,10},
              {80,30}})));
    Buildings.Fluid.Actuators.Valves.TwoWayLinear iso[n](redeclare each package Medium=Medium,each m_flow_nominal=mCell,each dpValve_nominal=10000,each strokeTime=15,each y_start=0,each l=0.0001) annotation(Placement(transformation(extent={{-40,10},
              {-20,-10}})));
    Buildings.Fluid.HeatExchangers.CoolingTowers.Merkel tower[n](redeclare
        each                                                                    package Medium=Medium,each dat(Q_flow_nominal=-QCell,TCooIn_nominal=TCWSet+dTCW,TCooOut_nominal=TCWSet,TAirInWB_nominal=TCWSet-approach,dp_nominal=110000,PFan_Q_flow_nominal=-fanRatio)) annotation(Placement(transformation(extent={{7,-15},{37,15}})));
    Modelica.Blocks.Sources.RealExpression wetBulb[n](each y=cmd[2*n+1]) annotation(Placement(transformation(extent={{-40,19},
              {-20,39}})));
    Modelica.Blocks.Sources.RealExpression pSum(y=sum(tower.PFan)) annotation(Placement(transformation(extent={{59,71},
              {79,91}})));
    Modelica.Blocks.Sources.RealExpression qSum(y=sum({max(0,-tower[i].Q_flow) for i in 1:n})) annotation(Placement(transformation(extent={{59,-69},
              {79,-49}})));
  equation
    connect(port_a,hot.ports[1]) annotation(Line(points={{-100,0},{-70,0},{-70,
            8}},                                                                               color={0,150,120}));
    connect(hot.ports[2:n+1],iso.port_a) annotation(Line(points={{-70,8},{-70,
            0},{-40,0}},                                                                              color={0,150,120}));
    connect(iso.port_b,tower.port_a) annotation(Line(points={{-20,0},{7,0}},color={0,150,120}));
    connect(tower.port_b,cold.ports[2:n+1]) annotation(Line(points={{37,0},{68,
            0},{68,10},{70,10}},                                                                     color={0,150,120}));
    connect(cold.ports[1],port_b) annotation(Line(points={{70,10},{70,0},{100,
            0}},                                                                            color={0,150,120}));
    connect(cmd[n+1:2*n],iso.y) annotation(Line(points={{-110,-61},{-30,-61},{
            -30,-12}},                                                                                   color={0,0,127},
        thickness=0));
    connect(cmd[1:n],tower.y) annotation(Line(points={{-110,-61},{-60,-61},{-60,
            -60},{4,-60},{4,12}},                                                 color={0,0,127},
        thickness=0));
    connect(wetBulb.y,tower.TWetBul) annotation(Line(points={{-19,29},{-6,29},
            {-6,6},{4,6}},                                                                    color={0,0,127},
        thickness=0));
    connect(pSum.y,P) annotation(Line(points={{80,81},{110,81}},color={0,0,127},
        thickness=0));
    connect(qSum.y,Q) annotation(Line(points={{80,-59},{110,-59}},color={0,0,127},
        thickness=0));
    annotation(Icon(coordinateSystem(preserveAspectRatio=false,extent={{-100,-100},{100,100}}),graphics={
          Rectangle(
            extent={{-70,60},{70,-60}},
            lineColor={0,0,255},
            pattern=LinePattern.None,
            fillColor={95,95,95},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{-101,5},{100,-4}},
            lineColor={0,0,255},
            pattern=LinePattern.None,
            fillColor={0,0,255},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{0,-4},{100,5}},
            lineColor={0,0,255},
            pattern=LinePattern.None,
            fillColor={255,0,0},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{-70,86},{70,-80}},
            lineColor={0,0,255},
            pattern=LinePattern.None,
            fillColor={95,95,95},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{-102,5},{99,-5}},
            lineColor={0,0,255},
            pattern=LinePattern.None,
            fillColor={0,0,0},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{76,-58},{100,-62}},
            lineColor={0,0,255},
            pattern=LinePattern.None,
            fillColor={0,0,127},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{76,-60},{80,-4}},
            lineColor={0,0,255},
            pattern=LinePattern.None,
            fillColor={0,0,127},
            fillPattern=FillPattern.Solid),
          Text(
           extent={{190,-6},{70,-56}},
            textColor={0,0,0},
            textString=DynamicSelect("", String(TLvg-273.15, format=".1f"))),
          Ellipse(
            extent={{-54,62},{0,50}},
            lineColor={255,255,255},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Ellipse(
            extent={{0,62},{54,50}},
            lineColor={255,255,255},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{78,82},{100,78}},
            lineColor={0,0,255},
            pattern=LinePattern.None,
            fillColor={0,0,127},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{70,56},{82,52}},
            lineColor={0,0,255},
            pattern=LinePattern.None,
            fillColor={0,0,127},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{78,54},{82,80}},
            lineColor={0,0,255},
            pattern=LinePattern.None,
            fillColor={0,0,127},
            fillPattern=FillPattern.Solid),
          Text(
            extent={{64,114},{98,76}},
            textColor={0,0,127},
            textString="PFan"),
          Rectangle(
            extent={{-100,-59},{-70,-62}},
            lineColor={0,0,255},
            pattern=LinePattern.None,
            fillColor={0,0,127},
            fillPattern=FillPattern.Solid),
          Ellipse(lineColor = {255, 255, 255}, fillColor = {255, 255, 255}, fillPattern = FillPattern.Solid, extent={{-54,62},
                {0,50}}),
          Ellipse(lineColor = {255, 255, 255}, fillColor = {255, 255, 255}, fillPattern = FillPattern.Solid, extent={{0,62},{
                54,50}}),
          Rectangle(lineColor = {0, 0, 255}, fillColor = {0, 0, 127}, pattern = LinePattern.None, fillPattern = FillPattern.Solid, extent={{78,82},
                {100,78}}),
          Rectangle(lineColor = {0, 0, 255}, fillColor = {0, 0, 127}, pattern = LinePattern.None, fillPattern = FillPattern.Solid, extent={{70,56},
                {82,52}}),
          Rectangle(lineColor = {0, 0, 255}, fillColor = {0, 0, 127}, pattern = LinePattern.None, fillPattern = FillPattern.Solid, extent={{78,54},
                {82,80}}),
          Text(
            extent={{-149,140},{151,100}},
            textColor={0,0,255},
            textString="%name")}),                                                                                                                                                                                                        Diagram(coordinateSystem(preserveAspectRatio=false,extent={{-100,-100},{100,100}})));
  end TowerBank;

  block PlantMeters
    Modelica.Blocks.Interfaces.RealInput u[10] annotation(Placement(transformation(extent={{-120,-10},{-100,10}}),iconTransformation(extent={{-120,-10},{-100,10}})));
    Real PIT=u[1], PChi=u[2], PPri=u[3], PSec=u[4], PCon=u[5], PFan=u[6], QCooling=u[7], QReject=u[8], TCWS=u[9], TCWR=u[10];
    Modelica.Blocks.Sources.RealExpression cooling(y=PChi+PPri+PSec+PCon+PFan) annotation(Placement(transformation(extent={{-75,70},{-55,90}})));
    Modelica.Blocks.Math.Add total annotation(Placement(transformation(extent={{-30,70},{-10,90}})));
    Modelica.Blocks.Continuous.Integrator EIT(k=1,y_start=0) annotation(Placement(transformation(extent={{-75,32},{-55,52}})));
    Modelica.Blocks.Continuous.Integrator ECooling(k=1,y_start=0) annotation(Placement(transformation(extent={{-30,32},{-10,52}})));
    Modelica.Blocks.Sources.RealExpression pumps(y=PPri+PSec+PCon) annotation(Placement(transformation(extent={{-75,-5},{-55,15}})));
    Modelica.Blocks.Continuous.Integrator EChiller(k=1,y_start=0) annotation(Placement(transformation(extent={{-30,-5},{-10,15}})));
    Modelica.Blocks.Continuous.Integrator EPumps(k=1,y_start=0) annotation(Placement(transformation(extent={{10,-5},{30,15}})));
    Modelica.Blocks.Continuous.Integrator EFans(k=1,y_start=0) annotation(Placement(transformation(extent={{50,-5},{70,15}})));
    Control.BLUnmet unmet annotation(Placement(transformation(extent={{-79,-47},{-51,-19}})));
    Modelica.Blocks.Continuous.Integrator EUnmet(k=1,y_start=0) annotation(Placement(transformation(extent={{-30,-43},{-10,-23}})));
    Control.BLLatentHeat latentHeat annotation(Placement(transformation(extent={{-79,-89},{-51,-61}})));
    Measure.Onsite onsite annotation(Placement(transformation(extent={{-35,-95},{5,-55}})));
    Measure.Offsite offsite annotation(Placement(transformation(extent={{40,-95},{80,-55}})));
    Control.BLMetrics metrics annotation(Placement(transformation(extent={{36,38},{84,86}})));
    Modelica.Blocks.Sources.Constant coc(k=5) annotation(Placement(transformation(extent={{-77,-127},{-63,-113}})));
    Modelica.Blocks.Sources.Constant latent(k=0.85) annotation(Placement(transformation(extent={{-52,-127},{-38,-113}})));
    Modelica.Blocks.Sources.Constant rho(k=997) annotation(Placement(transformation(extent={{-27,-127},{-13,-113}})));
    Modelica.Blocks.Sources.Constant wi(k=4.52) annotation(Placement(transformation(extent={{33,-127},{47,-113}})));
    Modelica.Blocks.Sources.Constant ef(k=0.277) annotation(Placement(transformation(extent={{58,-127},{72,-113}})));
  equation
    connect(u[1],total.u1) annotation(Line(points={{-110,-4.5},{-35,-4.5},{-35,
            86},{-32,86}},                                                               color={0,0,127}));
    connect(cooling.y,total.u2) annotation(Line(points={{-54,80},{-35,80},{-35,74},{-32,74}},color={0,0,127}));
    connect(u[1],EIT.u) annotation(Line(points={{-110,-4.5},{-80,-4.5},{-80,42},
            {-77,42}},                                                                color={0,0,127}));
    connect(cooling.y,ECooling.u) annotation(Line(points={{-54,80},{-35,80},{-35,42},{-32,42}},color={0,0,127}));
    connect(u[2],EChiller.u) annotation(Line(points={{-110,-3.5},{-35,-3.5},{-35,
            5},{-32,5}},                                                                 color={0,0,127}));
    connect(pumps.y,EPumps.u) annotation(Line(points={{-54,5},{5,5},{5,5},{8,5}},color={0,0,127}));
    connect(u[6],EFans.u) annotation(Line(points={{-110,0.5},{45,0.5},{45,5},{
            48,5}},                                                                  color={0,0,127}));
    connect(u[1],unmet.load) annotation(Line(points={{-110,-4.5},{-83,-4.5},{-83,
            -27},{-80,-27}},                                                                 color={0,0,127}));
    connect(u[7],unmet.actual) annotation(Line(points={{-110,1.5},{-83,1.5},{-83,
            -39},{-80,-39}},                                                                     color={0,0,127}));
    connect(unmet.Q,EUnmet.u) annotation(Line(points={{-50,-33},{-35,-33},{-35,-33},{-32,-33}},color={0,0,127}));
    connect(u[9],latentHeat.TCWS) annotation(Line(points={{-110,3.5},{-83,3.5},
            {-83,-69},{-80,-69}},                                                                   color={0,0,127}));
    connect(u[10],latentHeat.TCWR) annotation(Line(points={{-110,4.5},{-83,4.5},
            {-83,-81},{-80,-81}},                                                                      color={0,0,127}));
    connect(latentHeat.hfg,onsite.h_fg) annotation(Line(points={{-50,-75},{-40,-75},{-40,-91},{-37,-91}},color={0,0,127}));
    connect(coc.y,onsite.N_CoC) annotation(Line(points={{-62.3,-120},{-40,-120},
            {-40,-59},{-37,-59}},                                                                  color={0,0,127}));
    connect(latent.y,onsite.eta_lat) annotation(Line(points={{-37.3,-120},{-40,
            -120},{-40,-67},{-37,-67}},                                                                 color={0,0,127}));
    connect(rho.y,onsite.rho_w) annotation(Line(points={{-12.3,-120},{-40,-120},
            {-40,-83},{-37,-83}},                                                                  color={0,0,127}));
    connect(u[8],onsite.Q_CT) annotation(Line(points={{-110,2.5},{-40,2.5},{-40,
            -75},{-37,-75}},                                                                    color={0,0,127}));
    connect(wi.y,offsite.WI_L_per_kWh) annotation(Line(points={{47.7,-120},{35,
            -120},{35,-65},{38,-65}},                                                                 color={0,0,127}));
    connect(ef.y,offsite.EF_kg_per_kWh) annotation(Line(points={{72.7,-120},{35,
            -120},{35,-75},{38,-75}},                                                                  color={0,0,127}));
    connect(total.y,offsite.P) annotation(Line(points={{-9,80},{35,80},{35,-85},{38,-85}},color={0,0,127}));
    connect(u[1],metrics.PIT) annotation(Line(points={{-110,-4.5},{31,-4.5},{31,
            81},{34,81}},                                                                color={0,0,127}));
    connect(cooling.y,metrics.PCooling) annotation(Line(points={{-54,80},{31,80},{31,75},{34,75}},color={0,0,127}));
    connect(EIT.y,metrics.EIT) annotation(Line(points={{-54,42},{31,42},{31,69},{34,69}},color={0,0,127}));
    connect(ECooling.y,metrics.ECooling) annotation(Line(points={{-9,42},{31,42},{31,63},{34,63}},color={0,0,127}));
    connect(onsite.V_DCW_acc,metrics.VSite) annotation(Line(points={{7,-88},{31,-88},{31,57},{34,57}},color={0,0,127}));
    connect(offsite.V_acc,metrics.VGrid) annotation(Line(points={{82,-80},{31,-80},{31,51},{34,51}},color={0,0,127}));
    connect(offsite.m_CO2_acc,metrics.CO2) annotation(Line(points={{82,-88},{31,-88},{31,45},{34,45}},color={0,0,127}));
    connect(u[7],metrics.QActual) annotation(Line(points={{-110,1.5},{31,1.5},
            {31,41},{34,41}},                                                                  color={0,0,127}));
    annotation(Icon(coordinateSystem(preserveAspectRatio=false,extent={{-100,-120},{100,100}}),graphics={Rectangle(extent={{-100,100},{100,-120}},lineColor={0,0,127},fillColor={235,244,250},fillPattern=FillPattern.Solid),Text(extent={{-94,27},
                {94,-23}},
            textString="Meters",
            textColor={0,0,0}),
          Text(
            extent={{-157,150},{143,110}},
            textColor={0,0,255},
            textString="%name")}),                                                                                                                                                                                                        Diagram(coordinateSystem(preserveAspectRatio=false,extent={{-125,-135},{110,110}})));
  end PlantMeters;

  partial model RejectionBank "Common condenser-side equipment interface"
    replaceable package Medium=Buildings.Media.Water;
    parameter Integer n(min=1)=5;
    Modelica.Blocks.Interfaces.RealInput cmd[2*n+3] "Fan[n], enabled[n], wet bulb, dry bulb, measured CW supply" annotation(Placement(transformation(extent={{-120,
              -71},{-100,-51}}),                                                                                        iconTransformation(extent={{-120,
              -71},{-100,-51}})));
    parameter Real QCell=4.899e6, TCWSet=302.5944444, dTCW=10*5/9, approach=7*5/9, fanRatio=0.02;
    final parameter Real mCell=QCell/(4190*dTCW);
    Modelica.Fluid.Interfaces.FluidPort_a port_a(redeclare package Medium=Medium) annotation(Placement(transformation(extent={{-110,-10},{-90,10}}),iconTransformation(extent={{-110,-10},{-90,10}})));
    Modelica.Fluid.Interfaces.FluidPort_b port_b(redeclare package Medium=Medium) annotation(Placement(transformation(extent={{90,-10},{110,10}}),iconTransformation(extent={{90,-10},{110,10}})));
    Modelica.Blocks.Interfaces.RealOutput P annotation(Placement(transformation(extent={{100,71},
              {120,91}},                                                                                   rotation=0),iconTransformation(extent={{100,71},
              {120,91}},                                                                                                                                             rotation=0)));
    Modelica.Blocks.Interfaces.RealOutput Q annotation(Placement(transformation(extent={{100,-69},
              {120,-49}},                                                                                    rotation=0),iconTransformation(extent={{100,-69},
              {120,-49}},                                                                                                                                                rotation=0)));
    parameter Integer kind(min=1,max=3) "1 wet, 2 dry, 3 hybrid";
    parameter Modelica.Units.SI.HeatFlowRate dryCellCapacity(min=1)=5.4e6 "Full-speed dry capacity at rating, per cell";
    parameter Real dryApproach(unit="K",min=1)=5 "Rated leaving water minus outdoor dry bulb";
    parameter Real dryFanRatio(min=0)=0.04;
    parameter Real dryBranchDP(unit="Pa",min=1)=110000 "Coil and balancing allowance";
    parameter Real dryRating(unit="K")=311.15 "Nominal leaving condenser water";
    parameter Real startWet(unit="K")=304.15 "Predicted CW temperature to start the first wet cell";
    parameter Real stageStep(unit="K",min=0.1)=1.5;
    parameter Real hysteresisK(unit="K",min=0.1)=1.25;
    output Modelica.Units.SI.Power PWet, PDry;
    output Modelica.Units.SI.HeatFlowRate QWet, QDry;
    output Modelica.Units.SI.MassFlowRate mWet, mDry;
    output Integer nWet, nDry;
  end RejectionBank;

  model HybridWetBank "Original Merkel condenser-water tower bank"
    extends RejectionBank(final kind=1);
    parameter Boolean isolateIdle=false "Close wet air path while hybrid cell is isolated";
    Buildings.Fluid.MixingVolumes.MixingVolume hot(redeclare package Medium=Medium,nPorts=n+1,m_flow_nominal=n*mCell,V=1,T_start=TCWSet+dTCW,energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) annotation(Placement(transformation(extent={{-80,8},
              {-60,28}})));
    Buildings.Fluid.MixingVolumes.MixingVolume cold(redeclare package Medium=Medium,nPorts=n+1,m_flow_nominal=n*mCell,V=1,T_start=TCWSet,energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) annotation(Placement(transformation(extent={{60,10},
              {80,30}})));
    Buildings.Fluid.Actuators.Valves.TwoWayLinear iso[n](redeclare each package Medium=Medium,each m_flow_nominal=mCell,each dpValve_nominal=10000,each strokeTime=15,each y_start=0,each l=0.0001) annotation(Placement(transformation(extent={{-40,10},
              {-20,-10}})));
    Buildings.Fluid.HeatExchangers.CoolingTowers.Merkel tower[n](redeclare
        each                                                                    package Medium=Medium,each dat(Q_flow_nominal=-QCell,TCooIn_nominal=TCWSet+dTCW,TCooOut_nominal=TCWSet,TAirInWB_nominal=TCWSet-approach,dp_nominal=110000,PFan_Q_flow_nominal=-fanRatio)) annotation(Placement(transformation(extent={{7,-15},{37,15}})));
    Modelica.Blocks.Sources.RealExpression wetBulb[n](y={if isolateIdle and cmd[n+i]<0.5 then Medium.temperature(Medium.setState_phX(hot.ports[1].p,hot.ports[1].h_outflow,hot.ports[1].Xi_outflow)) else cmd[2*n+1] for i in 1:n}) annotation(Placement(transformation(extent={{-40,19},
              {-20,39}})));
    Modelica.Blocks.Sources.RealExpression pSum(y=sum(tower.PFan)) annotation(Placement(transformation(extent={{59,71},
              {79,91}})));
    Modelica.Blocks.Sources.RealExpression qSum(y=sum({(if isolateIdle and cmd[n+i]<0.5 then 0 else max(0,-tower[i].Q_flow)) for i in 1:n})) annotation(Placement(transformation(extent={{59,-69},
              {79,-49}})));
  equation
    connect(port_a,hot.ports[1]) annotation(Line(points={{-100,0},{-70,0},{-70,
            8}},                                                                               color={0,150,120}));
    connect(hot.ports[2:n+1],iso.port_a) annotation(Line(points={{-70,8},{-70,
            0},{-40,0}},                                                                              color={0,150,120}));
    connect(iso.port_b,tower.port_a) annotation(Line(points={{-20,0},{7,0}},color={0,150,120}));
    connect(tower.port_b,cold.ports[2:n+1]) annotation(Line(points={{37,0},{68,
            0},{68,10},{70,10}},                                                                     color={0,150,120}));
    connect(cold.ports[1],port_b) annotation(Line(points={{70,10},{70,0},{100,
            0}},                                                                            color={0,150,120}));
    connect(cmd[n+1:2*n],iso.y) annotation(Line(points={{-110,-61},{-30,-61},{
            -30,-12}},                                                                                   color={0,0,127},
        thickness=0));
    connect(cmd[1:n],tower.y) annotation(Line(points={{-110,-61},{-60,-61},{-60,
            -60},{4,-60},{4,12}},                                                 color={0,0,127},
        thickness=0));
    connect(wetBulb.y,tower.TWetBul) annotation(Line(points={{-19,29},{-6,29},
            {-6,6},{4,6}},                                                                    color={0,0,127},
        thickness=0));
    connect(pSum.y,P) annotation(Line(points={{80,81},{110,81}},color={0,0,127},
        thickness=0));
    connect(qSum.y,Q) annotation(Line(points={{80,-59},{110,-59}},color={0,0,127},
        thickness=0));
    nWet=sum({if cmd[n+i]>0.5 then 1 else 0 for i in 1:n});
    nDry=0;
    PWet=P;
    PDry=0;
    QWet=if isolateIdle and nWet==0 then 0 else Q;
    QDry=0;
    mWet=if nWet>0 then sum({(if isolateIdle and cmd[n+i]<0.5 then 0 else abs(tower[i].port_a.m_flow)) for i in 1:n}) else 0;
    mDry=0;
    annotation(Icon(coordinateSystem(preserveAspectRatio=false,extent={{-100,-100},{100,100}}),graphics={
          Rectangle(
            extent={{-70,60},{70,-60}},
            lineColor={0,0,255},
            pattern=LinePattern.None,
            fillColor={95,95,95},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{-101,5},{100,-4}},
            lineColor={0,0,255},
            pattern=LinePattern.None,
            fillColor={0,0,255},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{0,-4},{100,5}},
            lineColor={0,0,255},
            pattern=LinePattern.None,
            fillColor={255,0,0},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{-70,86},{70,-80}},
            lineColor={0,0,255},
            pattern=LinePattern.None,
            fillColor={95,95,95},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{-102,5},{99,-5}},
            lineColor={0,0,255},
            pattern=LinePattern.None,
            fillColor={0,0,0},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{76,-58},{100,-62}},
            lineColor={0,0,255},
            pattern=LinePattern.None,
            fillColor={0,0,127},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{76,-60},{80,-4}},
            lineColor={0,0,255},
            pattern=LinePattern.None,
            fillColor={0,0,127},
            fillPattern=FillPattern.Solid),
          Text(
           extent={{190,-6},{70,-56}},
            textColor={0,0,0},
            textString=DynamicSelect("", String(TLvg-273.15, format=".1f"))),
          Ellipse(
            extent={{-54,62},{0,50}},
            lineColor={255,255,255},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Ellipse(
            extent={{0,62},{54,50}},
            lineColor={255,255,255},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{78,82},{100,78}},
            lineColor={0,0,255},
            pattern=LinePattern.None,
            fillColor={0,0,127},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{70,56},{82,52}},
            lineColor={0,0,255},
            pattern=LinePattern.None,
            fillColor={0,0,127},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{78,54},{82,80}},
            lineColor={0,0,255},
            pattern=LinePattern.None,
            fillColor={0,0,127},
            fillPattern=FillPattern.Solid),
          Text(
            extent={{64,114},{98,76}},
            textColor={0,0,127},
            textString="PFan"),
          Rectangle(
            extent={{-100,-59},{-70,-62}},
            lineColor={0,0,255},
            pattern=LinePattern.None,
            fillColor={0,0,127},
            fillPattern=FillPattern.Solid),
          Ellipse(lineColor = {255, 255, 255}, fillColor = {255, 255, 255}, fillPattern = FillPattern.Solid, extent={{-54,62},
                {0,50}}),
          Ellipse(lineColor = {255, 255, 255}, fillColor = {255, 255, 255}, fillPattern = FillPattern.Solid, extent={{0,62},{
                54,50}}),
          Rectangle(lineColor = {0, 0, 255}, fillColor = {0, 0, 127}, pattern = LinePattern.None, fillPattern = FillPattern.Solid, extent={{78,82},
                {100,78}}),
          Rectangle(lineColor = {0, 0, 255}, fillColor = {0, 0, 127}, pattern = LinePattern.None, fillPattern = FillPattern.Solid, extent={{70,56},
                {82,52}}),
          Rectangle(lineColor = {0, 0, 255}, fillColor = {0, 0, 127}, pattern = LinePattern.None, fillPattern = FillPattern.Solid, extent={{78,54},
                {82,80}}),
          Text(
            extent={{-149,140},{151,100}},
            textColor={0,0,255},
            textString="%name")}),                                                                                                                                                                                                        Diagram(coordinateSystem(preserveAspectRatio=false,extent={{-100,-100},{100,100}})));
  end HybridWetBank;

  model DryCoolerBank "Closed dry condenser loop with parallel fan coils"
    extends RejectionBank(final kind=2);
    Buildings.Fluid.MixingVolumes.MixingVolume hot(redeclare package Medium=Medium,nPorts=n+1,m_flow_nominal=n*mCell,V=1,T_start=TCWSet+dTCW,energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) annotation(Placement(transformation(extent={{-80,8},
              {-60,28}})));
    Buildings.Fluid.MixingVolumes.MixingVolume cold(redeclare package Medium=Medium,nPorts=n+1,m_flow_nominal=n*mCell,V=1,T_start=TCWSet,energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) annotation(Placement(transformation(extent={{60,10},
              {80,30}})));
    Buildings.Fluid.Actuators.Valves.TwoWayLinear iso[n](redeclare each package Medium=Medium,each m_flow_nominal=mCell,each dpValve_nominal=10000,each strokeTime=15,each y_start=0,each l=0.0001) annotation(Placement(transformation(extent={{-40,10},
              {-20,-10}})));
    // Preserve original water-side sizing and pressure curves when increasing coil rating.
    final parameter Real dryRange(unit="K")=dTCW*dryCellCapacity/QCell;
    parameter Data.DryCoolerPerformance dryData(
      Q_flow_nominal=-dryCellCapacity,TCooIn_nominal=dryRating+dryRange,TCooOut_nominal=dryRating,
      TAirIn_nominal=dryRating-dryApproach,dp_nominal=dryBranchDP,PFan_Q_flow_nominal=-dryFanRatio);
    Buildings.Fluid.HeatExchangers.CoolingTowers.DryCooler dryCooler[n](
      redeclare each package Medium=Medium,each dat=dryData,each T_start=TCWSet,
      each energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial)
      annotation(Placement(transformation(extent={{7,-15},{37,15}})));
    Modelica.Blocks.Sources.RealExpression dryBulb[n](each y=cmd[2*n+2]) annotation(Placement(transformation(extent={{-40,19},
              {-20,39}})));
    Modelica.Blocks.Sources.RealExpression pSum(y=sum(dryCooler.PFan)) annotation(Placement(transformation(extent={{59,71},
              {79,91}})));
    Modelica.Blocks.Sources.RealExpression qSum(y=sum({-dryCooler[i].Q_flow for i in 1:n})) annotation(Placement(transformation(extent={{59,-69},
              {79,-49}})));
  equation
    connect(port_a,hot.ports[1]) annotation(Line(points={{-100,0},{-70,0},{-70,
            8}},                                                                               color={0,150,120}));
    connect(hot.ports[2:n+1],iso.port_a) annotation(Line(points={{-70,8},{-70,
            0},{-40,0}},                                                                              color={0,150,120}));
    connect(iso.port_b,dryCooler.port_a) annotation(Line(points={{-20,0},{7,0}},color={0,150,120}));
    connect(dryCooler.port_b,cold.ports[2:n+1]) annotation(Line(points={{37,0},{68,
            0},{68,10},{70,10}},                                                                     color={0,150,120}));
    connect(cold.ports[1],port_b) annotation(Line(points={{70,10},{70,0},{100,
            0}},                                                                            color={0,150,120}));
    connect(cmd[n+1:2*n],iso.y) annotation(Line(points={{-110,-61},{-30,-61},{
            -30,-12}},                                                                                   color={0,0,127},
        thickness=0));
    connect(cmd[1:n],dryCooler.y) annotation(Line(points={{-110,-61},{-60,-61},{-60,
            -60},{4,-60},{4,12}},                                                 color={0,0,127},
        thickness=0));
    connect(dryBulb.y,dryCooler.TDryBul) annotation(Line(points={{-19,29},{-6,29},
            {-6,6},{4,6}},                                                                    color={0,0,127},
        thickness=0));
    connect(pSum.y,P) annotation(Line(points={{80,81},{110,81}},color={0,0,127},
        thickness=0));
    connect(qSum.y,Q) annotation(Line(points={{80,-59},{110,-59}},color={0,0,127},
        thickness=0));
    nDry=sum({if cmd[n+i]>0.5 then 1 else 0 for i in 1:n});
    nWet=0;
    PDry=P;
    PWet=0;
    QDry=Q;
    QWet=0;
    mDry=sum({abs(dryCooler[i].port_a.m_flow) for i in 1:n});
    mWet=0;
  annotation(Icon(coordinateSystem(preserveAspectRatio=false,extent={{-100,-100},{100,100}}),
          graphics={
          Rectangle(
            extent={{-70,60},{70,-60}},
            lineColor={0,0,255},
            pattern=LinePattern.None,
            fillColor={95,95,95},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{-95,5},{106,-4}},
            lineColor={0,0,255},
            pattern=LinePattern.None,
            fillColor={0,0,255},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{6,-4},{106,5}},
            lineColor={0,0,255},
            pattern=LinePattern.None,
            fillColor={255,0,0},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{-70,86},{70,-80}},
            lineColor={0,0,255},
            pattern=LinePattern.None,
            fillColor={95,95,95},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{-96,5},{105,-5}},
            lineColor={0,0,255},
            pattern=LinePattern.None,
            fillColor={0,0,0},
            fillPattern=FillPattern.Solid),
          Text(
           extent={{196,-6},{76,-56}},
            textColor={0,0,0},
            textString=DynamicSelect("", String(TLvg-273.15, format=".1f"))),
          Ellipse(
            extent={{-48,62},{6,50}},
            lineColor={255,255,255},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Ellipse(
            extent={{6,62},{60,50}},
            lineColor={255,255,255},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Ellipse(lineColor = {255, 255, 255}, fillColor = {255, 255, 255}, fillPattern = FillPattern.Solid, extent={{-54,62},
                {0,50}}),
          Ellipse(lineColor = {255, 255, 255}, fillColor = {255, 255, 255}, fillPattern = FillPattern.Solid, extent={{-2,62},
                {52,50}}),
      Line(points={{-70,-40},{-58,-24},{-38,-48},{-19,-24},{0,-48},{19,-24},{38,
                -48},{57,-24},{70,-40}},                                                                color={255,255,
                255},                                                                                                      thickness=1),
        Text(
            extent={{-151,147},{149,107}},
            textColor={0,0,255},
            textString="%name")}),
      Diagram(coordinateSystem(preserveAspectRatio=false,extent={{-125,-105},{125,105}})));
  end DryCoolerBank;

  model HybridBank "Parallel dry cooler and Merkel tower trains on common condenser headers"
    extends RejectionBank(final kind=3);
    Control.HybridDispatch dispatch(n=n,dryApproach=dryApproach,startWet=startWet,stageStep=stageStep,hysteresisK=hysteresisK)
      annotation(Placement(transformation(extent={{-73,-81},{-43,-51}})));
    DryCoolerBank dry(redeclare package Medium=Medium,n=n,QCell=QCell,TCWSet=TCWSet,dTCW=dTCW,
      dryCellCapacity=dryCellCapacity,dryApproach=dryApproach,dryBranchDP=dryBranchDP,dryRating=dryRating,dryFanRatio=dryFanRatio)
      annotation(Placement(transformation(extent={{-20,21},{20,61}})));
    HybridWetBank wet(redeclare package Medium=Medium,n=n,QCell=QCell,TCWSet=TCWSet,dTCW=dTCW,
      approach=approach,fanRatio=fanRatio,isolateIdle=true)
      annotation(Placement(transformation(extent={{-20,-61},{20,-21}})));
    Modelica.Blocks.Math.Add sumP annotation(Placement(transformation(extent={{60,71},{80,91}})));
    Modelica.Blocks.Math.Add sumQ annotation(Placement(transformation(extent={{60,-69},{80,-49}})));
  equation
    nWet=wet.nWet;
    nDry=dry.nDry;
    QWet=wet.QWet;
    QDry=dry.QDry;
    mDry=dry.mDry;
    mWet=wet.mWet;
    PDry=dry.P;
    PWet=wet.P;
    connect(port_a,dry.port_a) annotation(Line(points={{-100,0},{-62,0},{-62,41},{-20,41}},color={0,135,130},thickness=0.75));
    connect(port_a,wet.port_a) annotation(Line(points={{-100,0},{-62,0},{-62,-41},{-20,-41}},color={0,135,130},thickness=0.75));
    connect(dry.port_b,port_b) annotation(Line(points={{20,41},{48,41},{48,0},{100,0}},color={0,135,130},thickness=0.75));
    connect(wet.port_b,port_b) annotation(Line(points={{20,-41},{48,-41},{48,0},{100,0}},color={0,135,130},thickness=0.75));
    connect(cmd,dispatch.u) annotation(Line(points={{-110,-61},{-86,-61},{-86,-66},{-74.5,-66}},color={0,0,127}));
    connect(dispatch.dryCmd,dry.cmd) annotation(Line(points={{-41.5,-58.5},{-37,-58.5},{-37,28.8},{-22,28.8}},color={0,0,127}));
    connect(dispatch.wetCmd,wet.cmd) annotation(Line(points={{-41.5,-73.5},{-29,-73.5},{-29,-53.2},{-22,-53.2}},color={0,0,127}));
    connect(dry.P,sumP.u1) annotation(Line(points={{22,57.2},{26,57.2},{26,87},{58,87}},color={0,0,127}));
    connect(wet.P,sumP.u2) annotation(Line(points={{22,-24.8},{35,-24.8},{35,75},{58,75}},color={0,0,127}));
    connect(dry.Q,sumQ.u1) annotation(Line(points={{22,29.2},{42,29.2},{42,-53},{58,-53}},color={0,0,127}));
    connect(wet.Q,sumQ.u2) annotation(Line(points={{22,-52.8},{28,-52.8},{28,-65},{58,-65}},color={0,0,127}));
    connect(sumP.y,P) annotation(Line(points={{81,81},{110,81}},color={0,0,127}));
    connect(sumQ.y,Q) annotation(Line(points={{81,-59},{110,-59}},color={0,0,127}));

    annotation(
      Icon(
        coordinateSystem(
          preserveAspectRatio=false,
          extent={{-100,-100},{100,100}}),
        graphics={
          Rectangle(
            extent={{-36,86},{34,26}},
            lineColor={0,0,255},
            pattern=LinePattern.None,
            fillColor={95,95,95},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{-51.5,58.5},{49,54}},
            lineColor={0,0,255},
            pattern=LinePattern.None,
            fillColor={0,0,255},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{-1,54},{49,58.5}},
            lineColor={0,0,255},
            pattern=LinePattern.None,
            fillColor={255,0,0},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{-36,101},{34,18}},
            lineColor={0,0,255},
            pattern=LinePattern.None,
            fillColor={95,95,95},
            fillPattern=FillPattern.Solid),
          Text(
            extent={{94,53},{34,28}},
            textColor={0,0,0},
            textString=DynamicSelect("", String(TLvg-273.15, format=".1f"))),
          Ellipse(
            extent={{-28,87},{-1,81}},
            lineColor={255,255,255},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Ellipse(
            extent={{-1,87},{26,81}},
            lineColor={255,255,255},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Ellipse(
            extent={{-28,87},{-1,81}},
            lineColor={255,255,255},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Ellipse(
            extent={{-2,87},{25,81}},
            lineColor={255,255,255},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Line(
            points={{-36,36},{-30,44},{-20,32},{-10.5,44},{-1,32},{8.5,44},{18,
                32},{27.5,44},{34,36}},
            color={255,255,255},
            thickness=0.5),
          Rectangle(
            extent={{-34,-30},{36,-90}},
            lineColor={0,0,255},
            pattern=LinePattern.None,
            fillColor={95,95,95},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{-49.5,-57.5},{51,-62}},
            lineColor={0,0,255},
            pattern=LinePattern.None,
            fillColor={0,0,255},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{1,-62},{51,-57.5}},
            lineColor={0,0,255},
            pattern=LinePattern.None,
            fillColor={255,0,0},
            fillPattern=FillPattern.Solid),
          Rectangle(
            extent={{-34,-17},{36,-100}},
            lineColor={0,0,255},
            pattern=LinePattern.None,
            fillColor={95,95,95},
            fillPattern=FillPattern.Solid),
          Text(
            extent={{96,-63},{36,-88}},
            textColor={0,0,0},
            textString=DynamicSelect("", String(TLvg-273.15, format=".1f"))),
          Ellipse(
            extent={{-26,-29},{1,-35}},
            lineColor={255,255,255},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Ellipse(
            extent={{1,-29},{28,-35}},
            lineColor={255,255,255},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Ellipse(
            extent={{-26,-29},{1,-35}},
            lineColor={255,255,255},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
          Ellipse(
            extent={{0,-29},{27,-35}},
            lineColor={255,255,255},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid),
        Text(
            extent={{-153,153},{147,113}},
            textColor={0,0,255},
            textString="%name"),
          Rectangle(
            extent={{-60,10},{60,-10}},
            lineColor={0,0,0},
            fillColor={0,127,255},
            fillPattern=FillPattern.HorizontalCylinder,
            origin={-60,-2},
            rotation=90),
          Rectangle(
            extent={{-100,10},{-64,-10}},
            lineColor={0,0,0},
            fillColor={0,127,255},
            fillPattern=FillPattern.HorizontalCylinder),
          Rectangle(
            extent={{-60,10},{60,-10}},
            lineColor={0,0,0},
            fillColor={0,127,255},
            fillPattern=FillPattern.HorizontalCylinder,
            origin={60,-2},
            rotation=90),
          Rectangle(
            extent={{64,10},{100,-10}},
            lineColor={0,0,0},
            fillColor={0,127,255},
            fillPattern=FillPattern.HorizontalCylinder)}),
      Diagram(
        coordinateSystem(
          preserveAspectRatio=false,
          extent={{-125,-105},{125,105}})));
  end HybridBank;
end BaselineComponents;
