within PSUDC.Control;
block BLLatentHeat
  Modelica.Blocks.Interfaces.RealInput TCWS annotation(Placement(transformation(extent={{-120,30},{-100,50}}),iconTransformation(extent={{-120,30},{-100,50}})));
  Modelica.Blocks.Interfaces.RealInput TCWR annotation(Placement(transformation(extent={{-120,-50},{-100,-30}}),iconTransformation(extent={{-120,-50},{-100,-30}})));
  Modelica.Blocks.Interfaces.RealOutput hfg annotation(Placement(transformation(extent={{100,-10},{120,10}}),iconTransformation(extent={{100,-10},{120,10}})));
  Modelica.Blocks.Sources.RealExpression calc_hfg(y=1000*(2500.9-2.36*((TCWS+TCWR)/2-273.15))) annotation(Placement(transformation(extent={{-18,-10},{2,10}})));
equation
  connect(calc_hfg.y,hfg) annotation(Line(points={{3,0},{110,0}},color={0,0,127}));
  annotation(Icon(coordinateSystem(extent={{-100,-100},{100,100}}),graphics={Rectangle(extent={{-100,100},{100,-100}},lineColor={0,0,127},fillColor={235,244,250},fillPattern=FillPattern.Solid),Text(extent={{-96,45},{96,-45}},textString="Water h_fg"),Text(extent={{-100,130},{100,105}},textString="%name")}),Diagram(coordinateSystem(extent={{-100,-100},{100,100}},preserveAspectRatio=false)));
end BLLatentHeat;
