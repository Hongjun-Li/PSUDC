within PSUDC;
package BaselineComponents "Equipment models (equivalent banks for fast annual simulation)"
  extends Modelica.Icons.Package;

  model DataCenter "100 % of IT electrical load rejected to facility water"
    replaceable package Medium=Buildings.Media.Water;
    parameter Modelica.Units.SI.MassFlowRate m_flow_nominal;
    parameter Modelica.Units.SI.PressureDifference dp_nominal;
    parameter Modelica.Units.SI.Power Q_flow_nominal=20e6;
    parameter Modelica.Units.SI.Temperature T_start;
    parameter Modelica.Units.SI.Time tau=30;
    Modelica.Fluid.Interfaces.FluidPort_a port_a(redeclare package Medium=Medium)
      annotation(Placement(transformation(extent={{-110,-10},{-90,10}})));
    Modelica.Fluid.Interfaces.FluidPort_b port_b(redeclare package Medium=Medium)
      annotation(Placement(transformation(extent={{90,-10},{110,10}})));
    Modelica.Blocks.Interfaces.RealInput P_IT(unit="W")
      annotation(Placement(transformation(extent={{-140,40},{-100,80}})));
    Buildings.Fluid.HeatExchangers.HeaterCooler_u heater(redeclare package Medium=Medium,
      m_flow_nominal=m_flow_nominal,dp_nominal=dp_nominal,Q_flow_nominal=Q_flow_nominal,
      energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,T_start=T_start,tau=tau);
  equation
    heater.u=P_IT/Q_flow_nominal;
    connect(port_a,heater.port_a);
    connect(heater.port_b,port_b);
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
            textString="%name")}));
  end DataCenter;

  partial model RejectionBank "Common condenser-side heat-rejection interface"
    replaceable package Medium=Buildings.Media.Water;
    parameter Integer n(min=1)=5;
    Modelica.Blocks.Interfaces.RealInput cmd[2*n+3] "Fan[n], enabled[n], wet bulb, dry bulb, measured CW supply"
      annotation(Placement(transformation(extent={{-120,-71},{-100,-51}})));
    parameter Real QCell=4.899e6, TCWSet=302.5944444, dTCW=10*5/9, approach=7*5/9, fanRatio=0.02;
    final parameter Real mCell=QCell/(4190*dTCW);
    Modelica.Fluid.Interfaces.FluidPort_a port_a(redeclare package Medium=Medium)
      annotation(Placement(transformation(extent={{-110,-10},{-90,10}})));
    Modelica.Fluid.Interfaces.FluidPort_b port_b(redeclare package Medium=Medium)
      annotation(Placement(transformation(extent={{90,-10},{110,10}})));
    Modelica.Blocks.Interfaces.RealOutput P annotation(Placement(transformation(extent={{100,71},{120,91}})));
    Modelica.Blocks.Interfaces.RealOutput Q annotation(Placement(transformation(extent={{100,-69},{120,-49}})));
    parameter Integer kind(min=1,max=3) "1 evaporative, 2 dry, 3 hybrid";
    parameter Modelica.Units.SI.HeatFlowRate dryCellCapacity(min=1)=5.4e6;
    parameter Real dryApproach(unit="K",min=1)=5;
    parameter Real dryFanRatio(min=0)=0.04;
    parameter Real dryBranchDP(unit="Pa",min=1)=110000;
    parameter Real dryRating(unit="K")=311.15;
    parameter Real startWet(unit="K")=304.15;
    parameter Real stageStep(unit="K",min=0.1)=1.5;
    parameter Real hysteresisK(unit="K",min=0.1)=1.25;
    parameter Real stressStart=0, stressStop=0 "Water-restriction window [s]";
    parameter Integer nWetStress=n "Maximum wet cells in the window";
    output Modelica.Units.SI.Power PWet, PDry;
    output Modelica.Units.SI.HeatFlowRate QWet, QDry;
    output Modelica.Units.SI.MassFlowRate mWet, mDry;
    output Integer nWet, nDry;
    annotation(Icon(coordinateSystem(preserveAspectRatio=false,extent={{-100,-100},{100,100}})));
  end RejectionBank;

  model EquivalentWetBank "One representative Merkel cell scaled by active count (evaporative)"
    extends RejectionBank(final kind=1);
    parameter Boolean isolateIdle=false "Close wet air path when no cell enabled (hybrid)";
    Buildings.Fluid.MixingVolumes.MixingVolume hot(redeclare package Medium=Medium,nPorts=2,
      m_flow_nominal=n*mCell,V=1,T_start=TCWSet+dTCW,energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial);
    Buildings.Fluid.MixingVolumes.MixingVolume cold(redeclare package Medium=Medium,nPorts=2,
      m_flow_nominal=n*mCell,V=1,T_start=TCWSet,energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial);
    Buildings.Fluid.BaseClasses.MassFlowRateMultiplier divideFlow(redeclare package Medium=Medium,use_input=true);
    Buildings.Fluid.BaseClasses.MassFlowRateMultiplier restoreFlow(redeclare package Medium=Medium,use_input=true);
    Buildings.Fluid.Actuators.Valves.TwoWayLinear iso(redeclare package Medium=Medium,m_flow_nominal=mCell,
      dpValve_nominal=10000,strokeTime=15,y_start=0,l=0.0001);
    Buildings.Fluid.HeatExchangers.CoolingTowers.Merkel tower(redeclare package Medium=Medium,
      dat(Q_flow_nominal=-QCell,TCooIn_nominal=TCWSet+dTCW,TCooOut_nominal=TCWSet,
        TAirInWB_nominal=TCWSet-approach,dp_nominal=110000,PFan_Q_flow_nominal=-fanRatio),
      energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,T_start=TCWSet);
    output Integer nCommanded=sum({if cmd[n+i]>0.5 then 1 else 0 for i in 1:n});
    output Boolean waterRestricted=time>=stressStart and time<stressStop;
    output Real flowScale=max(1,nWet);
    output Real fanCommand=sum({if cmd[n+i]>0.5 then cmd[i] else 0.0 for i in 1:n})/max(1,nCommanded);
  equation
    nWet=if waterRestricted and nCommanded>0 then max(1,min(nCommanded,nWetStress)) else nCommanded;
    nDry=0;
    divideFlow.u=1.0/flowScale;
    connect(divideFlow.uInv,restoreFlow.u);
    connect(port_a,hot.ports[1]);
    connect(hot.ports[2],divideFlow.port_a);
    connect(divideFlow.port_b,iso.port_a);
    connect(iso.port_b,tower.port_a);
    connect(tower.port_b,restoreFlow.port_a);
    connect(restoreFlow.port_b,cold.ports[2]);
    connect(cold.ports[1],port_b);
    iso.y=if nWet>0 then 1 else 0;
    tower.y=fanCommand;
    tower.TWetBul=if isolateIdle and nWet==0 then
      Medium.temperature(Medium.setState_phX(hot.ports[1].p,hot.ports[1].h_outflow,hot.ports[1].Xi_outflow))
      else cmd[2*n+1];
    P=nWet*tower.PFan;
    Q=if nWet>0 then nWet*max(0,-tower.Q_flow) else 0;
    PWet=P;
    QWet=Q;
    mWet=if nWet>0 then abs(port_a.m_flow) else 0;
    PDry=0;
    QDry=0;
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
            textString="%name")}));
  end EquivalentWetBank;

  model EquivalentDryBank "One representative dry cooler scaled by active count"
    extends RejectionBank(final kind=2);
    Buildings.Fluid.MixingVolumes.MixingVolume hot(redeclare package Medium=Medium,nPorts=2,
      m_flow_nominal=n*mCell,V=1,T_start=TCWSet+dTCW,energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial);
    Buildings.Fluid.MixingVolumes.MixingVolume cold(redeclare package Medium=Medium,nPorts=2,
      m_flow_nominal=n*mCell,V=1,T_start=TCWSet,energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial);
    Buildings.Fluid.BaseClasses.MassFlowRateMultiplier divideFlow(redeclare package Medium=Medium,use_input=true);
    Buildings.Fluid.BaseClasses.MassFlowRateMultiplier restoreFlow(redeclare package Medium=Medium,use_input=true);
    Buildings.Fluid.Actuators.Valves.TwoWayLinear iso(redeclare package Medium=Medium,m_flow_nominal=mCell,
      dpValve_nominal=10000,strokeTime=15,y_start=0,l=0.0001);
    final parameter Real dryRange(unit="K")=dTCW*dryCellCapacity/QCell;
    parameter Data.DryCoolerPerformance dryData(
      Q_flow_nominal=-dryCellCapacity,TCooIn_nominal=dryRating+dryRange,TCooOut_nominal=dryRating,
      TAirIn_nominal=dryRating-dryApproach,dp_nominal=dryBranchDP,PFan_Q_flow_nominal=-dryFanRatio);
    Buildings.Fluid.HeatExchangers.CoolingTowers.DryCooler cell(redeclare package Medium=Medium,
      dat=dryData,T_start=TCWSet,energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial);
    output Real flowScale=max(1,nDry);
    output Real fanCommand=sum({if cmd[n+i]>0.5 then cmd[i] else 0.0 for i in 1:n})/flowScale;
  equation
    nDry=sum({if cmd[n+i]>0.5 then 1 else 0 for i in 1:n});
    nWet=0;
    divideFlow.u=1.0/flowScale;
    connect(divideFlow.uInv,restoreFlow.u);
    connect(port_a,hot.ports[1]);
    connect(hot.ports[2],divideFlow.port_a);
    connect(divideFlow.port_b,iso.port_a);
    connect(iso.port_b,cell.port_a);
    connect(cell.port_b,restoreFlow.port_a);
    connect(restoreFlow.port_b,cold.ports[2]);
    connect(cold.ports[1],port_b);
    iso.y=if nDry>0 then 1 else 0;
    cell.y=fanCommand;
    cell.TDryBul=cmd[2*n+2];
    P=nDry*cell.PFan;
    Q=-flowScale*cell.Q_flow;
    PDry=P;
    QDry=Q;
    mDry=abs(port_a.m_flow);
    PWet=0;
    QWet=0;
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
            textString="%name")}));
  end EquivalentDryBank;

  model HybridEquivalentBanks "Parallel dry-cooler and Merkel trains on common CW headers"
    extends RejectionBank(final kind=3);
    Control.HybridDispatch dispatch(n=n,dryApproach=dryApproach,startWet=startWet,stageStep=stageStep,
      hysteresisK=hysteresisK,stressStart=stressStart,stressStop=stressStop,nWetStress=nWetStress)
      annotation(Placement(transformation(extent={{-75,-80},{-45,-50}})));
    EquivalentDryBank dry(redeclare package Medium=Medium,n=n,QCell=QCell,TCWSet=TCWSet,dTCW=dTCW,
      dryCellCapacity=dryCellCapacity,dryApproach=dryApproach,dryBranchDP=dryBranchDP,
      dryRating=dryRating,dryFanRatio=dryFanRatio)
      annotation(Placement(transformation(extent={{-20,20},{20,60}})));
    EquivalentWetBank wet(redeclare package Medium=Medium,n=n,QCell=QCell,TCWSet=TCWSet,dTCW=dTCW,
      approach=approach,fanRatio=fanRatio,isolateIdle=true)
      annotation(Placement(transformation(extent={{-20,-60},{20,-20}})));
  equation
    nWet=wet.nWet;
    nDry=dry.nDry;
    QWet=wet.QWet;
    QDry=dry.QDry;
    mDry=dry.mDry;
    mWet=wet.mWet;
    PDry=dry.P;
    PWet=wet.P;
    P=dry.P+wet.P;
    Q=dry.Q+wet.Q;
    connect(port_a,dry.port_a) annotation(Line(points={{-100,0},{-60,0},{-60,40},{-20,40}},color={0,140,72},thickness=0.5));
    connect(port_a,wet.port_a) annotation(Line(points={{-100,0},{-60,0},{-60,-40},{-20,-40}},color={0,140,72},thickness=0.5));
    connect(dry.port_b,port_b) annotation(Line(points={{20,40},{60,40},{60,0},{100,0}},color={0,140,72},thickness=0.5));
    connect(wet.port_b,port_b) annotation(Line(points={{20,-40},{60,-40},{60,0},{100,0}},color={0,140,72},thickness=0.5));
    connect(cmd,dispatch.u) annotation(Line(points={{-110,-61},{-94,-61},{-94,-65},{-78,-65}},color={0,0,127}));
    connect(dispatch.dryCmd,dry.cmd) annotation(Line(points={{-43.5,-57.5},{-32.75,-57.5},{-32.75,27.8},{-22,27.8}},color={0,0,127}));
    connect(dispatch.wetCmd,wet.cmd) annotation(Line(points={{-43.5,-72.5},{-32.75,-72.5},{-32.75,-52.2},{-22,-52.2}},color={0,0,127}));
    annotation(Icon(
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
            fillPattern=FillPattern.HorizontalCylinder)}));
  end HybridEquivalentBanks;

  model EquivalentPumpBank "N identical pumps at common speed in one representative branch"
    replaceable package Medium=Buildings.Media.Water;
    parameter Integer n(min=1)=7;
    Modelica.Blocks.Interfaces.RealInput cmd[2*n] "Speed[n], enable[n]";
    parameter Real mUnit=1710*0.0000630901964*997, head=55*2989, eta=0.85*0.94;
    parameter Real T_start=286.4833333;
    Modelica.Fluid.Interfaces.FluidPort_a port_a(redeclare package Medium=Medium);
    Modelica.Fluid.Interfaces.FluidPort_b port_b(redeclare package Medium=Medium);
    Modelica.Blocks.Interfaces.RealOutput P;
    Buildings.Fluid.MixingVolumes.MixingVolume suction(redeclare package Medium=Medium,nPorts=2,
      m_flow_nominal=n*mUnit,V=1,T_start=T_start,energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial);
    Buildings.Fluid.MixingVolumes.MixingVolume discharge(redeclare package Medium=Medium,nPorts=2,
      m_flow_nominal=n*mUnit,V=1,T_start=T_start,energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial);
    Buildings.Fluid.Movers.SpeedControlled_y pum(redeclare package Medium=Medium,
      per(pressure(V_flow={0,mUnit/997,1.5*mUnit/997},dp={1.3*head,head,0}),
        etaHydMet=Buildings.Fluid.Movers.BaseClasses.Types.HydraulicEfficiencyMethod.Efficiency_VolumeFlowRate,
        powerOrEfficiencyIsHydraulic=false,efficiency(V_flow={0,mUnit/997,1.5*mUnit/997},eta={0.20,eta,0.25})),
      addPowerToMedium=false);
    Buildings.Fluid.Actuators.Valves.TwoWayLinear iso(redeclare package Medium=Medium,m_flow_nominal=mUnit,
      dpValve_nominal=10000,strokeTime=15,y_start=0,l=0.0001);
    Buildings.Fluid.BaseClasses.MassFlowRateMultiplier divideFlow(redeclare package Medium=Medium,use_input=true);
    Buildings.Fluid.BaseClasses.MassFlowRateMultiplier restoreFlow(redeclare package Medium=Medium,use_input=true);
    output Integer nStandard=sum({if cmd[n+i]>0.5 then 1 else 0 for i in 1:n});
    output Real flowScale=max(1,nStandard);
    output Real speedCommand=sum({if cmd[n+i]>0.5 then cmd[i] else 0.0 for i in 1:n})/flowScale;
  equation
    divideFlow.u=1.0/flowScale;
    connect(divideFlow.uInv,restoreFlow.u);
    connect(port_a,suction.ports[1]);
    connect(suction.ports[2],divideFlow.port_a);
    connect(divideFlow.port_b,pum.port_a);
    connect(pum.port_b,iso.port_a);
    connect(iso.port_b,restoreFlow.port_a);
    connect(restoreFlow.port_b,discharge.ports[2]);
    connect(discharge.ports[1],port_b);
    pum.y=speedCommand;
    iso.y=if nStandard>0 then 1 else 0;
    P=flowScale*pum.P;
  end EquivalentPumpBank;

  model OPumpCurve "Algebraic N-pump bank: common VFD speed, equal flow sharing"
    replaceable package Medium=Buildings.Media.Water;
    parameter Integer n(min=1)=7;
    Modelica.Blocks.Interfaces.RealInput cmd[2*n] "Speed[n], enable[n]";
    parameter Real mUnit=1710*0.0000630901964*997, head=55*2989, eta=0.85*0.94;
    parameter Real tauDrive(unit="s",min=1)=10;
    Modelica.Fluid.Interfaces.FluidPort_a port_a(redeclare package Medium=Medium);
    Modelica.Fluid.Interfaces.FluidPort_b port_b(redeclare package Medium=Medium);
    Modelica.Blocks.Interfaces.RealOutput P;
    output Integer nStandard=sum({if cmd[n+i]>0.5 then 1 else 0 for i in 1:n});
    final parameter Real rho(unit="kg/m3")=997;
    Real speed(start=0,fixed=true);
    Real request=sum({if cmd[n+i]>0.5 then cmd[i] else 0.0 for i in 1:n})/max(1,nStandard);
    Real opening(start=0,fixed=true);
    Real effectiveOpening=0.0001+0.9999*noEvent(min(1,max(0,opening)));
    Real q "Individual flow / rated flow";
    Real excess;
    Real rise(unit="Pa");
    Real valveLoss(unit="Pa");
    Real efficiency;
    Real relativeFlow;
  equation
    der(speed)=(request-speed)/tauDrive;
    der(opening)=((if nStandard>0 then 1 else 0)-opening)/5;
    port_a.m_flow+port_b.m_flow=0;
    port_b.h_outflow=inStream(port_a.h_outflow);
    port_a.h_outflow=inStream(port_b.h_outflow);
    port_b.Xi_outflow=inStream(port_a.Xi_outflow);
    port_a.Xi_outflow=inStream(port_b.Xi_outflow);
    port_b.C_outflow=inStream(port_a.C_outflow);
    port_a.C_outflow=inStream(port_b.C_outflow);
    q=port_a.m_flow/(max(1,nStandard)*mUnit);
    excess=noEvent(max(0,q-speed));
    rise=head*(1.3*speed^2-0.18*speed*q-0.12*q*noEvent(abs(q))-3.04*excess^2);
    valveLoss=10000*q*sqrt(q*q+1e-6*effectiveOpening^2)/effectiveOpening^2;
    port_b.p-port_a.p=rise-valveLoss;
    relativeFlow=noEvent(min(1.5,max(0,q/max(0.01,speed))));
    efficiency=noEvent(if relativeFlow<=1 then eta-(eta-0.20)*(1-relativeFlow)^2
      else eta-(eta-0.25)*(2*(relativeFlow-1))^2);
    P=noEvent(max(0,port_a.m_flow)*max(0,rise))/(rho*efficiency);
  end OPumpCurve;

  model PumpBank "Selectable: algebraic curve (fast) or equivalent Buildings mover"
    replaceable package Medium=Buildings.Media.Water;
    parameter Integer n(min=1)=7;
    parameter Real mUnit=1710*0.0000630901964*997, head=55*2989, eta=0.85*0.94;
    parameter Real T_start=286.4833333;
    parameter Boolean light=true annotation(Evaluate=true);
    Modelica.Blocks.Interfaces.RealInput cmd[2*n] "Speed[n], enable[n]"
      annotation(Placement(transformation(extent={{-120,51},{-100,71}})));
    Modelica.Fluid.Interfaces.FluidPort_a port_a(redeclare package Medium=Medium)
      annotation(Placement(transformation(extent={{-110,-10},{-90,10}})));
    Modelica.Fluid.Interfaces.FluidPort_b port_b(redeclare package Medium=Medium)
      annotation(Placement(transformation(extent={{90,-10},{110,10}})));
    Modelica.Blocks.Interfaces.RealOutput P annotation(Placement(transformation(extent={{100,79},{120,99}})));
    OPumpCurve curve(redeclare package Medium=Medium,n=n,mUnit=mUnit,head=head,eta=eta) if light;
    EquivalentPumpBank original(redeclare package Medium=Medium,n=n,mUnit=mUnit,head=head,eta=eta,
      T_start=T_start) if not light;
  equation
    connect(port_a,curve.port_a);
    connect(curve.port_b,port_b);
    connect(cmd,curve.cmd);
    connect(curve.P,P);
    connect(port_a,original.port_a);
    connect(original.port_b,port_b);
    connect(cmd,original.cmd);
    connect(original.P,P);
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
            textString="%name")}));
  end PumpBank;

  model EquivalentTemperedPlant
    "One representative chiller (scaled by running count) + WSE + local CW recycle"
    replaceable package Medium1=Buildings.Media.Water;
    replaceable package Medium2=Buildings.Media.Water;
    parameter Integer numChi(min=1)=5;
    parameter Data.BaselineChillerData dataChi;
    parameter Real m1_flow_chi_nominal,m2_flow_chi_nominal,m1_flow_wse_nominal,m2_flow_wse_nominal;
    parameter Real T1_start,T2_start,eta;
    parameter Boolean allowRecycle=true;
    parameter Real recycleFlowTau(unit="s",min=1)=10;
    parameter Real recycleHeatTau(unit="s",min=0.1)=2;
    parameter Real mixTarget(unit="K")=297.65;
    parameter Real basePower(unit="W")=767275;
    Modelica.Fluid.Interfaces.FluidPort_a port_a1(redeclare package Medium=Medium1);
    Modelica.Fluid.Interfaces.FluidPort_b port_b1(redeclare package Medium=Medium1);
    Modelica.Fluid.Interfaces.FluidPort_a port_a2(redeclare package Medium=Medium2);
    Modelica.Fluid.Interfaces.FluidPort_b port_b2(redeclare package Medium=Medium2);
    Modelica.Blocks.Interfaces.BooleanInput on[numChi+1];
    Modelica.Blocks.Interfaces.RealInput TSet(unit="K"),yVal5,yVal6,deltaPower(unit="W");
    output Integer countOn=sum({if on[i] then 1 else 0 for i in 1:numChi});
    output Real mult=max(1,countOn);
    output Real powChi[numChi](each unit="W")={if on[i] then chiPar.P[1] else 0 for i in 1:numChi};
    output Real TCHWSupWSE(unit="K")=senTem.T;
    Buildings.Applications.BaseClasses.Equipment.ElectricChillerParallel chiPar(
      redeclare package Medium1=Medium1,redeclare package Medium2=Medium2,
      num=1,yValve_start={0.0},per={dataChi},m1_flow_nominal=m1_flow_chi_nominal,m2_flow_nominal=m2_flow_chi_nominal,
      dp1_nominal=110000,dp2_nominal=150000,dpValve_nominal={10000,10000},
      rhoStd={Medium1.density_pTX(101325,277.15,Medium1.X_default),Medium2.density_pTX(101325,277.15,Medium2.X_default)},
      use_strokeTime=true,strokeTime=15,T1_start=T1_start,T2_start=T2_start,
      energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial);
    Buildings.Applications.DataCenters.ChillerCooled.Equipment.WatersideEconomizer wse(
      redeclare package Medium1=Medium1,redeclare package Medium2=Medium2,
      m1_flow_nominal=m1_flow_wse_nominal,m2_flow_nominal=m2_flow_wse_nominal,
      dp1_nominal=100000,dp2_nominal=30000,dpValve_nominal={10000,8000},
      rhoStd={Medium1.density_pTX(101325,277.15,Medium1.X_default),Medium2.density_pTX(101325,277.15,Medium2.X_default)},
      use_controller=true,controllerType=Modelica.Blocks.Types.SimpleController.PI,
      k=0.35,Ti=60,eta=eta,yValWSE_start=0,yThrWayVal_start=0,tauThrWayVal=10,use_strokeTime=true,strokeTime=15,
      T_start=T2_start,energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial);
    Buildings.Fluid.Sensors.TemperatureTwoPort senTem(redeclare package Medium=Medium2,
      m_flow_nominal=m2_flow_wse_nominal,T_start=T2_start);
    Buildings.Fluid.Actuators.Valves.TwoWayLinear val5(redeclare package Medium=Medium2,
      m_flow_nominal=numChi*m2_flow_chi_nominal,dpValve_nominal=6000,use_strokeTime=true,strokeTime=15);
    Buildings.Fluid.Actuators.Valves.TwoWayLinear val6(redeclare package Medium=Medium2,
      m_flow_nominal=m2_flow_wse_nominal,dpValve_nominal=6500,use_strokeTime=true,strokeTime=15);
    Buildings.Fluid.FixedResistances.Junction jun3(redeclare package Medium=Medium2,
      m_flow_nominal={numChi*m2_flow_chi_nominal,-numChi*m2_flow_chi_nominal,m2_flow_wse_nominal},
      dp_nominal={0,0,0},T_start=T2_start,energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial);
    Buildings.Fluid.BaseClasses.MassFlowRateMultiplier conIn(redeclare package Medium=Medium1,use_input=true),
      conOut(redeclare package Medium=Medium1,use_input=true);
    Buildings.Fluid.BaseClasses.MassFlowRateMultiplier evaIn(redeclare package Medium=Medium2,use_input=true),
      evaOut(redeclare package Medium=Medium2,use_input=true);
    Buildings.Fluid.Sensors.MassFlowRate conFeed(redeclare package Medium=Medium1),
      conReturn(redeclare package Medium=Medium1);
    Buildings.Fluid.Movers.FlowControlled_m_flow recyclePump(
      redeclare package Medium=Medium1,m_flow_nominal=numChi*m1_flow_chi_nominal,
      dp_nominal=150000,dpMax=450000,nominalValuesDefineDefaultPressureCurve=true,
      use_riseTime=false,addPowerToMedium=false,energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState);
    Buildings.Fluid.HeatExchangers.HeaterCooler_u recHeat(
      redeclare package Medium=Medium1,m_flow_nominal=numChi*m1_flow_chi_nominal,
      Q_flow_nominal=numChi*basePower,dp_nominal=0,
      energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,tau=recycleHeatTau,T_start=T1_start);
    output Real mixedK(unit="K")=Medium1.temperature(Medium1.setState_phX(chiPar.port_a1.p,
      inStream(chiPar.port_a1.h_outflow),inStream(chiPar.port_a1.Xi_outflow)));
    output Real sourceK(unit="K")=Medium1.temperature(Medium1.setState_phX(port_a1.p,
      inStream(port_a1.h_outflow),inStream(port_a1.Xi_outflow)));
    output Real flowChi(unit="kg/s")=conIn.port_a.m_flow;
    output Real recycleRatio(start=0,fixed=true);
    output Real filteredChiFlow(unit="kg/s",start=0,fixed=true);
    Boolean active=countOn>0;
    output Real recycleFlow(unit="kg/s")=if allowRecycle and active then
      noEvent(min(recycleRatio*max(0,filteredChiFlow),0.96*max(0,flowChi))) else 0;
    output Real returnedPower(unit="W")=deltaPower*recycleFlow/noEvent(max(0.1,flowChi));
    Real desired;
  equation
    der(filteredChiFlow)=(noEvent(max(0,flowChi))-filteredChiFlow)/recycleFlowTau;
    desired=if allowRecycle and active then noEvent(min(0.96,max(0,recycleRatio+
      0.08*(mixTarget-mixedK)))) else 0;
    der(recycleRatio)=(desired-recycleRatio)/4;
    conIn.u=1.0/mult;
    evaIn.u=1.0/mult;
    connect(conIn.uInv,conOut.u);
    connect(evaIn.uInv,evaOut.u);
    chiPar.on[1]=active;
    wse.on[1]=on[numChi+1];
    chiPar.TSet=TSet;
    wse.TSet=TSet;
    val5.y=yVal5;
    val6.y=yVal6;
    recyclePump.m_flow_in=recycleFlow;
    recHeat.u=returnedPower/(numChi*basePower);
    connect(port_a1,wse.port_a1);
    connect(port_a1,conFeed.port_a);
    connect(conFeed.port_b,conIn.port_a);
    connect(recHeat.port_b,conIn.port_a);
    connect(conIn.port_b,chiPar.port_a1);
    connect(chiPar.port_b1,conOut.port_a);
    connect(conOut.port_b,recyclePump.port_a);
    connect(conOut.port_b,conReturn.port_a);
    connect(conReturn.port_b,port_b1);
    connect(wse.port_b1,port_b1);
    connect(recyclePump.port_b,recHeat.port_a);
    connect(port_a2,wse.port_a2);
    connect(port_a2,val5.port_a);
    connect(val5.port_b,jun3.port_1);
    connect(wse.port_b2,senTem.port_a);
    connect(senTem.port_b,jun3.port_3);
    connect(jun3.port_2,val6.port_a);
    connect(jun3.port_2,evaIn.port_a);
    connect(evaIn.port_b,chiPar.port_a2);
    connect(chiPar.port_b2,evaOut.port_a);
    connect(evaOut.port_b,port_b2);
    connect(val6.port_b,port_b2);
  end EquivalentTemperedPlant;

  model ChillerPlant
    "Five equal chillers (workbook kW/ton curve + CW lift correction) with integrated primary WSE"
    import SI=Modelica.Units.SI;
    replaceable package Medium=Buildings.Media.Water;
    parameter Integer n(min=1)=5;
    parameter Data.BaselineChillerData chiData;
    parameter Boolean normalizeExcelPower=true "Anchor full load to 767.275 kW";
    parameter SI.Temperature TCHWSet=279.8166667, TCWSet=302.5944444;
    parameter SI.MassFlowRate mCW=650, mCHW=550;
    parameter Real epsWSE=0.83;
    parameter Boolean allowRecycle=true;
    parameter SI.Temperature mixTarget=297.65;
    Modelica.Fluid.Interfaces.FluidPort_a con_a(redeclare package Medium=Medium)
      annotation(Placement(transformation(extent={{90,-70},{110,-50}})));
    Modelica.Fluid.Interfaces.FluidPort_b con_b(redeclare package Medium=Medium)
      annotation(Placement(transformation(extent={{-110,-70},{-90,-50}})));
    Modelica.Fluid.Interfaces.FluidPort_a eva_a(redeclare package Medium=Medium)
      annotation(Placement(transformation(extent={{-110,45},{-90,65}})));
    Modelica.Fluid.Interfaces.FluidPort_b eva_b(redeclare package Medium=Medium)
      annotation(Placement(transformation(extent={{90,45},{110,65}})));
    Modelica.Blocks.Interfaces.BooleanInput cmd[2*n+1] "Requests, trips/outages and WSE enable"
      annotation(Placement(transformation(extent={{-120,6},{-100,26}})));
    EquivalentTemperedPlant plant(allowRecycle=allowRecycle,mixTarget=mixTarget,
      basePower=Data.baselineReferencePower,
      redeclare package Medium1=Medium,redeclare package Medium2=Medium,
      numChi=n,dataChi=chiData,
      m1_flow_chi_nominal=chiData.mCon_flow_nominal,m2_flow_chi_nominal=chiData.mEva_flow_nominal,
      m1_flow_wse_nominal=mCW,m2_flow_wse_nominal=mCHW,
      eta=epsWSE,T1_start=TCWSet,T2_start=TCHWSet+6.67);
    Buildings.Fluid.HeatExchangers.HeaterCooler_u balance(
      redeclare package Medium=Medium,m_flow_nominal=n*chiData.mCon_flow_nominal+mCW,
      Q_flow_nominal=n*Data.baselineReferencePower,dp_nominal=0,
      energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState) "Applies curve-minus-EIR power to the condenser";
    final parameter Real a[5]=Data.baselineOriginalKWton;
    final parameter Real tons=-chiData.QEva_flow_nominal/3516.85284;
    final parameter Real scaleP=if normalizeExcelPower then Data.baselineReferencePower/(1000*tons*sum(a)) else 1;
    output Boolean running[n], fault[n](each start=false,each fixed=true);
    output Integer nRun=sum({if running[i] then 1 else 0 for i in 1:n});
    output Real enteringCW_C=(if nRun>0 then plant.mixedK else plant.sourceK)-273.15;
    output Real capacityFactor=chiData.capFunT[1]+chiData.capFunT[4]*enteringCW_C;
    output Real PLR=noEvent(max(0,-plant.chiPar.chi[1].QEva_flow/(-chiData.QEva_flow_nominal)));
    output Real x=noEvent(min(1,max(0.1,PLR)));
    output Real refC=(65-32+40*noEvent(max(0,x-0.5)))*5/9 "Workbook CW temperature along the curve";
    output Real powerFactor=(chiData.EIRFunT[1]+chiData.EIRFunT[4]*enteringCW_C)/(chiData.EIRFunT[1]+chiData.EIRFunT[4]*refC);
    output SI.Power rawW=1000*tons*scaleP*PLR*(a[1]+x*(a[2]+x*(a[3]+x*(a[4]+x*a[5])))) "Workbook curve, one machine";
    output SI.Power machineW=rawW*powerFactor;
    output SI.Power P=nRun*machineW;
    output SI.HeatFlowRate Q=nRun*max(0,-plant.chiPar.chi[1].QEva_flow);
    output SI.MassFlowRate mWSE=plant.wse.port_a2.m_flow, mCWBranch=plant.wse.port_a1.m_flow;
    output SI.HeatFlowRate freeHeat=plant.wse.heaExc.hex.Q1_flow "Heat received by CW in the WSE";
    output Boolean flowLow=nRun>0 and (plant.chiPar.chi[1].port_a1.m_flow<0.25*chiData.mCon_flow_nominal or
      plant.chiPar.chi[1].port_a2.m_flow<0.25*chiData.mEva_flow_nominal);
    discrete SI.Time tLowFlow(start=0,fixed=true);
    Boolean flowOverdue;
  equation
    for i in 1:n loop
      running[i]=cmd[i] and not cmd[n+i] and not fault[i];
    end for;
    // Loss of proven flow for 30 s latches a fault on every running unit (shared representative branch).
    when {initial(),flowLow} then
      tLowFlow=time;
    end when;
    flowOverdue=flowLow and time>=tLowFlow+30;
    for i in 1:n loop
      fault[i]=pre(fault[i]) or (pre(flowOverdue) and pre(running[i]));
    end for;
    plant.deltaPower=P-sum(plant.powChi);
    balance.u=(P-sum(plant.powChi)-plant.returnedPower)/(n*Data.baselineReferencePower);
    plant.on=cat(1,running,{cmd[2*n+1]});
    plant.TSet=TCHWSet;
    plant.yVal5=if cmd[2*n+1] then 0 else 1;
    plant.yVal6=if nRun==0 then 1 else 0;
    connect(con_a,plant.port_a1);
    connect(plant.port_b1,balance.port_a);
    connect(balance.port_b,con_b);
    connect(eva_a,plant.port_a2);
    connect(plant.port_b2,eva_b);
    annotation(Icon(graphics={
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
          Line(points={{-72,0},{-78,0},{-78,-54}}, color={0,128,255}),
          Line(points={{-24,0},{-18,0},{-18,-44}}, color={0,128,255}),
                            Line(points={{12,-44},{-18,-44}}, color={0,128,255}),
        Text(
            extent={{-153,155},{147,115}},
            textColor={0,0,255},
            textString="%name")}));
  end ChillerPlant;

  block PlantMeters
    "Competition outputs: energy, peak demand, water (evaporation/drift/blowdown/makeup), carbon, cost, PUE, WUE"
    import SI=Modelica.Units.SI;
    // Workbook data ("Utilty Carbon Emission" sheet)
    parameter Real energyRate=0.07 "USD/kWh";
    parameter Real demandRate=12 "USD/kW per month, on monthly peak hourly facility demand";
    parameter Real waterRate=4.35 "USD/kgal potable makeup";
    parameter Real sewerRate=9.88 "USD/kgal sewer";
    parameter Real EF_grid=0.277 "kg CO2/kWh (0.277 t/MWh)";
    parameter Real waterCO2=1.74 "kg CO2e/kgal water supply";
    parameter Real sewerCO2=1.44 "kg CO2e/kgal wastewater";
    // Assumptions (not in workbook) - state in report
    parameter Real WI_grid=4.52 "L/kWh upstream generation water intensity (assumption)";
    parameter Real N_CoC(min=1.5)=5 "Cycles of concentration (assumption)";
    parameter Real eta_lat(min=0,max=1)=0.85 "Latent fraction of wet heat rejection (assumption)";
    parameter Real driftFraction(min=0)=5e-6 "Drift / circulating flow, 0.0005 % (assumption)";
    parameter SI.Density rho=997;
    parameter Boolean sewerOnBlowdown=true "true: sewer billed on blowdown; false: on makeup";
    constant Real kgal=3.785411784 "m3 per 1000 gal";
    constant Integer monthEnd[12]={744,1416,2160,2880,3624,4344,5088,5832,6552,7296,8016,8760};
    Modelica.Blocks.Interfaces.RealInput u[8] "IT W, chiller W, pumps W, fans W, wet rejection W, wet circulating kg/s, CWS K, CWR K"
      annotation(Placement(transformation(extent={{-140,-20},{-100,20}})));
    Real PIT=u[1], PChi=u[2], PPump=u[3], PFan=u[4], QWet=u[5], mWet=u[6], TCWS=u[7], TCWR=u[8];
    // Instantaneous
    output SI.Power PCool=PChi+PPump+PFan;
    output SI.Power PFac=PIT+PCool;
    output Real PUE=1+PCool/max(1,PIT);
    output SI.SpecificEnergy hfg=1000*(2500.9-2.36*((TCWS+TCWR)/2-273.15));
    output SI.VolumeFlowRate V_evap=noEvent(max(0,eta_lat*QWet/(rho*hfg)));
    output SI.VolumeFlowRate V_makeup=N_CoC/(N_CoC-1)*V_evap;
    output SI.VolumeFlowRate V_drift=noEvent(min(V_evap/(N_CoC-1),driftFraction*max(0,mWet)/rho));
    output SI.VolumeFlowRate V_blowdown=V_makeup-V_evap-V_drift;
    // Integrals
    SI.Energy E_IT(start=0,fixed=true), E_Cool(start=0,fixed=true), E_Chi(start=0,fixed=true),
      E_Pump(start=0,fixed=true), E_Fan(start=0,fixed=true);
    SI.Volume V_evap_acc(start=0,fixed=true), V_makeup_acc(start=0,fixed=true),
      V_drift_acc(start=0,fixed=true), V_blowdown_acc(start=0,fixed=true);
    // Annual (to date) competition outputs
    output Real IT_kWh=E_IT/3.6e6;
    output Real cooling_kWh=E_Cool/3.6e6 "Annual cooling energy";
    output Real chiller_kWh=E_Chi/3.6e6, pump_kWh=E_Pump/3.6e6, fan_kWh=E_Fan/3.6e6;
    output Real facility_kWh=IT_kWh+cooling_kWh;
    output Real PUE_annual=1+E_Cool/max(1,E_IT);
    output Real evaporation_m3=V_evap_acc, drift_m3=V_drift_acc, blowdown_m3=V_blowdown_acc;
    output Real potable_m3=V_makeup_acc "Annual potable makeup";
    output Real potable_kgal=V_makeup_acc/kgal;
    output Real sewer_kgal=(if sewerOnBlowdown then V_blowdown_acc else V_makeup_acc)/kgal;
    output Real WUE_site=1000*V_makeup_acc/max(1e-6,IT_kWh) "L/kWh IT";
    output Real WUE_source=(1000*V_makeup_acc+WI_grid*facility_kWh)/max(1e-6,IT_kWh) "L/kWh IT";
    output Real carbon_t=(EF_grid*facility_kWh+waterCO2*potable_kgal+sewerCO2*sewer_kgal)/1000
      "Operational carbon, t CO2e";
    output Real coolingCarbon_t=(EF_grid*cooling_kWh+waterCO2*potable_kgal+sewerCO2*sewer_kgal)/1000;
    output Real energyCost_USD=energyRate*facility_kWh "Facility energy charge";
    output Real coolingEnergyCost_USD=energyRate*cooling_kWh;
    output Real demandCost_USD=demandBilled+(if month<=12 then demandRate*monthPeakFac_kW else 0)
      "Monthly demand charges billed to date";
    output Real waterSewerCost_USD=waterRate*potable_kgal+sewerRate*sewer_kgal;
    output Real totalCost_USD=energyCost_USD+demandCost_USD+waterSewerCost_USD;
    // Hourly (hour-end) values and peaks
    discrete output Real hourCool_kW(start=0,fixed=true), hourFac_kW(start=0,fixed=true),
      peakCool_kW(start=0,fixed=true) "Peak hourly cooling electrical demand",
      peakFac_kW(start=0,fixed=true) "Peak hourly facility demand",
      monthPeakFac_kW(start=0,fixed=true), demandBilled(start=0,fixed=true);
    discrete output Integer hour(start=0,fixed=true), month(start=1,fixed=true);
  protected
    discrete Real ECoolMark(start=0,fixed=true), EFacMark(start=0,fixed=true);
  equation
    der(E_IT)=PIT;
    der(E_Cool)=PCool;
    der(E_Chi)=PChi;
    der(E_Pump)=PPump;
    der(E_Fan)=PFan;
    der(V_evap_acc)=V_evap;
    der(V_makeup_acc)=V_makeup;
    der(V_drift_acc)=V_drift;
    der(V_blowdown_acc)=V_blowdown;
  algorithm
    when sample(3600,3600) then
      hour:=pre(hour)+1;
      hourCool_kW:=(E_Cool-pre(ECoolMark))/3.6e6;
      hourFac_kW:=(E_IT+E_Cool-pre(EFacMark))/3.6e6;
      ECoolMark:=E_Cool;
      EFacMark:=E_IT+E_Cool;
      peakCool_kW:=max(pre(peakCool_kW),hourCool_kW);
      peakFac_kW:=max(pre(peakFac_kW),hourFac_kW);
      monthPeakFac_kW:=max(pre(monthPeakFac_kW),hourFac_kW);
      demandBilled:=pre(demandBilled);
      month:=pre(month);
      if pre(month)<=12 then
        if hour>=monthEnd[pre(month)] then
          demandBilled:=pre(demandBilled)+demandRate*monthPeakFac_kW;
          monthPeakFac_kW:=0;
          month:=pre(month)+1;
        end if;
      end if;
    end when;
    annotation(Icon(graphics={Rectangle(extent={{-100,100},{100,-100}},lineColor={0,0,127},
      fillColor={235,244,250},fillPattern=FillPattern.Solid),Text(extent={{-94,30},{94,-30}},textString="Meters"),
      Text(extent={{-150,140},{150,105}},textColor={0,0,255},textString="%name")}));
  end PlantMeters;
end BaselineComponents;
