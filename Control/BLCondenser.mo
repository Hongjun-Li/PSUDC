within PSUDC.Control;
block BLCondenser
  Modelica.Blocks.Interfaces.IntegerInput n annotation(Placement(transformation(extent={{-120,-10},{-100,10}},rotation=0),iconTransformation(extent={{-120,-10},{-100,10}},rotation=0)));
  Modelica.Blocks.Interfaces.RealOutput y[5] annotation(Placement(transformation(extent={{100,25},{120,45}},rotation=0),iconTransformation(extent={{100,25},{120,45}},rotation=0)));
  Modelica.Blocks.Interfaces.RealOutput yPAHF annotation(Placement(transformation(extent={{100,-65},{120,-45}},rotation=0),iconTransformation(extent={{100,-65},{120,-45}},rotation=0)));
  parameter Boolean enablePAHF=false;
  Integer nActive=if n==0 then 0 else min(5,integer(ceil(n/2.0)));
  Modelica.Blocks.Sources.RealExpression count[5](each y=nActive) annotation(Placement(transformation(extent={{-75,25},{-55,45}})));
  Modelica.Blocks.Logical.GreaterEqualThreshold stage[5](threshold={i for i in 1:5}) annotation(Placement(transformation(extent={{-25,25},{-5,45}})));
  Modelica.Blocks.Math.BooleanToReal cmd[5] annotation(Placement(transformation(extent={{35,25},{55,45}})));
  Modelica.Blocks.Sources.RealExpression aux(y=if enablePAHF and n>=4 then 1 else 0) annotation(Placement(transformation(extent={{35,-65},{55,-45}})));
equation
  connect(count.y,stage.u) annotation(Line(points={{-54,35},{-27,35}},color={0,0,127}));
  connect(stage.y,cmd.u) annotation(Line(points={{-4,35},{33,35}},color={255,0,255}));
  connect(cmd.y,y) annotation(Line(points={{56,35},{110,35}},color={0,0,127}));
  connect(aux.y,yPAHF) annotation(Line(points={{56,-55},{110,-55}},color={0,0,127}));
  annotation(Icon(coordinateSystem(preserveAspectRatio=false,extent={{-100,-100},{100,100}}),graphics={Rectangle(extent={{-100,100},{100,-100}},lineColor={0,0,127},fillColor={235,244,250},fillPattern=FillPattern.Solid),Text(extent={{-94,55},{94,5}},textString="Condenser pumps"),Text(extent={{-95,-5},{95,-55}},textString=""),Text(extent={{-100,130},{100,105}},textString="%name")}),Diagram(coordinateSystem(preserveAspectRatio=false,extent={{-100,-100},{100,100}})));
end BLCondenser;
