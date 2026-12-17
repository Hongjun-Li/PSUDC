within PSUDC.Control;
block BLTowerReset
  Modelica.Blocks.Interfaces.RealInput WB annotation(Placement(transformation(extent={{-120,-10},{-100,10}}),iconTransformation(extent={{-120,-10},{-100,10}})));
  Modelica.Blocks.Interfaces.RealOutput TSet annotation(Placement(transformation(extent={{100,-10},{120,10}}),iconTransformation(extent={{100,-10},{120,10}})));
  parameter Real approach=7*5/9, Tmin=291.48333333;
  Modelica.Blocks.Sources.Constant app(k=approach) annotation(Placement(transformation(extent={{-75,-50},{-55,-30}},rotation=0)));
  Modelica.Blocks.Math.Add add annotation(Placement(transformation(extent={{-35,10},{-15,30}},rotation=0)));
  Modelica.Blocks.Sources.Constant minT(k=Tmin) annotation(Placement(transformation(extent={{-5,-50},{15,-30}},rotation=0)));
  Modelica.Blocks.Math.Max maximum annotation(Placement(transformation(extent={{45,10},{65,30}},rotation=0)));
equation
  connect(WB,add.u1) annotation(Line(points={{-110,0},{-50,0},{-50,26},{-37,26}},color={0,0,127}));
  connect(app.y,add.u2) annotation(Line(points={{-54,-40},{-45,-40},{-45,14},{-37,14}},color={0,0,127}));
  connect(add.y,maximum.u1) annotation(Line(points={{-14,20},{20,20},{20,26},{43,26}},color={0,0,127}));
  connect(minT.y,maximum.u2) annotation(Line(points={{16,-40},{30,-40},{30,14},{43,14}},color={0,0,127}));
  connect(maximum.y,TSet) annotation(Line(points={{66,20},{90,20},{90,0},{110,0}},color={0,0,127}));
  annotation(Icon(coordinateSystem(extent={{-100,-100},{100,100}}),graphics={Rectangle(extent={{-100,100},{100,-100}},lineColor={0,0,127},fillColor={235,244,250},fillPattern=FillPattern.Solid),Text(extent={{-96,45},{96,-45}},textString="WB reset"),Text(extent={{-100,130},{100,105}},textString="%name")}),Diagram(coordinateSystem(extent={{-100,-100},{100,100}},preserveAspectRatio=false)));
end BLTowerReset;
