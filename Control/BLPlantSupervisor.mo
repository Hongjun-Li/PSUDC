within PSUDC.Control;
block BLPlantSupervisor
  parameter Integer rejectionKind(min=1,max=3)=1;
  parameter Real dryApproach=11.1, dryCeiling=308.15, hybridCeiling=303.65;
  Modelica.Blocks.Interfaces.RealInput feedback[7] annotation(Placement(transformation(extent={{-120,55},{-100,75}}),iconTransformation(extent={{-120,55},{-100,75}})));
  Modelica.Blocks.Interfaces.IntegerInput counts[2] annotation(Placement(transformation(extent={{-120,10},{-100,30}}),iconTransformation(extent={{-120,10},{-100,30}})));
  Modelica.Blocks.Interfaces.BooleanInput pumpRequest[10] "1..5 pump run-on, 6..10 equipment or flow fault" annotation(Placement(transformation(extent={{-120,-50},{-100,-30}},rotation=0),iconTransformation(extent={{-120,-50},{-100,-30}},rotation=0)));
  Modelica.Blocks.Interfaces.BooleanOutput request[5] annotation(Placement(transformation(extent={{100,75},{120,95}},rotation=0),iconTransformation(extent={{100,75},{120,95}},rotation=0)));
  Modelica.Blocks.Interfaces.RealOutput priSpeed[7] annotation(Placement(transformation(extent={{100,50},{120,70}},rotation=0),iconTransformation(extent={{100,50},{120,70}},rotation=0)));
  Modelica.Blocks.Interfaces.RealOutput priAux annotation(Placement(transformation(extent={{100,25},{120,45}},rotation=0),iconTransformation(extent={{100,25},{120,45}},rotation=0)));
  Modelica.Blocks.Interfaces.RealOutput secSpeed[5] annotation(Placement(transformation(extent={{100,0},{120,20}},rotation=0),iconTransformation(extent={{100,0},{120,20}},rotation=0)));
  Modelica.Blocks.Interfaces.RealOutput secValve[5] annotation(Placement(transformation(extent={{100,-25},{120,-5}},rotation=0),iconTransformation(extent={{100,-25},{120,-5}},rotation=0)));
  Modelica.Blocks.Interfaces.RealOutput conSpeed[5] annotation(Placement(transformation(extent={{100,-50},{120,-30}},rotation=0),iconTransformation(extent={{100,-50},{120,-30}},rotation=0)));
  Modelica.Blocks.Interfaces.RealOutput conAux annotation(Placement(transformation(extent={{100,-75},{120,-55}},rotation=0),iconTransformation(extent={{100,-75},{120,-55}},rotation=0)));
  Modelica.Blocks.Interfaces.RealOutput towerValve[5] annotation(Placement(transformation(extent={{100,-100},{120,-80}},rotation=0),iconTransformation(extent={{100,-100},{120,-80}},rotation=0)));
  Modelica.Blocks.Interfaces.RealOutput towerSpeed[5] annotation(Placement(transformation(extent={{100,-125},{120,-105}},rotation=0),iconTransformation(extent={{100,-125},{120,-105}},rotation=0)));
  parameter Boolean enablePAHF=false;
  parameter Real QNom=1175*3516.85284, TSet=279.8166667;
  parameter Real towerApproach=7*5/9;
  parameter Real reviewPeriod(min=1)=10;
  parameter Integer firstRequest(min=1,max=4)=1;
  BLStage stage(period=reviewPeriod, firstRequest=firstRequest,QNom=QNom,TSet=TSet) annotation(Placement(transformation(extent={{-65,58},{-25,94}})));
  BLRotation rotation annotation(Placement(transformation(extent={{-61,14},{-29,46}})));
  parameter Boolean eventDispatch=false;
  BLDispatch dispatch(eventDispatch=eventDispatch) annotation(Placement(transformation(extent={{20,58},{60,94}})));
  Modelica.Blocks.Sources.BooleanExpression tripSignal[5](y=pumpRequest[6:10]) annotation(Placement(transformation(extent={{-10,20},{10,40}})));
  BLPrimary primary(enablePAHF=enablePAHF) annotation(Placement(transformation(extent={{20,-11},{60,21}})));
  BLSecondary secondary annotation(Placement(transformation(extent={{20,-54},{60,-22}})));
  BLCondenser condenser(enablePAHF=enablePAHF) annotation(Placement(transformation(extent={{20,-96},{60,-64}})));
  BLTowerReset towerReset(approach=towerApproach,kind=rejectionKind,dryApproach=dryApproach,dryCeiling=dryCeiling,hybridCeiling=hybridCeiling) annotation(Placement(transformation(extent={{-80,-160},{-50,-130}})));
  BLTowerPI towerPI annotation(Placement(transformation(extent={{-30,-160},{0,-130}})));
  BLTowerStage towerStage annotation(Placement(transformation(extent={{20,-161},{60,-129}})));
  parameter Boolean haveFW=false "Enable facility controls for the HX plant" annotation(Evaluate=true);
  parameter Modelica.Units.SI.Temperature TFWSet=303.15 annotation(Dialog(enable=haveFW));
  parameter Modelica.Units.SI.TemperatureDifference dTFW(min=1)=22*5/9 annotation(Dialog(enable=haveFW));
  parameter Modelica.Units.SI.SpecificHeatCapacity cpFW(min=Modelica.Constants.small)=4184 annotation(Dialog(enable=haveFW));
  Modelica.Blocks.Interfaces.RealInput fwFeedback[3] if haveFW "Facility supply (K), secondary bank (W), facility pump (W)"
    annotation(Placement(transformation(extent={{-120,-320},{-100,-300}}),iconTransformation(extent={{-120,-100},{-100,-80}})));
  Modelica.Blocks.Interfaces.RealOutput yValve(unit="1") if haveFW "CHW valve command"
    annotation(Placement(transformation(extent={{100,-230},{120,-210}}),iconTransformation(extent={{-10,-10},{10,10}},rotation=-90,origin={65,-135})));
  Modelica.Blocks.Interfaces.RealOutput mSet(unit="kg/s") if haveFW "Facility flow command"
    annotation(Placement(transformation(extent={{100,-282},{120,-262}}),iconTransformation(extent={{-10,-10},{10,10}},rotation=-90,origin={10,-135})));
  Modelica.Blocks.Interfaces.RealOutput PSecFW(unit="W") "Pump subtotal for HX metering, unused without HX"
    annotation(Placement(transformation(extent={{100,-336},{120,-316}}),iconTransformation(extent={{-10,-10},{10,10}},rotation=-90,origin={-60,-135})));
  BLFacilityControl fwControl(TFWSet=TFWSet,dTFW=dTFW,cpFW=cpFW) if haveFW
    annotation(Placement(transformation(extent={{-20,-279.333333},{20,-212.666667}})));
  Modelica.Blocks.Math.Add sumSecFW if haveFW
    annotation(Placement(transformation(extent={{-10,-336},{10,-316}})));
