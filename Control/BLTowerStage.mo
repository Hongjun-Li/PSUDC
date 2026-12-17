within PSUDC.Control;
block BLTowerStage
  Modelica.Blocks.Interfaces.BooleanInput request[5] annotation(Placement(transformation(extent={{-120,30},{-100,50}},rotation=0),iconTransformation(extent={{-120,30},{-100,50}},rotation=0)));
  Modelica.Blocks.Interfaces.RealInput fan annotation(Placement(transformation(extent={{-120,-50},{-100,-30}},rotation=0),iconTransformation(extent={{-120,-50},{-100,-30}},rotation=0)));
  Modelica.Blocks.Interfaces.RealOutput valve[5] annotation(Placement(transformation(extent={{100,30},{120,50}},rotation=0),iconTransformation(extent={{100,30},{120,50}},rotation=0)));
  Modelica.Blocks.Interfaces.RealOutput y[5] annotation(Placement(transformation(extent={{100,-50},{120,-30}},rotation=0),iconTransformation(extent={{100,-50},{120,-30}},rotation=0)));
  Modelica.Blocks.Math.BooleanToReal gate[5] annotation(Placement(transformation(extent={{-65,30},{-45,50}})));
  Modelica.Blocks.Sources.RealExpression fanVector[5](each y=fan) annotation(Placement(transformation(extent={{-65,-50},{-45,-30}})));
  Modelica.Blocks.Math.Product speed[5] annotation(Placement(transformation(extent={{20,-50},{40,-30}})));
equation
  connect(request,gate.u) annotation(Line(points={{-110,40},{-67,40}},color={255,0,255}));
  connect(gate.y,valve) annotation(Line(points={{-44,40},{110,40}},color={0,0,127}));
  connect(gate.y,speed.u1) annotation(Line(points={{-44,40},{0,40},{0,-34},{18,-34}},color={0,0,127}));
  connect(fanVector.y,speed.u2) annotation(Line(points={{-44,-40},{-5,-40},{-5,-46},{18,-46}},color={0,0,127}));
  connect(speed.y,y) annotation(Line(points={{41,-40},{110,-40}},color={0,0,127}));
  annotation(Icon(coordinateSystem(preserveAspectRatio=false,extent={{-100,-100},{100,100}}),graphics={Rectangle(extent={{-100,100},{100,-100}},lineColor={0,0,127},fillColor={235,244,250},fillPattern=FillPattern.Solid),Text(extent={{-94,55},{94,5}},textString="Tower stage"),Text(extent={{-95,-5},{95,-55}},textString="5 cells"),Text(extent={{-100,130},{100,105}},textString="%name")}),Diagram(coordinateSystem(preserveAspectRatio=false,extent={{-100,-100},{100,100}})));
end BLTowerStage;
