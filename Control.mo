within PSUDC;
package Control
  "Event-driven FC/FMC and cooling-tower PI control components"
  extends Modelica.Icons.Package;







  block TowerPressureSet
    parameter Modelica.Units.SI.PressureDifference dpBranch=12000;
    parameter Modelica.Units.SI.PressureDifference dpHX=2500;
    extends Modelica.Blocks.Interfaces.SISO;
  equation
    y=if u > 0 then dpBranch+dpHX*u^2 else 0;
    annotation(Icon(graphics={Rectangle(extent={{-100,100},{100,-100}},lineColor={0,0,127},fillColor={235,245,255},fillPattern=FillPattern.Solid),Text(extent={{-90,20},{90,70}},textString="dp set"),Text(extent={{-90,-60},{90,0}},textString="0/1/2 CT")}));
  end TowerPressureSet;

  block CHWSupplySupervisorEvent
    "Event-driven FC/FMC supervisor with minimum mode dwell"
    extends Modelica.Blocks.Icons.Block;
    import SI = Modelica.Units.SI;
    parameter SI.TemperatureDifference dTOn=1.0
      "Mechanical cooling when CHW supply exceeds setpoint by this amount";
    parameter SI.TemperatureDifference dTOff=0.3
      "Maximum CHW excess permitted before attempting free cooling";
    parameter SI.TemperatureDifference ambientMarginOn=12;
    parameter SI.TemperatureDifference ambientMarginOff=9;
    parameter SI.Time minimumDwell(min=1)=1800;
    Modelica.Blocks.Interfaces.RealInput TSet(unit="K")
      annotation(Placement(transformation(extent={{-140,62},{-100,102}}),
        iconTransformation(extent={{-140,62},{-100,102}})));
    Modelica.Blocks.Interfaces.RealInput TSup(unit="K")
      annotation(Placement(transformation(extent={{-140,-18},{-100,22}}),
        iconTransformation(extent={{-140,-18},{-100,22}})));
    Modelica.Blocks.Interfaces.RealInput TAmb(unit="K")
      annotation(Placement(transformation(extent={{-140,-98},{-100,-58}}),
        iconTransformation(extent={{-140,-98},{-100,-58}})));
    Modelica.Blocks.Interfaces.BooleanOutput onChiller
      annotation(Placement(transformation(extent={{100,60},{140,100}}),
        iconTransformation(extent={{100,60},{140,100}})));
    Modelica.Blocks.Interfaces.BooleanOutput onWSE
      annotation(Placement(transformation(extent={{100,15},{140,55}}),
        iconTransformation(extent={{100,15},{140,55}})));
    Modelica.Blocks.Interfaces.RealOutput yVal5
      annotation(Placement(transformation(extent={{100,-40},{140,0}}),
        iconTransformation(extent={{100,-40},{140,0}})));
    Modelica.Blocks.Interfaces.RealOutput yVal6
      annotation(Placement(transformation(extent={{100,-98},{140,-58}}),
        iconTransformation(extent={{100,-98},{140,-58}})));
    discrete Boolean mechanical(start=true,fixed=true);
    discrete SI.Time lastSwitch(start=-minimumDwell,fixed=true);
    SI.TemperatureDifference supplyError=TSup-TSet;
    Boolean dwellOK;
    Boolean requestFC;
    Boolean requestFMC;
  equation
    dwellOK=time>=pre(lastSwitch)+minimumDwell;
    requestFC=pre(mechanical) and dwellOK
      and TSup<=TSet+dTOff and TAmb<=TSet-ambientMarginOn;
    requestFMC=not pre(mechanical) and dwellOK
      and (TSup>=TSet+dTOn or TAmb>=TSet-ambientMarginOff);
    when {initial(), requestFC, requestFMC} then
      mechanical=if requestFC then false else if requestFMC then true
        else pre(mechanical);
      lastSwitch=if mechanical<>pre(mechanical) then time else pre(lastSwitch);
    end when;
    onChiller=mechanical;
    onWSE=not mechanical;
    yVal5=if mechanical then 1 else 0;
    yVal6=if mechanical then 0 else 1;
    annotation(Icon(graphics={
      Rectangle(extent={{-80,60},{80,-60}},lineColor={0,0,127}),
      Text(extent={{-76,30},{76,8}},textString="CHW supply"),
      Text(extent={{-76,-6},{76,-30}},textString="FC / FMC event")}),
      Documentation(info="<html><p>Event-driven supervisor. Minimum dwell and original temperature thresholds retained. Re-evaluates at threshold crossings and dwell expiry.</p></html>"));
  end CHWSupplySupervisorEvent;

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

  block BLStage
    Modelica.Blocks.Interfaces.BooleanInput failed[5] annotation(Placement(transformation(extent={{-10,90},{10,110}},rotation=0),iconTransformation(extent={{-10,90},{10,110}})));
    Boolean allHealthy=not (failed[1] or failed[2] or failed[3] or failed[4] or failed[5]);
    final parameter Real reserveReleasePLR(min=0,max=1)=0.95 "Emergency reset threshold relative to four healthy machines";
    Modelica.Blocks.Interfaces.RealInput load annotation(Placement(transformation(extent={{-120,70},{-100,90}}),iconTransformation(extent={{-120,70},{-100,90}})));
    Modelica.Blocks.Interfaces.RealInput TSup annotation(Placement(transformation(extent={{-120,30},{-100,50}}),iconTransformation(extent={{-120,30},{-100,50}})));
    Modelica.Blocks.Interfaces.RealInput availableRatio "Available capacity divided by nameplate"
      annotation(Placement(transformation(extent={{-120,10},{-100,30}}),iconTransformation(extent={{-120,10},{-100,30}})));
    Modelica.Blocks.Interfaces.RealInput QActual annotation(Placement(transformation(extent={{-120,-10},{-100,10}}),iconTransformation(extent={{-120,-10},{-100,10}})));
    Modelica.Blocks.Interfaces.IntegerInput nRun annotation(Placement(transformation(extent={{-120,-50},{-100,-30}}),iconTransformation(extent={{-120,-50},{-100,-30}})));
    Modelica.Blocks.Interfaces.IntegerInput nRequested annotation(Placement(transformation(extent={{-120,-90},{-100,-70}}),iconTransformation(extent={{-120,-90},{-100,-70}})));
    Modelica.Blocks.Interfaces.IntegerOutput target annotation(Placement(transformation(extent={{100,-10},{120,10}}),iconTransformation(extent={{100,-10},{120,10}})));
    parameter Real QNom=1175*3516.85284, TSet=279.8166667;
    parameter Real period(min=1)=10;
    discrete Boolean firstDemandPending(start=true,fixed=true) "First demand in this simulation, independent of calendar date";
    parameter Integer firstRequest(min=1,max=4)=1 "First demand only, not a simulated steady state";
    Modelica.Blocks.Sources.BooleanExpression highLoad(y=nRun>0 and nRun==nRequested and nRequested==target and QActual>0.8*nRun*QNom*availableRatio) annotation(Placement(transformation(extent={{-75,50},{-55,70}})));
    Modelica.Blocks.Logical.Timer upTimer annotation(Placement(transformation(extent={{-30,50},{-10,70}})));
    Modelica.Blocks.Logical.GreaterEqualThreshold upReady(threshold=600) annotation(Placement(transformation(extent={{18,50},{38,70}})));
    Modelica.Blocks.Sources.BooleanExpression highTemp(y=nRun>0 and TSup>TSet+2*5/9 and nRun==nRequested and nRequested==target) annotation(Placement(transformation(extent={{-75,-10},{-55,10}})));
    Modelica.Blocks.Logical.Timer hotTimer annotation(Placement(transformation(extent={{-30,-10},{-10,10}})));
    Modelica.Blocks.Logical.GreaterEqualThreshold hotReady(threshold=300) annotation(Placement(transformation(extent={{18,-10},{38,10}})));
    Modelica.Blocks.Sources.BooleanExpression lowLoad(y=nRun==nRequested and nRequested==target and nRun>1 and load<(if target==5 then reserveReleasePLR else 0.65)*(nRun-1)*QNom*availableRatio and abs(TSup-TSet)<0.3) annotation(Placement(transformation(extent={{-75,-70},{-55,-50}})));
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

  block BLRotation
    Modelica.Blocks.Interfaces.IntegerOutput lead annotation(Placement(transformation(extent={{100,-10},{120,10}}),iconTransformation(extent={{100,-10},{120,10}})));
  equation
    lead=1+mod(integer(floor(time/604800)),4);
    annotation(Icon(coordinateSystem(extent={{-100,-100},{100,100}}),graphics={Rectangle(extent={{-100,100},{100,-100}},lineColor={0,0,127},fillColor={235,244,250},fillPattern=FillPattern.Solid),Text(extent={{-96,45},{96,-45}},textString="Weekly lead"),Text(extent={{-100,130},{100,105}},textString="%name")}),Diagram(coordinateSystem(extent={{-100,-100},{100,100}},preserveAspectRatio=false)));
  end BLRotation;

  block BLDispatch
    Integer preferred "First healthy duty machine in weekly order, zero if unavailable";
    Integer dutyAvailable;
    discrete Boolean cover[4](each start=false,each fixed=true);
    discrete Boolean needSpare(start=false,fixed=true);
    discrete Integer dutyGoal(start=0,fixed=true);
    discrete Integer sequenceNo(start=0,fixed=true);
    discrete Integer previousLead(start=0,fixed=true);
    parameter Boolean eventDispatch=false;
    Modelica.Blocks.Interfaces.IntegerInput target annotation(Placement(transformation(extent={{-120,70},{-100,90}}),iconTransformation(extent={{-120,70},{-100,90}})));
    Modelica.Blocks.Interfaces.IntegerInput lead annotation(Placement(transformation(extent={{-120,30},{-100,50}}),iconTransformation(extent={{-120,30},{-100,50}})));
    Modelica.Blocks.Interfaces.BooleanInput trip[5] annotation(Placement(transformation(extent={{-120,-10},{-100,10}}),iconTransformation(extent={{-120,-10},{-100,10}})));
    Modelica.Blocks.Interfaces.BooleanOutput request[5] annotation(Placement(transformation(extent={{100,20},{120,40}}),iconTransformation(extent={{100,20},{120,40}})));
    Modelica.Blocks.Interfaces.IntegerOutput nRequested annotation(Placement(transformation(extent={{100,-50},{120,-30}}),iconTransformation(extent={{100,-50},{120,-30}})));
    discrete Integer rank[5](each start=0,each fixed=true);
    discrete Integer selected(start=0,fixed=true);
  initial equation
    pre(request)=fill(false,5);
  equation
    nRequested=sum({if request[i] then 1 else 0 for i in 1:5});
    dutyAvailable=sum({if trip[i] then 0 else 1 for i in 1:4});
    preferred=if not trip[lead] then lead else
      if not trip[1+mod(lead,4)] then 1+mod(lead,4) else
      if not trip[1+mod(lead+1,4)] then 1+mod(lead+1,4) else
      if not trip[1+mod(lead+2,4)] then 1+mod(lead+2,4) else 0;
  algorithm
    when {initial(),sample(1,if eventDispatch then 86400 else 10),
          change(target),change(lead),change(trip[1]),change(trip[2]),
          change(trip[3]),change(trip[4]),change(trip[5])} then
      request:=pre(request);
      rank:=pre(rank);
      sequenceNo:=pre(sequenceNo);
      selected:=0;
      for i in 1:4 loop
        cover[i]:=target>0 and trip[i] and (pre(request[i]) or pre(cover[i]));
        if trip[i] then request[i]:=false; end if;
      end for;
      needSpare:=target>0 and not trip[5] and
        (target>dutyAvailable or cover[1] or cover[2] or cover[3] or cover[4]);
      dutyGoal:=max(0,min(dutyAvailable,min(target,4)-(if needSpare and target<=4 then 1 else 0)));
      if needSpare and not pre(request[5]) then
        sequenceNo:=sequenceNo+1;
        rank[5]:=sequenceNo;
      end if;
      request[5]:=needSpare;
      // A weekly change exchanges one duty request only if the new lead is idle.
      // When all four run, only the priority changes. CH5 never enters the rotation.
      if lead<>pre(previousLead) and preferred>0 and dutyGoal>0 then
        if not request[preferred] then
          if sum({if request[i] then 1 else 0 for i in 1:4})>=dutyGoal then
            selected:=0;
            for i in 1:4 loop
              if request[i] then
                if selected==0 then selected:=i;
                elseif rank[i]<rank[selected] then selected:=i; end if;
              end if;
            end for;
            if selected>0 then request[selected]:=false; end if;
          end if;
          sequenceNo:=sequenceNo+1;
          request[preferred]:=true;
          rank[preferred]:=sequenceNo;
        end if;
      end if;
      previousLead:=lead;
      for j in 1:4 loop
        selected:=0;
        if sum({if request[i] then 1 else 0 for i in 1:4})>dutyGoal then
          for i in 1:4 loop
            if request[i] then
              if selected==0 then selected:=i;
              elseif rank[i]>rank[selected] then selected:=i; end if;
            end if;
          end for;
          if selected>0 then request[selected]:=false; end if;
        elseif sum({if request[i] then 1 else 0 for i in 1:4})<dutyGoal then
          for i in 1:4 loop
            if selected==0 and not request[1+mod(lead+i-2,4)] and not trip[1+mod(lead+i-2,4)] then
              selected:=1+mod(lead+i-2,4);
            end if;
          end for;
          if selected>0 then
            sequenceNo:=sequenceNo+1;
            request[selected]:=true;
            rank[selected]:=sequenceNo;
          end if;
        end if;
      end for;
    end when;
    annotation(Icon(coordinateSystem(extent={{-100,-100},{100,100}}),graphics={Rectangle(extent={{-100,100},{100,-100}},lineColor={0,0,127},fillColor={235,244,250},fillPattern=FillPattern.Solid),Text(extent={{-96,45},{96,-45}},textString="Lead / lag"),Text(extent={{-100,130},{100,105}},textString="%name")}),Diagram(coordinateSystem(extent={{-100,-100},{100,100}},preserveAspectRatio=false)));
  end BLDispatch;

  block BLCount
    Modelica.Blocks.Interfaces.BooleanInput u[5] annotation(Placement(transformation(extent={{-120,-10},{-100,10}}),iconTransformation(extent={{-120,-10},{-100,10}})));
    Modelica.Blocks.Interfaces.IntegerOutput n annotation(Placement(transformation(extent={{100,-10},{120,10}}),iconTransformation(extent={{100,-10},{120,10}})));
  equation
    n=sum({if u[i] then 1 else 0 for i in 1:5});
    annotation(Icon(coordinateSystem(extent={{-100,-100},{100,100}}),graphics={Rectangle(extent={{-100,100},{100,-100}},lineColor={0,0,127},fillColor={235,244,250},fillPattern=FillPattern.Solid),Text(extent={{-96,45},{96,-45}},textString="Count active"),Text(extent={{-100,130},{100,105}},textString="%name")}),Diagram(coordinateSystem(extent={{-100,-100},{100,100}},preserveAspectRatio=false)));
  end BLCount;

  block BLPrimary
    Modelica.Blocks.Interfaces.IntegerInput n annotation(Placement(transformation(extent={{-120,-10},{-100,10}},rotation=0),iconTransformation(extent={{-120,-10},{-100,10}},rotation=0)));
    Modelica.Blocks.Interfaces.RealOutput y[7] annotation(Placement(transformation(extent={{100,25},{120,45}},rotation=0),iconTransformation(extent={{100,25},{120,45}},rotation=0)));
    Modelica.Blocks.Interfaces.RealOutput yPAHF annotation(Placement(transformation(extent={{100,-65},{120,-45}},rotation=0),iconTransformation(extent={{100,-65},{120,-45}},rotation=0)));
    parameter Boolean enablePAHF=false;
    Integer nActive=if n==0 then 0 else min(7,n+1);
    Modelica.Blocks.Sources.RealExpression count[7](each y=nActive) annotation(Placement(transformation(extent={{-75,25},{-55,45}})));
    Modelica.Blocks.Logical.GreaterEqualThreshold stage[7](threshold={i for i in 1:7}) annotation(Placement(transformation(extent={{-25,25},{-5,45}})));
    Modelica.Blocks.Math.BooleanToReal cmd[7] annotation(Placement(transformation(extent={{35,25},{55,45}})));
    Modelica.Blocks.Sources.RealExpression aux(y=if enablePAHF and n>=4 then 1 else 0) annotation(Placement(transformation(extent={{35,-65},{55,-45}})));
  equation
    connect(count.y,stage.u) annotation(Line(points={{-54,35},{-27,35}},color={0,0,127}));
    connect(stage.y,cmd.u) annotation(Line(points={{-4,35},{33,35}},color={255,0,255}));
    connect(cmd.y,y) annotation(Line(points={{56,35},{110,35}},color={0,0,127}));
    connect(aux.y,yPAHF) annotation(Line(points={{56,-55},{110,-55}},color={0,0,127}));
    annotation(Icon(coordinateSystem(preserveAspectRatio=false,extent={{-100,-100},{100,100}}),graphics={Rectangle(extent={{-100,100},{100,-100}},lineColor={0,0,127},fillColor={235,244,250},fillPattern=FillPattern.Solid),Text(extent={{-94,55},{94,5}},textString="Primary pumps"),Text(extent={{-95,-5},{95,-55}},textString=""),Text(extent={{-100,130},{100,105}},textString="%name")}),Diagram(coordinateSystem(preserveAspectRatio=false,extent={{-100,-100},{100,100}})));
  end BLPrimary;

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

  block BLTowerStage
    Modelica.Blocks.Interfaces.BooleanInput request[5] annotation(Placement(transformation(extent={{-120,30},{-100,50}},rotation=0),iconTransformation(extent={{-120,30},{-100,50}},rotation=0)));
    Modelica.Blocks.Interfaces.RealInput fan annotation(Placement(transformation(extent={{-120,-50},{-100,-30}},rotation=0),iconTransformation(extent={{-120,-50},{-100,-30}},rotation=0)));
    Modelica.Blocks.Interfaces.RealOutput valve[5] annotation(Placement(transformation(extent={{100,30},{120,50}},rotation=0),iconTransformation(extent={{100,30},{120,50}},rotation=0)));
    Modelica.Blocks.Interfaces.RealOutput y[5] annotation(Placement(transformation(extent={{100,-50},{120,-30}},rotation=0),iconTransformation(extent={{100,-50},{120,-30}},rotation=0)));
    Modelica.Blocks.Math.BooleanToReal gate[5] annotation(Placement(transformation(extent={{-65,30},{-45,50}})));
    Modelica.Blocks.Sources.RealExpression fanVector[5](each y=fan) annotation(Placement(transformation(extent={{-65,-50},{-45,-30}})));
    Modelica.Blocks.Math.Product speed[5] annotation(Placement(transformation(extent={{20,-50},{40,-30}})));
  equation
    connect(request,gate.u) annotation(Line(points={{-110,40},{-67,40}},color={255,0,255}));
    connect(gate.y,valve) annotation(Line(points={{-44,40},{110,40}},color={0,0,127}));
    connect(gate.y,speed.u1) annotation(Line(points={{-44,40},{0,40},{0,-34},{18,-34}},color={0,0,127}));
    connect(fanVector.y,speed.u2) annotation(Line(points={{-44,-40},{-5,-40},{-5,-46},{18,-46}},color={0,0,127}));
    connect(speed.y,y) annotation(Line(points={{41,-40},{110,-40}},color={0,0,127}));
    annotation(Icon(coordinateSystem(preserveAspectRatio=false,extent={{-100,-100},{100,100}}),graphics={Rectangle(extent={{-100,100},{100,-100}},lineColor={0,0,127},fillColor={235,244,250},fillPattern=FillPattern.Solid),Text(extent={{-94,55},{94,5}},textString="Tower stage"),Text(extent={{-95,-5},{95,-55}},textString="5 cells"),Text(extent={{-100,130},{100,105}},textString="%name")}),Diagram(coordinateSystem(preserveAspectRatio=false,extent={{-100,-100},{100,100}})));
  end BLTowerStage;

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

  block BLMetrics
    Modelica.Blocks.Interfaces.RealInput PIT annotation(Placement(transformation(extent={{-120,70},{-100,90}}),iconTransformation(extent={{-120,70},{-100,90}})));
    Modelica.Blocks.Interfaces.RealInput PCooling annotation(Placement(transformation(extent={{-120,45},{-100,65}}),iconTransformation(extent={{-120,45},{-100,65}})));
    Modelica.Blocks.Interfaces.RealInput EIT annotation(Placement(transformation(extent={{-120,20},{-100,40}}),iconTransformation(extent={{-120,20},{-100,40}})));
    Modelica.Blocks.Interfaces.RealInput ECooling annotation(Placement(transformation(extent={{-120,-5},{-100,15}}),iconTransformation(extent={{-120,-5},{-100,15}})));
    Modelica.Blocks.Interfaces.RealInput VSite annotation(Placement(transformation(extent={{-120,-30},{-100,-10}}),iconTransformation(extent={{-120,-30},{-100,-10}})));
    Modelica.Blocks.Interfaces.RealInput VGrid annotation(Placement(transformation(extent={{-120,-55},{-100,-35}}),iconTransformation(extent={{-120,-55},{-100,-35}})));
    Modelica.Blocks.Interfaces.RealInput CO2 annotation(Placement(transformation(extent={{-120,-80},{-100,-60}}),iconTransformation(extent={{-120,-80},{-100,-60}})));
    Modelica.Blocks.Interfaces.RealInput QActual annotation(Placement(transformation(extent={{-120,-100},{-100,-80}}),iconTransformation(extent={{-120,-100},{-100,-80}})));
    Modelica.Blocks.Interfaces.RealOutput PUE annotation(Placement(transformation(extent={{100,70},{120,90}}),iconTransformation(extent={{100,70},{120,90}})));
    Modelica.Blocks.Interfaces.RealOutput PUEannual annotation(Placement(transformation(extent={{100,35},{120,55}}),iconTransformation(extent={{100,35},{120,55}})));
    Modelica.Blocks.Interfaces.RealOutput WUEsite annotation(Placement(transformation(extent={{100,0},{120,20}}),iconTransformation(extent={{100,0},{120,20}})));
    Modelica.Blocks.Interfaces.RealOutput WUEsource annotation(Placement(transformation(extent={{100,-35},{120,-15}}),iconTransformation(extent={{100,-35},{120,-15}})));
    Modelica.Blocks.Interfaces.RealOutput CUEannual annotation(Placement(transformation(extent={{100,-70},{120,-50}}),iconTransformation(extent={{100,-70},{120,-50}})));
    Modelica.Blocks.Interfaces.RealOutput kWton annotation(Placement(transformation(extent={{100,-100},{120,-80}}),iconTransformation(extent={{100,-100},{120,-80}})));
    Modelica.Blocks.Sources.RealExpression calc_PUE(y=1+PCooling/max(1,PIT)) annotation(Placement(transformation(extent={{-18,70},{2,90}})));
    Modelica.Blocks.Sources.RealExpression calc_PUEannual(y=1+ECooling/max(1,EIT)) annotation(Placement(transformation(extent={{-18,35},{2,55}})));
    Modelica.Blocks.Sources.RealExpression calc_WUEsite(y=VSite*3.6e9/max(1,EIT)) annotation(Placement(transformation(extent={{-18,0},{2,20}})));
    Modelica.Blocks.Sources.RealExpression calc_WUEsource(y=(VSite+VGrid)*3.6e9/max(1,EIT)) annotation(Placement(transformation(extent={{-18,-35},{2,-15}})));
    Modelica.Blocks.Sources.RealExpression calc_CUEannual(y=CO2*3.6e6/max(1,EIT)) annotation(Placement(transformation(extent={{-18,-70},{2,-50}})));
    Modelica.Blocks.Sources.RealExpression calc_kWton(y=PCooling*3.51685284/max(1,QActual)) annotation(Placement(transformation(extent={{-18,-100},{2,-80}})));
  equation
    connect(calc_PUE.y,PUE) annotation(Line(points={{3,80},{110,80}},color={0,0,127}));
    connect(calc_PUEannual.y,PUEannual) annotation(Line(points={{3,45},{110,45}},color={0,0,127}));
    connect(calc_WUEsite.y,WUEsite) annotation(Line(points={{3,10},{110,10}},color={0,0,127}));
    connect(calc_WUEsource.y,WUEsource) annotation(Line(points={{3,-25},{110,-25}},color={0,0,127}));
    connect(calc_CUEannual.y,CUEannual) annotation(Line(points={{3,-60},{110,-60}},color={0,0,127}));
    connect(calc_kWton.y,kWton) annotation(Line(points={{3,-90},{110,-90}},color={0,0,127}));
    annotation(Icon(coordinateSystem(extent={{-100,-100},{100,100}}),graphics={Rectangle(extent={{-100,100},{100,-100}},lineColor={0,0,127},fillColor={235,244,250},fillPattern=FillPattern.Solid),Text(extent={{-96,45},{96,-45}},textString="Plant metrics"),Text(extent={{-100,130},{100,105}},textString="%name")}),Diagram(coordinateSystem(extent={{-100,-100},{100,100}},preserveAspectRatio=false)));
  end BLMetrics;

  block BLUnmet
    Modelica.Blocks.Interfaces.RealInput load annotation(Placement(transformation(extent={{-120,30},{-100,50}}),iconTransformation(extent={{-120,30},{-100,50}})));
    Modelica.Blocks.Interfaces.RealInput actual annotation(Placement(transformation(extent={{-120,-50},{-100,-30}}),iconTransformation(extent={{-120,-50},{-100,-30}})));
    Modelica.Blocks.Interfaces.RealOutput Q annotation(Placement(transformation(extent={{100,-10},{120,10}}),iconTransformation(extent={{100,-10},{120,10}})));
    Modelica.Blocks.Sources.RealExpression calc_Q(y=max(0,load-actual)) annotation(Placement(transformation(extent={{-18,-10},{2,10}})));
  equation
    connect(calc_Q.y,Q) annotation(Line(points={{3,0},{110,0}},color={0,0,127}));
    annotation(Icon(coordinateSystem(extent={{-100,-100},{100,100}}),graphics={Rectangle(extent={{-100,100},{100,-100}},lineColor={0,0,127},fillColor={235,244,250},fillPattern=FillPattern.Solid),Text(extent={{-96,45},{96,-45}},textString="Cooling shortfall"),Text(extent={{-100,130},{100,105}},textString="%name")}),Diagram(coordinateSystem(extent={{-100,-100},{100,100}},preserveAspectRatio=false)));
  end BLUnmet;

  block BLLatentHeat
    Modelica.Blocks.Interfaces.RealInput TCWS annotation(Placement(transformation(extent={{-120,30},{-100,50}}),iconTransformation(extent={{-120,30},{-100,50}})));
    Modelica.Blocks.Interfaces.RealInput TCWR annotation(Placement(transformation(extent={{-120,-50},{-100,-30}}),iconTransformation(extent={{-120,-50},{-100,-30}})));
    Modelica.Blocks.Interfaces.RealOutput hfg annotation(Placement(transformation(extent={{100,-10},{120,10}}),iconTransformation(extent={{100,-10},{120,10}})));
    Modelica.Blocks.Sources.RealExpression calc_hfg(y=1000*(2500.9-2.36*((TCWS+TCWR)/2-273.15))) annotation(Placement(transformation(extent={{-18,-10},{2,10}})));
  equation
    connect(calc_hfg.y,hfg) annotation(Line(points={{3,0},{110,0}},color={0,0,127}));
    annotation(Icon(coordinateSystem(extent={{-100,-100},{100,100}}),graphics={Rectangle(extent={{-100,100},{100,-100}},lineColor={0,0,127},fillColor={235,244,250},fillPattern=FillPattern.Solid),Text(extent={{-96,45},{96,-45}},textString="Water h_fg"),Text(extent={{-100,130},{100,105}},textString="%name")}),Diagram(coordinateSystem(extent={{-100,-100},{100,100}},preserveAspectRatio=false)));
  end BLLatentHeat;

  block BLFacilityControl "HX chilled-water valve and facility pump commands"
    parameter Modelica.Units.SI.Temperature TFWSet=303.15 "Facility supply target";
    parameter Modelica.Units.SI.TemperatureDifference dTFW(min=1)=22*5/9 "Design facility temperature rise";
    parameter Modelica.Units.SI.SpecificHeatCapacity cpFW(min=Modelica.Constants.small)=4184;
    Modelica.Blocks.Interfaces.RealInput TSupply(unit="K") "Measured facility supply"
      annotation(Placement(transformation(extent={{-10,-10},{10,10}},rotation=0,origin={-130,8}),iconTransformation(extent={{-10,-10},{10,10}},rotation=90,origin={0,-110})));
    Modelica.Blocks.Interfaces.RealInput PIT(unit="W") "IT heat load"
      annotation(Placement(transformation(extent={{-140,-66},{-120,-46}}),iconTransformation(extent={{-80,-88},{-60,-68}})));
    Modelica.Blocks.Interfaces.RealOutput yValve(unit="1") "CHW valve opening command"
      annotation(Placement(transformation(extent={{120,42},{140,62}}),iconTransformation(extent={{60,68},{80,88}})));
    Modelica.Blocks.Interfaces.RealOutput mSet(unit="kg/s") "Facility pump mass flow command"
      annotation(Placement(transformation(extent={{120,-66},{140,-46}}),iconTransformation(extent={{60,-88},{80,-68}})));
    Modelica.Blocks.Sources.Constant setFW(k=TFWSet)
      annotation(Placement(transformation(extent={{-94,40},{-70,64}})));
    Buildings.Controls.Continuous.LimPID piFW(controllerType=Modelica.Blocks.Types.SimpleController.PI,k=0.009,Ti=55,reverseActing=false,yMin=0.01,yMax=1,initType=Modelica.Blocks.Types.Init.InitialOutput,y_start=0.25)
      annotation(Placement(transformation(extent={{16,38},{44,66}})));
    Modelica.Blocks.Math.Gain flowSetFW(k=1/(cpFW*dTFW))
      annotation(Placement(transformation(extent={{16,-70},{44,-42}})));
  equation
    connect(setFW.y,piFW.u_s) annotation(Line(points={{-68.8,52},{13.2,52}},color={0,0,127}));
    connect(TSupply,piFW.u_m) annotation(Line(points={{-130,8},{30,8},{30,35.2}},color={0,0,127}));
    connect(piFW.y,yValve) annotation(Line(points={{45.4,52},{130,52}},color={0,0,127}));
    connect(PIT,flowSetFW.u) annotation(Line(points={{-130,-56},{13.2,-56}},color={0,0,127}));
    connect(flowSetFW.y,mSet) annotation(Line(points={{45.4,-56},{130,-56}},color={0,0,127}));
    annotation(Icon(coordinateSystem(extent={{-60,-100},{60,100}}),graphics={
      Rectangle(extent={{-60,100},{60,-100}},lineColor={0,0,127},fillColor={235,244,250},fillPattern=FillPattern.Solid),
      Text(extent={{-80,128},{80,106}},textString="%name",textColor={0,0,127}),
      Text(extent={{-55,90},{55,65}},textString="HX valve",textColor={0,0,127}),
      Text(extent={{-55,42},{55,4}},textString="FW",textColor={0,0,0}),
      Text(extent={{-58,4},{58,-27}},textString="Control",textColor={0,0,0}),
      Text(extent={{-55,-64},{55,-89}},textString="Pump",textColor={0,0,127})}),
      Diagram(coordinateSystem(extent={{-140,-120},{140,110}}),graphics={
        Text(extent={{-108,108},{108,88}},textString="HX valve  /  Supply temperature PI",textColor={0,74,110}),
        Text(extent={{-108,-10},{108,-30}},textString="FW pump  /  IT load feedforward",textColor={0,74,110})}),
      Documentation(info="<html><p>The valve opens as measured supply temperature rises above target. Pump flow equals IT load divided by water specific heat and the design temperature rise. No return temperature feedback is imposed.</p></html>"));
  end BLFacilityControl;

  block BLPlantSupervisor
    Modelica.Blocks.Interfaces.RealInput feedback[7] annotation(Placement(transformation(extent={{-120,55},{-100,75}}),iconTransformation(extent={{-120,55},{-100,75}})));
    Modelica.Blocks.Interfaces.IntegerInput counts[2] annotation(Placement(transformation(extent={{-120,10},{-100,30}}),iconTransformation(extent={{-120,10},{-100,30}})));
    Modelica.Blocks.Interfaces.BooleanInput pumpRequest[10] "1..5 pump run-on, 6..10 equipment or flow fault" annotation(Placement(transformation(extent={{-120,-50},{-100,-30}},rotation=0),iconTransformation(extent={{-120,-50},{-100,-30}},rotation=0)));
    Modelica.Blocks.Interfaces.BooleanOutput request[5] annotation(Placement(transformation(extent={{100,75},{120,95}},rotation=0),iconTransformation(extent={{100,75},{120,95}},rotation=0)));
    Modelica.Blocks.Interfaces.RealOutput priSpeed[7] annotation(Placement(transformation(extent={{100,50},{120,70}},rotation=0),iconTransformation(extent={{100,50},{120,70}},rotation=0)));
    Modelica.Blocks.Interfaces.RealOutput priAux annotation(Placement(transformation(extent={{100,25},{120,45}},rotation=0),iconTransformation(extent={{100,25},{120,45}},rotation=0)));
    Modelica.Blocks.Interfaces.RealOutput secSpeed[5] annotation(Placement(transformation(extent={{100,0},{120,20}},rotation=0),iconTransformation(extent={{100,0},{120,20}},rotation=0)));
    Modelica.Blocks.Interfaces.RealOutput secValve[5] annotation(Placement(transformation(extent={{100,-25},{120,-5}},rotation=0),iconTransformation(extent={{100,-25},{120,-5}},rotation=0)));
    Modelica.Blocks.Interfaces.RealOutput conSpeed[5] annotation(Placement(transformation(extent={{100,-50},{120,-30}},rotation=0),iconTransformation(extent={{100,-50},{120,-30}},rotation=0)));
    Modelica.Blocks.Interfaces.RealOutput conAux annotation(Placement(transformation(extent={{100,-75},{120,-55}},rotation=0),iconTransformation(extent={{100,-75},{120,-55}},rotation=0)));
    Modelica.Blocks.Interfaces.RealOutput towerValve[5] annotation(Placement(transformation(extent={{100,-100},{120,-80}},rotation=0),iconTransformation(extent={{100,-100},{120,-80}},rotation=0)));
    Modelica.Blocks.Interfaces.RealOutput towerSpeed[5] annotation(Placement(transformation(extent={{100,-125},{120,-105}},rotation=0),iconTransformation(extent={{100,-125},{120,-105}},rotation=0)));
    parameter Boolean enablePAHF=false;
    parameter Real QNom=1175*3516.85284, TSet=279.8166667;
    parameter Real towerApproach=7*5/9;
    parameter Real reviewPeriod(min=1)=10;
    parameter Integer firstRequest(min=1,max=4)=1;
    BLStage stage(period=reviewPeriod, firstRequest=firstRequest,QNom=QNom,TSet=TSet) annotation(Placement(transformation(extent={{-65,58},{-25,94}})));
    BLRotation rotation annotation(Placement(transformation(extent={{-61,14},{-29,46}})));
    parameter Boolean eventDispatch=false;
    BLDispatch dispatch(eventDispatch=eventDispatch) annotation(Placement(transformation(extent={{20,58},{60,94}})));
    Modelica.Blocks.Sources.BooleanExpression tripSignal[5](y=pumpRequest[6:10]) annotation(Placement(transformation(extent={{-10,20},{10,40}})));
    BLPrimary primary(enablePAHF=enablePAHF) annotation(Placement(transformation(extent={{20,-11},{60,21}})));
    BLSecondary secondary annotation(Placement(transformation(extent={{20,-54},{60,-22}})));
    BLCondenser condenser(enablePAHF=enablePAHF) annotation(Placement(transformation(extent={{20,-96},{60,-64}})));
    BLTowerReset towerReset(approach=towerApproach) annotation(Placement(transformation(extent={{-80,-160},{-50,-130}})));
    BLTowerPI towerPI annotation(Placement(transformation(extent={{-30,-160},{0,-130}})));
    BLTowerStage towerStage annotation(Placement(transformation(extent={{20,-161},{60,-129}})));
    parameter Boolean haveFW=false "Enable facility controls for the HX plant" annotation(Evaluate=true);
    parameter Modelica.Units.SI.Temperature TFWSet=303.15 annotation(Dialog(enable=haveFW));
    parameter Modelica.Units.SI.TemperatureDifference dTFW(min=1)=22*5/9 annotation(Dialog(enable=haveFW));
    parameter Modelica.Units.SI.SpecificHeatCapacity cpFW(min=Modelica.Constants.small)=4184 annotation(Dialog(enable=haveFW));
    Modelica.Blocks.Interfaces.RealInput fwFeedback[3] if haveFW "Facility supply (K), secondary bank (W), facility pump (W)"
      annotation(Placement(transformation(extent={{-120,-320},{-100,-300}}),iconTransformation(extent={{-120,-100},{-100,-80}})));
    Modelica.Blocks.Interfaces.RealOutput yValve(unit="1") if haveFW "CHW valve command"
      annotation(Placement(transformation(extent={{100,-230},{120,-210}}),iconTransformation(extent={{-10,-10},{10,10}},rotation=-90,origin={65,-135})));
    Modelica.Blocks.Interfaces.RealOutput mSet(unit="kg/s") if haveFW "Facility flow command"
      annotation(Placement(transformation(extent={{100,-282},{120,-262}}),iconTransformation(extent={{-10,-10},{10,10}},rotation=-90,origin={10,-135})));
    Modelica.Blocks.Interfaces.RealOutput PSecFW(unit="W") "Pump subtotal for HX metering, unused without HX"
      annotation(Placement(transformation(extent={{100,-336},{120,-316}}),iconTransformation(extent={{-10,-10},{10,10}},rotation=-90,origin={-60,-135})));
    BLFacilityControl fwControl(TFWSet=TFWSet,dTFW=dTFW,cpFW=cpFW) if haveFW
      annotation(Placement(transformation(extent={{-20,-279.333333},{20,-212.666667}})));
    Modelica.Blocks.Math.Add sumSecFW if haveFW
      annotation(Placement(transformation(extent={{-10,-336},{10,-316}})));
  equation
    connect(feedback[1],fwControl.PIT) annotation(Line(points={{-110,60.8333},{-126,60.8333},{-126,-272},{-23.3333,-272}},color={0,0,127}));
    connect(fwFeedback[1],fwControl.TSupply) annotation(Line(points={{-110,-310},{-70,-310},{-70,-296},{0,-296},{0,-282.667}},color={0,0,127}));
    connect(fwFeedback[2],sumSecFW.u1) annotation(Line(points={{-110,-310},{-60,-310},{-60,-320},{-12,-320}},color={0,0,127}));
    connect(fwFeedback[3],sumSecFW.u2) annotation(Line(points={{-110,-310},{-88,-310},{-88,-332},{-12,-332}},color={0,0,127}));
    connect(fwControl.yValve,yValve) annotation(Line(points={{23.3333,-220},{110,-220}},color={0,0,127}));
    connect(fwControl.mSet,mSet) annotation(Line(points={{23.3333,-272},{110,-272}},color={0,0,127}));
    connect(sumSecFW.y,PSecFW) annotation(Line(points={{11,-326},{110,-326}},color={0,0,127}));
    if not haveFW then
      PSecFW=0;
    end if;

    connect(feedback[1],stage.load) annotation(Line(points={{-110,60.8333},{-67,
            60.8333},{-67,90}},                                                          color={0,0,127}));
    connect(feedback[7],stage.availableRatio) annotation(Line(points={{-110,70},{-79,70},{-79,79.6},{-67,79.6}},color={0,0,127}));
    connect(feedback[2],stage.TSup) annotation(Line(points={{-110,60},{-82,60},{-82,83},{-67,83}},color={0,0,127}));
    connect(feedback[3],stage.QActual) annotation(Line(points={{-110,64.1667},
            {-90,64.1667},{-90,76},{-67,76}},                                                        color={0,0,127}));
    connect(counts[1],stage.nRun) annotation(Line(points={{-110,10},{-96,10},{-96,69},{-67,69}},color={255,127,0}));
    connect(stage.target,dispatch.target) annotation(Line(points={{-23,76},{5,76},{5,90},{18,90}},color={255,127,0}));
    connect(rotation.lead,dispatch.lead) annotation(Line(points={{-27,30},{-15,30},{-15,83},{18,83}},color={255,127,0}));
    connect(tripSignal.y,stage.failed) annotation(Line(points={{11,30},{12,30},{12,100},{-45,100},{-45,94}},color={255,0,255}));
    connect(tripSignal.y,dispatch.trip) annotation(Line(points={{11,30},{12,30},{12,76},{18,76}},color={255,0,255}));
    connect(dispatch.nRequested,stage.nRequested) annotation(Line(points={{62,69},{75,69},{75,108},{-74,108},{-74,62},{-67,62}},color={255,127,0}));
    connect(dispatch.request,request) annotation(Line(points={{62,81},{110,85}},color={255,0,255}));
    connect(counts[2],primary.n) annotation(Line(points={{-110,22.5},{-10,22.5},
            {-10,5},{18,5}},                                                                  color={255,127,0}));
    connect(counts[2],condenser.n) annotation(Line(points={{-110,22.5},{-12,22.5},
            {-12,-80},{18,-80}},                                                                    color={255,127,0}));
    connect(feedback[1],secondary.load) annotation(Line(points={{-110,60.8333},
            {-105,60.8333},{-105,-28},{18,-28}},                                                         color={0,0,127}));
    connect(feedback[4],secondary.dp) annotation(Line(points={{-110,65.8333},{
            -25,65.8333},{-25,-44},{18,-44}},                                                          color={0,0,127}));
    connect(primary.y,priSpeed) annotation(Line(points={{62,10},{80,10},{80,60},{110,60}},color={0,0,127}));
    connect(primary.yPAHF,priAux) annotation(Line(points={{62,-3},{80,-3},{80,35},{110,35}},color={0,0,127}));
    connect(secondary.y,secSpeed) annotation(Line(points={{62,-38},{80,-38},{80,10},{110,10}},color={0,0,127}));
    connect(secondary.valve,secValve) annotation(Line(points={{62,-48},{80,-48},{80,-15},{110,-15}},color={0,0,127}));
    connect(condenser.y,conSpeed) annotation(Line(points={{62,-75},{80,-75},{80,-40},{110,-40}},color={0,0,127}));
    connect(condenser.yPAHF,conAux) annotation(Line(points={{62,-88},{80,-88},{80,-65},{110,-65}},color={0,0,127}));
    connect(feedback[5],towerReset.WB) annotation(Line(points={{-110,67.5},{-100,
            67.5},{-100,-145},{-81,-145}},                                                                   color={0,0,127}));
    connect(towerReset.TSet,towerPI.TSet) annotation(Line(points={{-48,-145},{-37,-145},{-37,-136},{-31,-136}},color={0,0,127}));
    connect(feedback[6],towerPI.TCW) annotation(Line(points={{-110,69.1667},{-90,
            69.1667},{-90,-170},{-34,-170},{-34,-145},{-31,-145}},                                                               color={0,0,127}));
    connect(counts[2],towerPI.n) annotation(Line(points={{-110,22.5},{-115,22.5},
            {-115,-185},{-37,-185},{-37,-154},{-31,-154}},                                                                   color={255,127,0}));
    connect(pumpRequest[1:5],towerStage.request) annotation(Line(points={{-110,-40},
            {-118,-40},{-118,-195},{14,-195},{14,-138.6},{18,-138.6}},                                                               color={255,0,255}));
    connect(towerPI.y,towerStage.fan) annotation(Line(points={{2,-145},{8,-145},
            {8,-151.4},{18,-151.4}},                                                                color={0,0,127}));
    connect(towerStage.valve,towerValve) annotation(Line(points={{62,-139},{88,-139},{88,-90},{110,-90}},color={0,0,127}));
    connect(towerStage.y,towerSpeed) annotation(Line(points={{62,-151},{96,-151},{96,-115},{110,-115}},color={0,0,127}));
    annotation(Icon(coordinateSystem(preserveAspectRatio=false,extent={{-100,-125},{100,100}}),graphics={Rectangle(extent={{-100,100},{100,-125}},lineColor={0,0,127},fillColor={235,244,250},fillPattern=FillPattern.Solid),Text(extent={{-96,13},
                {92,-37}},
            textString="Control",
            textColor={0,0,0}),
          Text(
            extent={{-155,148},{145,108}},
            textColor={0,0,255},
            textString="%name")}),                                                                                                                                                                                                        Diagram(coordinateSystem(preserveAspectRatio=false,extent={{-140,-354},{140,120}})));
  end BLPlantSupervisor;

  block WSEStage
    Modelica.Blocks.Interfaces.BooleanInput failed[5] annotation(Placement(transformation(extent={{-10,90},{10,110}},rotation=0),iconTransformation(extent={{-10,90},{10,110}})));
    Boolean allHealthy=not (failed[1] or failed[2] or failed[3] or failed[4] or failed[5]);
    final parameter Real reserveReleasePLR(min=0,max=1)=0.95 "Emergency reset threshold relative to four healthy machines";
    Modelica.Blocks.Interfaces.RealInput load annotation(Placement(transformation(extent={{-120,70},{-100,90}}),iconTransformation(extent={{-120,70},{-100,90}})));
    Modelica.Blocks.Interfaces.RealInput TSup annotation(Placement(transformation(extent={{-120,30},{-100,50}}),iconTransformation(extent={{-120,30},{-100,50}})));
    Modelica.Blocks.Interfaces.RealInput availableRatio "Available capacity divided by nameplate"
      annotation(Placement(transformation(extent={{-120,10},{-100,30}}),iconTransformation(extent={{-120,10},{-100,30}})));
    Modelica.Blocks.Interfaces.RealInput QActual annotation(Placement(transformation(extent={{-120,-10},{-100,10}}),iconTransformation(extent={{-120,-10},{-100,10}})));
    Modelica.Blocks.Interfaces.IntegerInput nRun annotation(Placement(transformation(extent={{-120,-50},{-100,-30}}),iconTransformation(extent={{-120,-50},{-100,-30}})));
    Modelica.Blocks.Interfaces.IntegerInput nRequested annotation(Placement(transformation(extent={{-120,-90},{-100,-70}}),iconTransformation(extent={{-120,-90},{-100,-70}})));
    Modelica.Blocks.Interfaces.IntegerOutput target annotation(Placement(transformation(extent={{100,-10},{120,10}}),iconTransformation(extent={{100,-10},{120,10}})));
    parameter Real QNom=1175*3516.85284, TSet=279.8166667;
    output Integer thermalFloor(start=0,fixed=true);
    output Integer lowReviews(start=0,fixed=true);
    parameter Real flowPerUnit(min=10)=148;
    Modelica.Blocks.Interfaces.RealInput secFlow,commonFlow;
    output Integer hydraulicFloor(start=0,fixed=true);
    parameter Real period(min=1)=10;
    discrete Boolean firstDemandPending(start=true,fixed=true) "First demand in this simulation, independent of calendar date";
    parameter Integer firstRequest(min=1,max=4)=1 "First demand only, not a simulated steady state";
    Modelica.Blocks.Sources.BooleanExpression highLoad(y=nRun>0 and nRun==nRequested and nRequested==target and QActual>0.8*nRun*QNom*availableRatio) annotation(Placement(transformation(extent={{-75,50},{-55,70}})));
    Modelica.Blocks.Logical.Timer upTimer annotation(Placement(transformation(extent={{-30,50},{-10,70}})));
    Modelica.Blocks.Logical.GreaterEqualThreshold upReady(threshold=600) annotation(Placement(transformation(extent={{18,50},{38,70}})));
    Modelica.Blocks.Sources.BooleanExpression highTemp(y=nRun>0 and TSup>TSet+2*5/9 and nRun==nRequested and nRequested==target) annotation(Placement(transformation(extent={{-75,-10},{-55,10}})));
    Modelica.Blocks.Logical.Timer hotTimer annotation(Placement(transformation(extent={{-30,-10},{-10,10}})));
    Modelica.Blocks.Logical.GreaterEqualThreshold hotReady(threshold=300) annotation(Placement(transformation(extent={{18,-10},{38,10}})));
    Modelica.Blocks.Sources.BooleanExpression lowLoad(y=nRun==nRequested and nRequested==target and nRun>1 and load<(if target==5 then reserveReleasePLR else 0.65)*(nRun-1)*QNom*availableRatio and abs(TSup-TSet)<0.3) annotation(Placement(transformation(extent={{-75,-70},{-55,-50}})));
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
      // Limit duty requests to four. Reserve release remains on the original emergency path.
      hydraulicFloor:=if load<1000 then 0 else min(4,max(1,integer(ceil(1.05*max(0,secFlow)/flowPerUnit))));
      if load>=1000 and pre(nRun)>0 and commonFlow < -10 then
        hydraulicFloor:=max(hydraulicFloor,min(4,pre(nRun)+1));
      end if;
      thermalFloor:=if load<1000 then 0 else min(4,max(1,integer(ceil(load/(0.95*QNom*max(0.5,availableRatio))))));
      lowReviews:=if pre(nRun)==pre(target) and pre(target)>max(hydraulicFloor,thermalFloor)
        and TSup<TSet+0.6 and commonFlow>=-5 and QActual<0.85*(pre(target)-1)*QNom*availableRatio
        then min(2,pre(lowReviews)+1) else 0;
      target:=pre(target);
      firstDemandPending:=pre(firstDemandPending);
      if load<1000 then
        target:=0;
      elseif pre(target)==0 then
        // Size a restart from the residual load after economizer cooling.
        target:=min(if pre(firstDemandPending) then firstRequest else 4,
          max(1,integer(ceil(load/(0.95*QNom*max(0.5,availableRatio))))));
        firstDemandPending:=false;
      elseif pre(target)==5 and not allHealthy then
        target:=4;
      elseif lowReviews>=2 then
        target:=pre(target)-1;
        lowReviews:=0;
      elseif pre(target)==4 and allHealthy and pre(hotReady.y) and pre(nRun)==4 then
        target:=5;
      elseif pre(target)<4 and (pre(upReady.y) or pre(hotReady.y)) then
        target:=pre(target)+1;
      elseif pre(downReady.y) then
        target:=max(1,pre(target)-1);
      end if;
      target:=max(thermalFloor,max(target,hydraulicFloor));
    end when;
  initial equation
    pre(target)=0;
    annotation(Icon(coordinateSystem(extent={{-100,-100},{100,100}}),graphics={Rectangle(extent={{-100,100},{100,-100}},lineColor={0,0,127},fillColor={235,244,250},fillPattern=FillPattern.Solid),Text(extent={{-96,45},{96,-45}},textString="Chiller staging"),Text(extent={{-100,130},{100,105}},textString="%name")}),Diagram(coordinateSystem(extent={{-100,-100},{100,100}},preserveAspectRatio=false)));
  end WSEStage;

  block WSEPlantSupervisor
    Modelica.Blocks.Interfaces.RealInput feedback[9] annotation(Placement(transformation(extent={{-158,67},
              {-138,87}}),                                                                                              iconTransformation(extent={{-158,67},
              {-138,87}})));
    Modelica.Blocks.Interfaces.RealInput wseFeedback[12]
      "IT W, DB, CW, primary return, CHWS, FWS, WSE W, WSE CHW and CW flow, low inlet seconds, evaporator W, compressor W"
      annotation(Placement(transformation(extent={{-158,141},{-138,161}}),
        iconTransformation(extent={{-158,90},{-138,110}})));
    Modelica.Blocks.Interfaces.IntegerInput counts[3] annotation(Placement(transformation(extent={{-160,
              -50},{-140,-30}}),                                                                                        iconTransformation(extent={{-160,
              -50},{-140,-30}})));
    Modelica.Blocks.Interfaces.BooleanInput pumpRequest[10] "1..5 pump run-on, 6..10 equipment or flow fault" annotation(Placement(transformation(extent={{-160,
              -110},{-140,-90}},                                                                                                                                                 rotation=0),iconTransformation(extent={{-160,
              -110},{-140,-90}},                                                                                                                                                                                                        rotation=0)));
    Modelica.Blocks.Interfaces.BooleanOutput request[5] annotation(Placement(transformation(extent={{100,71},
              {120,91}},                                                                                               rotation=0),iconTransformation(extent={{100,71},
              {120,91}},                                                                                                                                                         rotation=0)));
    Modelica.Blocks.Interfaces.RealOutput priSpeed[7] annotation(Placement(transformation(extent={{100,0},
              {120,20}},                                                                                             rotation=0),iconTransformation(extent={{100,0},
              {120,20}},                                                                                                                                                       rotation=0)));
    Modelica.Blocks.Interfaces.RealOutput priAux annotation(Placement(transformation(extent={{100,-13},
              {120,7}},                                                                                         rotation=0),iconTransformation(extent={{100,-13},
              {120,7}},                                                                                                                                                   rotation=0)));
    Modelica.Blocks.Interfaces.RealOutput secSpeed[5] annotation(Placement(transformation(extent={{100,-48},
              {120,-28}},                                                                                           rotation=0),iconTransformation(extent={{100,-48},
              {120,-28}},                                                                                                                                                    rotation=0)));
    Modelica.Blocks.Interfaces.RealOutput secValve[5] annotation(Placement(transformation(extent={{100,-57},
              {120,-37}},                                                                                             rotation=0),iconTransformation(extent={{100,-57},
              {120,-37}},                                                                                                                                                        rotation=0)));
    Modelica.Blocks.Interfaces.RealOutput conSpeed[5] annotation(Placement(transformation(extent={{100,-84},
              {120,-64}},                                                                                              rotation=0),iconTransformation(extent={{100,-84},
              {120,-64}},                                                                                                                                                          rotation=0)));
    Modelica.Blocks.Interfaces.RealOutput conAux annotation(Placement(transformation(extent={{100,-99},
              {120,-79}},                                                                                         rotation=0),iconTransformation(extent={{100,-99},
              {120,-79}},                                                                                                                                                     rotation=0)));
    Modelica.Blocks.Interfaces.RealOutput towerValve[5] annotation(Placement(transformation(extent={{98,-148},
              {118,-128}},                                                                                                rotation=0),iconTransformation(extent={{98,-148},
              {118,-128}},                                                                                                                                                             rotation=0)));
    Modelica.Blocks.Interfaces.RealOutput towerSpeed[5] annotation(Placement(transformation(extent={{100,
              -161},{120,-141}},                                                                                           rotation=0),iconTransformation(extent={{100,
              -161},{120,-141}},                                                                                                                                                         rotation=0)));
    parameter Boolean enablePAHF=false;
    parameter Real QNom=1175*3516.85284, TSet=279.8166667;
    parameter Real towerApproach=7*5/9;
    parameter Real reviewPeriod(min=1)=10;
    parameter Integer firstRequest(min=1,max=4)=1;
    parameter Real flowPerUnit(min=10)=148;
    parameter Boolean useWSE=true;
    parameter Real dryApproach(unit="K")=5, approachReserve(unit="K")=2;
    parameter Modelica.Units.SI.Time modeReviewPeriod(min=1)=10
      "Sampled WSE qualification and VFD mode review interval";
    PrimaryEconomizerControl economizer(setCHW=TSet,setFW=TFWSet,
      dryApproach=dryApproach,margin=approachReserve,useWSE=useWSE)
      annotation(Placement(transformation(extent={{-112,133},{-76,169}})));
    Modelica.Blocks.Sources.RealExpression trimSignal(y=economizer.trimLoad)
      annotation(Placement(transformation(extent={{-112,112},{-92,132}})));
    output Boolean wseEnabled=economizer.enabled, fullRequest=economizer.fullRequest;
    output Boolean cwRecovery=economizer.recovery>0;
    output Real trimLoad(unit="W")=economizer.trimLoad;
    Boolean wseQualified(start=false,fixed=true), fullQualified(start=false,fixed=true);
    output Boolean wseActive=wseEnabled and wseQualified;
    output Boolean fullFC=wseActive and counts[1]==0 and fullQualified;
    WSEStage stage(flowPerUnit=flowPerUnit,period=reviewPeriod, firstRequest=firstRequest,QNom=QNom,TSet=TSet) annotation(Placement(transformation(extent={{-65,58},{-25,94}})));
    BLRotation rotation annotation(Placement(transformation(extent={{-61,14},{-29,46}})));
    parameter Boolean eventDispatch=false;
    BLDispatch dispatch(eventDispatch=eventDispatch) annotation(Placement(transformation(extent={{20,58},{60,94}})));
    Modelica.Blocks.Sources.BooleanExpression tripSignal[5](y=pumpRequest[6:10]) annotation(Placement(transformation(extent={{-10,20},{10,40}})));
    BLPrimary primary(enablePAHF=enablePAHF) annotation(Placement(transformation(extent={{20,-11},{60,21}})));
    BLSecondary secondary annotation(Placement(transformation(extent={{20,-54},{60,-22}})));
    BLCondenser condenser(enablePAHF=enablePAHF) annotation(Placement(transformation(extent={{20,-96},{60,-64}})));
    BLTowerReset towerReset(approach=towerApproach,Tmin=273.15) annotation(Placement(transformation(extent={{-80,-160},{-50,-130}})));
    BLTowerPI towerPI annotation(Placement(transformation(extent={{-30,-160},{0,-130}})));
    BLTowerStage towerStage annotation(Placement(transformation(extent={{20,-161},{60,-129}})));
    parameter Boolean haveFW=false "Enable facility controls for the HX plant" annotation(Evaluate=true);
    parameter Modelica.Units.SI.Temperature TFWSet=303.15 annotation(Dialog(enable=haveFW));
    parameter Modelica.Units.SI.TemperatureDifference dTFW(min=1)=22*5/9 annotation(Dialog(enable=haveFW));
    parameter Modelica.Units.SI.SpecificHeatCapacity cpFW(min=Modelica.Constants.small)=4184 annotation(Dialog(enable=haveFW));
    Modelica.Blocks.Interfaces.RealInput fwFeedback[3] if haveFW "Facility supply (K), secondary bank (W), facility pump (W)"
      annotation(Placement(transformation(extent={{-160,-330},{-140,-310}}),iconTransformation(extent={{-120,-100},{-100,-80}})));
    Modelica.Blocks.Interfaces.RealOutput yValve(unit="1") if haveFW "CHW valve command"
      annotation(Placement(transformation(extent={{100,-230},{120,-210}}),iconTransformation(extent={{-10,-10},{10,10}},rotation=-90,origin={65,-135})));
    Modelica.Blocks.Interfaces.RealOutput mSet(unit="kg/s") if haveFW "Facility flow command"
      annotation(Placement(transformation(extent={{100,-282},{120,-262}}),iconTransformation(extent={{-10,-10},{10,10}},rotation=-90,origin={10,-135})));
    Modelica.Blocks.Interfaces.RealOutput PSecFW(unit="W") "Pump subtotal for HX metering, unused without HX"
      annotation(Placement(transformation(extent={{100,-336},{120,-316}}),iconTransformation(extent={{-10,-10},{10,10}},rotation=-90,origin={-60,-135})));
    BLFacilityControl fwControl(TFWSet=TFWSet,dTFW=dTFW,cpFW=cpFW) if haveFW
      annotation(Placement(transformation(extent={{-20,-279.333333},{20,-212.666667}})));
    Modelica.Blocks.Math.Add sumSecFW if haveFW
      annotation(Placement(transformation(extent={{-10,-336},{10,-316}})));
  equation
    connect(feedback[1],fwControl.PIT) annotation(Line(points={{-148,72.5},{-78,
            72.5},{-78,4},{10,4},{10,-40},{4,-40},{4,-180},{-34,-180},{-34,-272},
            {-23.3333,-272}},                                                                                             color={0,0,127},
        pattern=LinePattern.Dash));
    connect(fwFeedback[1],fwControl.TSupply) annotation(Line(points={{-150,-323.333},
            {-142,-323.333},{-142,-320},{-140,-320},{-140,-292},{0,-292},{0,-282.667}},                                       color={0,0,127},
        pattern=LinePattern.Dash));
    connect(fwFeedback[2],sumSecFW.u1) annotation(Line(points={{-150,-320},{-12,
            -320}},                                                                                          color={0,0,127},
        pattern=LinePattern.Dash));
    connect(fwFeedback[3],sumSecFW.u2) annotation(Line(points={{-150,-316.667},
            {-146,-316.667},{-146,-320},{-140,-320},{-140,-332},{-12,-332}},                                 color={0,0,127},
        pattern=LinePattern.Dash));
    connect(fwControl.yValve,yValve) annotation(Line(points={{23.3333,-220},{110,-220}},color={0,0,127},
        pattern=LinePattern.Dash));
    connect(fwControl.mSet,mSet) annotation(Line(points={{23.3333,-272},{110,-272}},color={0,0,127},
        pattern=LinePattern.Dash));
    connect(sumSecFW.y,PSecFW) annotation(Line(points={{11,-326},{110,-326}},color={0,0,127},
        pattern=LinePattern.Dash));
    if not haveFW then
      PSecFW=0;
    end if;

    // The economizer is now colocated with the chiller staging logic.
    connect(wseFeedback,economizer.u) annotation(Line(points={{-148,151},{-113.8,151}},
      color={0,0,127}));
    connect(trimSignal.y,stage.load) annotation(Line(points={{-91,122},{-82,122},{-82,90.4},{-67,90.4}},
      color={0,0,127},pattern=LinePattern.Dash));
    stage.secFlow=feedback[8];
    stage.commonFlow=feedback[9];
    // Qualify WSE operation on a clock: avoid instant threshold-to-VFD feedback.
    // The independent low-inlet protection at plant level remains continuous.
    when {initial(),sample(0,modeReviewPeriod)} then
      wseQualified=wseEnabled and wseFeedback[8]>5 and wseFeedback[9]>5
        and wseFeedback[7]>0.01*max(wseFeedback[1],1000);
      fullQualified=wseQualified and counts[1]==0
        and wseFeedback[7]>=0.95*wseFeedback[1]
        and wseFeedback[6]<=TFWSet+0.5 and wseFeedback[5]<=TSet+0.5;
    end when;
    connect(feedback[7],stage.availableRatio) annotation(Line(points={{-148,78.5},
            {-146,78.5},{-146,78},{-106,78},{-106,79.6},{-67,79.6}},                                            color={0,0,127},
        pattern=LinePattern.Dash));
    connect(feedback[2],stage.TSup) annotation(Line(points={{-148,73.5},{-136,
            73.5},{-136,74},{-82,74},{-82,78},{-68,78},{-68,83.2},{-67,83.2}},                    color={0,0,127},
        pattern=LinePattern.Dash));
    connect(feedback[3],stage.QActual) annotation(Line(points={{-148,74.5},{-136,
            74.5},{-136,72},{-78,72},{-78,76},{-67,76}},                                             color={0,0,127},
        pattern=LinePattern.Dash));
    connect(counts[1],stage.nRun) annotation(Line(points={{-150,-43.3333},{-88,
            -43.3333},{-88,68.8},{-67,68.8}},                                                   color={255,127,0},
        pattern=LinePattern.Dash));
    connect(stage.target,dispatch.target) annotation(Line(points={{-23,76},{5,76},{5,90},{18,90}},color={255,127,0},
        pattern=LinePattern.Dash));
    connect(rotation.lead,dispatch.lead) annotation(Line(points={{-27,30},{-15,30},{-15,83},{18,83}},color={255,127,0},
        pattern=LinePattern.Dash));
    connect(tripSignal.y,stage.failed) annotation(Line(points={{11,30},{12,30},{12,100},{-45,100},{-45,94}},color={255,0,255},
        pattern=LinePattern.Dash));
    connect(tripSignal.y,dispatch.trip) annotation(Line(points={{11,30},{12,30},{12,76},{18,76}},color={255,0,255},
        pattern=LinePattern.Dash));
    connect(dispatch.nRequested,stage.nRequested) annotation(Line(points={{62,69},{75,69},{75,108},{-74,108},{-74,62},{-67,62}},color={255,127,0},
        pattern=LinePattern.Dash));
    connect(dispatch.request,request) annotation(Line(points={{62,81.4},{110,81}},
                                                                                color={255,0,255},
        pattern=LinePattern.Dash));
    connect(counts[2],primary.n) annotation(Line(points={{-150,-40},{0,-40},{0,
            5},{18,5}},                                                                       color={255,127,0},
        pattern=LinePattern.Dash));
    connect(counts[3],condenser.n) annotation(Line(points={{-150,-36.6667},{-92,
            -36.6667},{-92,-80},{18,-80}},                                                          color={255,127,0},
        pattern=LinePattern.Dash));
    connect(feedback[1],secondary.load) annotation(Line(points={{-148,72.5},{-78,
            72.5},{-78,4},{10,4},{10,-28.4},{18,-28.4}},                                                 color={0,0,127},
        pattern=LinePattern.Dash));
    connect(feedback[4],secondary.dp) annotation(Line(points={{-148,75.5},{-132,
            75.5},{-132,-42},{10,-42},{10,-44.4},{18,-44.4}},                                          color={0,0,127},
        pattern=LinePattern.Dash));
    connect(primary.y,priSpeed) annotation(Line(points={{62,10.6},{86,10.6},{86,
            10},{110,10}},                                                                color={0,0,127},
        pattern=LinePattern.Dash));
    connect(primary.yPAHF,priAux) annotation(Line(points={{62,-3.8},{110,-3.8},
            {110,-3}},                                                                      color={0,0,127},
        pattern=LinePattern.Dash));
    connect(secondary.y,secSpeed) annotation(Line(points={{62,-38},{110,-38}},                color={0,0,127},
        pattern=LinePattern.Dash));
    connect(secondary.valve,secValve) annotation(Line(points={{62,-47.6},{110,
            -47.6},{110,-47}},                                                                      color={0,0,127},
        pattern=LinePattern.Dash));
    connect(condenser.y,conSpeed) annotation(Line(points={{62,-74.4},{86,-74.4},
            {86,-74},{110,-74}},                                                                color={0,0,127},
        pattern=LinePattern.Dash));
    connect(condenser.yPAHF,conAux) annotation(Line(points={{62,-88.8},{94,-88.8},
            {94,-90},{110,-90},{110,-89}},                                                        color={0,0,127},
        pattern=LinePattern.Dash));
    connect(feedback[5],towerReset.WB) annotation(Line(points={{-148,76.5},{-86,
            76.5},{-86,-145},{-81.5,-145}},                                                                  color={0,0,127},
        pattern=LinePattern.Dash));
    connect(towerReset.TSet,towerPI.TSet) annotation(Line(points={{-48,-145},{-37,-145},{-37,-136},{-31,-136}},color={0,0,127},
        pattern=LinePattern.Dash));
    connect(feedback[6],towerPI.TCW) annotation(Line(points={{-148,77.5},{-90,
            77.5},{-90,-48},{-40,-48},{-40,-145},{-31.5,-145}},                                                                  color={0,0,127},
        pattern=LinePattern.Dash));
    connect(counts[3],towerPI.n) annotation(Line(points={{-150,-36.6667},{-96,
            -36.6667},{-96,-80},{-36,-80},{-36,-154},{-31.5,-154}},                                                          color={255,127,0},
        pattern=LinePattern.Dash));
    connect(pumpRequest[1:5],towerStage.request) annotation(Line(points={{-150,
            -100.5},{10,-100.5},{10,-138.6},{18,-138.6}},                                                                            color={255,0,255},
        pattern=LinePattern.Dash));
    connect(towerPI.y,towerStage.fan) annotation(Line(points={{2,-145},{8,-145},
            {8,-151.4},{18,-151.4}},                                                                color={0,0,127},
        pattern=LinePattern.Dash));
    connect(towerStage.valve,towerValve) annotation(Line(points={{62,-138.6},{
            85,-138.6},{85,-138},{108,-138}},                                                            color={0,0,127},
        pattern=LinePattern.Dash));
    connect(towerStage.y,towerSpeed) annotation(Line(points={{62,-151.4},{110,
            -151.4},{110,-151}},                                                                       color={0,0,127},
        pattern=LinePattern.Dash));
    connect(conAux, conAux)
      annotation (Line(points={{110,-89},{110,-89}}, color={0,0,127}));
    annotation(Icon(coordinateSystem(preserveAspectRatio=false,extent={{-100,-125},{100,100}}),graphics={Rectangle(extent={{-100,100},{100,-125}},lineColor={0,0,127},fillColor={235,244,250},fillPattern=FillPattern.Solid),Text(extent={{-96,13},
                {92,-37}},
            textString="Plant + FC",
            textColor={0,0,0}),
          Text(
            extent={{-155,148},{145,108}},
            textColor={0,0,255},
            textString="%name")}),                                                                                                                                                                                                        Diagram(coordinateSystem(preserveAspectRatio=false,extent={{-160,-354},{140,186}})));
  end WSEPlantSupervisor;

  block PrimaryEconomizerControl
    parameter Real setCHW=279.8166667, setFW=303.15, dryApproach=5, margin=2;
    parameter Boolean useWSE=true;
    Modelica.Blocks.Interfaces.RealInput u[12] "IT W, DB, CW, primary return, CHWS, FWS, WSE W, WSE CHW and CW flow, low inlet seconds, evaporator W, compressor W"
      annotation(Placement(transformation(extent={{-120,-10},{-100,10}})));
    output Boolean enabled(start=false,fixed=true),fullRequest(start=false,fixed=true);
    output Integer idleProof(start=0,fixed=true);
    Boolean unloaded(start=false,fixed=true), canCoast(start=false,fixed=true);
    output Integer recovery(start=0,fixed=true) "Minutes of warm mechanical fallback";
    output Integer good(start=0,fixed=true),trial(start=0,fixed=true);
    discrete output Real trimLoad(start=0,fixed=true);
    Boolean cold(start=false,fixed=true), proof(start=false,fixed=true);
  algorithm
    when {initial(),sample(0,60)} then
      // These predicates are only consumed by the minute-level supervisor.
      // Evaluate them here instead of generating independent threshold events.
      unloaded:=u[11]<0.02*max(1000,u[1]) and u[12]<20000;
      cold:=u[2]+dryApproach+margin<=setCHW;
      proof:=u[8]>20 and u[9]>20 and u[7]>=0.95*u[1]
        and u[5]<=setCHW+0.5 and u[6]<=setFW+0.5;
      canCoast:=proof and unloaded and u[3]<setCHW;
      // A verified takeover stops all compressors, so no warm mechanical reset is needed.
      idleProof:=if pre(enabled) and canCoast then min(2,pre(idleProof)+1) else 0;
      recovery:=if u[10]>=90 and idleProof<2 then 10 else max(0,pre(recovery)-1);
      enabled:=recovery==0 and useWSE and u[1]>1000 and (if initial() then cold else
        (u[4]-u[3]>(if pre(enabled) then 0.6 else 2) or
        (u[2]+dryApproach<setCHW+3 and u[3]>setCHW+3)));
      good:=if enabled and proof then min(3,pre(good)+1) else 0;
      trial:=if initial() and enabled then 5 else if not enabled or not pre(fullRequest)
        then 0 else max(0,pre(trial)-1);
      fullRequest:=enabled and ((trial>0 and (trial>=4 or (u[8]>20 and u[9]>20 and
        u[6]<setFW+2 and u[5]<setCHW+3))) or idleProof>=2 or good>=3 or (pre(fullRequest) and
        u[8]>20 and u[9]>20 and u[7]>0.9*u[1] and u[5]<setCHW+1 and u[6]<setFW+0.75));
      trimLoad:=if fullRequest or u[1]<=1000 then 0 else if not enabled then u[1]
        else max(0.25e6,u[1]-max(0,u[7]));
    end when;
    annotation(Icon(graphics={Rectangle(extent={{-100,94},{100,-94}},lineColor={0,96,112},fillColor={228,248,244},fillPattern=FillPattern.Solid),
      Text(extent={{-94,65},{94,4}},textString="CHW WSE"),Text(extent={{-98,0},{98,-64}},textString="FC / PMC / FMC")}));
  end PrimaryEconomizerControl;

  block HybridDispatch "Stage paired wet and dry condenser branches"
    parameter Integer n(min=1)=5;
    parameter Real startWet(unit="K")=304.15,stageStep(unit="K")=1.5,hysteresisK(unit="K")=1.25,dryApproach(unit="K")=5;
    Modelica.Blocks.Interfaces.RealInput u[2*n+3] annotation(Placement(transformation(extent={{-120,-10},{-100,10}})));
    Modelica.Blocks.Interfaces.RealOutput dryCmd[2*n+3] annotation(Placement(transformation(extent={{100,40},{120,60}})));
    Modelica.Blocks.Interfaces.RealOutput wetCmd[2*n+3] annotation(Placement(transformation(extent={{100,-60},{120,-40}})));
    Modelica.Blocks.Sources.RealExpression risk[n](each y=max(u[2*n+2]+dryApproach,u[2*n+3]))
      annotation(Placement(transformation(extent={{-88,48},{-68,68}})));
    Modelica.Blocks.Logical.Hysteresis wetStage[n](
        uHigh={startWet+(i-1)*stageStep for i in 1:n},
        uLow={startWet+(i-1)*stageStep-hysteresisK for i in 1:n})
      annotation(Placement(transformation(extent={{-45,48},{-25,68}})));
    Integer slots=sum({if wetStage[i].y then 1 else 0 for i in 1:n});
    Integer activeRank[n];
    Boolean toWet[n];
    Modelica.Blocks.Sources.RealExpression drySignals[2*n+3](y=cat(1,
        {if toWet[i] then 0 else u[i] for i in 1:n},
        {if toWet[i] then 0 else u[n+i] for i in 1:n},u[2*n+1:2*n+3]))
      annotation(Placement(transformation(extent={{37,40},{57,60}})));
    Modelica.Blocks.Sources.RealExpression wetSignals[2*n+3](y=cat(1,
        {if toWet[i] then u[i] else 0 for i in 1:n},
        {if toWet[i] then u[n+i] else 0 for i in 1:n},u[2*n+1:2*n+3]))
      annotation(Placement(transformation(extent={{37,-60},{57,-40}})));
  equation
    for i in 1:n loop
      activeRank[i]=sum({if u[n+j]>0.5 then 1 else 0 for j in 1:i});
      toWet[i]=u[n+i]>0.5 and activeRank[i]<=slots;
    end for;
    connect(risk.y,wetStage.u) annotation(Line(points={{-67,58},{-47,58}},color={0,0,127}));
    connect(drySignals.y,dryCmd) annotation(Line(points={{58,50},{110,50}},color={0,0,127}));
    connect(wetSignals.y,wetCmd) annotation(Line(points={{58,-50},{110,-50}},color={0,0,127}));
    annotation(Icon(coordinateSystem(extent={{-100,-100},{100,100}}),graphics={
      Rectangle(extent={{-100,100},{100,-100}},lineColor={0,85,108},fillColor={226,241,248},fillPattern=FillPattern.Solid),
      Text(extent={{-91,62},{91,14}},textString="DRY",textColor={18,86,129}),
      Text(extent={{-91,-14},{91,-62}},textString="WET",textColor={0,119,104})}),
      Diagram(coordinateSystem(extent={{-120,-100},{120,100}})),
      Documentation(info="<html><p>Stage on the larger of actual supply and outdoor dry bulb plus nominal dry approach. Each requested cell has one active route. Wet allocation uses the rank among commanded cells, including pump run-on. Fan speed remains under the original CW PI. Isolation valves have 15 s travel, so the two flow paths can overlap briefly.</p></html>"));
  end HybridDispatch;
end Control;
