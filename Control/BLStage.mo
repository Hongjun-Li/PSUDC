within PSUDC.Control;
block BLStage
  Modelica.Blocks.Interfaces.BooleanInput failed[5] annotation(Placement(transformation(extent={{-10,90},{10,110}},rotation=0),iconTransformation(extent={{-10,90},{10,110}})));
  Boolean allHealthy=not (failed[1] or failed[2] or failed[3] or failed[4] or failed[5]);
  final parameter Real reserveReleasePLR(min=0,max=1)=0.95 "Emergency reset threshold relative to four healthy machines";
  Modelica.Blocks.Interfaces.RealInput load annotation(Placement(transformation(extent={{-120,70},{-100,90}}),iconTransformation(extent={{-120,70},{-100,90}})));
  Modelica.Blocks.Interfaces.RealInput TSup annotation(Placement(transformation(extent={{-120,30},{-100,50}}),iconTransformation(extent={{-120,30},{-100,50}})));
  Modelica.Blocks.Interfaces.RealInput QActual annotation(Placement(transformation(extent={{-120,-10},{-100,10}}),iconTransformation(extent={{-120,-10},{-100,10}})));
  Modelica.Blocks.Interfaces.IntegerInput nRun annotation(Placement(transformation(extent={{-120,-50},{-100,-30}}),iconTransformation(extent={{-120,-50},{-100,-30}})));
  Modelica.Blocks.Interfaces.IntegerInput nRequested annotation(Placement(transformation(extent={{-120,-90},{-100,-70}}),iconTransformation(extent={{-120,-90},{-100,-70}})));
  Modelica.Blocks.Interfaces.IntegerOutput target annotation(Placement(transformation(extent={{100,-10},{120,10}}),iconTransformation(extent={{100,-10},{120,10}})));
  parameter Real QNom=1175*3516.85284, TSet=279.8166667;
  parameter Real period(min=1)=10;
  discrete Boolean firstDemandPending(start=true,fixed=true) "First demand in this simulation, independent of calendar date";
  parameter Integer firstRequest(min=1,max=4)=1 "First demand only, not a simulated steady state";
  Modelica.Blocks.Sources.BooleanExpression highLoad(y=nRun>0 and nRun==nRequested and nRequested==target and QActual>0.8*nRun*QNom) annotation(Placement(transformation(extent={{-75,50},{-55,70}})));
  Modelica.Blocks.Logical.Timer upTimer annotation(Placement(transformation(extent={{-30,50},{-10,70}})));
  Modelica.Blocks.Logical.GreaterEqualThreshold upReady(threshold=600) annotation(Placement(transformation(extent={{18,50},{38,70}})));
  Modelica.Blocks.Sources.BooleanExpression highTemp(y=nRun>0 and TSup>TSet+2*5/9 and nRun==nRequested and nRequested==target) annotation(Placement(transformation(extent={{-75,-10},{-55,10}})));
  Modelica.Blocks.Logical.Timer hotTimer annotation(Placement(transformation(extent={{-30,-10},{-10,10}})));
  Modelica.Blocks.Logical.GreaterEqualThreshold hotReady(threshold=300) annotation(Placement(transformation(extent={{18,-10},{38,10}})));
  Modelica.Blocks.Sources.BooleanExpression lowLoad(y=nRun==nRequested and nRequested==target and nRun>1 and load<(if target==5 then reserveReleasePLR else 0.65)*(nRun-1)*QNom and abs(TSup-TSet)<0.3) annotation(Placement(transformation(extent={{-75,-70},{-55,-50}})));
  Modelica.Blocks.Logical.Timer downTimer annotation(Placement(transformation(extent={{-30,-70},{-10,-50}})));
  Modelica.Blocks.Logical.GreaterEqualThreshold downReady(threshold=1800) annotation(Placement(transformation(extent={{18,-70},{38,-50}})));
equation
  connect(highLoad.y,upTimer.u) annotation(Line(points={{-54,60},{-32,60}},color={255,0,255}));
  connect(upTimer.y,upReady.u) annotation(Line(points={{-9,60},{16,60}},color={0,0,127}));
  connect(highTemp.y,hotTimer.u) annotation(Line(points={{-54,0},{-32,0}},color={255,0,255}));
  connect(hotTimer.y,hotReady.u) annotation(Line(points={{-9,0},{16,0}},color={0,0,127}));
  connect(lowLoad.y,downTimer.u) annotation(Line(points={{-54,-60},{-32,-60}},color={255,0,255}));
  connect(downTimer.y,downReady.u) annotation(Line(points={{-9,-60},{16,-60}},color={0,0,127}));
algorithm
  when sample(0,period) then
    target:=pre(target);
    firstDemandPending:=pre(firstDemandPending);
    if load<1000 then
      target:=0;
    elseif pre(target)==0 then
      target:=if pre(firstDemandPending) then firstRequest else 1;
      firstDemandPending:=false;
    elseif pre(target)==5 and not allHealthy then
      target:=4;
    elseif pre(target)==4 and allHealthy and pre(hotReady.y) and pre(nRun)==4 then
      target:=5;
    elseif pre(target)<4 and (pre(upReady.y) or pre(hotReady.y)) then
      target:=pre(target)+1;
    elseif pre(downReady.y) then
      target:=max(1,pre(target)-1);
    end if;
  end when;
initial equation
  pre(target)=0;
  annotation(Icon(coordinateSystem(extent={{-100,-100},{100,100}}),graphics={Rectangle(extent={{-100,100},{100,-100}},lineColor={0,0,127},fillColor={235,244,250},fillPattern=FillPattern.Solid),Text(extent={{-96,45},{96,-45}},textString="Chiller staging"),Text(extent={{-100,130},{100,105}},textString="%name")}),Diagram(coordinateSystem(extent={{-100,-100},{100,100}},preserveAspectRatio=false)));
end BLStage;
