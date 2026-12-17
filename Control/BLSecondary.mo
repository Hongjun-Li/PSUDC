within PSUDC.Control;
block BLSecondary
  parameter Modelica.Units.SI.PressureDifference dpRemote(min=0)=0 "Zero retains the original load reset, positive selects constant terminal pressure";
  Modelica.Blocks.Interfaces.RealInput load annotation(Placement(transformation(extent={{-120,50},{-100,70}}),iconTransformation(extent={{-120,50},{-100,70}})));
  Modelica.Blocks.Interfaces.RealInput dp annotation(Placement(transformation(extent={{-120,-50},{-100,-30}}),iconTransformation(extent={{-120,-50},{-100,-30}})));
  Modelica.Blocks.Interfaces.RealOutput y[5] annotation(Placement(transformation(extent={{100,-10},{120,10}}),iconTransformation(extent={{100,-10},{120,10}})));
  Modelica.Blocks.Interfaces.RealOutput valve[5] annotation(Placement(transformation(extent={{100,-70},{120,-50}}),iconTransformation(extent={{100,-70},{120,-50}})));
  parameter Real mUnit=1710*0.0000630901964*997, cp=4190, dT=12*5/9, dpMax=480000;
  Real f=min(1,max(0,load/(5*mUnit*cp*dT)));
  Integer n=if load>1000 then min(5,max(1,integer(ceil(5*f)))) else 0;
  Modelica.Blocks.Sources.RealExpression dpSet(y=if dpRemote>0 then dpRemote else dpMax*f^2) annotation(Placement(transformation(extent={{-75,50},{-55,70}},rotation=0)));
  Buildings.Controls.Continuous.LimPID pi(controllerType=Modelica.Blocks.Types.SimpleController.PI,k=0.000004,Ti=90,reverseActing=true,yMin=0,yMax=1) annotation(Placement(transformation(extent={{-10,30},{10,50}},rotation=0)));
equation
  connect(dpSet.y,pi.u_s) annotation(Line(points={{-54,60},{-25,60},{-25,40},{-12,40}},color={0,0,127}));
  connect(dp,pi.u_m) annotation(Line(points={{-110,-40},{0,-40},{0,28}},color={0,0,127}));
  for i in 1:5 loop
    y[i]=if i<=n then max(0.15,pi.y) else 0;
    valve[i]=if i<=n then 1 else 0;
  end for;
  annotation(Icon(coordinateSystem(extent={{-100,-100},{100,100}}),graphics={Rectangle(extent={{-100,100},{100,-100}},lineColor={0,0,127},fillColor={235,244,250},fillPattern=FillPattern.Solid),Text(extent={{-96,45},{96,-45}},textString="Secondary DP"),Text(extent={{-100,130},{100,105}},textString="%name")}),Diagram(coordinateSystem(extent={{-100,-100},{100,100}},preserveAspectRatio=false)));
end BLSecondary;
