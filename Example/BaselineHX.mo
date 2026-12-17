within PSUDC.Example;
model BaselineHX
  "Water-cooled plant with isolated IT facility circuit and single CHW control valve"
  extends Modelica.Icons.Example;
  import SI=Modelica.Units.SI;
  parameter Boolean enablePAHF=false;
  parameter SI.Temperature TCHWSet=273.15+(44-32)*5/9, TCWSet=273.15+(85-32)*5/9;
  parameter SI.TemperatureDifference dTCHW=12*5/9, dTCW=10*5/9, towerApproach=7*5/9;
  parameter SI.MassFlowRate mPriUnit=1710*0.0000630901964*997, mSecUnit=mPriUnit, mConUnit=7050*0.0000630901964*997;
  parameter SI.MassFlowRate mPAHFPri=4000*0.0000630901964*997, mPAHFCon=6000*0.0000630901964*997;
  parameter Boolean normalizeExcelPower=true "True anchors full load to 767 kW. False uses the raw kW per ton curve";
  parameter Data.BaselineChillerData chiData;
  parameter SI.Power QTowerCell=-chiData.QEva_flow_nominal+Data.baselineReferencePower;
  parameter Real towerFanPowerRatio=0.02;
  parameter Real primaryMotorHP=30, secondaryMotorHP=200, condenserMotorHP=200, PAHFPrimaryMotorHP=150, PAHFCondenserMotorHP=250;
  parameter SI.Power primaryReferencePower=22000, secondaryReferencePower=159000, condenserReferencePower=159000, PAHFPrimaryReferencePower=52000, PAHFCondenserReferencePower=156390;
  Modelica.Blocks.Sources.CombiTimeTable ITLoadTable(tableOnFile=false,table=PSUDC.Data.ITLoad.table,columns={2},smoothness=Modelica.Blocks.Types.Smoothness.ConstantSegments) annotation(Placement(transformation(extent={{-300,
            181},{-280,201}})));
  Modelica.Blocks.Sources.CombiTimeTable weather(tableOnFile=false,table=PSUDC.Data.Weather.table,columns={2,3},smoothness=Modelica.Blocks.Types.Smoothness.LinearSegments) annotation(Placement(transformation(extent={{-260,
            180},{-240,200}})));
  parameter SI.Time reviewPeriod(min=1)=10 "Staging decision interval";
  parameter Integer firstRequest(min=1,max=4)=1 "Initial requested chillers only";
  parameter Boolean eventDispatch=false;
  Control.BLPlantSupervisor supervisor(haveFW=true,TFWSet=TFWSet,cpFW=cpFW,dTFW=dTFW,secondary(dpRemote=dpTerminal,pi(k=1.5e-6,Ti=30)),eventDispatch=eventDispatch,reviewPeriod=reviewPeriod,firstRequest=firstRequest,enablePAHF=enablePAHF,QNom=-chiData.QEva_flow_nominal,TSet=TCHWSet,towerApproach=towerApproach) annotation(Placement(transformation(extent={{-262,98},
            {-221,139}})));
  BaselineComponents.PumpBank primary(n=7,haveAux=true,mUnit=mPriUnit,head=55*2989,eta=0.85*0.94,mAux=mPAHFPri,headAux=55*2989,etaAux=0.85*0.94,T_start=TCHWSet+dTCHW) annotation(Placement(transformation(extent={{-20.5,
            -20},{20.5,20}},
        rotation=90,
        origin={120.5,70})));
  BaselineComponents.ChillerBank chillers(n=5,normalizeExcelPower=normalizeExcelPower,chiData=chiData,TCHWSet=TCHWSet,TCWSet=TCWSet) annotation(Placement(transformation(extent={{22,130},
            {-18,90}})));
  BaselineComponents.PumpBank secondary(n=5,mUnit=mSecUnit,head=190*2989,eta=0.85*0.94,T_start=TCHWSet) annotation(Placement(transformation(extent={{-20,20},
            {20,-20}},
        rotation=-90,
        origin={-100,-54})));
  BaselineComponents.PumpBank condenser(n=5,haveAux=true,mUnit=mConUnit,head=85*2989,eta=0.85*0.94,mAux=mPAHFCon,headAux=95*2989,etaAux=0.85*0.954,T_start=TCWSet) annotation(Placement(transformation(extent={{21,-20},
            {-21,20}},
        rotation=90,
        origin={120,155})));
  BaselineComponents.TowerBank towers(n=5,QCell=QTowerCell,TCWSet=TCWSet,dTCW=dTCW,approach=towerApproach,fanRatio=towerFanPowerRatio) annotation(Placement(transformation(extent={{-18,180},
            {21,219}})));
  Buildings.Fluid.FixedResistances.PressureDrop decoupler(redeclare package Medium=Medium.MediumW,m_flow_nominal=200,dp_nominal=100) annotation(Placement(transformation(extent={{65,58.5},
            {45,76.5}},                                                                                                                                                                             rotation=180,
        origin={55,66.5})));
  parameter SI.Temperature TFWSet=303.15 "Facility supply target";
  parameter SI.TemperatureDifference dTFW(min=1)=22*5/9;
  parameter SI.SpecificHeatCapacity cpFW=4184;
  parameter SI.Power QFWDesign=15e6 "Reference IT trace average";
  final parameter SI.MassFlowRate mFWNom=QFWDesign/(cpFW*dTFW);
  parameter Real epsFW(min=0.01,max=0.99)=0.60 "Assumed rated effectiveness";
  parameter SI.PressureDifference dpHXCold(min=1)=30000, dpHXHot(min=1)=30000, dpIT(min=1)=70000, dpValve(min=1)=60000;
  parameter SI.PressureDifference dpTerminal(min=1)=dpHXCold+dpValve "Valve plus plate exchanger target";
  parameter SI.PressureDifference dpDistribution(min=1)=390000 "Remaining CHW distribution drop at five-pump rated flow";
  output SI.PressureDifference dpTerminalError=dpLoad.p_rel-dpTerminal;
  output Boolean allFiveRunning=nRun==5 "All machines on, no reserve";
  output Real meanRunning_kW=P_Chiller/(1000*max(1,nRun)) "Mean compressor kW across enabled machines";
  output Real totalChiller_kW=P_Chiller/1000;
  output Real mixedReturn_degC=TMixed.T-273.15 "Chiller evaporator inlet after the primary pumps";
  output SI.Power Q_FW=mFW*cpFW*deltaT_FW "IT-side estimate from facility temperatures";
  output Real valveActual=valCHW.y_actual;
  output SI.TemperatureDifference errDeltaFW=deltaT_FW-dTFW;
  Buildings.Fluid.Sensors.TemperatureTwoPort TMixed(redeclare package Medium=Medium.MediumW,m_flow_nominal=5*mPriUnit,T_start=TCHWSet+dTCHW)
    "Mixed CHW return at the evaporator inlet"
    annotation(Placement(transformation(extent={{10,-10},{-10,10}},origin={70,99})));
  Buildings.Fluid.FixedResistances.Junction junSup(
    redeclare package Medium=Medium.MediumW,
    m_flow_nominal={5*mPriUnit,decoupler.m_flow_nominal-5*mPriUnit,-decoupler.m_flow_nominal},
    dp_nominal={0,0,0},energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState)
    "Evaporator outlet, secondary suction and bidirectional common pipe"
    annotation(Placement(transformation(extent={{10,-10},{-10,10}},rotation=90,origin={-100,-1})));
  Buildings.Fluid.FixedResistances.Junction junRet(
    redeclare package Medium=Medium.MediumW,
    m_flow_nominal={5*mPriUnit-decoupler.m_flow_nominal,-5*mPriUnit,decoupler.m_flow_nominal},
    dp_nominal={0,0,0},energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState)
    "Load return, primary suction and bidirectional common pipe"
    annotation(Placement(transformation(extent={{10,-10},{-10,10}},rotation=-90,origin={120.5,-1})));
  output SI.Power P_Facility=pumpFW.P, Q_HX=mCHW*cpFW*deltaT_CHW "Estimated cold-side duty from inline sensors, positive for heat absorbed";
  output SI.Temperature T_FWS=TFWS.T, T_FWR=TFWR.T;
  output SI.TemperatureDifference deltaT_FW=TFWR.T-TFWS.T, errFW=TFWS.T-TFWSet;
  output Real FWS_degC=TFWS.T-273.15, FWR_degC=TFWR.T-273.15;
  output SI.MassFlowRate mFW=flowFW.m_flow, mFWThroughHX=HX.port_a2.m_flow;
  output Real openingHX=valCHW.y;
  Buildings.Fluid.HeatExchangers.PlateHeatExchangerEffectivenessNTU HX(redeclare package Medium1=Medium.MediumW,redeclare package Medium2=Medium.MediumW,m1_flow_nominal=5*mSecUnit,m2_flow_nominal=mFWNom,dp1_nominal=dpHXCold,dp2_nominal=dpHXHot,configuration=Buildings.Fluid.Types.HeatExchangerConfiguration.CounterFlow,use_Q_flow_nominal=false,eps_nominal=epsFW) annotation(Placement(transformation(extent={{-18,
            -136},{22,-96}})));
  Buildings.Fluid.FixedResistances.PressureDrop distCHW(redeclare package Medium=Medium.MediumW,m_flow_nominal=5*mSecUnit,dp_nominal=dpDistribution) annotation(Placement(transformation(extent={{86,-114},{106,-94}})));
  Modelica.Blocks.Sources.RealExpression itDemand(y=ITLoadTable.y[1]) annotation(Placement(transformation(extent={{-48,
            -172},{-28,-152}})));
  BaselineComponents.DataCenter dataCenter(redeclare package Medium=Medium.MediumW,m_flow_nominal=mFWNom,dp_nominal=dpIT,Q_flow_nominal=20e6,energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,T_start=TFWSet+dTFW,tau=30) annotation(Placement(transformation(extent={{-7,-221},
            {32,-182}})));
  Buildings.Fluid.Movers.FlowControlled_m_flow pumpFW(redeclare package Medium=Medium.MediumW,m_flow_nominal=mFWNom,dp_nominal=dpIT+dpHXHot,nominalValuesDefineDefaultPressureCurve=true,use_riseTime=false,energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,T_start=TFWSet) annotation(Placement(transformation(extent={{-20,20},
            {20,-20}},
        rotation=-90,
        origin={-100,-162})));
  Buildings.Fluid.Sensors.MassFlowRate flowFW(redeclare package Medium=Medium.MediumW) annotation(Placement(transformation(extent={{-10,-10},
            {10,10}},
        rotation=0,
        origin={-80,-200})));
  Buildings.Fluid.Sensors.TemperatureTwoPort TFWS(redeclare package Medium=Medium.MediumW,m_flow_nominal=mFWNom,T_start=TFWSet) annotation(Placement(transformation(extent={{-60,
            -192},{-40,-212}})));
  Buildings.Fluid.Sensors.TemperatureTwoPort TFWR(redeclare package Medium=Medium.MediumW,m_flow_nominal=mFWNom,T_start=TFWSet+dTFW) annotation(Placement(transformation(extent={{62,-212},
            {82,-192}})));
  Buildings.Fluid.Sources.Boundary_pT refFW(redeclare package Medium=Medium.MediumW,nPorts=1,p=300000,T=TFWSet) annotation(Placement(transformation(extent={{-154,
            -138},{-134,-118}})));
  Buildings.Fluid.Actuators.Valves.TwoWayLinear valCHW(redeclare package Medium=Medium.MediumW,m_flow_nominal=5*mSecUnit,dpValve_nominal=dpValve,strokeTime=12,l=0.001,y_start=0.25) annotation(Placement(transformation(extent={{30,-114},
            {50,-94}})));
  Modelica.Blocks.Sources.RealExpression fwFeedback[3](y={TFWS.T,secondary.P,pumpFW.P})
    annotation(Placement(transformation(extent={{-320,76},{-300,96}})));
  Buildings.Fluid.Sensors.TemperatureTwoPort TCHWS(redeclare package Medium=Medium.MediumW,m_flow_nominal=5*mSecUnit) annotation(Placement(transformation(extent={{-89,
            -114},{-69,-94}})));
  Buildings.Fluid.Sensors.TemperatureTwoPort TCHWR(redeclare package Medium=Medium.MediumW,m_flow_nominal=5*mSecUnit) annotation(Placement(transformation(extent={{135,
            73.8},{153,91.8}},                                                                                                                                                        rotation=90,
        origin={203.8,-215})));
  Buildings.Fluid.Sensors.MassFlowRate mLoad(redeclare package Medium=Medium.MediumW) annotation(Placement(transformation(extent={{-58,
            -114},{-38,-94}})));
  Buildings.Fluid.Sensors.RelativePressure dpLoad(redeclare package Medium=Medium.MediumW) annotation(Placement(transformation(extent={{5,-70},
            {25,-50}})));
  Buildings.Fluid.Sensors.TemperatureTwoPort TCWS(
    redeclare package Medium=Medium.MediumW,
    m_flow_nominal=5*chiData.mCon_flow_nominal)
    annotation(Placement(transformation(extent={{40,190},{60,210}})));
  Buildings.Fluid.Sensors.TemperatureTwoPort TCWR(
    redeclare package Medium=Medium.MediumW,
    m_flow_nominal=5*chiData.mCon_flow_nominal)
    annotation(Placement(transformation(extent={{-60,189.5},{-40,209.5}})));
  Buildings.Fluid.Sources.Boundary_pT refCHW(redeclare package Medium=Medium.MediumW,nPorts=1,p=300000,T=TCHWSet+dTCHW) annotation(Placement(transformation(extent={{161,-28},
            {141,-8}})));
  Buildings.Fluid.Sources.Boundary_pT refCW(redeclare package Medium=Medium.MediumW,nPorts=1,p=300000,T=TCWSet) annotation(Placement(transformation(extent={{159,177},
            {139,197}})));

  BaselineComponents.PlantMeters meters annotation(Placement(transformation(extent={{-260,
            -22},{-221,17}})));
  output SI.Power P_IT=ITLoadTable.y[1], P_Chiller=chillers.P, P_Primary=primary.P, P_Secondary=secondary.P, P_Condenser=condenser.P, P_Tower=towers.P, PCoolingElectrical=meters.cooling.y, P_Total=meters.total.y;
  output SI.Energy E_IT=meters.EIT.y, E_Cooling=meters.ECooling.y, E_Chiller=meters.EChiller.y, E_Pumps=meters.EPumps.y, E_Fans=meters.EFans.y, E_Unmet=meters.EUnmet.y;
  output SI.Power QDelivered=chillers.Q, QUnmet=meters.unmet.Q;
  output SI.Temperature T_CHWS=TCHWS.T, T_CHWR=TCHWR.T, T_CWS=TCWS.T, T_CWR=TCWR.T;
  output Integer nRun=chillers.nRun;
  output Integer nTarget=supervisor.stage.target;
  output Boolean fifthRequested=supervisor.request[5];
  output Boolean fifthRunning=chillers.ena[5].y;
  output Real standby_kW=chillers.chi[5].P/1000;
  output Integer nPrimary=supervisor.primary.nActive, nSecondary=supervisor.secondary.n, nCondenser=supervisor.condenser.nActive;
  output SI.MassFlowRate mBypass=decoupler.port_a.m_flow "Positive from CHW supply to return";
  output SI.MassFlowRate mPrimary=primary.port_b.m_flow*(-1);
  output SI.MassFlowRate flowResidual=mPrimary-mCHW-mBypass;
  output SI.TemperatureDifference deltaT_CHW=T_CHWR-T_CHWS, deltaT_CW=T_CWR-T_CWS;
  output Real CHWS_degC=T_CHWS-273.15, CHWR_degC=T_CHWR-273.15;
  output Real IT_MW=P_IT/1e6, delivered_MW=QDelivered/1e6;
  output Real waterLoad_MW=Q_HX/1e6 "Approximate terminal heat transfer, steady operation";
  output Real supplyHigh_h(start=0,fixed=true) "Hours above 46 degF including startup, diagnostic only";
  output Real cooling_kWh=E_Cooling/3.6e6, IT_kWh=E_IT/3.6e6;
  output Real makeup_m3=meters.onsite.V_DCW_acc, carbon_kg=meters.offsite.m_CO2_acc;
  output Real COPplant=QDelivered/max(1,PCoolingElectrical);
  output Real secSpeed=supervisor.secondary.pi.y;
  output Real towerFanCommand=supervisor.towerPI.y;
  output SI.MassFlowRate mCHW=mLoad.m_flow;
  output SI.PressureDifference dpSecondary=dpLoad.p_rel;
  output Real PUE=meters.metrics.PUE, PUE_annual=meters.metrics.PUEannual, WUE_site_annual=meters.metrics.WUEsite, WUE_source_annual=meters.metrics.WUEsource, CUE_annual=meters.metrics.CUEannual, plant_kW_per_ton=meters.metrics.kWton;
  Modelica.Blocks.Sources.RealExpression feedback[6](y={ITLoadTable.y[1],TCHWS.T,chillers.Q,dpLoad.p_rel,weather.y[2],TCWS.T}) annotation(Placement(transformation(extent={{-320,
            139},{-300,159}})));
  Modelica.Blocks.Sources.IntegerExpression counts[2](y={chillers.nRun,chillers.nPump}) annotation(Placement(transformation(extent={{-320,
            117},{-300,137}})));
  Modelica.Blocks.Sources.RealExpression meterSignals[10](y={ITLoadTable.y[1],chillers.P,primary.P,supervisor.PSecFW,condenser.P,towers.P,chillers.Q,towers.Q,TCWS.T,TCWR.T}) annotation(Placement(transformation(extent={{-321,
            -11},{-301,9}})));
  Modelica.Blocks.Sources.RealExpression primaryCmd[15](y=cat(1,supervisor.priSpeed,supervisor.priSpeed,{supervisor.priAux})) annotation(Placement(transformation(extent={{62,20},
            {79,40}})));
  Modelica.Blocks.Sources.RealExpression condenserCmd[11](y=cat(1,supervisor.conSpeed,supervisor.conSpeed,{supervisor.conAux})) annotation(Placement(transformation(extent={{65,174},
            {81,190}})));
  Modelica.Blocks.Sources.RealExpression secondaryCmd[11](y=cat(1,supervisor.secSpeed,supervisor.secValve,{0.0})) annotation(Placement(transformation(extent={{-156,
            -27},{-140,-11}})));
  Modelica.Blocks.Sources.RealExpression towerCmd[11](y=cat(1,supervisor.towerSpeed,supervisor.towerValve,{weather.y[2]})) annotation(Placement(transformation(extent={{-40,178},
            {-24,194}})));
  Modelica.Blocks.Sources.BooleanExpression chillerCmd[10](y=cat(1,supervisor.request,supervisor.tripSignal.y)) annotation(Placement(transformation(extent={{-39,136},
            {-23,152}})));
  Modelica.Blocks.Sources.BooleanExpression pumpFeedback[10](y=cat(1,chillers.pumpRequest,chillers.fault.y)) annotation(Placement(transformation(extent={{-318,99},
            {-302,115}})));
