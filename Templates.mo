within PSUDC;
package Templates
  extends Modelica.Icons.BasesPackage;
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
    parameter Boolean useLiftCorrection=true "False restores constant core temperature modifiers and original PLR power";
    parameter Data.BaselineChillerData chiData(
        capFunT=if useLiftCorrection then {1-Data.capSlopeCW*Data.cwRefC,0,0,Data.capSlopeCW,0,0} else {1,0,0,0,0,0},
        EIRFunT=if useLiftCorrection then {1-Data.eirSlopeCW*Data.cwRefC,0,0,Data.eirSlopeCW,0,0} else {1,0,0,0,0,0});
    output Real chillerInlet_degC=chillers.enteringCW_C;
    output Real capacityFactor=chillers.capacityFactor;
    output Real dutyCapacity_MW=-4*chiData.QEva_flow_nominal*capacityFactor/1e6;
    output Real excelOnly_kW=sum(chillers.watts.y)/1000;
    output Real liftDelta_kW=(chillers.P-sum(chillers.watts.y))/1000;
    output Real overLimit_K=noEvent(max(0,chillers.enteringCW_C-40));
    output Real proxyExcess_K=noEvent(max(0,max(24-chillers.enteringCW_C,chillers.enteringCW_C-35)));
    parameter SI.Power QTowerCell=-chiData.QEva_flow_nominal+Data.baselineReferencePower;
    parameter Real towerFanPowerRatio=0.02;
    parameter Real primaryMotorHP=30, secondaryMotorHP=200, condenserMotorHP=200, PAHFPrimaryMotorHP=150, PAHFCondenserMotorHP=250;
    parameter SI.Power primaryReferencePower=22000, secondaryReferencePower=159000, condenserReferencePower=159000, PAHFPrimaryReferencePower=52000, PAHFCondenserReferencePower=156390;
    Modelica.Blocks.Sources.CombiTimeTable ITLoadTable(tableOnFile=false,table=PSUDC.Data.ITLoad.table,columns={2},smoothness=Modelica.Blocks.Types.Smoothness.ConstantSegments) annotation(Placement(transformation(extent={{-260,
              121},{-240,141}})));
    Modelica.Blocks.Sources.CombiTimeTable weather(tableOnFile=false,table=PSUDC.Data.Weather.table,columns={2,3},smoothness=Modelica.Blocks.Types.Smoothness.LinearSegments) annotation(Placement(transformation(extent={{-260,60},
              {-240,80}})));
    parameter SI.Time reviewPeriod(min=1)=10 "Staging decision interval";
    parameter Integer firstRequest(min=1,max=4)=1 "Initial requested chillers only";
    parameter Boolean eventDispatch=false;
    Control.BLPlantSupervisor supervisor(haveFW=true,TFWSet=TFWSet,cpFW=cpFW,dTFW=dTFW,secondary(dpRemote=dpTerminal,pi(k=1.5e-6,Ti=30)),eventDispatch=eventDispatch,reviewPeriod=reviewPeriod,firstRequest=firstRequest,enablePAHF=enablePAHF,QNom=-chiData.QEva_flow_nominal,TSet=TCHWSet,towerApproach=towerApproach) annotation(Placement(transformation(extent={{-200,
              -42},{-159,-1}})));
    BaselineComponents.PumpBank primary(n=7,haveAux=true,mUnit=mPriUnit,head=55*2989,eta=0.85*0.94,mAux=mPAHFPri,headAux=55*2989,etaAux=0.85*0.94,T_start=TCHWSet+dTCHW) annotation(Placement(transformation(extent={{-20.5,
              -20},{20.5,20}},
          rotation=90,
          origin={180.5,66})));
    BaselineComponents.ChillerBank chillers(n=5,normalizeExcelPower=normalizeExcelPower,chiData=chiData,TCHWSet=TCHWSet,TCWSet=TCWSet) annotation(Placement(transformation(extent={{82,132},
              {42,92}})));
    BaselineComponents.PumpBank secondary(n=5,mUnit=mSecUnit,head=190*2989,eta=0.85*0.94,T_start=TCHWSet) annotation(Placement(transformation(extent={{-20,20},
              {20,-20}},
          rotation=-90,
          origin={-40,-32})));
    BaselineComponents.PumpBank condenser(n=5,haveAux=true,mUnit=mConUnit,head=85*2989,eta=0.85*0.94,mAux=mPAHFCon,headAux=95*2989,etaAux=0.85*0.954,T_start=TCWSet) annotation(Placement(transformation(extent={{21,-20},
              {-21,20}},
          rotation=90,
          origin={-40,153})));
    BaselineComponents.TowerBank towers(n=5,QCell=QTowerCell,TCWSet=TCWSet,dTCW=dTCW,approach=towerApproach,fanRatio=towerFanPowerRatio) annotation(Placement(transformation(extent={{81,180},
              {42,219}})));
    Buildings.Fluid.FixedResistances.PressureDrop decoupler(redeclare package Medium=Medium.MediumW,m_flow_nominal=200,dp_nominal=100) annotation(Placement(transformation(extent={{65,58.5},
              {45,76.5}},                                                                                                                                                                             rotation=180,
          origin={115,88.5})));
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
      annotation(Placement(transformation(extent={{10,-10},{-10,10}},origin={130,101})));
    Buildings.Fluid.FixedResistances.Junction junSup(
      redeclare package Medium=Medium.MediumW,
      m_flow_nominal={5*mPriUnit,decoupler.m_flow_nominal-5*mPriUnit,-decoupler.m_flow_nominal},
      dp_nominal={0,0,0},energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState)
      "Evaporator outlet, secondary suction and bidirectional common pipe"
      annotation(Placement(transformation(extent={{10,-10},{-10,10}},rotation=90,origin={-40,21})));
    Buildings.Fluid.FixedResistances.Junction junRet(
      redeclare package Medium=Medium.MediumW,
      m_flow_nominal={5*mPriUnit-decoupler.m_flow_nominal,-5*mPriUnit,decoupler.m_flow_nominal},
      dp_nominal={0,0,0},energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState)
      "Load return, primary suction and bidirectional common pipe"
      annotation(Placement(transformation(extent={{10,-10},{-10,10}},rotation=-90,origin={180.5,21})));
    output SI.Power P_Facility=pumpFW.P, Q_HX=mCHW*cpFW*deltaT_CHW "Estimated cold-side duty from inline sensors, positive for heat absorbed";
    output SI.Temperature T_FWS=TFWS.T, T_FWR=TFWR.T;
    output SI.TemperatureDifference deltaT_FW=TFWR.T-TFWS.T, errFW=TFWS.T-TFWSet;
    output Real FWS_degC=TFWS.T-273.15, FWR_degC=TFWR.T-273.15;
    output SI.MassFlowRate mFW=flowFW.m_flow, mFWThroughHX=HX.port_a2.m_flow;
    output Real openingHX=valCHW.y;
    Buildings.Fluid.HeatExchangers.PlateHeatExchangerEffectivenessNTU HX(redeclare package Medium1=Medium.MediumW,redeclare package Medium2=Medium.MediumW,m1_flow_nominal=5*mSecUnit,m2_flow_nominal=mFWNom,dp1_nominal=dpHXCold,dp2_nominal=dpHXHot,configuration=Buildings.Fluid.Types.HeatExchangerConfiguration.CounterFlow,use_Q_flow_nominal=false,eps_nominal=epsFW) annotation(Placement(transformation(extent={{42,-114},
              {82,-74}})));
    Buildings.Fluid.FixedResistances.PressureDrop distCHW(redeclare package Medium=Medium.MediumW,m_flow_nominal=5*mSecUnit,dp_nominal=dpDistribution) annotation(Placement(transformation(extent={{146,-92},
              {166,-72}})));
    Modelica.Blocks.Sources.RealExpression itDemand(y=ITLoadTable.y[1]) annotation(Placement(transformation(extent={{0,-152},
              {20,-132}})));
    BaselineComponents.DataCenter dataCenter(redeclare package Medium=Medium.MediumW,m_flow_nominal=mFWNom,dp_nominal=dpIT,Q_flow_nominal=20e6,energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,T_start=TFWSet+dTFW,tau=30) annotation(Placement(transformation(extent={{47,-199},
              {86,-160}})));
    Buildings.Fluid.Movers.FlowControlled_m_flow pumpFW(redeclare package Medium=Medium.MediumW,m_flow_nominal=mFWNom,dp_nominal=dpIT+dpHXHot,nominalValuesDefineDefaultPressureCurve=true,use_riseTime=false,energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,T_start=TFWSet) annotation(Placement(transformation(extent={{-20,20},
              {20,-20}},
          rotation=-90,
          origin={-40,-142})));
    Buildings.Fluid.Sensors.MassFlowRate flowFW(redeclare package Medium=Medium.MediumW) annotation(Placement(transformation(extent={{-10,-10},
              {10,10}},
          rotation=0,
          origin={-20,-180})));
    Buildings.Fluid.Sensors.TemperatureTwoPort TFWS(redeclare package Medium=Medium.MediumW,m_flow_nominal=mFWNom,T_start=TFWSet) annotation(Placement(transformation(extent={{0,-190},
              {20,-170}})));
    Buildings.Fluid.Sensors.TemperatureTwoPort TFWR(redeclare package Medium=Medium.MediumW,m_flow_nominal=mFWNom,T_start=TFWSet+dTFW) annotation(Placement(transformation(extent={{122,
              -190},{142,-170}})));
    Buildings.Fluid.Sources.Boundary_pT refFW(redeclare package Medium=Medium.MediumW,nPorts=1,p=300000,T=TFWSet) annotation(Placement(transformation(extent={{-94,
              -116},{-74,-96}})));
    Buildings.Fluid.Actuators.Valves.TwoWayLinear valCHW(redeclare package Medium=Medium.MediumW,m_flow_nominal=5*mSecUnit,dpValve_nominal=dpValve,strokeTime=12,l=0.001,y_start=0.25) annotation(Placement(transformation(extent={{90,-92},
              {110,-72}})));
    Modelica.Blocks.Sources.RealExpression fwFeedback[3](y={TFWS.T,secondary.P,pumpFW.P})
      annotation(Placement(transformation(extent={{-258,-64},{-238,-44}})));
    Buildings.Fluid.Sensors.TemperatureTwoPort TCHWS(redeclare package Medium=Medium.MediumW,m_flow_nominal=5*mSecUnit) annotation(Placement(transformation(extent={{-29,-92},
              {-9,-72}})));
    Buildings.Fluid.Sensors.TemperatureTwoPort TCHWR(redeclare package Medium=Medium.MediumW,m_flow_nominal=5*mSecUnit) annotation(Placement(transformation(extent={{135,
              73.8},{153,91.8}},                                                                                                                                                        rotation=90,
          origin={263.8,-193})));
    Buildings.Fluid.Sensors.MassFlowRate mLoad(redeclare package Medium=Medium.MediumW) annotation(Placement(transformation(extent={{2,-92},
              {22,-72}})));
    Buildings.Fluid.Sensors.RelativePressure dpLoad(redeclare package Medium=Medium.MediumW) annotation(Placement(transformation(extent={{65,-48},
              {85,-28}})));
    Buildings.Fluid.Sensors.TemperatureTwoPort TCWS(
      redeclare package Medium=Medium.MediumW,
      m_flow_nominal=5*chiData.mCon_flow_nominal)
      annotation(Placement(transformation(extent={{20,190},{0,210}})));
    Buildings.Fluid.Sensors.TemperatureTwoPort TCWR(
      redeclare package Medium=Medium.MediumW,
      m_flow_nominal=5*chiData.mCon_flow_nominal)
      annotation(Placement(transformation(extent={{120,189.5},{100,209.5}})));
    Buildings.Fluid.Sources.Boundary_pT refCHW(redeclare package Medium=Medium.MediumW,nPorts=1,p=300000,T=TCHWSet+dTCHW) annotation(Placement(transformation(extent={{221,-6},
              {201,14}})));
    Buildings.Fluid.Sources.Boundary_pT refCW(redeclare package Medium=Medium.MediumW,nPorts=1,p=300000,T=TCWSet) annotation(Placement(transformation(extent={{-81,189},
              {-61,209}})));

    BaselineComponents.PlantMeters meters annotation(Placement(transformation(extent={{-200,80},
              {-161,119}})));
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
    Modelica.Blocks.Sources.RealExpression feedback[7](y={ITLoadTable.y[1],TCHWS.T,chillers.Q,dpLoad.p_rel,weather.y[2],TCWS.T,chillers.capacityFactor}) annotation(Placement(transformation(extent={{-258,-1},
              {-238,19}})));
    Modelica.Blocks.Sources.IntegerExpression counts[2](y={chillers.nRun,chillers.nPump}) annotation(Placement(transformation(extent={{-258,
              -23},{-238,-3}})));
    Modelica.Blocks.Sources.RealExpression meterSignals[10](y={ITLoadTable.y[1],chillers.P,primary.P,supervisor.PSecFW,condenser.P,towers.P,chillers.Q,towers.Q,TCWS.T,TCWR.T}) annotation(Placement(transformation(extent={{-239,91},
              {-219,111}})));
    Modelica.Blocks.Sources.RealExpression primaryCmd[15](y=cat(1,supervisor.priSpeed,supervisor.priSpeed,{supervisor.priAux})) annotation(Placement(transformation(extent={{122,22},
              {139,42}})));
    Modelica.Blocks.Sources.RealExpression condenserCmd[11](y=cat(1,supervisor.conSpeed,supervisor.conSpeed,{supervisor.conAux})) annotation(Placement(transformation(extent={{-101,
              176},{-85,192}})));
    Modelica.Blocks.Sources.RealExpression secondaryCmd[11](y=cat(1,supervisor.secSpeed,supervisor.secValve,{0.0})) annotation(Placement(transformation(extent={{-96,-5},
              {-80,11}})));
    Modelica.Blocks.Sources.RealExpression towerCmd[11](y=cat(1,supervisor.towerSpeed,supervisor.towerValve,{weather.y[2]})) annotation(Placement(transformation(extent={{20,160},
              {36,176}})));
    Modelica.Blocks.Sources.BooleanExpression chillerCmd[10](y=cat(1,supervisor.request,supervisor.tripSignal.y)) annotation(Placement(transformation(extent={{21,138},
              {37,154}})));
    Modelica.Blocks.Sources.BooleanExpression pumpFeedback[10](y=cat(1,chillers.pumpRequest,chillers.fault.y)) annotation(Placement(transformation(extent={{-256,
              -41},{-240,-25}})));
  equation
    assert(not fifthRequested or (not chillers.fault[5].y and (nTarget==5 or chillers.fault[1].y or chillers.fault[2].y or chillers.fault[3].y or chillers.fault[4].y)),"CH5 requested outside emergency operation");
    der(supplyHigh_h)=if T_CHWS>TCHWSet+2*5/9 then 1/3600 else 0;
    connect(primaryCmd.y,primary.cmd) annotation(Line(points={{139.85,32},{168.3,
            32},{168.3,43.45}},                                                                                  color={0,0,127},
        pattern=LinePattern.Dash));
    connect(condenserCmd.y,condenser.cmd) annotation(Line(points={{-84.2,184},
            {-52.2,184},{-52.2,176.1}},                                                                                    color={0,0,127},
        pattern=LinePattern.Dash));
    connect(secondaryCmd.y,secondary.cmd) annotation(Line(points={{-79.2,3},{-52.2,
            3},{-52.2,-10}},                                                                                 color={0,0,127},
        pattern=LinePattern.Dash));
    connect(towerCmd.y,towers.cmd) annotation(Line(points={{36.8,168},{88,168},
            {88,187.605},{82.95,187.605}},                                                                  color={0,0,127},
        pattern=LinePattern.Dash));
    connect(chillerCmd.y,chillers.cmd) annotation(Line(points={{37.8,146},{108,146},
            {108,108.8},{84,108.8}},                                                                            color={255,0,255},
        pattern=LinePattern.Dash));
    connect(pumpFeedback.y,supervisor.pumpRequest) annotation(Line(points={{-239.2,
            -33},{-210,-33},{-210,-26.5111},{-202.05,-26.5111}},                                                                      color={255,0,255},
        pattern=LinePattern.Dash));
    connect(feedback.y,supervisor.feedback) annotation(Line(points={{-237,9},{
            -212,9},{-212,-7.37778},{-202.05,-7.37778}},                                                           color={0,0,127},
        pattern=LinePattern.Dash));
    connect(counts.y,supervisor.counts) annotation(Line(points={{-237,-13},{-210,
            -13},{-210,-15.5778},{-202.05,-15.5778}},                                                          color={255,127,0},
        pattern=LinePattern.Dash));
    connect(meterSignals.y,meters.u) annotation(Line(points={{-218,101},{-208.975,
            101},{-208.975,101.273},{-201.95,101.273}},                               color={0,0,127},
        pattern=LinePattern.Dash));
    connect(refCHW.ports[1],junRet.port_1) annotation(Line(points={{201,4},{180.5,
            4},{180.5,11}},                                                                           color={0,127,255},thickness=1,
        pattern=LinePattern.Dash));
    connect(junRet.port_2,primary.port_a) annotation(Line(points={{180.5,31},{
            180.5,45.5}},                                                                 color={0,127,255},thickness=1,
        pattern=LinePattern.Dash));
    connect(primary.port_b,TMixed.port_a) annotation(Line(points={{180.5,86.5},
            {180.5,101},{140,101}},                                                                color={0,127,255},thickness=1,
        pattern=LinePattern.Dash));
    connect(TMixed.port_b,chillers.eva_a) annotation(Line(points={{120,101},{82,101}},
                                                                                   color={0,127,255},thickness=1,
        pattern=LinePattern.Dash));
    connect(chillers.eva_b,junSup.port_1) annotation(Line(points={{42,101},{-40,
            101},{-40,31}},                                                                    color={0,127,255},thickness=1));
    connect(junSup.port_2,secondary.port_a) annotation(Line(points={{-40,11},{
            -40,-12}},                                                                     color={0,127,255},thickness=1));
    connect(secondary.port_b,TCHWS.port_a) annotation(Line(points={{-40,-52},{
            -40,-82},{-29,-82}},                                                      color={0,127,255},
        thickness=1));
    connect(TCHWS.port_b,mLoad.port_a) annotation(Line(points={{-9,-82},{2,-82}}, color={0,127,255},
        thickness=1));


    connect(TCHWR.port_b,junRet.port_1) annotation(Line(points={{181,-40},{181,
            -23},{180.5,-23},{180.5,11}},                                                                    color={0,127,255},thickness=1,
        pattern=LinePattern.Dash));
    connect(junSup.port_3,decoupler.port_a) annotation(Line(points={{-30,21},{
            50,21}},                                                                   color={0,127,255},thickness=1));
    connect(decoupler.port_b,junRet.port_3) annotation(Line(points={{70,21},{170.5,
            21}},                                                                       color={0,127,255},thickness=1));



    connect(refCW.ports[1],condenser.port_a) annotation(Line(points={{-61,199},
            {-40,199},{-40,174}},                                                           color={0,150,120},
        thickness=1));
    connect(condenser.port_b,chillers.con_a) annotation(Line(points={{-40,132},
            {-40,124.2},{42,124.2}},                                                                          color={0,150,120},
        thickness=1));
    connect(chillers.con_b,TCWR.port_a) annotation(Line(points={{82,123.8},{132,
            123.8},{132,124},{180,124},{180,199.5},{120,199.5}},
                                                           color={0,150,120},
        thickness=1,
        pattern=LinePattern.Dash));
    connect(TCWR.port_b,towers.port_a) annotation(Line(points={{100,199.5},{81,
            199.5}},                                                                  color={0,150,120},
        thickness=1,
        pattern=LinePattern.Dash));
    connect(towers.port_b,TCWS.port_a) annotation(Line(points={{42,199.5},{28,
            199.5},{28,200},{20,200}},
                               color={0,150,120},
        thickness=1));
    connect(TCWS.port_b,condenser.port_a) annotation(Line(points={{0,200},{-40,
            200},{-40,174}},
                       color={0,150,120},
        thickness=1));

    connect(fwFeedback.y,supervisor.fwFeedback) annotation(Line(points={{-237,
            -54},{-212,-54},{-212,-35.6222},{-202.05,-35.6222}},                                                              color={0,0,127},pattern=LinePattern.Dash));
    connect(mLoad.port_b,HX.port_a1) annotation(Line(points={{22,-82},{42,-82}},  color={0,127,255},
        thickness=1));
    connect(HX.port_b1,valCHW.port_a) annotation(Line(points={{82,-82},{90,-82}},  color={0,127,255}));
    connect(valCHW.port_b,distCHW.port_a) annotation(Line(points={{110,-82},{146,
            -82}},                                                                     color={0,127,255},
        thickness=1,
        pattern=LinePattern.Dash));
    connect(distCHW.port_b,TCHWR.port_a) annotation(Line(points={{166,-82},{181,
            -82},{181,-58}},                                                                      color={0,127,255},
        thickness=1,
        pattern=LinePattern.Dash));
    connect(dpLoad.port_a,HX.port_a1) annotation(Line(points={{65,-38},{30,-38},
            {30,-82},{42,-82}},                                                                    color={0,127,255},
        thickness=1));
    connect(dpLoad.port_b,valCHW.port_b) annotation(Line(points={{85,-38},{122,
            -38},{122,-82},{110,-82}},                                                                  color={0,127,255},
        thickness=1));
    connect(TFWR.port_b,HX.port_a2) annotation(Line(points={{142,-180},{180,-180},
            {180,-106},{82,-106}},                                                                     color={0,148,130},
        thickness=1,
        pattern=LinePattern.Dash));
    connect(HX.port_b2,pumpFW.port_a) annotation(Line(points={{42,-106},{-40,-106},
            {-40,-122}},                                                                                                            color={0,148,130},
        thickness=1));
    connect(refFW.ports[1],pumpFW.port_a) annotation(Line(points={{-74,-106},{
            -40,-106},{-40,-122}},                                                         color={0,148,130},
        thickness=1));
    connect(pumpFW.port_b,flowFW.port_a) annotation(Line(points={{-40,-162},{-40,
            -180},{-30,-180}},                                                            color={0,148,130},
        thickness=1));
    connect(flowFW.port_b,TFWS.port_a) annotation(Line(points={{-10,-180},{0,-180}},   color={0,148,130},
        thickness=1));
    connect(TFWS.port_b,dataCenter.port_a) annotation(Line(points={{20,-180},{
            36.5,-180},{36.5,-179.5},{47,-179.5}},                                        color={0,148,130},
        thickness=1));
    connect(dataCenter.port_b,TFWR.port_a) annotation(Line(points={{86,-179.5},
            {116,-179.5},{116,-180},{122,-180}},                                        color={0,148,130},
        pattern=LinePattern.Dash,
        thickness=1));
    connect(itDemand.y,dataCenter.P_IT) annotation(Line(points={{21,-142},{36,
            -142},{36,-167.8},{43.1,-167.8}},                                                      color={0,0,127},
        pattern=LinePattern.Dash));
    connect(supervisor.mSet,pumpFW.m_flow_in) annotation(Line(points={{-177.45,
            -43.8222},{-177.45,-142},{-64,-142}},                                                                                      color={0,0,127},pattern=LinePattern.Dash));
    connect(supervisor.yValve,valCHW.y) annotation(Line(points={{-166.175,-43.8222},
            {-166.175,-64},{100,-64},{100,-70}},                                                                                        color={0,0,127},pattern=LinePattern.Dash));
    annotation(Diagram(coordinateSystem(preserveAspectRatio=false,extent={{-260,-220},
              {220,220}})),
      Icon(coordinateSystem(extent={{-100,-100},{100,100}})),
      experiment(StopTime=86400,Interval=30,Tolerance=0.0001,__Dymola_Algorithm="Dassl"),
      Documentation(info="<html><p>A single plant HX isolates the facility loop. The HeaterCooler represents the combined CDU and IT load. TFWS and TFWR bracket this load. No separate TCS pump power is assumed. The PI opens the chilled-water return valve when TFWS rises. Facility flow is IT power divided by cp and 22 degF, not a fixed return temperature. The remote pressure sensor spans HX plus valve only. Rated secondary pressure budget is 30 + 60 + 390 kPa. Original secondary pump count schedule retained; validate actual pump minimum flow. TCHWR measures the variable terminal return. TMixed measures water entering the evaporator bank downstream of the primary pumps. junSup and junRet are steady-state tees with zero extra pressure drop. The common pipe allows flow in either direction. The CHW pressure reference stays on the suction side. Sensor-based heat estimates are approximate during transients. Pump electricity includes pumpFW once. HX effectiveness, pressure drops, controller gains and pump data are provisional. The 30 and 40 degC examples request four chillers initially and use a 60 s staging review. Check startup and chiller operating limits before annual use. No dynamic validation performed.</p></html>"));
  end BaselineHX;

  partial model AirRejectionHX
    "Primary CHW economizer upstream of the common pipe and secondary rack HX"
    extends Modelica.Icons.Example;
    replaceable model Rejector=PSUDC.BaselineComponents.DryCoolerBank
      constrainedby PSUDC.BaselineComponents.RejectionBank;
    parameter Modelica.Units.SI.HeatFlowRate dryCellCapacity(min=1)=5.4e6 "Full-speed dry capacity at rating, per cell";
    parameter Real dryApproach(unit="K",min=1)=5;
    parameter Real dryFanRatio(min=0)=0.04;
    parameter Real dryBranchDP(unit="Pa",min=1)=110000;
    parameter Real dryRating(unit="K")=311.15;
    parameter Real dryCeiling(unit="K")=308.15 "Operating target ceiling, distinct from the coil rating";
    parameter Real hybridCeiling(unit="K")=303.65;
    parameter Real startWet(unit="K")=304.15, stageStep(unit="K",min=0.1)=1.5, hysteresisK(unit="K",min=0.1)=1.25;
    // Feed the target directly through the common reset with zero added approach.
    // Actual dry and wet bulb measurements stay on the equipment command bus.
    output Real dryDesignAir_degC=dryRating-273.15-dryApproach;
    output Real dryDesignRange_K=dTCW*dryCellCapacity/QTowerCell;
    output Real dryFourMW=4*dryCellCapacity/1e6;
    output Real dryFanRated_kW=4*dryCellCapacity*dryFanRatio/1000;
    output Real dryTrackingError_K=TCWS.T-supervisor.towerReset.TSet;
    output Real dryTarget(unit="K")=min(weather.y[1]+dryApproach,dryCeiling);
    output Real normalTarget(unit="K")=max(291.48333333,if towers.kind==2 then dryTarget else max(weather.y[2]+towerApproach,min(hybridCeiling,dryTarget)));
    output Real scheduledCW(unit="K")=if cwRecovery then max(condenserTarget,normalTarget) else if useWSE and (wseEnabled or weather.y[1]+dryApproach<TCHWSet+3)
      then max(cwFloor,max(TCHWSet-approachReserve,dryTarget)) else normalTarget;
    Real filteredCW(unit="K",start=TCWSet,fixed=false);
    output Real rejectionTarget(unit="K")=if cwRecovery or not useWSE then scheduledCW else filteredCW;
    output Real CWSet_degC=supervisor.towerReset.TSet-273.15;
    output SI.Power P_DryFan=towers.PDry, P_WetFan=towers.PWet;
    output SI.HeatFlowRate Q_Dry=towers.QDry, Q_Wet=towers.QWet, Q_Rejected=towers.Q;
    output SI.MassFlowRate mDry=towers.mDry, mWet=towers.mWet;
    output Integer nDry=towers.nDry, nWet=towers.nWet;
    output Integer rejectionKind=towers.kind "1 wet, 2 dry, 3 hybrid";

    import SI=Modelica.Units.SI;
    parameter Boolean enablePAHF=false;
    parameter SI.Temperature TCHWSet=273.15+(44-32)*5/9, TCWSet=273.15+(85-32)*5/9;
    parameter SI.TemperatureDifference dTCHW=12*5/9, dTCW=10*5/9, towerApproach=7*5/9;
    parameter SI.MassFlowRate mPriUnit=1710*0.0000630901964*997, mSecUnit=mPriUnit, mConUnit=7050*0.0000630901964*997;
    parameter SI.MassFlowRate mPAHFPri=4000*0.0000630901964*997, mPAHFCon=6000*0.0000630901964*997;
    parameter Boolean normalizeExcelPower=true "True anchors full load to 767 kW. False uses the raw kW per ton curve";
    parameter Boolean useLiftCorrection=true "False restores constant core temperature modifiers and original PLR power";
    parameter Data.BaselineChillerData chiData(
        capFunT=if useLiftCorrection then {1-Data.capSlopeCW*Data.cwRefC,0,0,Data.capSlopeCW,0,0} else {1,0,0,0,0,0},
        EIRFunT=if useLiftCorrection then {1-Data.eirSlopeCW*Data.cwRefC,0,0,Data.eirSlopeCW,0,0} else {1,0,0,0,0,0});
    output Real chillerInlet_degC=chillers.enteringCW_C;
    output Real capacityFactor=chillers.capacityFactor;
    output Real dutyCapacity_MW=-4*chiData.QEva_flow_nominal*capacityFactor/1e6;
    output Real excelOnly_kW=sum(chillers.rawW)/1000;
    output Real liftDelta_kW=(chillers.P-sum(chillers.rawW))/1000;
    output Real overLimit_K=noEvent(max(0,chillers.enteringCW_C-40));
    output Real proxyExcess_K=noEvent(max(0,max(24-chillers.enteringCW_C,chillers.enteringCW_C-35)));
    parameter SI.Power QTowerCell=-chiData.QEva_flow_nominal+Data.baselineReferencePower;
    parameter Real towerFanPowerRatio=0.02;
    parameter Real primaryMotorHP=30, secondaryMotorHP=200, condenserMotorHP=200, PAHFPrimaryMotorHP=150, PAHFCondenserMotorHP=250;
    parameter SI.Power primaryReferencePower=22000, secondaryReferencePower=159000, condenserReferencePower=159000, PAHFPrimaryReferencePower=52000, PAHFCondenserReferencePower=156390;
    Modelica.Blocks.Sources.CombiTimeTable ITLoadTable(tableOnFile=false,table=PSUDC.Data.ITLoad.table,columns={2},smoothness=Modelica.Blocks.Types.Smoothness.ConstantSegments) annotation(Placement(transformation(extent={{-260,
              121},{-240,141}})));
    Modelica.Blocks.Sources.CombiTimeTable weather(tableOnFile=false,table=PSUDC.Data.Weather.table,columns={2,3},smoothness=Modelica.Blocks.Types.Smoothness.LinearSegments) annotation(Placement(transformation(extent={{-260,60},
              {-240,80}})));
    parameter SI.Time reviewPeriod(min=1)=10 "Staging decision interval";
    parameter SI.Time modeReviewPeriod(min=1)=10 "WSE mode and VFD enable review interval";
    parameter Integer firstRequest(min=1,max=4)=1 "Initial requested chillers only";
    parameter Boolean eventDispatch=false;
    Control.WSEPlantSupervisor supervisor(flowPerUnit=hydraulicPerUnit,haveFW=true,TFWSet=TFWSet,cpFW=cpFW,dTFW=dTFW,secondary(dpRemote=dpTerminal,pi(k=1.5e-6,Ti=30)),eventDispatch=eventDispatch,reviewPeriod=reviewPeriod,firstRequest=firstRequest,enablePAHF=enablePAHF,QNom=-chiData.QEva_flow_nominal,TSet=TCHWSet,towerApproach=0,
      useWSE=useWSE,dryApproach=dryApproach,approachReserve=approachReserve,
      modeReviewPeriod=modeReviewPeriod) annotation(Placement(transformation(extent={{-200,
              -42},{-159,-1}})));
    BaselineComponents.PumpBank primary(n=7,haveAux=true,mUnit=mPriUnit,head=55*2989,eta=0.85*0.94,mAux=mPAHFPri,headAux=55*2989,etaAux=0.85*0.94,T_start=TCHWSet+dTCHW) annotation(Placement(transformation(extent={{-20.5,
              -20},{20.5,20}},
          rotation=90,
          origin={180.5,66})));
    BaselineComponents.IntegratedCHWBank chillers(n=5,allowRecycle=useRecycle,regularizeRecycle=regularizeRecycle,mixTarget=condenserTarget,mCW=mWSEConDesign,mCHW=mWSEDesign,epsWSE=epsWSE,normalizeExcelPower=normalizeExcelPower,chiData=chiData,TCHWSet=TCHWSet,TCWSet=TCWSet) annotation(Placement(transformation(extent={{82,132},
              {42,92}})));
    BaselineComponents.PumpBank secondary(n=5,mUnit=mSecUnit,head=190*2989,eta=0.85*0.94,T_start=TCHWSet) annotation(Placement(transformation(extent={{-20,20},
              {20,-20}},
          rotation=-90,
          origin={-40,-32})));
    BaselineComponents.PumpBank condenser(n=5,haveAux=true,mUnit=mConUnit,head=85*2989,eta=0.85*0.94,mAux=mPAHFCon,headAux=95*2989,etaAux=0.85*0.954,T_start=TCWSet) annotation(Placement(transformation(extent={{21,-20},
              {-21,20}},
          rotation=90,
          origin={-40,153})));
    Rejector towers(n=5,dryCellCapacity=dryCellCapacity,dryApproach=dryApproach,dryFanRatio=dryFanRatio,dryBranchDP=dryBranchDP,dryRating=dryRating,startWet=startWet,stageStep=stageStep,hysteresisK=hysteresisK,QCell=QTowerCell,TCWSet=TCWSet,dTCW=dTCW,approach=towerApproach,fanRatio=towerFanPowerRatio) annotation(Placement(transformation(extent={{81,180},
              {42,219}})));
    Buildings.Fluid.FixedResistances.PressureDrop decoupler(redeclare package Medium=Medium.MediumW,m_flow_nominal=200,dp_nominal=100) annotation(Placement(transformation(extent={{65,58.5},
              {45,76.5}},                                                                                                                                                                             rotation=180,
          origin={115,88.5})));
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
    output Real mixedReturn_degC=TMixed.T-273.15 "Primary return entering the integrated plant before WSE or bypass";
    output SI.Power Q_FW=mFW*cpFW*deltaT_FW "IT-side estimate from facility temperatures";
    output Real valveActual=valCHW.y_actual;
    output SI.TemperatureDifference errDeltaFW=deltaT_FW-dTFW;
    Buildings.Fluid.Sensors.TemperatureTwoPort TMixed(redeclare package Medium=Medium.MediumW,m_flow_nominal=5*mPriUnit,T_start=TCHWSet+dTCHW)
      "Mixed CHW return at the evaporator inlet"
      annotation(Placement(transformation(extent={{10,-10},{-10,10}},origin={130,101})));
    Buildings.Fluid.FixedResistances.Junction junSup(
      redeclare package Medium=Medium.MediumW,
      m_flow_nominal={5*mPriUnit,decoupler.m_flow_nominal-5*mPriUnit,-decoupler.m_flow_nominal},
      dp_nominal={0,0,0},energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState)
      "Evaporator outlet, secondary suction and bidirectional common pipe"
      annotation(Placement(transformation(extent={{10,-10},{-10,10}},rotation=90,origin={-40,21})));
    Buildings.Fluid.FixedResistances.Junction junRet(
      redeclare package Medium=Medium.MediumW,
      m_flow_nominal={5*mPriUnit-decoupler.m_flow_nominal,-5*mPriUnit,decoupler.m_flow_nominal},
      dp_nominal={0,0,0},energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState)
      "Load return, primary suction and bidirectional common pipe"
      annotation(Placement(transformation(extent={{10,-10},{-10,10}},rotation=-90,origin={180.5,21})));
    parameter Boolean usePrimaryVFD=true, useCWVFD=true, useRecycle=true;
    parameter Boolean regularizeRecycle=true "Filter recycle feedback and use finite thermal volume";
    parameter SI.Temperature condenserTarget=297.65 "Local chiller inlet target";
    parameter SI.TemperatureDifference fcPrimaryDT=8.5, fcCWDT=5.7;
    parameter Real primaryMin(min=0.4,max=1)=0.62,cwMin(min=0.4,max=1)=0.72;
    parameter SI.MassFlowRate hydraulicPerUnit(min=10)=chiData.mEva_flow_nominal;
    output Real primarySpeed(start=1,fixed=true),cwSpeed(start=1,fixed=true);
    output SI.MassFlowRate primaryGoal=noEvent(max(1.06*mCHW,if nRun>0 then 0.88*nRun*hydraulicPerUnit
      else max(320,P_IT/(4186*max(2,fcPrimaryDT)))));
    output SI.MassFlowRate cwGoal=noEvent(max(430,P_IT/(4186*max(2,fcCWDT))));
    output SI.Power P_Recirculation=chillers.plant.recyclePump.P;
    output SI.Power P_CWMain=condenser.P;
    output Real total_kW=PCoolingElectrical/1000,primary_kW=P_Primary/1000,cwMain_kW=P_CWMain/1000,
      recycle_kW=P_Recirculation/1000,compressor_kW=P_Chiller/1000;
    output SI.MassFlowRate mRecycle=chillers.plant.recycleFlow;
    output SI.MassFlowRate mConThrough=chillers.plant.flowChi;
    output SI.MassFlowRate mConFiltered=chillers.plant.filteredChiFlow;
    output SI.MassFlowRate mFreshCon=chillers.plant.freshFlow;
    output Real recycleHead_kPa=chillers.plant.recycleHead_kPa;
    output Real recycleLimited(unit="1")=chillers.plant.recycleLimited;
    output Real recycleRatio=chillers.plant.recycleRatio;
    output Real recycleCorrection_kW=chillers.plant.returnedPower/1000;
    output Real cwHeader_degC=TCWS.T-273.15,cwReturn_degC=TCWR.T-273.15;
    output Real dryBulb_degC=weather.y[1]-273.15;
    output Real wetBulb_degC=weather.y[2]-273.15;
    output Boolean compressorLoaded=P_Chiller>=20000 or Q_Chiller>=0.02*max(P_IT,1000);
    output Boolean idleEnabled=nRun>0 and not compressorLoaded;
    output Integer thermalFloor=supervisor.stage.thermalFloor;
    output Real trimRequest_MW=supervisor.trimLoad/1e6;
    output Boolean lowInlet=nRun>0 and chillerInlet_degC<18.3333333;
    output Boolean cwRecovery=supervisor.cwRecovery;
    output Real bypassFraction=noEvent(max(0,mBypass)/max(1,mPrimary));
    output Integer hydraulicFloor=supervisor.stage.hydraulicFloor;
    Modelica.Blocks.Logical.Timer underTemp
      annotation(Placement(transformation(extent={{-156,164},{-136,184}})));
    discrete output Real lowInlet_h(start=0,fixed=true), reverseFlow_h(start=0,fixed=true);
    output SI.Energy E_Recirculation(start=0,fixed=true);
    Real pDrive,cDrive;
    Boolean pumpTrim;
    parameter Boolean useWSE=true "Allow plant-side free cooling";
    parameter SI.MassFlowRate mWSEDesign=550, mWSEConDesign=650;
    parameter Real epsWSE(min=0.1,max=0.95)=0.83;
    parameter SI.TemperatureDifference approachReserve(min=1)=2;
    parameter SI.Temperature cwFloor=277.15 "WSE low limit for CW reset, no freeze safety function";
    Modelica.Blocks.Sources.RealExpression wseInputs[12](y={ITLoadTable.y[1],weather.y[1],TCWS.T,
      TMixed.T,TCHWS.T,TFWS.T,Q_WSE,mWSE,mWSECW,underTemp.y,Q_Chiller,P_Chiller})
      annotation(Placement(transformation(extent={{-238,164},{-218,184}})));
    output SI.MassFlowRate mWSE=chillers.mWSE,mWSECW=chillers.mCWBranch;
    output SI.Temperature TAfterWSE=chillers.plant.TCHWSupWSE;
    output Real afterWSE_degC=TAfterWSE-273.15;
    output SI.HeatFlowRate Q_WSE=chillers.freeHeat, Q_Chiller=chillers.Q, Q_Trim=Q_Chiller;
    output Real WSE_MW=Q_WSE/1e6,trim_MW=Q_Chiller/1e6;
    output Real heatResidual_MW=(Q_WSE+Q_Chiller-HX.Q1_flow)/1e6;
    output Real yVal5=chillers.v5.y, yVal6=chillers.v6.y;
    output Boolean wseEnabled=supervisor.wseEnabled,fullRequest=supervisor.fullRequest;
    output Integer nPriEquivalent=if wseEnabled then max(nRun,if usePrimaryVFD and nRun==0 then 3 else 4) else nRun;
    output Integer nCWEquivalent=if wseEnabled then nRun+4 else nRun;
    output Boolean rejectionRequest[5]={chillers.running[i] or (wseEnabled and i<=4) for i in 1:5};
    output Boolean wseActive=supervisor.wseActive;
    output Boolean fullFC=supervisor.fullFC;
    output Boolean partialFC=wseActive and nRun>0;
    output Boolean directDryFC=fullFC and nWet==0 and nDry>0 and Q_Dry>1000;
    output Integer coolingMode=if fullFC then 2 else if partialFC then 1 else if nRun>0 then 0 else -1;
    output Real fwExcess_K=noEvent(max(0,TFWS.T-TFWSet-0.5));
    output Boolean dryWeatherCandidate=weather.y[1]+dryApproach+approachReserve<=TCHWSet;
    discrete output Real Hours_ProxyOutside(start=0,fixed=true,unit="h");
    discrete output Real Hours_Economizer(start=0,fixed=true,unit="h");
    discrete output Real Hours_FullFC(start=0,fixed=true,unit="h");
    discrete output Real Hours_PartialFC(start=0,fixed=true,unit="h");
    discrete output Real Hours_DirectDry(start=0,fixed=true,unit="h");
    discrete output Real Hours_Mechanical(start=0,fixed=true,unit="h");
    discrete output Real Hours_WSETransition(start=0,fixed=true,unit="h");
    discrete output Real Hours_FWHigh(start=0,fixed=true,unit="h");
    discrete output Real WSE_kWh(start=0,fixed=true);
    discrete Real lastTick(start=-1,fixed=true);
    discrete Real tick_h(start=0,fixed=true);
    discrete output Real Hours_DryReject(start=0,fixed=true,unit="h");
    discrete output Real Hours_WetReject(start=0,fixed=true,unit="h");
    discrete output Real Hours_BothReject(start=0,fixed=true,unit="h");
    discrete output Real Hours_Spare(start=0,fixed=true,unit="h");
    discrete output Real Hours_MechOnly(start=0,fixed=true,unit="h");
    discrete output Real Hours_DryPossible(start=0,fixed=true,unit="h");
    Buildings.Fluid.Sensors.TemperatureTwoPort TPrimaryCHWS(
      redeclare package Medium=Medium.MediumW,m_flow_nominal=5*chiData.mEva_flow_nominal,
      T_start=TCHWSet,tau=1)
      annotation(Placement(transformation(extent={{13,91},{-7,111}})));
    output Real primaryCHWS_degC=TPrimaryCHWS.T-273.15;
    output SI.Power P_Facility=pumpFW.P, Q_HX=mCHW*cpFW*deltaT_CHW "Estimated cold-side duty from inline sensors, positive for heat absorbed";
    output SI.Temperature T_FWS=TFWS.T, T_FWR=TFWR.T;
    output SI.TemperatureDifference deltaT_FW=TFWR.T-TFWS.T, errFW=TFWS.T-TFWSet;
    output Real FWS_degC=TFWS.T-273.15, FWR_degC=TFWR.T-273.15;
    output SI.MassFlowRate mFW=flowFW.m_flow, mFWThroughHX=HX.port_a2.m_flow;
    output Real openingHX=valCHW.y;
    Buildings.Fluid.HeatExchangers.PlateHeatExchangerEffectivenessNTU HX(redeclare package Medium1=Medium.MediumW,redeclare package Medium2=Medium.MediumW,m1_flow_nominal=5*mSecUnit,m2_flow_nominal=mFWNom,dp1_nominal=dpHXCold,dp2_nominal=dpHXHot,configuration=Buildings.Fluid.Types.HeatExchangerConfiguration.CounterFlow,use_Q_flow_nominal=false,eps_nominal=epsFW) annotation(Placement(transformation(extent={{42,-114},
              {82,-74}})));
    Buildings.Fluid.FixedResistances.PressureDrop distCHW(redeclare package Medium=Medium.MediumW,m_flow_nominal=5*mSecUnit,dp_nominal=dpDistribution) annotation(Placement(transformation(extent={{146,-92},
              {166,-72}})));
    Modelica.Blocks.Sources.RealExpression itDemand(y=ITLoadTable.y[1]) annotation(Placement(transformation(extent={{0,-152},
              {20,-132}})));
    BaselineComponents.DataCenter dataCenter(redeclare package Medium=Medium.MediumW,m_flow_nominal=mFWNom,dp_nominal=dpIT,Q_flow_nominal=20e6,energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,T_start=TFWSet+dTFW,tau=30) annotation(Placement(transformation(extent={{47,-199},
              {86,-160}})));
    Buildings.Fluid.Movers.FlowControlled_m_flow pumpFW(redeclare package Medium=Medium.MediumW,m_flow_nominal=mFWNom,dp_nominal=dpIT+dpHXHot,nominalValuesDefineDefaultPressureCurve=true,use_riseTime=false,energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,T_start=TFWSet) annotation(Placement(transformation(extent={{-20,20},
              {20,-20}},
          rotation=-90,
          origin={-40,-142})));
    Buildings.Fluid.Sensors.MassFlowRate flowFW(redeclare package Medium=Medium.MediumW) annotation(Placement(transformation(extent={{-10,-10},
              {10,10}},
          rotation=0,
          origin={-20,-180})));
    Buildings.Fluid.Sensors.TemperatureTwoPort TFWS(redeclare package Medium=Medium.MediumW,m_flow_nominal=mFWNom,T_start=TFWSet) annotation(Placement(transformation(extent={{0,-190},
              {20,-170}})));
    Buildings.Fluid.Sensors.TemperatureTwoPort TFWR(redeclare package Medium=Medium.MediumW,m_flow_nominal=mFWNom,T_start=TFWSet+dTFW) annotation(Placement(transformation(extent={{122,
              -190},{142,-170}})));
    Buildings.Fluid.Sources.Boundary_pT refFW(redeclare package Medium=Medium.MediumW,nPorts=1,p=300000,T=TFWSet) annotation(Placement(transformation(extent={{-94,
              -116},{-74,-96}})));
    Buildings.Fluid.Actuators.Valves.TwoWayLinear valCHW(redeclare package Medium=Medium.MediumW,m_flow_nominal=5*mSecUnit,dpValve_nominal=dpValve,strokeTime=12,l=0.001,y_start=0.25) annotation(Placement(transformation(extent={{90,-92},
              {110,-72}})));
    Modelica.Blocks.Sources.RealExpression fwFeedback[3](y={TFWS.T,secondary.P,pumpFW.P})
      annotation(Placement(transformation(extent={{-258,-64},{-238,-44}})));
    Buildings.Fluid.Sensors.TemperatureTwoPort TCHWS(redeclare package Medium=Medium.MediumW,m_flow_nominal=5*mSecUnit) annotation(Placement(transformation(extent={{-29,-92},
              {-9,-72}})));
    Buildings.Fluid.Sensors.TemperatureTwoPort TCHWR(redeclare package Medium=Medium.MediumW,m_flow_nominal=5*mSecUnit) annotation(Placement(transformation(extent={{135,
              73.8},{153,91.8}},                                                                                                                                                        rotation=90,
          origin={263.8,-193})));
    Buildings.Fluid.Sensors.MassFlowRate mLoad(redeclare package Medium=Medium.MediumW) annotation(Placement(transformation(extent={{2,-92},
              {22,-72}})));
    Buildings.Fluid.Sensors.RelativePressure dpLoad(redeclare package Medium=Medium.MediumW) annotation(Placement(transformation(extent={{65,-48},
              {85,-28}})));
    Buildings.Fluid.Sensors.TemperatureTwoPort TCWS(
      redeclare package Medium=Medium.MediumW,
      m_flow_nominal=5*chiData.mCon_flow_nominal)
      annotation(Placement(transformation(extent={{20,190},{0,210}})));
    Buildings.Fluid.Sensors.TemperatureTwoPort TCWR(
      redeclare package Medium=Medium.MediumW,
      m_flow_nominal=5*chiData.mCon_flow_nominal)
      annotation(Placement(transformation(extent={{120,189.5},{100,209.5}})));
    Buildings.Fluid.Sources.Boundary_pT refCHW(redeclare package Medium=Medium.MediumW,nPorts=1,p=300000,T=TCHWSet+dTCHW) annotation(Placement(transformation(extent={{221,-6},
              {201,14}})));
    Buildings.Fluid.Sources.Boundary_pT refCW(redeclare package Medium=Medium.MediumW,nPorts=1,p=300000,T=TCWSet) annotation(Placement(transformation(extent={{-81,189},
              {-61,209}})));

    BaselineComponents.PlantMeters meters annotation(Placement(transformation(extent={{-200,80},
              {-161,119}})));
    output SI.Power P_IT=ITLoadTable.y[1], P_Chiller=chillers.P, P_Primary=primary.P, P_Secondary=secondary.P, P_Condenser=condenser.P+P_Recirculation, P_Tower=towers.P, PCoolingElectrical=meters.cooling.y, P_Total=meters.total.y;
    output SI.Energy E_IT=meters.EIT.y, E_Cooling=meters.ECooling.y, E_Chiller=meters.EChiller.y, E_Pumps=meters.EPumps.y, E_Fans=meters.EFans.y, E_Unmet=meters.EUnmet.y;
    output SI.Power QDelivered=HX.Q1_flow, QUnmet=meters.unmet.Q;
    output SI.Temperature T_CHWS=TCHWS.T, T_CHWR=TCHWR.T, T_CWS=TCWS.T, T_CWR=TCWR.T;
    output Integer nRun=chillers.nRun;
    output Integer nTarget=supervisor.stage.target;
    output Boolean fifthRequested=supervisor.request[5];
    output Boolean fifthRunning=chillers.running[5];
    output Real standby_kW=chillers.machineW[5]/1000;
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
    Modelica.Blocks.Sources.RealExpression feedback[9](y={ITLoadTable.y[1],TCHWS.T,chillers.Q,dpLoad.p_rel,rejectionTarget,TCWS.T,chillers.capacityFactor,mCHW,mBypass}) annotation(Placement(transformation(extent={{-258,-1},
              {-238,19}})));
    Modelica.Blocks.Sources.IntegerExpression counts[3](y={chillers.nRun,nPriEquivalent,nCWEquivalent}) annotation(Placement(transformation(extent={{-258,
              -23},{-238,-3}})));
    Modelica.Blocks.Sources.RealExpression meterSignals[10](y={ITLoadTable.y[1],chillers.P,primary.P,supervisor.PSecFW,P_Condenser,towers.P,QDelivered,towers.QWet,TCWS.T,TCWR.T}) annotation(Placement(transformation(extent={{-239,91},
              {-219,111}})));
    Modelica.Blocks.Sources.RealExpression primaryCmd[15](y=cat(1,primarySpeed*supervisor.priSpeed,supervisor.priSpeed,{supervisor.priAux})) annotation(Placement(transformation(extent={{122,22},
              {139,42}})));
    Modelica.Blocks.Sources.RealExpression condenserCmd[11](y=cat(1,cwSpeed*supervisor.conSpeed,supervisor.conSpeed,{supervisor.conAux})) annotation(Placement(transformation(extent={{-101,
              176},{-85,192}})));
    Modelica.Blocks.Sources.RealExpression secondaryCmd[11](y=cat(1,supervisor.secSpeed,supervisor.secValve,{0.0})) annotation(Placement(transformation(extent={{-96,-5},
              {-80,11}})));
    Modelica.Blocks.Sources.RealExpression towerCmd[13](y=cat(1,supervisor.towerSpeed,supervisor.towerValve,{weather.y[2],weather.y[1],TCWS.T})) annotation(Placement(transformation(extent={{20,160},
              {36,176}})));
    Modelica.Blocks.Sources.BooleanExpression chillerCmd[11](y=cat(1,supervisor.request,supervisor.tripSignal.y,{wseEnabled})) annotation(Placement(transformation(extent={{21,138},
              {37,154}})));
    Modelica.Blocks.Sources.BooleanExpression pumpFeedback[10](y=cat(1,rejectionRequest,chillers.fault)) annotation(Placement(transformation(extent={{-256,
              -41},{-240,-25}})));
  initial equation
    filteredCW=scheduledCW;
  equation
    // Keep the original inlet alarm at all times, including enabled idle intervals.
    underTemp.u=lowInlet;
    der(filteredCW)=(scheduledCW-filteredCW)/15;
    der(E_Recirculation)=P_Recirculation;
    // Limit acceleration and slow the reduction. Keep valve commands independent of speed.
    pumpTrim=wseEnabled and not cwRecovery and (nRun>0 or fullFC);
    pDrive=if not usePrimaryVFD or not pumpTrim then 1 else
      noEvent(min(1,max(if nRun>0 then 0.93 else primaryMin,primarySpeed+
      min(0.08,max(-0.025,(primaryGoal-mPrimary)/1000+
      0.25*max(0,T_CHWS-TCHWSet-0.15)+0.10*max(0,errFW-0.3))))));
    cDrive=if not useCWVFD or not pumpTrim or lowInlet then 1 else
      noEvent(min(1,max(if nRun>0 then 0.93 else cwMin,cwSpeed+
      min(0.06,max(-0.018,(cwGoal-mWSECW)/1600+
      0.05*(deltaT_CW-fcCWDT)+0.20*max(0,T_CHWS-TCHWSet-0.15)+
      0.12*max(0,TCWS.T-rejectionTarget-0.3))))));
    der(primarySpeed)=(pDrive-primarySpeed)/8;
    der(cwSpeed)=(cDrive-cwSpeed)/10;
    connect(wseInputs.y,supervisor.wseFeedback) annotation(Line(
      points={{-217,174},{-214,174},{-214,-1},{-209.84,-1}},
      color={0,0,127},pattern=LinePattern.Dash));
    when sample(0,60) then
      tick_h=if pre(lastTick)<0 then 0 else (time-pre(lastTick))/3600;
      lastTick=time;
      Hours_Economizer=pre(Hours_Economizer)+(if wseActive then tick_h else 0);
      Hours_FullFC=pre(Hours_FullFC)+(if fullFC then tick_h else 0);
      Hours_PartialFC=pre(Hours_PartialFC)+(if partialFC then tick_h else 0);
      Hours_DirectDry=pre(Hours_DirectDry)+(if directDryFC then tick_h else 0);
      Hours_Mechanical=pre(Hours_Mechanical)+(if nRun>0 then tick_h else 0);
      Hours_WSETransition=pre(Hours_WSETransition)+(if coolingMode<0 then tick_h else 0);
      Hours_FWHigh=pre(Hours_FWHigh)+(if fwExcess_K>0 then tick_h else 0);
      WSE_kWh=pre(WSE_kWh)+max(0,Q_WSE)*tick_h/1000;
      Hours_DryReject=pre(Hours_DryReject)+(if nDry>0 and Q_Dry>1000 then tick_h else 0);
      Hours_WetReject=pre(Hours_WetReject)+(if nWet>0 and Q_Wet>1000 then tick_h else 0);
      Hours_BothReject=pre(Hours_BothReject)+(if nDry>0 and nWet>0 and Q_Dry>1000 and Q_Wet>1000 then tick_h else 0);
      Hours_Spare=pre(Hours_Spare)+(if fifthRunning then tick_h else 0);
      Hours_MechOnly=pre(Hours_MechOnly)+(if coolingMode==0 then tick_h else 0);
      Hours_DryPossible=pre(Hours_DryPossible)+(if dryWeatherCandidate and P_IT>1000 then tick_h else 0);
      lowInlet_h=pre(lowInlet_h)+(if lowInlet then tick_h else 0);
      reverseFlow_h=pre(reverseFlow_h)+(if mBypass < -10 then tick_h else 0);
      Hours_ProxyOutside=pre(Hours_ProxyOutside)+(if nRun>0 and proxyExcess_K>0 then tick_h else 0);
    end when;
    assert(not fifthRequested or (not chillers.fault[5] and (nTarget==5 or chillers.fault[1] or chillers.fault[2] or chillers.fault[3] or chillers.fault[4])),"CH5 requested outside emergency operation");
    der(supplyHigh_h)=if T_CHWS>TCHWSet+2*5/9 then 1/3600 else 0;
    connect(primaryCmd.y,primary.cmd) annotation(Line(points={{139.85,32},{168.3,
            32},{168.3,43.45}},                                                                                  color={0,0,127},
        pattern=LinePattern.Dash));
    connect(condenserCmd.y,condenser.cmd) annotation(Line(points={{-84.2,184},
            {-52.2,184},{-52.2,176.1}},                                                                                    color={0,0,127},
        pattern=LinePattern.Dash));
    connect(secondaryCmd.y,secondary.cmd) annotation(Line(points={{-79.2,3},{-52.2,
            3},{-52.2,-10}},                                                                                 color={0,0,127},
        pattern=LinePattern.Dash));
    connect(towerCmd.y,towers.cmd) annotation(Line(points={{36.8,168},{88,168},
            {88,187.605},{82.95,187.605}},                                                                  color={0,0,127},
        pattern=LinePattern.Dash));
    connect(chillerCmd.y,chillers.cmd) annotation(Line(points={{37.8,146},{108,146},
            {108,108.8},{84,108.8}},                                                                            color={255,0,255},
        pattern=LinePattern.Dash));
    connect(pumpFeedback.y,supervisor.pumpRequest) annotation(Line(points={{-239.2,
            -33},{-210,-33},{-210,-37.4444},{-210.25,-37.4444}},                                                                      color={255,0,255},
        pattern=LinePattern.Dash));
    connect(feedback.y,supervisor.feedback) annotation(Line(points={{-237,9},{
            -212,9},{-212,-5.19111},{-209.84,-5.19111}},                                                           color={0,0,127},
        pattern=LinePattern.Dash));
    connect(counts.y,supervisor.counts) annotation(Line(points={{-237,-13},{-210,
            -13},{-210,-26.5111},{-210.25,-26.5111}},                                                          color={255,127,0},
        pattern=LinePattern.Dash));
    connect(meterSignals.y,meters.u) annotation(Line(points={{-218,101},{-208.975,
            101},{-208.975,101.273},{-201.95,101.273}},                               color={0,0,127},
        pattern=LinePattern.Dash));
    connect(refCHW.ports[1],junRet.port_1) annotation(Line(points={{201,4},{180.5,
            4},{180.5,11}},                                                                           color={238,46,
            47},                                                                                                        thickness=1));
    connect(junRet.port_2,primary.port_a) annotation(Line(points={{180.5,31},{
            180.5,45.5}},                                                                 color={238,46,
            47},                                                                                            thickness=1));
    connect(primary.port_b,TMixed.port_a) annotation(Line(points={{180.5,86.5},
            {180.5,101},{140,101}},                                                                color={238,46,
            47},                                                                                                     thickness=1));
    connect(TMixed.port_b,chillers.eva_a) annotation(Line(points={{120,101},{82,101}},
                                                                                   color={238,46,
            47},                                                                                     thickness=1));
    connect(chillers.eva_b,TPrimaryCHWS.port_a) annotation(Line(points={{42,101},{13,101}},color={0,127,255},thickness=1));
    connect(TPrimaryCHWS.port_b,junSup.port_1) annotation(Line(points={{-7,101},{-40,
            101},{-40,31}},                                                                    color={0,127,255},thickness=1));
    connect(junSup.port_2,secondary.port_a) annotation(Line(points={{-40,11},{
            -40,-12}},                                                                     color={0,127,255},thickness=1));
    connect(secondary.port_b,TCHWS.port_a) annotation(Line(points={{-40,-52},{
            -40,-82},{-29,-82}},                                                      color={0,127,255},
        thickness=1));
    connect(TCHWS.port_b,mLoad.port_a) annotation(Line(points={{-9,-82},{2,-82}}, color={0,127,255},
        thickness=1));


    connect(TCHWR.port_b,junRet.port_1) annotation(Line(points={{181,-40},{181,
            -23},{180.5,-23},{180.5,11}},                                                                    color={238,46,
            47},                                                                                                               thickness=1));
    connect(junSup.port_3,decoupler.port_a) annotation(Line(points={{-30,21},{
            50,21}},                                                                   color={0,127,255},thickness=1));
    connect(decoupler.port_b,junRet.port_3) annotation(Line(points={{70,21},{170.5,
            21}},                                                                       color={0,127,255},thickness=1));



    connect(refCW.ports[1],condenser.port_a) annotation(Line(points={{-61,199},
            {-40,199},{-40,174}},                                                           color={28,108,
            200},
        thickness=1));
    connect(condenser.port_b,chillers.con_a) annotation(Line(points={{-40,132},
            {-40,124.2},{42,124.2}},                                                                          color={28,108,
            200},
        thickness=1));
    connect(chillers.con_b,TCWR.port_a) annotation(Line(points={{82,123.8},{132,
            123.8},{132,124},{180,124},{180,199.5},{120,199.5}},
                                                           color={238,46,47},
        thickness=1));
    connect(TCWR.port_b,towers.port_a) annotation(Line(points={{100,199.5},{81,
            199.5}},                                                                  color={238,46,
            47},
        thickness=1));
    connect(towers.port_b,TCWS.port_a) annotation(Line(points={{42,199.5},{28,
            199.5},{28,200},{20,200}},
                               color={28,108,200},
        thickness=1));
    connect(TCWS.port_b,condenser.port_a) annotation(Line(points={{0,200},{-40,
            200},{-40,174}},
                       color={28,108,200},
        thickness=1));

    connect(fwFeedback.y,supervisor.fwFeedback) annotation(Line(points={{-237,
            -54},{-212,-54},{-212,-35.6222},{-202.05,-35.6222}},                                                              color={0,0,127},pattern=LinePattern.Dash));
    connect(mLoad.port_b,HX.port_a1) annotation(Line(points={{22,-82},{42,-82}},  color={0,127,255},
        thickness=1));
    connect(HX.port_b1,valCHW.port_a) annotation(Line(points={{82,-82},{90,-82}},  color={0,127,255}));
    connect(valCHW.port_b,distCHW.port_a) annotation(Line(points={{110,-82},{146,
            -82}},                                                                     color={238,46,
            47},
        thickness=1));
    connect(distCHW.port_b,TCHWR.port_a) annotation(Line(points={{166,-82},{181,
            -82},{181,-58}},                                                                      color={238,46,
            47},
        thickness=1));
    connect(dpLoad.port_a,HX.port_a1) annotation(Line(points={{65,-38},{30,-38},
            {30,-82},{42,-82}},                                                                    color={0,127,255},
        thickness=1));
    connect(dpLoad.port_b,valCHW.port_b) annotation(Line(points={{85,-38},{122,
            -38},{122,-82},{110,-82}},                                                                  color={0,127,255},
        thickness=1));
    connect(TFWR.port_b,HX.port_a2) annotation(Line(points={{142,-180},{180,-180},
            {180,-106},{82,-106}},                                                                     color={238,46,
            47},
        thickness=1));
    connect(HX.port_b2,pumpFW.port_a) annotation(Line(points={{42,-106},{-40,
            -106},{-40,-122}},                                                                                                      color={28,108,
            200},
        thickness=1));
    connect(refFW.ports[1],pumpFW.port_a) annotation(Line(points={{-74,-106},{
            -40,-106},{-40,-122}},                                                         color={28,108,
            200},
        thickness=1));
    connect(pumpFW.port_b,flowFW.port_a) annotation(Line(points={{-40,-162},{-40,
            -180},{-30,-180}},                                                            color={28,108,
            200},
        thickness=1));
    connect(flowFW.port_b,TFWS.port_a) annotation(Line(points={{-10,-180},{0,-180}},   color={28,108,
            200},
        thickness=1));
    connect(TFWS.port_b,dataCenter.port_a) annotation(Line(points={{20,-180},{
            36.5,-180},{36.5,-179.5},{47,-179.5}},                                        color={28,108,
            200},
        thickness=1));
    connect(dataCenter.port_b,TFWR.port_a) annotation(Line(points={{86,-179.5},
            {116,-179.5},{116,-180},{122,-180}},                                        color={238,46,
            47},
        thickness=1));
    connect(itDemand.y,dataCenter.P_IT) annotation(Line(points={{21,-142},{36,
            -142},{36,-167.8},{43.1,-167.8}},                                                      color={0,0,127},
        pattern=LinePattern.Dash));
    connect(supervisor.mSet,pumpFW.m_flow_in) annotation(Line(points={{-177.45,
            -43.8222},{-177.45,-142},{-64,-142}},                                                                                      color={0,0,127},pattern=LinePattern.Dash));
    connect(supervisor.yValve,valCHW.y) annotation(Line(points={{-166.175,-43.8222},
            {-166.175,-64},{100,-64},{100,-70}},                                                                                        color={0,0,127},pattern=LinePattern.Dash));
    annotation(Diagram(coordinateSystem(preserveAspectRatio=false,extent={{-260,-220},{320,220}})),
      Icon(coordinateSystem(extent={{-100,-100},{100,100}})),
      experiment(StopTime=86400,Interval=30,Tolerance=0.0001,__Dymola_Algorithm="Dassl"),
      Documentation(info="<html><p>The local recycle pump is metered within condenser electricity. The WSE receives unmixed CW. Sustained low chiller inlet temperature requests a warm CW reset and blocks the economizer temporarily. This is supervisory control without a safety trip. Open chillers.plant for the Buildings IntegratedPrimaryPlantSide module. Its WSE is on the primary chilled-water return after the primary pumps. The existing secondary HX is the only facility-water interface. V5 bypasses the WSE and V6 bypasses the chiller evaporators. Controllers use measured water temperatures and minute dispatch. Check both chiller and WSE flows. Running compressors outside the original temperature curve require independent validation.</p></html>"));
  end AirRejectionHX;
end Templates;
