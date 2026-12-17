within PSUDC.Example;
model Baseline
  "Vectorized individual water-cooled plant; equipment arrays remain physically parallel"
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
  Modelica.Blocks.Sources.CombiTimeTable ITLoadTable(tableOnFile=false,table=PSUDC.Data.ITLoad.table,columns={2},smoothness=Modelica.Blocks.Types.Smoothness.ConstantSegments) annotation(Placement(transformation(extent={{-238,
            109},{-218,129}})));
  Modelica.Blocks.Sources.CombiTimeTable weather(tableOnFile=false,table=PSUDC.Data.Weather.table,columns={2,3},smoothness=Modelica.Blocks.Types.Smoothness.LinearSegments) annotation(Placement(transformation(extent={{-238,64},
            {-218,84}})));
  parameter SI.Time reviewPeriod(min=1)=10 "Staging decision interval";
  parameter Integer firstRequest(min=1,max=4)=1 "Initial requested chillers only";
  parameter Boolean eventDispatch=false;
  Control.BLPlantSupervisor supervisor(eventDispatch=eventDispatch,reviewPeriod=reviewPeriod,firstRequest=firstRequest,enablePAHF=enablePAHF,QNom=-chiData.QEva_flow_nominal,TSet=TCHWSet,towerApproach=towerApproach) annotation(Placement(transformation(extent={{-246,
            -18},{-205,23}})));
  BaselineComponents.PumpBank primary(n=7,haveAux=true,mUnit=mPriUnit,head=55*2989,eta=0.85*0.94,mAux=mPAHFPri,headAux=55*2989,etaAux=0.85*0.94,T_start=TCHWSet+dTCHW) annotation(Placement(transformation(extent={{-20.5,
            -20},{20.5,20}},
        rotation=90,
        origin={120.5,42})));
  BaselineComponents.ChillerBank chillers(n=5,normalizeExcelPower=normalizeExcelPower,chiData=chiData,TCHWSet=TCHWSet,TCWSet=TCWSet) annotation(Placement(transformation(extent={{28,134},
            {-12,94}})));
  BaselineComponents.PumpBank secondary(n=5,mUnit=mSecUnit,head=190*2989,eta=0.85*0.94,T_start=TCHWSet) annotation(Placement(transformation(extent={{-20,-20},
            {20,20}},
        rotation=-90,
        origin={-106,-70})));
  BaselineComponents.PumpBank condenser(n=5,haveAux=true,mUnit=mConUnit,head=85*2989,eta=0.85*0.94,mAux=mPAHFCon,headAux=95*2989,etaAux=0.85*0.954,T_start=TCWSet) annotation(Placement(transformation(extent={{21,-20},
            {-21,20}},
        rotation=90,
        origin={120,155})));
  BaselineComponents.TowerBank towers(n=5,QCell=QTowerCell,TCWSet=TCWSet,dTCW=dTCW,approach=towerApproach,fanRatio=towerFanPowerRatio) annotation(Placement(transformation(extent={{0,180},
            {39,219}})));
  Buildings.Fluid.FixedResistances.PressureDrop decoupler(redeclare package Medium=Medium.MediumW,m_flow_nominal=200,dp_nominal=100) annotation(Placement(transformation(extent={{65,65},
            {45,85}},                                                                                                                                                                               rotation=180,
        origin={56,58})));
  BaselineComponents.DataCenter dataCenter(redeclare package Medium=Medium.MediumW,m_flow_nominal=5*mSecUnit,dp_nominal=480000,Q_flow_nominal=20e6,energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,T_start=TCHWSet+dTCHW,tau=30) annotation(Placement(transformation(extent={{1,-118},
            {29,-90}})));
  Buildings.Fluid.Sensors.TemperatureTwoPort TCHWS(redeclare package Medium=Medium.MediumW,m_flow_nominal=5*mSecUnit) annotation(Placement(transformation(extent={{-63,
            -114},{-43,-94}})));
  Buildings.Fluid.Sensors.TemperatureTwoPort TCHWR(redeclare package Medium=Medium.MediumW,m_flow_nominal=5*mSecUnit) annotation(Placement(transformation(extent={{150,82},{170,102}},rotation=90,
        origin={212,-234})));
  Buildings.Fluid.Sensors.MassFlowRate mLoad(redeclare package Medium=Medium.MediumW) annotation(Placement(transformation(extent={{-34,
            -114},{-14,-94}})));
  Buildings.Fluid.Sensors.RelativePressure dpLoad(redeclare package Medium=Medium.MediumW) annotation(Placement(transformation(extent={{5,-150},
            {25,-130}})));
  Buildings.Fluid.Sensors.TemperatureTwoPort TCWS(
    redeclare package Medium=Medium.MediumW,
    m_flow_nominal=5*chiData.mCon_flow_nominal)
    annotation(Placement(transformation(extent={{84,190},{104,210}})));
  Buildings.Fluid.Sensors.TemperatureTwoPort TCWR(
    redeclare package Medium=Medium.MediumW,
    m_flow_nominal=5*chiData.mCon_flow_nominal)
    annotation(Placement(transformation(extent={{-92,189.5},{-72,209.5}})));
  Buildings.Fluid.Sources.Boundary_pT refCHW(redeclare package Medium=Medium.MediumW,nPorts=1,p=300000,T=TCHWSet+dTCHW) annotation(Placement(transformation(extent={{179,-28},
            {159,-8}})));
  Buildings.Fluid.Sources.Boundary_pT refCW(redeclare package Medium=Medium.MediumW,nPorts=1,p=300000,T=TCWSet) annotation(Placement(transformation(extent={{199,177},
            {179,197}})));
  Modelica.Blocks.Sources.RealExpression itDemand(y=ITLoadTable.y[1]) annotation(Placement(transformation(extent={{-32,-71},
            {-12,-51}})));
  BaselineComponents.PlantMeters meters annotation(Placement(transformation(extent={{-240,
            -120},{-201,-81}})));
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
  output Real waterLoad_MW=mCHW*4184*deltaT_CHW/1e6 "Approximate terminal heat transfer, steady operation";
  output Real supplyHigh_h(start=0,fixed=true) "Hours above 46 degF including startup, diagnostic only";
  output Real cooling_kWh=E_Cooling/3.6e6, IT_kWh=E_IT/3.6e6;
  output Real makeup_m3=meters.onsite.V_DCW_acc, carbon_kg=meters.offsite.m_CO2_acc;
  output Real COPplant=QDelivered/max(1,PCoolingElectrical);
  output Real secSpeed=supervisor.secondary.pi.y;
  output Real towerFanCommand=supervisor.towerPI.y;
  output SI.MassFlowRate mCHW=mLoad.m_flow;
  output SI.PressureDifference dpSecondary=dpLoad.p_rel;
  output Real PUE=meters.metrics.PUE, PUE_annual=meters.metrics.PUEannual, WUE_site_annual=meters.metrics.WUEsite, WUE_source_annual=meters.metrics.WUEsource, CUE_annual=meters.metrics.CUEannual, plant_kW_per_ton=meters.metrics.kWton;
  Modelica.Blocks.Sources.RealExpression feedback[6](y={ITLoadTable.y[1],TCHWS.T,chillers.Q,dpLoad.p_rel,weather.y[2],TCWS.T}) annotation(Placement(transformation(extent={{-298,21},
            {-278,41}})));
  Modelica.Blocks.Sources.IntegerExpression counts[2](y={chillers.nRun,chillers.nPump}) annotation(Placement(transformation(extent={{-300,-1},
            {-280,19}})));
  Modelica.Blocks.Sources.RealExpression meterSignals[10](y={ITLoadTable.y[1],chillers.P,primary.P,secondary.P,condenser.P,towers.P,chillers.Q,towers.Q,TCWS.T,TCWR.T}) annotation(Placement(transformation(extent={{-279,
            -109},{-259,-89}})));
  Modelica.Blocks.Sources.RealExpression primaryCmd[15](y=cat(1,supervisor.priSpeed,supervisor.priSpeed,{supervisor.priAux})) annotation(Placement(transformation(extent={{59,0},{
            75,16}})));
  Modelica.Blocks.Sources.RealExpression condenserCmd[11](y=cat(1,supervisor.conSpeed,supervisor.conSpeed,{supervisor.conAux})) annotation(Placement(transformation(extent={{65,174},
            {81,190}})));
  Modelica.Blocks.Sources.RealExpression secondaryCmd[11](y=cat(1,supervisor.secSpeed,supervisor.secValve,{0.0})) annotation(Placement(transformation(extent={{-156,
            -41},{-140,-25}})));
  Modelica.Blocks.Sources.RealExpression towerCmd[11](y=cat(1,supervisor.towerSpeed,supervisor.towerValve,{weather.y[2]})) annotation(Placement(transformation(extent={{-42,206},
            {-26,222}})));
  Modelica.Blocks.Sources.BooleanExpression chillerCmd[10](y=cat(1,supervisor.request,supervisor.tripSignal.y)) annotation(Placement(transformation(extent={{-39,142},
            {-23,158}})));
  Modelica.Blocks.Sources.BooleanExpression pumpFeedback[10](y=cat(1,chillers.pumpRequest,chillers.fault.y)) annotation(Placement(transformation(extent={{-300,
            -19},{-284,-3}})));
