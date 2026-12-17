within PSUDC.Control;
block BLUnmet
  Modelica.Blocks.Interfaces.RealInput load annotation(Placement(transformation(extent={{-120,30},{-100,50}}),iconTransformation(extent={{-120,30},{-100,50}})));
  Modelica.Blocks.Interfaces.RealInput actual annotation(Placement(transformation(extent={{-120,-50},{-100,-30}}),iconTransformation(extent={{-120,-50},{-100,-30}})));
  Modelica.Blocks.Interfaces.RealOutput Q annotation(Placement(transformation(extent={{100,-10},{120,10}}),iconTransformation(extent={{100,-10},{120,10}})));
  Modelica.Blocks.Sources.RealExpression calc_Q(y=max(0,load-actual)) annotation(Placement(transformation(extent={{-18,-10},{2,10}})));
equation
  connect(calc_Q.y,Q) annotation(Line(points={{3,0},{110,0}},color={0,0,127}));
  annotation(Icon(coordinateSystem(extent={{-100,-100},{100,100}}),graphics={Rectangle(extent={{-100,100},{100,-100}},lineColor={0,0,127},fillColor={235,244,250},fillPattern=FillPattern.Solid),Text(extent={{-96,45},{96,-45}},textString="Cooling shortfall"),Text(extent={{-100,130},{100,105}},textString="%name")}),Diagram(coordinateSystem(extent={{-100,-100},{100,100}},preserveAspectRatio=false)));
end BLUnmet;
