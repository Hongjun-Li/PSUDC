within PSUDC.Control;
block TowerStagingPIEvent
  "Event-driven dry-priority staging with common PI fan demand, anti-windup and per-cell timers"
  import SI = Modelica.Units.SI;
  parameter SI.Time minDwell(min=1)=900 "Minimum time between stage changes";
  parameter SI.Time minOnTime(min=1)=minDwell "Minimum enabled time per cell";
  parameter SI.Time minOffTime(min=1)=minDwell "Minimum disabled time per cell";
  parameter Real kPI(unit="1/K", min=0)=0.20;
  parameter SI.Time Ti(min=1)=300;
  parameter SI.Time Tt(min=1)=60 "Anti-windup tracking time";
  parameter SI.Temperature TFreeze=278.15;
  parameter SI.TemperatureDifference dTOn=1;
  parameter SI.TemperatureDifference dTOff=1;
  parameter SI.TemperatureDifference dTStageUp=0.5;
  parameter SI.TemperatureDifference dTStageDown=0.2;
  parameter Real yStageUp(min=0,max=1)=0.95;
  parameter Real yStageDown(min=0,max=1)=0.35;
  Modelica.Blocks.Interfaces.RealInput TDry(unit="K") annotation(Placement(transformation(extent={{-120,60},{-100,80}})));
  Modelica.Blocks.Interfaces.RealInput TCW(unit="K") annotation(Placement(transformation(extent={{-120,20},{-100,40}})));
  Modelica.Blocks.Interfaces.RealInput TSet(unit="K") annotation(Placement(transformation(extent={{-120,-20},{-100,0}})));
  Modelica.Blocks.Interfaces.RealInput TAmb(unit="K") annotation(Placement(transformation(extent={{-120,-60},{-100,-40}})));
  Modelica.Blocks.Interfaces.RealOutput yCT1 annotation(Placement(transformation(extent={{100,50},{120,70}})));
  Modelica.Blocks.Interfaces.RealOutput yCT2 annotation(Placement(transformation(extent={{100,0},{120,20}})));
  Modelica.Blocks.Interfaces.RealOutput yPump annotation(Placement(transformation(extent={{100,-50},{120,-30}})));
  Modelica.Blocks.Interfaces.RealOutput yFan1(min=0,max=1) annotation(Placement(transformation(extent={{100,-72},{120,-52}})));
  Modelica.Blocks.Interfaces.RealOutput yFan2(min=0,max=1) annotation(Placement(transformation(extent={{100,-96},{120,-76}})));
  parameter Real yShutdown(min=0,max=1)=0.10 "Maximum PI demand for shutting off final cell";
  discrete Integer stage(start=0,fixed=true) "0 dry; 1 one tower; 2 two towers";
  discrete SI.Time lastSwitch(start=-minDwell,fixed=true);
  discrete SI.Time lastOn1(start=-minOnTime,fixed=true);
  discrete SI.Time lastOn2(start=-minOnTime,fixed=true);
  discrete SI.Time lastOff1(start=-minOffTime,fixed=true);
  discrete SI.Time lastOff2(start=-minOffTime,fixed=true);
  Boolean freezeLockout;
  Boolean dwellOK;
  Boolean up01;
  Boolean up12;
  Boolean down21;
  Boolean down10;
  SI.TemperatureDifference e=TCW-TSet;
  Real x(start=0,fixed=true) "PI integral contribution";
  Real uRaw=kPI*e+x "Total equivalent full-speed cell demand";
  Real uLimited "Demand limited by number of enabled cells";
  Real yFan(min=0,max=1) "Common fan speed of enabled cells";
equation 
  uLimited=if stage==0 then 0 else noEvent(min(stage,max(0,uRaw)));
  der(x)=if stage==0 then -x/Tt else kPI*e/Ti+(uLimited-uRaw)/Tt;
  yFan=if stage>0 then uLimited/max(1,stage) else 0;
  // Evaluate on threshold crossings and timer expiry, not a periodic clock.
  freezeLockout=TAmb<TFreeze;
  dwellOK=time>=pre(lastSwitch)+minDwell;
  up01=not freezeLockout and pre(stage)==0 and dwellOK
    and time>=pre(lastOff1)+minOffTime and TDry>TSet+dTOn;
  up12=not freezeLockout and pre(stage)==1 and dwellOK
    and time>=pre(lastOff2)+minOffTime and e>dTStageUp and uRaw>=yStageUp;
  down21=not freezeLockout and pre(stage)==2 and dwellOK
    and time>=pre(lastOn2)+minOnTime and e<=dTStageDown and uRaw<=2*yStageDown;
  down10=not freezeLockout and pre(stage)==1 and dwellOK
    and time>=pre(lastOn1)+minOnTime and TDry<TSet-dTOff
    and e<=0 and uRaw<=yShutdown;

  when {initial(), freezeLockout, up01, up12, down21, down10} then
    stage=if freezeLockout then 0
      else if up01 then 1
      else if up12 then 2
      else if down21 then 1
      else if down10 then 0
      else pre(stage);
    lastSwitch=if stage<>pre(stage) then time else pre(lastSwitch);
    lastOn1=if stage>=1 and pre(stage)==0 then time else pre(lastOn1);
    lastOn2=if stage==2 and pre(stage)<2 then time else pre(lastOn2);
    lastOff1=if stage==0 and pre(stage)>=1 then time else pre(lastOff1);
    lastOff2=if stage<2 and pre(stage)==2 then time else pre(lastOff2);
  end when;
  yCT1=if stage>=1 then 1 else 0;
  yCT2=if stage>=2 then 1 else 0;
  yPump=(yCT1+yCT2)/2;
  yFan1=yCT1*yFan;
  yFan2=yCT2*yFan;
  annotation(Icon(coordinateSystem(preserveAspectRatio=false),graphics={Rectangle(extent={{-100,100},{100,-100}},lineColor={0,0,127},fillColor={235,245,255},fillPattern=FillPattern.Solid),Text(extent={{-90,35},{90,75}},textString="Tower staging"),Text(extent={{-90,-20},{90,25}},textString="PI fan"),Text(extent={{-90,-85},{90,-45}},textString="%name")}),Diagram(coordinateSystem(preserveAspectRatio=false)));
end TowerStagingPIEvent;
