within PSUDC.Control;
block TowerStaging
  parameter Real samplePeriod=300;
  parameter Real minDwell=900;
  Modelica.Blocks.Interfaces.RealInput TDry annotation(Placement(transformation(extent={{-120,60},{-100,80}})));
  Modelica.Blocks.Interfaces.RealInput TCW annotation(Placement(transformation(extent={{-120,20},{-100,40}})));
  Modelica.Blocks.Interfaces.RealInput TSet annotation(Placement(transformation(extent={{-120,-20},{-100,0}})));
  Modelica.Blocks.Interfaces.RealInput TAmb annotation(Placement(transformation(extent={{-120,-60},{-100,-40}})));
  Modelica.Blocks.Interfaces.RealOutput yCT1 annotation(Placement(transformation(extent={{100,50},{120,70}})));
  Modelica.Blocks.Interfaces.RealOutput yCT2 annotation(Placement(transformation(extent={{100,0},{120,20}})));
  Modelica.Blocks.Interfaces.RealOutput yPump annotation(Placement(transformation(extent={{100,-50},{120,-30}})));
  discrete Integer stage(start=0,fixed=true) "0 dry; 1 one tower; 2 two towers";
  discrete Real lastSwitch(start=-900,fixed=true);
equation 
  when sample(samplePeriod,samplePeriod) then
    stage = if TAmb < 278.15 then 0
      else if time-pre(lastSwitch) < minDwell then pre(stage)
      else if pre(stage)==0 and TDry>TSet+1 then 1
      else if pre(stage)==1 and TCW>TSet+1 then 2
      else if pre(stage)==2 and TCW<TSet-1 then 1
      else if pre(stage)==1 and TDry<TSet-1 then 0
      else pre(stage);
    lastSwitch = if stage<>pre(stage) then time else pre(lastSwitch);
  end when;
  yCT1=if stage>=1 then 1 else 0;
  yCT2=if stage>=2 then 1 else 0;
  yPump=(yCT1+yCT2)/2;
  annotation(Icon(coordinateSystem(preserveAspectRatio=false),graphics={Rectangle(extent={{-100,100},{100,-100}},lineColor={0,0,127},fillColor={235,245,255},fillPattern=FillPattern.Solid),Text(extent={{-90,35},{90,75}},textString="Tower staging"),Text(extent={{-90,-35},{90,25}},textString="0 / 1 / 2 CT"),Text(extent={{-90,-85},{90,-45}},textString="%name")}),Diagram(coordinateSystem(preserveAspectRatio=false)));
end TowerStaging;
