within PSUDC.Control;
block BLRotation
  Modelica.Blocks.Interfaces.IntegerOutput lead annotation(Placement(transformation(extent={{100,-10},{120,10}}),iconTransformation(extent={{100,-10},{120,10}})));
equation
  lead=1+mod(integer(floor(time/604800)),4);
  annotation(Icon(coordinateSystem(extent={{-100,-100},{100,100}}),graphics={Rectangle(extent={{-100,100},{100,-100}},lineColor={0,0,127},fillColor={235,244,250},fillPattern=FillPattern.Solid),Text(extent={{-96,45},{96,-45}},textString="Weekly lead"),Text(extent={{-100,130},{100,105}},textString="%name")}),Diagram(coordinateSystem(extent={{-100,-100},{100,100}},preserveAspectRatio=false)));
end BLRotation;