equation
  assert(not fifthRequested or (not chillers.fault[5].y and (nTarget==5 or chillers.fault[1].y or chillers.fault[2].y or chillers.fault[3].y or chillers.fault[4].y)),"CH5 requested outside emergency operation");
  der(supplyHigh_h)=if T_CHWS>TCHWSet+2*5/9 then 1/3600 else 0;
  connect(primaryCmd.y,primary.cmd) annotation(Line(points={{79.85,30},{108.3,
          30},{108.3,47.45}},                                                                                  color={0,0,127},
      pattern=LinePattern.Dash));
  connect(condenserCmd.y,condenser.cmd) annotation(Line(points={{81.8,182},{
          107.8,182},{107.8,178.1}},                                                                                     color={0,0,127},
      pattern=LinePattern.Dash));
  connect(secondaryCmd.y,secondary.cmd) annotation(Line(points={{-139.2,-19},
          {-112.2,-19},{-112.2,-32}},                                                                      color={0,0,127},
      pattern=LinePattern.Dash));
  connect(towerCmd.y,towers.cmd) annotation(Line(points={{-23.2,186},{-23.2,
          187.605},{-19.95,187.605}},                                                                     color={0,0,127}));
  connect(chillerCmd.y,chillers.cmd) annotation(Line(points={{-22.2,144},{48,
          144},{48,106.8},{24,106.8}},                                                                        color={255,0,255}));
  connect(pumpFeedback.y,supervisor.pumpRequest) annotation(Line(points={{-301.2,
          107},{-276,107},{-276,113.489},{-264.05,113.489}},                                                                        color={255,0,255},
      pattern=LinePattern.Dash));
  connect(feedback.y,supervisor.feedback) annotation(Line(points={{-299,149},
          {-280,149},{-280,132.622},{-264.05,132.622}},                                                          color={0,0,127},
      pattern=LinePattern.Dash));
  connect(counts.y,supervisor.counts) annotation(Line(points={{-299,127},{-299,
          124.422},{-264.05,124.422}},                                                                       color={255,127,0},
      pattern=LinePattern.Dash));
  connect(meterSignals.y,meters.u) annotation(Line(points={{-300,-1},{-264,-1},
          {-264,-0.727273},{-261.95,-0.727273}},                                    color={0,0,127},
      pattern=LinePattern.Dash));
  connect(refCHW.ports[1],junRet.port_1) annotation(Line(points={{141,-18},{120.5,-18},{120.5,-11}},color={0,127,255},thickness=1));
  connect(junRet.port_2,primary.port_a) annotation(Line(points={{120.5,9},{120.5,49.5}},color={0,127,255},thickness=1));
  connect(primary.port_b,TMixed.port_a) annotation(Line(points={{120.5,90.5},{120.5,99},{80,99}},color={0,127,255},thickness=1));
  connect(TMixed.port_b,chillers.eva_a) annotation(Line(points={{60,99},{22,99}},color={0,127,255},thickness=1));
  connect(chillers.eva_b,junSup.port_1) annotation(Line(points={{-18,99},{-100,99},{-100,9}},color={0,127,255},thickness=1));
  connect(junSup.port_2,secondary.port_a) annotation(Line(points={{-100,-11},{-100,-34}},color={0,127,255},thickness=1));
  connect(secondary.port_b,TCHWS.port_a) annotation(Line(points={{-100,-74},
          {-100,-104},{-89,-104}},                                                  color={0,127,255},
      thickness=1));
  connect(TCHWS.port_b,mLoad.port_a) annotation(Line(points={{-69,-104},{-58,
          -104}},                                                               color={0,127,255},
      thickness=1));


  connect(TCHWR.port_b,junRet.port_1) annotation(Line(points={{121,-62},{121,-25},{120.5,-25},{120.5,-11}},color={0,127,255},thickness=1));
  connect(junSup.port_3,decoupler.port_a) annotation(Line(points={{-90,-1},{-10,-1}},color={0,127,255},thickness=1));
  connect(decoupler.port_b,junRet.port_3) annotation(Line(points={{10,-1},{110.5,-1}},color={0,127,255},thickness=1));



  connect(refCW.ports[1],condenser.port_a) annotation(Line(points={{139,187},
          {120,187},{120,176}},                                                           color={0,150,120},
      thickness=1));
  connect(condenser.port_b,chillers.con_a) annotation(Line(points={{120,134},
          {120,121},{22,121}},                                                                              color={0,150,120},
      thickness=1));
  connect(chillers.con_b,TCWR.port_a) annotation(Line(points={{-18,121},{-60,121},
          {-60,120},{-100,120},{-100,199.5},{-60,199.5}},color={0,150,120},
      thickness=1));
  connect(TCWR.port_b,towers.port_a) annotation(Line(points={{-40,199.5},{-18,199.5}},
                                                                                    color={0,150,120},
      thickness=1));
  connect(towers.port_b,TCWS.port_a) annotation(Line(points={{21,199.5},{30.5,199.5},
          {30.5,200},{40,200}},
                             color={0,150,120},
      thickness=1));
  connect(TCWS.port_b,condenser.port_a) annotation(Line(points={{60,200},{120,200},
          {120,176}},color={0,150,120},
      thickness=1));

  connect(fwFeedback.y,supervisor.fwFeedback) annotation(Line(points={{-299,86},{-274,86},{-274,104.378},{-264.05,104.378}},color={0,0,127},pattern=LinePattern.Dash));
  connect(mLoad.port_b,HX.port_a1) annotation(Line(points={{-38,-104},{-18,-104}},
                                                                                color={0,127,255},
      thickness=1));
  connect(HX.port_b1,valCHW.port_a) annotation(Line(points={{22,-104},{30,-104}},color={0,127,255}));
  connect(valCHW.port_b,distCHW.port_a) annotation(Line(points={{50,-104},{86,
          -104}},                                                                    color={0,127,255},
      thickness=1));
  connect(distCHW.port_b,TCHWR.port_a) annotation(Line(points={{106,-104},{121,
          -104},{121,-80}},                                                                     color={0,127,255},
      thickness=1));
  connect(dpLoad.port_a,HX.port_a1) annotation(Line(points={{5,-60},{-30,-60},
          {-30,-104},{-18,-104}},                                                                color={0,127,255},
      thickness=1));
  connect(dpLoad.port_b,valCHW.port_b) annotation(Line(points={{25,-60},{62,
          -60},{62,-104},{50,-104}},                                                                  color={0,127,255},
      thickness=1));
  connect(TFWR.port_b,HX.port_a2) annotation(Line(points={{82,-202},{120,-202},
          {120,-128},{22,-128}},                                                                     color={0,148,130},
      thickness=1));
  connect(HX.port_b2,pumpFW.port_a) annotation(Line(points={{-18,-128},{-100,
          -128},{-100,-142}},                                                                                                     color={0,148,130},
      thickness=1));
  connect(refFW.ports[1],pumpFW.port_a) annotation(Line(points={{-134,-128},
          {-100,-128},{-100,-142}},                                                      color={0,148,130},
      thickness=1));
  connect(pumpFW.port_b,flowFW.port_a) annotation(Line(points={{-100,-182},{
          -100,-200},{-90,-200}},                                                       color={0,148,130},
      thickness=1));
  connect(flowFW.port_b,TFWS.port_a) annotation(Line(points={{-70,-200},{-68,
          -202},{-60,-202}},                                                         color={0,148,130},
      thickness=1));
  connect(TFWS.port_b,dataCenter.port_a) annotation(Line(points={{-40,-202},
          {-14,-202},{-14,-201.5},{-7,-201.5}},                                         color={0,148,130},
      thickness=1));
  connect(dataCenter.port_b,TFWR.port_a) annotation(Line(points={{32,-201.5},
          {56,-201.5},{56,-202},{62,-202}},                                           color={0,148,130}));
  connect(itDemand.y,dataCenter.P_IT) annotation(Line(points={{-27,-162},{-20,
          -162},{-20,-189.8},{-10.9,-189.8}},                                                    color={0,0,127}));
  connect(supervisor.mSet,pumpFW.m_flow_in) annotation(Line(points={{-239.45,96.178},{-239.45,58},{-208,58},{-208,-162},{-124,-162}},color={0,0,127},pattern=LinePattern.Dash));
  connect(supervisor.yValve,valCHW.y) annotation(Line(points={{-228.175,96.178},{-228.175,68},{-194,68},{-194,-84},{40,-84},{40,-92}},color={0,0,127},pattern=LinePattern.Dash));
  annotation(Diagram(coordinateSystem(preserveAspectRatio=false,extent={{-320,
            -260},{200,240}})),
    Icon(coordinateSystem(extent={{-320,-260},{200,240}}),graphics={Text(extent={{-78,28},{78,-28}},textString="HX",textColor={0,120,118})}),
    experiment(StopTime=86400,Interval=30,Tolerance=0.0001,__Dymola_Algorithm="Dassl"),
    Documentation(info="<html><p>A single plant HX isolates the facility loop. The HeaterCooler represents the combined CDU and IT load. TFWS and TFWR bracket this load. No separate TCS pump power is assumed. The PI opens the chilled-water return valve when TFWS rises. Facility flow is IT power divided by cp and 22 degF, not a fixed return temperature. The remote pressure sensor spans HX plus valve only. Rated secondary pressure budget is 30 + 60 + 390 kPa. Original secondary pump count schedule retained; validate actual pump minimum flow. TCHWR measures the variable terminal return. TMixed measures water entering the evaporator bank downstream of the primary pumps. junSup and junRet are steady-state tees with zero extra pressure drop. The common pipe allows flow in either direction. The CHW pressure reference stays on the suction side. Sensor-based heat estimates are approximate during transients. Pump electricity includes pumpFW once. HX effectiveness, pressure drops, controller gains and pump data are provisional. The 30 and 40 degC examples request four chillers initially and use a 60 s staging review. Check startup and chiller operating limits before annual use. No dynamic validation performed.</p></html>"));
end BaselineHX;