equation
  connect(feedback[1],fwControl.PIT) annotation(Line(points={{-110,60.8333},{-126,60.8333},{-126,-272},{-23.3333,-272}},color={0,0,127}));
  connect(fwFeedback[1],fwControl.TSupply) annotation(Line(points={{-110,-310},{-70,-310},{-70,-296},{0,-296},{0,-282.667}},color={0,0,127}));
  connect(fwFeedback[2],sumSecFW.u1) annotation(Line(points={{-110,-310},{-60,-310},{-60,-320},{-12,-320}},color={0,0,127}));
  connect(fwFeedback[3],sumSecFW.u2) annotation(Line(points={{-110,-310},{-88,-310},{-88,-332},{-12,-332}},color={0,0,127}));
  connect(fwControl.yValve,yValve) annotation(Line(points={{23.3333,-220},{110,-220}},color={0,0,127}));
  connect(fwControl.mSet,mSet) annotation(Line(points={{23.3333,-272},{110,-272}},color={0,0,127}));
  connect(sumSecFW.y,PSecFW) annotation(Line(points={{11,-326},{110,-326}},color={0,0,127}));
  if not haveFW then
    PSecFW=0;
  end if;

  connect(feedback[1],stage.load) annotation(Line(points={{-110,60.8333},{-67,
          60.8333},{-67,90}},                                                          color={0,0,127}));
  connect(feedback[2],stage.TSup) annotation(Line(points={{-110,60},{-82,60},{-82,83},{-67,83}},color={0,0,127}));
  connect(feedback[3],stage.QActual) annotation(Line(points={{-110,64.1667},
          {-90,64.1667},{-90,76},{-67,76}},                                                        color={0,0,127}));
  connect(counts[1],stage.nRun) annotation(Line(points={{-110,10},{-96,10},{-96,69},{-67,69}},color={255,127,0}));
  connect(stage.target,dispatch.target) annotation(Line(points={{-23,76},{5,76},{5,90},{18,90}},color={255,127,0}));
  connect(rotation.lead,dispatch.lead) annotation(Line(points={{-27,30},{-15,30},{-15,83},{18,83}},color={255,127,0}));
  connect(tripSignal.y,stage.failed) annotation(Line(points={{11,30},{12,30},{12,100},{-45,100},{-45,94}},color={255,0,255}));
  connect(tripSignal.y,dispatch.trip) annotation(Line(points={{11,30},{12,30},{12,76},{18,76}},color={255,0,255}));
  connect(dispatch.nRequested,stage.nRequested) annotation(Line(points={{62,69},{75,69},{75,108},{-74,108},{-74,62},{-67,62}},color={255,127,0}));
  connect(dispatch.request,request) annotation(Line(points={{62,81},{110,85}},color={255,0,255}));
  connect(counts[2],primary.n) annotation(Line(points={{-110,22.5},{-10,22.5},
          {-10,5},{18,5}},                                                                  color={255,127,0}));
  connect(counts[2],condenser.n) annotation(Line(points={{-110,22.5},{-12,22.5},
          {-12,-80},{18,-80}},                                                                    color={255,127,0}));
  connect(feedback[1],secondary.load) annotation(Line(points={{-110,60.8333},
          {-105,60.8333},{-105,-28},{18,-28}},                                                         color={0,0,127}));
  connect(feedback[4],secondary.dp) annotation(Line(points={{-110,65.8333},{
          -25,65.8333},{-25,-44},{18,-44}},                                                          color={0,0,127}));
  connect(primary.y,priSpeed) annotation(Line(points={{62,10},{80,10},{80,60},{110,60}},color={0,0,127}));
  connect(primary.yPAHF,priAux) annotation(Line(points={{62,-3},{80,-3},{80,35},{110,35}},color={0,0,127}));
  connect(secondary.y,secSpeed) annotation(Line(points={{62,-38},{80,-38},{80,10},{110,10}},color={0,0,127}));
  connect(secondary.valve,secValve) annotation(Line(points={{62,-48},{80,-48},{80,-15},{110,-15}},color={0,0,127}));
  connect(condenser.y,conSpeed) annotation(Line(points={{62,-75},{80,-75},{80,-40},{110,-40}},color={0,0,127}));
  connect(condenser.yPAHF,conAux) annotation(Line(points={{62,-88},{80,-88},{80,-65},{110,-65}},color={0,0,127}));
  connect(feedback[7],towerReset.DB) annotation(Line(points={{-110,65},{-104,65},{-104,-134.5},{-81.5,-134.5}},color={0,0,127}));
  connect(feedback[5],towerReset.WB) annotation(Line(points={{-110,67.5},{-100,
          67.5},{-100,-145},{-81,-145}},                                                                   color={0,0,127}));
  connect(towerReset.TSet,towerPI.TSet) annotation(Line(points={{-48,-145},{-37,-145},{-37,-136},{-31,-136}},color={0,0,127}));
  connect(feedback[6],towerPI.TCW) annotation(Line(points={{-110,69.1667},{-90,
          69.1667},{-90,-170},{-34,-170},{-34,-145},{-31,-145}},                                                               color={0,0,127}));
  connect(counts[2],towerPI.n) annotation(Line(points={{-110,22.5},{-115,22.5},
          {-115,-185},{-37,-185},{-37,-154},{-31,-154}},                                                                   color={255,127,0}));
  connect(pumpRequest[1:5],towerStage.request) annotation(Line(points={{-110,-40},
          {-118,-40},{-118,-195},{14,-195},{14,-138.6},{18,-138.6}},                                                               color={255,0,255}));
  connect(towerPI.y,towerStage.fan) annotation(Line(points={{2,-145},{8,-145},
          {8,-151.4},{18,-151.4}},                                                                color={0,0,127}));
  connect(towerStage.valve,towerValve) annotation(Line(points={{62,-139},{88,-139},{88,-90},{110,-90}},color={0,0,127}));
  connect(towerStage.y,towerSpeed) annotation(Line(points={{62,-151},{96,-151},{96,-115},{110,-115}},color={0,0,127}));
  annotation(Icon(coordinateSystem(preserveAspectRatio=false,extent={{-100,-125},{100,100}}),graphics={Rectangle(extent={{-100,100},{100,-125}},lineColor={0,0,127},fillColor={235,244,250},fillPattern=FillPattern.Solid),Text(extent={{-96,13},
              {92,-37}},
          textString="Control",
          textColor={0,0,0}),
        Text(
          extent={{-155,148},{145,108}},
          textColor={0,0,255},
          textString="%name")}),                                                                                                                                                                                                        Diagram(coordinateSystem(preserveAspectRatio=false,extent={{-140,-354},{140,120}})));
end BLPlantSupervisor;
