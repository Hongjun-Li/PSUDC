within PSUDC;
package Templates
  extends Modelica.Icons.BasesPackage;

  partial model Plant
    "Liquid-cooled 15 MW plant: primary CHW with WSE and 5 chillers, secondary CHW to facility HX, replaceable heat rejection"
    extends Modelica.Icons.Example;
    import SI=Modelica.Units.SI;
    package MediumW=PSUDC.Medium.MediumW;
    replaceable model Rejector=PSUDC.BaselineComponents.EquivalentDryBank
      constrainedby PSUDC.BaselineComponents.RejectionBank "Dry, evaporative or hybrid";
    // ---------- Competition case definition ----------
    parameter SI.Temperature TFWSet=303.15 "Facility-water supply: 30 or 40 degC";
    parameter SI.TemperatureDifference dTFW(min=1)=22*5/9 "Constant 22 degF (12.2 K) facility-water rise";
    parameter Boolean useCHWReset=true
      "Control variable 1 (improved cases): CHW supply temperature reset from the facility-water setpoint";
    parameter SI.Temperature TCHWMax=chiData.TEvaLvgMax "Warmest chiller leaving CHW allowed by the chiller data (17 degC)";
    parameter SI.TemperatureDifference hxMargin(min=0)=1.5 "Reserve on the facility (CDU) heat exchanger";
    final parameter SI.Temperature TCHWLimit=TFWSet-dTFW*(1/epsFW-1)-hxMargin
      "Warmest CHW supply that still delivers TFWSet at the design 22 degF rise (eps-NTU HX at design flow)";
    parameter SI.Temperature TCHWSet=if useCHWReset then min(TCHWMax,TCHWLimit) else 273.15+8
      "Chiller (mechanical / partial free cooling) CHW supply setpoint";
    final parameter SI.Temperature TWSESet=if useCHWReset then max(TCHWSet,TCHWLimit) else TCHWSet
      "CHW supply limit used to qualify and hold 100 % free cooling (no chiller running)";
    parameter Boolean useWSE=true "Waterside economizer (false = workbook baseline)";
    parameter Integer firstRequest(min=1,max=4)=4;
    parameter SI.Time dt(min=60)=900
      "Supervisory review interval for WSE/mode logic (15 min; staging timers stay event-based). 1800 s is faster still";
    // ---------- Stress scenario (combined grid emergency + water restriction) ----------
    parameter SI.Time stressStart=0 "Window start [s], e.g. 4704*3600 for mid-July";
    parameter SI.Time stressStop=0 "Window end [s]; equal to start = no stress";
    parameter Integer nWetStress=5 "Wet cells allowed in window (water restriction)";
    parameter Integer nChillerOutStress=0 "Duty chillers forced out in window (component loss/demand limit)";
    // ---------- Heat rejection ----------
    parameter SI.HeatFlowRate dryCellCapacity(min=1)=5.4e6 "Dry cooler per cell at rating";
    parameter Real dryApproach(unit="K",min=1)=5;
    parameter Real dryFanRatio(min=0)=0.04;
    parameter Real dryBranchDP(unit="Pa",min=1)=110000;
    parameter Real dryRating(unit="K")=311.15;
    parameter Real dryCeiling(unit="K")=308.15 "Operating CW target ceiling";
    parameter Real hybridCeiling(unit="K")=303.65;
    parameter Real startWet(unit="K")=304.15, stageStep(unit="K",min=0.1)=1.5, hysteresisK(unit="K",min=0.1)=1.25;
    parameter SI.TemperatureDifference towerApproach=7*5/9 "Workbook 7 degF approach at 78 degF WB";
    parameter Real towerFanPowerRatio=0.02;
    parameter SI.TemperatureDifference dTCW=10*5/9, dTCHW=12*5/9;
    parameter SI.TemperatureDifference approachReserve(min=1)=2;
    parameter SI.TemperatureDifference wseResetMargin(min=1)=approachReserve;
    parameter SI.Temperature cwFloor=277.15;
    parameter Real guardOnC=20.5, guardOffC=23.0, guardMaxK(min=0)=6, guardStepK(min=0)=1.5, guardDecayK(min=0)=0.25;
    // ---------- Pumps (workbook) ----------
    parameter SI.MassFlowRate mPriUnit=1710*0.0000630901964*997, mSecUnit=mPriUnit, mConUnit=7050*0.0000630901964*997;
    parameter Boolean lightPumps=true "Algebraic pump curves (fast)" annotation(Evaluate=true);
    parameter Boolean usePrimaryVFD=true, useCWVFD=true, useRecycle=true;
    parameter SI.Temperature condenserTarget=297.65 "Recycle mixes chiller CW inlet up to this";
    parameter SI.TemperatureDifference fcPrimaryDT=8.5, fcCWDT=5.7;
    parameter Boolean hybridWetFC=true
      "Hybrid: allow evaporative (wet-cell) assist so that 100 % free cooling is reached when dry cooling alone cannot";
    parameter SI.Time tauPumpTrim(min=1)=300
      "Primary/CW VFD trim loop time constant (well above the 10 s drive lag, avoids flow limit cycles)";
    parameter Real primaryMin(min=0.4,max=1)=0.62, cwMin(min=0.4,max=1)=0.72;
    parameter SI.TemperatureDifference fcBandK(min=0.5,max=2)=1.5;
    parameter SI.MassFlowRate mWSEDesign=550, mWSEConDesign=650;
    parameter Real epsWSE(min=0.1,max=0.95)=0.83;
    parameter SI.MassFlowRate trimFlowOn(min=0)=20, trimFlowOff(min=0)=5;
    parameter SI.TemperatureDifference trimTempOn(min=0)=0.2, trimTempOff(min=0)=0.5;
    parameter Integer trimProofSamples(min=1)=2;
    // ---------- Facility water ----------
    parameter SI.SpecificHeatCapacity cpFW=4184;
    parameter SI.Power QFWDesign=15e6;
    final parameter SI.MassFlowRate mFWNom=QFWDesign/(cpFW*dTFW);
    parameter Real epsFW(min=0.01,max=0.99)=0.60;
    parameter SI.PressureDifference dpHXCold(min=1)=30000, dpHXHot(min=1)=30000, dpIT(min=1)=70000,
      dpValve(min=1)=60000, dpDistribution(min=1)=390000;
    parameter SI.PressureDifference dpTerminal(min=1)=dpHXCold+dpValve;
    parameter Boolean useLiftCorrection=true;
    parameter Data.BaselineChillerData chiData(
      capFunT=if useLiftCorrection then {1-Data.capSlopeCW*Data.cwRefC,0,0,Data.capSlopeCW,0,0} else {1,0,0,0,0,0},
      EIRFunT=if useLiftCorrection then {1-Data.eirSlopeCW*Data.cwRefC,0,0,Data.eirSlopeCW,0,0} else {1,0,0,0,0,0});
    parameter SI.Power QTowerCell=-chiData.QEva_flow_nominal+Data.baselineReferencePower;
    final parameter Real airApproach(unit="K")=if towers.kind==1 then towerApproach else dryApproach;

    // ---------- Diagram components ----------
    Modelica.Blocks.Sources.RealExpression wetSig(y=if wetAssist then
        startWet+max(0,weather.y[1]+dryApproach-TCWFC) else TCWS.T)
      "Hybrid wet-cell staging signal (measured CW supply, or free-cooling demand when wet assist is active)"
      annotation(Placement(transformation(extent={{54,158},{74,178}})));
    Modelica.Blocks.Sources.CombiTimeTable ITLoadTable(tableOnFile=false,table=PSUDC.Data.ITLoad.table,
      columns={2},smoothness=Modelica.Blocks.Types.Smoothness.ConstantSegments) "IT load [W]"
      annotation(Placement(transformation(extent={{-2,-150},{18,-130}})));
    Modelica.Blocks.Sources.CombiTimeTable weather(tableOnFile=false,table=PSUDC.Data.Weather.table,
      columns={2,3},smoothness=Modelica.Blocks.Types.Smoothness.LinearSegments,
      timeEvents=Modelica.Blocks.Types.TimeEvents.AtDiscontinuities) "y[1] dry bulb, y[2] wet bulb [K]"
      annotation(Placement(transformation(extent={{-20,220},{0,240}})));
    Control.PlantSupervisor supervisor(QNom=-chiData.QEva_flow_nominal,TSet=TCHWSet,TWSE=TWSESet,TCWFC=TCWFC,TFWSet=TFWSet,dTFW=dTFW,
      cpFW=cpFW,dpTerminal=dpTerminal,firstRequest=firstRequest,flowPerUnit=chiData.mEva_flow_nominal,
      useWSE=useWSE,dt=dt,airApproach=airApproach,approachReserve=approachReserve,resetMargin=wseResetMargin,
      effectiveness=epsWSE,cwFloor=cwFloor,inletMarginC=guardOnC+0.5,fcBandK=fcBandK,mSecUnit=mSecUnit)
      annotation(Placement(transformation(extent={{-200,-40},{-140,20}})));
    BaselineComponents.PumpBank primary(light=lightPumps,n=7,mUnit=mPriUnit,head=55*2989,eta=0.85*0.941,
      T_start=TCHWSet+dTCHW) "Primary CHW pumps (7 x 1710 gpm, 55 ft)"
      annotation(Placement(transformation(extent={{-20.5,-20},{20.5,20}},rotation=90,origin={180.5,70})));
    BaselineComponents.ChillerPlant chillers(n=5,allowRecycle=useRecycle,mixTarget=condenserTarget,
      mCW=mWSEConDesign,mCHW=mWSEDesign,epsWSE=epsWSE,chiData=chiData,TCHWSet=TCHWSet,TCWSet=Data.cwRefC+273.15)
      annotation(Placement(transformation(extent={{82,132},{42,92}})));
    BaselineComponents.PumpBank secondary(light=lightPumps,n=5,mUnit=mSecUnit,head=190*2989,eta=0.85*0.936,
      T_start=TCHWSet) "Secondary CHW pumps (5 x 1710 gpm, 190 ft)"
      annotation(Placement(transformation(extent={{-20,20},{20,-20}},rotation=-90,origin={-40,-32})));
    BaselineComponents.PumpBank condenser(light=lightPumps,n=5,mUnit=mConUnit,head=85*2989,eta=0.85*0.94,
      T_start=Data.cwRefC+273.15) "Condenser pumps (5 x 7050 gpm, 85 ft)"
      annotation(Placement(transformation(extent={{21,-20},{-21,20}},rotation=90,origin={-40,153})));
    Rejector towers(n=5,dryCellCapacity=dryCellCapacity,dryApproach=dryApproach,dryFanRatio=dryFanRatio,
      dryBranchDP=dryBranchDP,dryRating=dryRating,startWet=startWet,stageStep=stageStep,hysteresisK=hysteresisK,
      QCell=QTowerCell,TCWSet=Data.cwRefC+273.15,dTCW=dTCW,approach=towerApproach,fanRatio=towerFanPowerRatio,
      stressStart=stressStart,stressStop=stressStop,nWetStress=nWetStress) "Heat rejection"
      annotation(Placement(transformation(extent={{81,180},{42,219}})));
    Buildings.Fluid.FixedResistances.PressureDrop decoupler(redeclare package Medium=MediumW,
      m_flow_nominal=200,dp_nominal=100) "Common pipe"
      annotation(Placement(transformation(extent={{50,19},{70,39}})));
    Buildings.Fluid.Sensors.TemperatureTwoPort TMixed(redeclare package Medium=MediumW,
      m_flow_nominal=5*mPriUnit,T_start=TCHWSet+dTCHW) "Primary return"
      annotation(Placement(transformation(extent={{10,-10},{-10,10}},origin={130,101})));
    Buildings.Fluid.Sensors.TemperatureTwoPort TPrimaryCHWS(redeclare package Medium=MediumW,
      m_flow_nominal=5*chiData.mEva_flow_nominal,T_start=TCHWSet,tau=1)
      annotation(Placement(transformation(extent={{13,91},{-7,111}})));
    Buildings.Fluid.FixedResistances.Junction junSup(redeclare package Medium=MediumW,
      m_flow_nominal={5*mPriUnit,decoupler.m_flow_nominal-5*mPriUnit,-decoupler.m_flow_nominal},
      dp_nominal={0,0,0},energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState)
      annotation(Placement(transformation(extent={{10,-10},{-10,10}},rotation=90,origin={-40,29})));
    Buildings.Fluid.FixedResistances.Junction junRet(redeclare package Medium=MediumW,
      m_flow_nominal={5*mPriUnit-decoupler.m_flow_nominal,-5*mPriUnit,decoupler.m_flow_nominal},
      dp_nominal={0,0,0},energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState)
      annotation(Placement(transformation(extent={{10,-10},{-10,10}},rotation=-90,origin={180.5,29})));
    Buildings.Fluid.HeatExchangers.ConstantEffectiveness HX(redeclare package Medium1=MediumW,
      redeclare package Medium2=MediumW,m1_flow_nominal=5*mSecUnit,m2_flow_nominal=mFWNom,
      dp1_nominal=dpHXCold,dp2_nominal=dpHXHot,eps=epsFW)
      "Facility-water (CDU) heat exchanger, constant effectiveness (no eps-NTU singularity at equal capacity rates)"
      annotation(Placement(transformation(extent={{42,-114},{82,-74}})));
    Buildings.Fluid.FixedResistances.PressureDrop distCHW(redeclare package Medium=MediumW,
      m_flow_nominal=5*mSecUnit,dp_nominal=dpDistribution)
      annotation(Placement(transformation(extent={{146,-92},{166,-72}})));
    BaselineComponents.DataCenter dataCenter(redeclare package Medium=MediumW,m_flow_nominal=mFWNom,
      dp_nominal=dpIT,Q_flow_nominal=20e6,T_start=TFWSet+dTFW,tau=30) "100 % liquid-cooled IT"
      annotation(Placement(transformation(extent={{47,-199.5},{86,-160.5}})));
    Buildings.Fluid.Movers.FlowControlled_m_flow pumpFW(redeclare package Medium=MediumW,m_flow_nominal=mFWNom,
      dp_nominal=dpIT+dpHXHot,nominalValuesDefineDefaultPressureCurve=true,use_riseTime=false,
      energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,T_start=TFWSet) "Facility-water pump"
      annotation(Placement(transformation(extent={{-20,20},{20,-20}},rotation=-90,origin={-40,-142})));
    Buildings.Fluid.Sensors.MassFlowRate flowFW(redeclare package Medium=MediumW)
      annotation(Placement(transformation(extent={{-30,-190},{-10,-170}})));
    Buildings.Fluid.Sensors.TemperatureTwoPort TFWS(redeclare package Medium=MediumW,m_flow_nominal=mFWNom,T_start=TFWSet)
      annotation(Placement(transformation(extent={{0,-190},{20,-170}})));
    Buildings.Fluid.Sensors.TemperatureTwoPort TFWR(redeclare package Medium=MediumW,m_flow_nominal=mFWNom,T_start=TFWSet+dTFW)
      annotation(Placement(transformation(extent={{122,-190},{142,-170}})));
    Buildings.Fluid.Sources.Boundary_pT refFW(redeclare package Medium=MediumW,nPorts=1,p=300000,T=TFWSet)
      annotation(Placement(transformation(extent={{-94,-116},{-74,-96}})));
    Buildings.Fluid.Actuators.Valves.TwoWayLinear valCHW(redeclare package Medium=MediumW,m_flow_nominal=5*mSecUnit,
      dpValve_nominal=dpValve,strokeTime=12,l=0.001,y_start=0.25)
      annotation(Placement(transformation(extent={{90,-92},{110,-72}})));
    Buildings.Fluid.Sensors.TemperatureTwoPort TCHWS(redeclare package Medium=MediumW,m_flow_nominal=5*mSecUnit)
      annotation(Placement(transformation(extent={{-29,-92},{-9,-72}})));
    Buildings.Fluid.Sensors.TemperatureTwoPort TCHWR(redeclare package Medium=MediumW,m_flow_nominal=5*mSecUnit)
      annotation(Placement(transformation(extent={{-9,-9},{9,9}},rotation=90,origin={180.5,-49})));
    Buildings.Fluid.Sensors.MassFlowRate mLoad(redeclare package Medium=MediumW)
      annotation(Placement(transformation(extent={{2,-92},{22,-72}})));
    Buildings.Fluid.Sensors.RelativePressure dpLoad(redeclare package Medium=MediumW)
      annotation(Placement(transformation(extent={{65,-48},{85,-28}})));
    Buildings.Fluid.Sensors.TemperatureTwoPort TCWS(redeclare package Medium=MediumW,m_flow_nominal=5*chiData.mCon_flow_nominal)
      annotation(Placement(transformation(extent={{20,189.5},{0,209.5}})));
    Buildings.Fluid.Sensors.TemperatureTwoPort TCWR(redeclare package Medium=MediumW,m_flow_nominal=5*chiData.mCon_flow_nominal)
      annotation(Placement(transformation(extent={{120,189.5},{100,209.5}})));
    Buildings.Fluid.Sources.Boundary_pT refCHW(redeclare package Medium=MediumW,nPorts=1,p=300000,T=TCHWSet+dTCHW)
      annotation(Placement(transformation(extent={{221,-6},{201,14}})));
    Buildings.Fluid.Sources.Boundary_pT refCW(redeclare package Medium=MediumW,nPorts=1,p=300000,T=Data.cwRefC+273.15)
      annotation(Placement(transformation(extent={{-81,189.5},{-61,209.5}})));
    BaselineComponents.PlantMeters meters "Competition outputs"
      annotation(Placement(transformation(extent={{-200,60},{-140,120}})));
    Modelica.Blocks.Sources.RealExpression meterExpr[8](y={P_IT,P_Chiller,P_Pumps,P_Fans,towers.QWet,towers.mWet,TCWS.T,TCWR.T})
      annotation(Placement(transformation(extent={{-250,80},{-230,100}})));
    Modelica.Blocks.Sources.RealExpression feedbackExpr[9](y={P_IT,TCHWS.T,chillers.Q,dpLoad.p_rel,rejectionTarget,TCWS.T,
      chillers.capacityFactor,mCHW,mBypass})
      annotation(Placement(transformation(extent={{-250,30},{-230,50}})));
    Modelica.Blocks.Sources.RealExpression wseExpr[12](y={P_IT,airT,TCWS.T,TMixed.T,TCHWS.T,TFWS.T,Q_WSE,mWSE,mWSECW,
      lowInletSeconds,Q_Chiller,P_Chiller})
      annotation(Placement(transformation(extent={{-250,5},{-230,25}})));
    Modelica.Blocks.Sources.IntegerExpression countsExpr[3](y={nRun,nPriEquivalent,nCWEquivalent})
      annotation(Placement(transformation(extent={{-250,-20},{-230,0}})));
    Modelica.Blocks.Sources.BooleanExpression rejReqExpr[5](y=rejectionRequest) "Heat-rejection cell requests"
      annotation(Placement(transformation(extent={{-250,-45},{-230,-25}})));
    Modelica.Blocks.Sources.BooleanExpression tripExpr[5](y={chillers.fault[i] or outage[i] for i in 1:5}) "Faults and stress outages"
      annotation(Placement(transformation(extent={{-250,-70},{-230,-50}})));
    Modelica.Blocks.Sources.RealExpression auxExpr[4](y={QDelivered,TAfterWSE,chillerInlet_degC,TFWS.T})
      annotation(Placement(transformation(extent={{-250,-95},{-230,-75}})));
    Modelica.Blocks.Sources.RealExpression priSpeedSig[7](each y=primarySpeed) "Primary VFD trim"
      annotation(Placement(transformation(extent={{106,-18},{126,2}})));
    Modelica.Blocks.Math.Product priScale[7]
      annotation(Placement(transformation(extent={{140,-12},{160,8}})));
    Modelica.Blocks.Sources.RealExpression cwSpeedSig[5](each y=cwSpeed) "CW VFD trim"
      annotation(Placement(transformation(extent={{-150,160},{-130,180}})));
    Modelica.Blocks.Math.Product cwScale[5]
      annotation(Placement(transformation(extent={{-100,166},{-80,186}})));
    Modelica.Blocks.Sources.BooleanExpression wseCmd(y=wseEnabled) "WSE enable"
      annotation(Placement(transformation(extent={{54,140},{74,160}})));

    // ---------- Signals ----------
    output SI.Power P_IT=ITLoadTable.y[1];
    output SI.Power P_Chiller=chillers.P, P_Primary=primary.P, P_Secondary=secondary.P, P_Facility=pumpFW.P;
    output SI.Power P_Recirculation=chillers.plant.recyclePump.P;
    output SI.Power P_Condenser=condenser.P+P_Recirculation, P_Fans=towers.P;
    output SI.Power P_Pumps=P_Primary+P_Secondary+P_Facility+P_Condenser;
    output SI.Power PCoolingElectrical=P_Chiller+P_Pumps+P_Fans;
    output SI.Power QDelivered=HX.Q1_flow, QUnmet=noEvent(max(0,P_IT-QDelivered));
    output Integer nRun=chillers.nRun;
    output SI.MassFlowRate mCHW=mLoad.m_flow, mBypass=decoupler.port_a.m_flow, mPrimary=-primary.port_b.m_flow;
    output SI.MassFlowRate mWSE=chillers.mWSE, mWSECW=chillers.mCWBranch;
    output SI.HeatFlowRate Q_WSE=chillers.freeHeat, Q_Chiller=chillers.Q;
    output SI.Temperature TAfterWSE=chillers.plant.TCHWSupWSE;
    output Real chillerInlet_degC=chillers.plant.mixedK-273.15;
    output Boolean lowInlet=nRun>0 and chillerInlet_degC<18.3333333;
    output Real recycleRatio=chillers.plant.recycleRatio;
    output Boolean wseEnabled=supervisor.wseEnabled, wseActive=supervisor.wseActive, fullFC=supervisor.fullFC;
    output Boolean cwRecovery=supervisor.cwRecovery;
    output Boolean partialFC=wseActive and nRun>0;
    output Integer coolingMode=if fullFC then 2 else if partialFC then 1 else if nRun>0 then 0 else -1
      "2 full free cooling, 1 partial, 0 mechanical, -1 transition";
    output Integer nDry=towers.nDry, nWet=towers.nWet;
    output Boolean stress=time>=stressStart and time<stressStop;
    output Boolean outage[5]={stress and i<=nChillerOutStress for i in 1:5};
    output Integer nPriEquivalent=if wseEnabled then max(nRun,if usePrimaryVFD and nRun==0 then 3 else 4) else nRun;
    output Integer nCWEquivalent=if wseEnabled then nRun+4 else nRun;
    output Boolean rejectionRequest[5]={chillers.running[i] or (wseEnabled and i<=4) for i in 1:5};
    output Real T_FWS_degC=TFWS.T-273.15, T_FWR_degC=TFWR.T-273.15, T_CHWS_degC=TCHWS.T-273.15,
      T_CWS_degC=TCWS.T-273.15, dryBulb_degC=weather.y[1]-273.15, wetBulb_degC=weather.y[2]-273.15;
    final parameter SI.Temperature TCWFC=TWSESet-fcPrimaryDT*(1/epsWSE-1)-wseResetMargin
      "CW supply needed for 100 % free cooling at the free-cooling CHW limit";
    final parameter Boolean wetFCAllowed=towers.kind==3 and hybridWetFC and useWSE and useCHWReset;
    output Real airT(unit="K")=if towers.kind==1 then weather.y[2]
      else if wetFCAllowed and weather.y[2]+towerApproach+approachReserve<=TWSESet
        then min(weather.y[1],weather.y[2]+towerApproach-dryApproach) else weather.y[1]
      "Air temperature seen by the economizer (hybrid: wet path only where it can reach 100 % free cooling)";
    discrete Boolean wetAssist(start=false,fixed=true) "Hybrid wet cells staged to reach free cooling";
    output Real airTargetFC(unit="K")=if wetAssist then min(airTarget,weather.y[2]+towerApproach) else airTarget;
    output Real airTarget(unit="K")=if towers.kind==1 then weather.y[2]+towerApproach
      else min(weather.y[1]+dryApproach,dryCeiling);
    output Real normalTarget(unit="K")=max(291.48333333,if towers.kind==3 then
      max(weather.y[2]+towerApproach,min(hybridCeiling,airTarget)) else airTarget);
    discrete Real cwGuardK(unit="K",start=0,fixed=true);
    output Real scheduledCW(unit="K")=if cwRecovery then max(condenserTarget,normalTarget)
      else if useWSE and (wseEnabled or airT+airApproach<TWSESet+3)
      then max(cwFloor,max(TCWWSE,airTargetFC))+
        (if wseEnabled and nRun>0 then min(cwGuardK,max(0,normalTarget-max(cwFloor,max(TCWWSE,airTargetFC)))) else 0)
      else normalTarget;
    final parameter SI.Temperature TCWWSE=TCHWSet-fcPrimaryDT*(1/epsWSE-1)-wseResetMargin
      "WSE-mode CW target: lets the WSE alone reach the chiller CHW setpoint (approach at free-cooling CHW rise)";
    Real filteredCW(unit="K",start=Data.cwRefC+273.15,fixed=false);
    output SI.Temperature TCHWActive=if nRun==0 then TWSESet else TCHWSet "Active CHW supply setpoint";
    output Real rejectionTarget(unit="K")=if cwRecovery or not useWSE then scheduledCW else filteredCW;
    output Real primarySpeed(start=1,fixed=true), cwSpeed(start=1,fixed=true);
    output SI.MassFlowRate primaryGoal=noEvent(max(1.06*mCHW,if nRun>0 then 0.88*nRun*chiData.mEva_flow_nominal
      else max(320,P_IT/(4186*max(2,fcPrimaryDT)))));
    output SI.MassFlowRate cwGoal=noEvent(max(430,P_IT/(4186*max(2,fcCWDT))));
    discrete Integer trimProofCount(start=0,fixed=true);
    Boolean pumpTrim;
    Real pDrive, cDrive;

    // ---------- Competition operating hours ----------
    Real H_mechanical(start=0,fixed=true,unit="h") "Hours with >=1 chiller running";
    Real H_economizer(start=0,fixed=true,unit="h") "Hours with WSE active (full or partial)";
    Real H_fullFC(start=0,fixed=true,unit="h") "Hours of 100 % free cooling (no compressor)";
    Real H_partialFC(start=0,fixed=true,unit="h");
    Real H_dryReject(start=0,fixed=true,unit="h") "Hours dry coolers reject heat";
    Real H_dryOnly(start=0,fixed=true,unit="h") "Hours rejection is dry only (no water)";
    Real H_directDry(start=0,fixed=true,unit="h") "Dry-only and full free cooling";
    Real H_wetReject(start=0,fixed=true,unit="h") "Evaporative/adiabatic operating hours";
    Real H_FWHigh(start=0,fixed=true,unit="h") "Hours facility supply > setpoint + 0.5 K";
    Real H_lowInlet(start=0,fixed=true,unit="h");
    discrete SI.Time tLowInlet(start=0,fixed=true);
    output SI.Time lowInletSeconds=if lowInlet then time-tLowInlet else 0
      "Seconds with running chiller CW inlet below 65 degF";
  initial equation
    filteredCW=scheduledCW;
  equation
    // ---- Hours ----
    der(H_mechanical)=if nRun>0 then 1/3600 else 0;
    der(H_economizer)=if wseActive then 1/3600 else 0;
    der(H_fullFC)=if fullFC then 1/3600 else 0;
    der(H_partialFC)=if partialFC then 1/3600 else 0;
    der(H_dryReject)=noEvent(if nDry>0 and towers.QDry>1000 then 1/3600 else 0);
    der(H_dryOnly)=noEvent(if nDry>0 and towers.QDry>1000 and not (nWet>0 and towers.QWet>1000) then 1/3600 else 0);
    der(H_directDry)=noEvent(if fullFC and nDry>0 and towers.QDry>1000 and not (nWet>0 and towers.QWet>1000) then 1/3600 else 0);
    der(H_wetReject)=noEvent(if nWet>0 and towers.QWet>1000 then 1/3600 else 0);
    der(H_FWHigh)=noEvent(if TFWS.T>TFWSet+0.5 then 1/3600 else 0);
    der(H_lowInlet)=if lowInlet then 1/3600 else 0;
    when {initial(),lowInlet} then
      tLowInlet=time;
    end when;
    // ---- CW guard and reset filter (reviewed with the supervisor) ----
    when {initial(),sample(0,dt)} then
      wetAssist=wetFCAllowed and wseEnabled and not cwRecovery and
        ((pre(wetAssist) and weather.y[1]+dryApproach>TCWFC-2) or
         (weather.y[1]+dryApproach>TCWFC and weather.y[2]+towerApproach<=TCWFC-1))
        "enter when dry alone cannot but wet can reach free-cooling CW; leave only when dry alone clearly can";
      cwGuardK=if initial() or not useWSE or not useRecycle then 0
        else if cwRecovery then min(guardMaxK,max(pre(cwGuardK),2*guardStepK))
        else if not wseEnabled or nRun==0 then max(0,pre(cwGuardK)-guardDecayK)
        else if chillerInlet_degC<guardOnC and recycleRatio>=0.90 then min(guardMaxK,pre(cwGuardK)+guardStepK)
        else if chillerInlet_degC>=guardOffC and recycleRatio<0.88 then max(0,pre(cwGuardK)-guardDecayK)
        else pre(cwGuardK);
      trimProofCount=if not wseEnabled or cwRecovery or nRun>0 then 0
        else if min(mWSE,mWSECW)<=trimFlowOff or TCHWS.T>=TCHWActive+trimTempOff or TFWS.T>=TFWSet+trimTempOff then 0
        else if pre(trimProofCount)>=trimProofSamples then trimProofSamples
        else if min(mWSE,mWSECW)>=trimFlowOn and TCHWS.T<=TCHWActive+trimTempOn and TFWS.T<=TFWSet+trimTempOn
          then min(trimProofSamples,pre(trimProofCount)+1)
        else 0;
    end when;
    der(filteredCW)=(scheduledCW-filteredCW)/15;
    pumpTrim=wseEnabled and not cwRecovery and (nRun>0 or trimProofCount>=trimProofSamples);
    pDrive=if not usePrimaryVFD or not pumpTrim then 1 else
      noEvent(min(1,max(if nRun>0 then 0.93 else primaryMin,primarySpeed+
      min(0.08,max(-0.025,(primaryGoal-mPrimary)/1000+
      0.25*max(0,TCHWS.T-TCHWActive-0.15)+0.10*max(0,TFWS.T-TFWSet-0.3))))));
    cDrive=if not useCWVFD or not pumpTrim or lowInlet then 1 else
      noEvent(min(1,max(if nRun>0 then 0.93 else cwMin,cwSpeed+
      min(0.06,max(-0.018,(cwGoal-mWSECW)/1600+
      0.05*(TCWR.T-TCWS.T-fcCWDT)+0.20*max(0,TCHWS.T-TCHWActive-0.15)+
      0.12*max(0,TCWS.T-rejectionTarget-0.3))))));
    der(primarySpeed)=(pDrive-primarySpeed)/tauPumpTrim;
    der(cwSpeed)=(cDrive-cwSpeed)/tauPumpTrim;
    // ---- Diagram connections ----
    connect(refCHW.ports[1],junRet.port_1) annotation(Line(points={{201,4},{
            180.5,4},{180.5,19}},                                                                color={238,46,47},thickness=1));
    connect(junRet.port_2,primary.port_a) annotation(Line(points={{180.5,39},{
            180.5,49.5}},                                                                  color={238,46,47},thickness=1));
    connect(primary.port_b,TMixed.port_a) annotation(Line(points={{180.5,90.5},
            {180.5,101},{140,101}},                                                                   color={238,46,47},thickness=1));
    connect(TMixed.port_b,chillers.eva_a) annotation(Line(points={{120,101},{82,101}},color={238,46,47},thickness=1));
    connect(chillers.eva_b,TPrimaryCHWS.port_a) annotation(Line(points={{42,101},{13,101}},color={0,127,255},thickness=1));
    connect(TPrimaryCHWS.port_b,junSup.port_1) annotation(Line(points={{-7,101},
            {-40,101},{-40,39}},                                                                    color={0,127,255},thickness=1));
    connect(junSup.port_3,decoupler.port_a) annotation(Line(points={{-30,29},{
            50,29}},                                                                  color={0,127,255},thickness=1));
    connect(decoupler.port_b,junRet.port_3) annotation(Line(points={{70,29},{
            170.5,29}},                                                                 color={0,127,255},thickness=1));
    connect(junSup.port_2,secondary.port_a) annotation(Line(points={{-40,19},{
            -40,-12}},                                                                  color={0,127,255},thickness=1));
    connect(secondary.port_b,TCHWS.port_a) annotation(Line(points={{-40,-52},{-40,-82},{-29,-82}},color={0,127,255},thickness=1));
    connect(TCHWS.port_b,mLoad.port_a) annotation(Line(points={{-9,-82},{2,-82}},color={0,127,255},thickness=1));
    connect(mLoad.port_b,HX.port_a1) annotation(Line(points={{22,-82},{42,-82}},color={0,127,255},thickness=1));
    connect(HX.port_b1,valCHW.port_a) annotation(Line(points={{82,-82},{90,-82}},color={238,46,47},thickness=1));
    connect(valCHW.port_b,distCHW.port_a) annotation(Line(points={{110,-82},{146,-82}},color={238,46,47},thickness=1));
    connect(distCHW.port_b,TCHWR.port_a) annotation(Line(points={{166,-82},{180.5,-82},{180.5,-58}},color={238,46,47},thickness=1));
    connect(TCHWR.port_b,junRet.port_1) annotation(Line(points={{180.5,-40},{
            180.5,19}},                                                                 color={238,46,47},thickness=1));
    connect(dpLoad.port_a,HX.port_a1) annotation(Line(points={{65,-38},{30,-38},{30,-82},{42,-82}},color={0,127,255},thickness=1));
    connect(dpLoad.port_b,valCHW.port_b) annotation(Line(points={{85,-38},{122,-38},{122,-82},{110,-82}},color={238,46,47},thickness=1));
    connect(refCW.ports[1],condenser.port_a) annotation(Line(points={{-61,199.5},{-40,199.5},{-40,174}},color={28,108,200},thickness=1));
    connect(condenser.port_b,chillers.con_a) annotation(Line(points={{-40,132},{-40,124},{42,124}},color={28,108,200},thickness=1));
    connect(chillers.con_b,TCWR.port_a) annotation(Line(points={{82,124},{180.5,124},{180.5,199.5},{120,199.5}},color={238,46,47},thickness=1));
    connect(TCWR.port_b,towers.port_a) annotation(Line(points={{100,199.5},{81,199.5}},color={238,46,47},thickness=1));
    connect(towers.port_b,TCWS.port_a) annotation(Line(points={{42,199.5},{20,199.5}},color={28,108,200},thickness=1));
    connect(TCWS.port_b,condenser.port_a) annotation(Line(points={{0,199.5},{-40,199.5},{-40,174}},color={28,108,200},thickness=1));
    connect(TFWR.port_b,HX.port_a2) annotation(Line(points={{142,-180},{180.5,-180},{180.5,-106},{82,-106}},color={238,46,47},thickness=1));
    connect(HX.port_b2,pumpFW.port_a) annotation(Line(points={{42,-106},{-40,-106},{-40,-122}},color={28,108,200},thickness=1));
    connect(refFW.ports[1],pumpFW.port_a) annotation(Line(points={{-74,-106},{-40,-106},{-40,-122}},color={28,108,200},thickness=1));
    connect(pumpFW.port_b,flowFW.port_a) annotation(Line(points={{-40,-162},{-40,-180},{-30,-180}},color={28,108,200},thickness=1));
    connect(flowFW.port_b,TFWS.port_a) annotation(Line(points={{-10,-180},{0,-180}},color={28,108,200},thickness=1));
    connect(TFWS.port_b,dataCenter.port_a) annotation(Line(points={{20,-180},{47,-180}},color={28,108,200},thickness=1));
    connect(dataCenter.port_b,TFWR.port_a) annotation(Line(points={{86,-180},{122,-180}},color={238,46,47},thickness=1));
    connect(ITLoadTable.y[1],dataCenter.P_IT) annotation(Line(points={{19,-140},
            {34,-140},{34,-168.3},{43.1,-168.3}},                                                                   color={0,0,127},
        pattern=LinePattern.Dash,
        thickness=0));
    connect(meterExpr.y,meters.u) annotation(Line(points={{-229,90},{-206,90}},color={0,0,127},
        pattern=LinePattern.Dash,
        thickness=0));
    connect(feedbackExpr.y,supervisor.feedback) annotation(Line(points={{-229,40},{-216,40},{-216,14},{-203,14}},color={0,0,127},
        pattern=LinePattern.Dash,
        thickness=0));
    connect(wseExpr.y,supervisor.wseFeedback) annotation(Line(points={{-229,15},{-216,15},{-216,2},{-203,2}},color={0,0,127},
        pattern=LinePattern.Dash,
        thickness=0));
    connect(countsExpr.y,supervisor.counts) annotation(Line(points={{-229,-10},{-203,-10}},color={255,127,0},
        pattern=LinePattern.Dash,
        thickness=0));
    connect(rejReqExpr.y,supervisor.pumpRequest[1:5]) annotation(Line(points={{-229,-35},{-216,-35},{-216,-22},{-203,-22}},color={255,0,255}));
    connect(tripExpr.y,supervisor.pumpRequest[6:10]) annotation(Line(points={{-229,-60},{-216,-60},{-216,-22},{-203,-22}},color={255,0,255},
        pattern=LinePattern.Dash,
        thickness=0));
    connect(auxExpr.y,supervisor.aux) annotation(Line(points={{-229,-85},{-216,-85},{-216,-34},{-203,-34}},color={0,0,127},
        pattern=LinePattern.Dash,
        thickness=0));
    connect(supervisor.request,chillers.cmd[1:5]) annotation(Line(points={{-137,17},
            {96,17},{96,108.8},{84,108.8}},                                                                              color={255,0,255},
        pattern=LinePattern.Dash,
        thickness=0));
    connect(tripExpr.y,chillers.cmd[6:10]) annotation(Line(points={{-229,-60},{
            96,-60},{96,108.8},{84,108.8}},                                                                         color={255,0,255},
        pattern=LinePattern.Dash,
        thickness=0));
    connect(wseCmd.y,chillers.cmd[11]) annotation(Line(points={{75,150},{96,150},
            {96,108.8},{84,108.8}},                                                                            color={255,0,255},
        pattern=LinePattern.Dash,
        thickness=0));
    connect(supervisor.priSpeed,priScale.u1) annotation(Line(points={{-137,11},
            {-130,11},{-130,4},{138,4}},                                                                     color={0,0,127},
        pattern=LinePattern.Dash,
        thickness=0));
    connect(priSpeedSig.y,priScale.u2) annotation(Line(points={{127,-8},{138,-8}},                      color={0,0,127},
        pattern=LinePattern.Dash,
        thickness=0));
    connect(priScale.y,primary.cmd[1:7]) annotation(Line(points={{161,-2},{168,
            -2},{168,44},{168.3,44},{168.3,47.45}},                                                                 color={0,0,127},
        pattern=LinePattern.Dash,
        thickness=0));
    connect(supervisor.priSpeed,primary.cmd[8:14]) annotation(Line(points={{-137,11},
            {168,11},{168,44},{168.3,44},{168.3,47.45}},                                                                     color={0,0,127},
        pattern=LinePattern.Dash,
        thickness=0));
    connect(supervisor.secSpeed,secondary.cmd[1:5]) annotation(Line(points={{-137,5},{-94.6,5},{-94.6,-10},{-52.2,-10}},color={0,0,127},
        pattern=LinePattern.Dash,
        thickness=0));
    connect(supervisor.secValve,secondary.cmd[6:10]) annotation(Line(points={{-137,-1},{-94.6,-1},{-94.6,-10},{-52.2,-10}},color={0,0,127},
        pattern=LinePattern.Dash,
        thickness=0));
    connect(supervisor.conSpeed,cwScale.u1) annotation(Line(points={{-137,-7},{-119.5,-7},{-119.5,182},{-102,182}},color={0,0,127},
        pattern=LinePattern.Dash,
        thickness=0));
    connect(cwSpeedSig.y,cwScale.u2) annotation(Line(points={{-129,170},{-102,
            170}},                                                                                            color={0,0,127},
        pattern=LinePattern.Dash,
        thickness=0));
    connect(cwScale.y,condenser.cmd[1:5]) annotation(Line(points={{-79,176},{-65.6,176},{-65.6,176.1},{-52.2,176.1}},color={0,0,127}));
    connect(supervisor.conSpeed,condenser.cmd[6:10]) annotation(Line(points={{-137,-7},
            {-72,-7},{-72,176},{-62,176},{-62,176.1},{-52.2,176.1}},                                                           color={0,0,127},
        pattern=LinePattern.Dash,
        thickness=0));
    connect(supervisor.towerSpeed,towers.cmd[1:5]) annotation(Line(points={{-137,
            -19},{88,-19},{88,188},{86,188},{86,187.6},{82.95,187.6}},                                                           color={0,0,127},
        pattern=LinePattern.Dash,
        thickness=0));
    connect(supervisor.towerValve,towers.cmd[6:10]) annotation(Line(points={{-137,
            -13},{88,-13},{88,187.6},{82.95,187.6}},                                                                              color={0,0,127},
        pattern=LinePattern.Dash,
        thickness=0));
    connect(weather.y[2],towers.cmd[11]) annotation(Line(points={{1,230},{88,
            230},{88,187.605},{82.95,187.605}},                                                                        color={0,0,127}));
    connect(weather.y[1],towers.cmd[12]) annotation(Line(points={{1,230},{88,
            230},{88,187.605},{82.95,187.605}},                                                                        color={0,0,127},
        pattern=LinePattern.Dash,
        thickness=0));
    connect(wetSig.y,towers.cmd[13]) annotation(Line(points={{75,168},{88,168},
            {88,187.605},{82.95,187.605}},                                                               color={0,0,127},
        pattern=LinePattern.Dash,
        thickness=0));
    connect(supervisor.yValve,valCHW.y) annotation(Line(points={{-137,-28},{-74,
            -28},{-74,-64},{100,-64},{100,-70}},                                                              color={0,0,127},
        pattern=LinePattern.Dash,
        thickness=0));
    connect(supervisor.mSet,pumpFW.m_flow_in) annotation(Line(points={{-137,-35.5},{-100.5,-35.5},{-100.5,-142},{-64,-142}},color={0,0,127},
        pattern=LinePattern.Dash,
        thickness=0));
    annotation(Diagram(coordinateSystem(preserveAspectRatio=false,extent={{-260,-220},{240,230}})),
      experiment(StopTime=31536000,Interval=3600,Tolerance=1e-4,__Dymola_Algorithm="Dassl"),
      Documentation(info="<html>
<p>One template for all competition cases. 100 % of the IT load enters the facility-water loop (liquid cooling),
which is held at TFWSet with a constant 22 degF rise. A single plate HX couples it to a primary/secondary CHW plant with
5 x 1175-ton chillers (4 duty + 1 standby, workbook kW/ton curve) and an integrated primary-side WSE. Heat rejection is
replaceable: EquivalentWetBank (evaporative towers), EquivalentDryBank (dry coolers) or HybridEquivalentBanks.</p>
<p>Speed: no 60 s sampling. Chiller staging is event driven (StageEvent); WSE/mode logic runs every dt (300 s);
hours are integrated continuously; demand peaks use one hour-end sample. Weather and IT load are read from
Resources/Data.</p>
<p>Stress scenario: between stressStart and stressStop, wet cells are limited to nWetStress and nChillerOutStress
duty chillers are forced out (standby CH5 covers one).</p></html>"));
  end Plant;
end Templates;