equation
  assert(not fifthRequested or (not chillers.fault[5].y and (nTarget==5 or chillers.fault[1].y or chillers.fault[2].y or chillers.fault[3].y or chillers.fault[4].y)),"CH5 requested outside emergency operation");
  der(supplyHigh_h)=if T_CHWS>TCHWSet+2*5/9 then 1/3600 else 0;
  connect(primaryCmd.y,primary.cmd) annotation(Line(points={{75.8,8},{108.3,8},{
          108.3,20.27}},                                                                                       color={0,0,127}));
  connect(condenserCmd.y,condenser.cmd) annotation(Line(points={{81.8,182},{107.8,
          182},{107.8,177.26}},                                                                                          color={0,0,127}));
  connect(secondaryCmd.y,secondary.cmd) annotation(Line(points={{-139.2,-33},{-93.8,
          -33},{-93.8,-48.8}},                                                                             color={0,0,127}));
  connect(towerCmd.y,towers.cmd) annotation(Line(points={{-25.2,214},{-16,214},{
          -16,208.665},{-1.17,208.665}},                                                                  color={0,0,127}));
  connect(chillerCmd.y,chillers.cmd) annotation(Line(points={{-22.2,150},{48,150},
          {48,113.6},{29.6,113.6}},                                                                           color={255,0,255}));
  connect(pumpFeedback.y,supervisor.pumpRequest) annotation(Line(points={{-283.2,
          -11},{-258,-11},{-258,-2.51111},{-248.05,-2.51111}},                                                                      color={255,0,255}));
  connect(feedback.y,supervisor.feedback) annotation(Line(points={{-277,31},{-262,
          31},{-262,16.6222},{-248.05,16.6222}},                                                                 color={0,0,127}));
  connect(counts.y,supervisor.counts) annotation(Line(points={{-279,9},{-270,8.42222},
          {-248.05,8.42222}},                                                                                color={255,127,0}));
  connect(meterSignals.y,meters.u) annotation(Line(points={{-258,-99},{-252,-98.7273},
          {-241.95,-98.7273}},                                                      color={0,0,127}));
  connect(refCHW.ports[1],primary.port_a) annotation(Line(points={{159,-18},{120.5,
          -18},{120.5,21.5}},                                                          color={0,127,255}));
  connect(primary.port_b,chillers.eva_a) annotation(Line(points={{120.5,62.5},{120.5,
          100},{36,100},{36,103},{28,103}},                                                    color={0,127,255}));
  connect(chillers.eva_b,secondary.port_a) annotation(Line(points={{-12,103},{-30,
          103},{-30,104},{-108,104},{-108,-50},{-106,-50}},                                             color={0,127,255}));
  connect(secondary.port_b,TCHWS.port_a) annotation(Line(points={{-106,-90},{-108,
          -90},{-108,-104},{-63,-104}},                                             color={0,127,255}));
  connect(TCHWS.port_b,mLoad.port_a) annotation(Line(points={{-43,-104},{-34,-104}},
                                                                                color={0,127,255}));
  connect(mLoad.port_b,dataCenter.port_a) annotation(Line(points={{-14,-104},{1,
          -104}},                                                                    color={0,127,255}));
  connect(dataCenter.port_b,TCHWR.port_a) annotation(Line(points={{29,-104},{120,
          -104},{120,-84}},                                                                            color={0,127,255}));
  connect(TCHWR.port_b,primary.port_a) annotation(Line(points={{120,-64},{120,-21.25},
          {120.5,-21.25},{120.5,21.5}},                                                                color={0,127,255}));
  connect(chillers.eva_b,decoupler.port_a) annotation(Line(points={{-12,103},{-60,
          103},{-60,104},{-108,104},{-108,-17},{-9,-17}},                                                color={0,127,255}));
  connect(decoupler.port_b,primary.port_a) annotation(Line(points={{11,-17},{120.5,
          -17},{120.5,21.5}},                                                                              color={0,127,255}));
  connect(dpLoad.port_a,dataCenter.port_a) annotation(Line(points={{5,-140},{-8,
          -140},{-8,-104},{1,-104}},                                                                  color={0,127,255}));
  connect(dpLoad.port_b,dataCenter.port_b) annotation(Line(points={{25,-140},{46,
          -140},{46,-104},{29,-104}},                                                                 color={0,127,255}));
  connect(refCW.ports[1],condenser.port_a) annotation(Line(points={{179,187},{120,
          187},{120,176}},                                                                color={0,150,120}));
  connect(condenser.port_b,chillers.con_a) annotation(Line(points={{120,134},{120,
          125},{28,125}},                                                                                   color={0,150,120}));
  connect(chillers.con_b,TCWR.port_a) annotation(Line(points={{-12,125},{-60,125},
          {-60,126},{-106,126},{-106,199.5},{-92,199.5}},color={0,150,120}));
  connect(TCWR.port_b,towers.port_a) annotation(Line(points={{-72,199.5},{0,199.5}},color={0,150,120}));
  connect(towers.port_b,TCWS.port_a) annotation(Line(points={{39,199.5},{60,199.5},
          {60,200},{84,200}},color={0,150,120}));
  connect(TCWS.port_b,condenser.port_a) annotation(Line(points={{104,200},{120,200},
          {120,176}},color={0,150,120}));
  connect(itDemand.y,dataCenter.P_IT) annotation(Line(points={{-11,-61},{-1.8,-61},
          {-1.8,-95.6}},                                                                                       color={0,0,127}));
  annotation(Diagram(coordinateSystem(preserveAspectRatio=false,extent={{-240,-160},
            {220,220}})),
    experiment(StopTime=31536000,Interval=3600,Tolerance=0.0001,__Dymola_Algorithm="Dassl"),
    Documentation(info="<html><p>Five independent ElectricEIR chillers, 7/5/5 existing pumps, two optional disabled-by-default PAHF pumps, five assumed tower cells. Arrays are physically parallel, not equivalent machines. Each active branch has its own isolation valve. Control and meters are hierarchical. Named expression vectors carry measured and commanded signals between diagram areas; each vector is connected locally to its receiving component. Record binding corrected by keeping the inherited standard record fields only. Preliminary pump curves, flow proof values, pressure losses, tower rating and temperature curves require verification. No air-side fan energy. Not compiler or simulation verified in this environment.</p></html>"),
    Icon(coordinateSystem(extent={{-240,-160},{220,220}})));
end Baseline;
