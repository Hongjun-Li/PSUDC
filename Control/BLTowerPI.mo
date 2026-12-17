within PSUDC.Control;
block BLTowerPI
  Modelica.Blocks.Interfaces.RealInput TSet annotation(Placement(transformation(extent={{-120,50},{-100,70}}),iconTransformation(extent={{-120,50},{-100,70}})));
  Modelica.Blocks.Interfaces.RealInput TCW annotation(Placement(transformation(extent={{-120,-10},{-100,10}}),iconTransformation(extent={{-120,-10},{-100,10}})));
  Modelica.Blocks.Interfaces.IntegerInput n annotation(Placement(transformation(extent={{-120,-70},{-100,-50}}),iconTransformation(extent={{-120,-70},{-100,-50}})));
  Modelica.Blocks.Interfaces.RealOutput y annotation(Placement(transformation(extent={{100,-10},{120,10}}),iconTransformation(extent={{100,-10},{120,10}})));
  Buildings.Controls.Continuous.LimPID pi(controllerType=Modelica.Blocks.Types.SimpleController.PI,k=0.2,Ti=300,reverseActing=false,yMin=0,yMax=1) annotation(Placement(transformation(extent={{-10,20},{10,40}},rotation=0)));
equation
  connect(TSet,pi.u_s) annotation(Line(points={{-110,60},{-35,60},{-35,30},{-12,30}},color={0,0,127}));
  connect(TCW,pi.u_m) annotation(Line(points={{-110,0},{0,0},{0,18}},color={0,0,127}));
  y=if n>0 then pi.y else 0;
  annotation(Icon(coordinateSystem(extent={{-100,-100},{100,100}}),graphics={Rectangle(extent={{-100,100},{100,-100}},lineColor={0,0,127},fillColor={235,244,250},fillPattern=FillPattern.Solid),Text(extent={{-96,45},{96,-45}},textString="Tower fan PI"),Text(extent={{-100,130},{100,105}},textString="%name")}),Diagram(coordinateSystem(extent={{-100,-100},{100,100}},preserveAspectRatio=false)));
end BLTowerPI;
