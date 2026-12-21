within PSUDC;
package Control "Supervisory control (event driven, no fast sampling)"
  extends Modelica.Icons.Package;

  block StageEvent
    "Event-driven chiller staging: workbook baseline sequence (80 %/10 min up, +2 degF/5 min up, 65 %/30 min down, standby on trip)"
    import SI=Modelica.Units.SI;
    parameter Real QNom=1175*3516.85284 "Rated capacity per chiller [W]";
    parameter SI.Temperature TSet=279.8166667 "CHW supply setpoint";
    parameter Integer firstRequest(min=1,max=4)=1 "First start only";
    parameter Boolean useFloors=true "Thermal and hydraulic floors (WSE plants)";
    parameter Real flowPerUnit(min=10)=148 "Evaporator flow per chiller [kg/s]";
    parameter SI.Time tUp=600, tHot=300, tDown=1800;
    parameter SI.Time tPull=1800 "After a start from zero, CHW pull-down from the free-cooling level is not a capacity shortage";
    parameter Real reserveReleasePLR(min=0,max=1)=0.95;
    Modelica.Blocks.Interfaces.BooleanInput failed[5]
      annotation(Placement(transformation(extent={{-20,-20},{20,20}},rotation=-90,origin={0,120})));
    Modelica.Blocks.Interfaces.RealInput load
      annotation(Placement(transformation(extent={{-140,60},{-100,100}})));
    Modelica.Blocks.Interfaces.RealInput TSup
      annotation(Placement(transformation(extent={{-140,40},{-100,80}})));
    Modelica.Blocks.Interfaces.RealInput availableRatio
      annotation(Placement(transformation(extent={{-140,20},{-100,60}})));
    Modelica.Blocks.Interfaces.RealInput QActual
      annotation(Placement(transformation(extent={{-140,0},{-100,40}})));
    Modelica.Blocks.Interfaces.RealInput secFlow
      annotation(Placement(transformation(extent={{-140,-20},{-100,20}})));
    Modelica.Blocks.Interfaces.RealInput commonFlow
      annotation(Placement(transformation(extent={{-140,-40},{-100,0}})));
    Modelica.Blocks.Interfaces.IntegerInput nRun
      annotation(Placement(transformation(extent={{-140,-70},{-100,-30}})));
    Modelica.Blocks.Interfaces.IntegerInput nRequested
      annotation(Placement(transformation(extent={{-140,-100},{-100,-60}})));
    Modelica.Blocks.Interfaces.IntegerOutput target(start=0,fixed=true)
      annotation(Placement(transformation(extent={{100,-10},{120,10}})));
    output Integer thermalFloor, hydraulicFloor, floorTarget;
  protected
    Boolean allHealthy=not (failed[1] or failed[2] or failed[3] or failed[4] or failed[5]);
    Boolean synced=pre(nRun)==pre(nRequested) and pre(nRequested)==pre(target);
    Boolean highLoad=synced and pre(nRun)>0 and QActual>0.8*pre(nRun)*QNom*availableRatio;
    discrete SI.Time tStart(start=-1e9,fixed=true);
    Boolean highTemp=synced and pre(nRun)>0 and TSup>TSet+2*5/9 and time>=tStart+tPull;
    Boolean lowLoad=synced and pre(nRun)>1 and load<(if pre(target)==5 then reserveReleasePLR else 0.65)*(pre(nRun)-1)*QNom*availableRatio
      and abs(TSup-TSet)<0.3;
    discrete SI.Time tHighOn(start=0,fixed=true), tHotOn(start=0,fixed=true), tLowOn(start=0,fixed=true);
    discrete Boolean firstPending(start=true,fixed=true);
    Boolean upReady=highLoad and time>=tHighOn+tUp;
    Boolean hotReady=highTemp and time>=tHotOn+tHot;
    Boolean downReady=lowLoad and time>=tLowOn+tDown;
    Boolean goOff=load<1000 and pre(target)>0;
    Boolean goStart=load>=1000 and pre(target)==0;
    Boolean drop5=pre(target)==5 and not allHealthy;
    Boolean add5=pre(target)==4 and allHealthy and hotReady and pre(nRun)==4;
    Boolean up=pre(target)>=1 and pre(target)<4 and (upReady or hotReady);
    Boolean down=pre(target)>1 and downReady and (not useFloors or
      (pre(target)>floorTarget and commonFlow>=-5 and QActual<0.85*(pre(target)-1)*QNom*availableRatio));
    Boolean raise=useFloors and pre(target)>0 and pre(target)<floorTarget;
  equation
    thermalFloor=if not useFloors or load<1000 then 0
      else min(4,max(1,integer(ceil(load/(0.95*QNom*max(0.5,availableRatio))))));
    hydraulicFloor=if not useFloors or load<1000 then 0
      else max(min(4,max(1,integer(ceil(1.05*max(0,secFlow)/flowPerUnit)))),
        if pre(nRun)>0 and commonFlow< -10 then min(4,pre(nRun)+1) else 0);
    floorTarget=max(thermalFloor,hydraulicFloor);
    when pre(nRun)>0 then
      tStart=time;
    end when;
    when {initial(),highLoad} then
      tHighOn=time;
    end when;
    when {initial(),highTemp} then
      tHotOn=time;
    end when;
    when {initial(),lowLoad} then
      tLowOn=time;
    end when;
    when {initial(),goOff,goStart,drop5,add5,up,down,raise} then
      target=if load<1000 then 0 else max(floorTarget,min(5,
        if pre(target)==0 then (if useFloors then
            min(if pre(firstPending) then firstRequest else 4,max(1,thermalFloor))
          else (if pre(firstPending) then firstRequest else 1))
        elseif drop5 then 4
        elseif add5 then 5
        elseif up then pre(target)+1
        elseif down then max(1,pre(target)-1)
        else pre(target)));
      firstPending=if pre(target)==0 and load>=1000 then false else pre(firstPending);
    end when;
    annotation(Icon(graphics={Rectangle(extent={{-100,100},{100,-100}},lineColor={0,0,127},
      fillColor={235,244,250},fillPattern=FillPattern.Solid),Text(extent={{-96,40},{96,-40}},textString="Staging")}));
  end StageEvent;

  block BLDispatch "Lead/lag duty dispatch, CH5 standby only"
    Modelica.Blocks.Interfaces.IntegerInput target
      annotation(Placement(transformation(extent={{-140,40},{-100,80}})));
    Modelica.Blocks.Interfaces.IntegerInput lead
      annotation(Placement(transformation(extent={{-140,0},{-100,40}})));
    Modelica.Blocks.Interfaces.BooleanInput trip[5]
      annotation(Placement(transformation(extent={{-140,-60},{-100,-20}})));
    Modelica.Blocks.Interfaces.BooleanOutput request[5]
      annotation(Placement(transformation(extent={{100,30},{120,50}})));
    Modelica.Blocks.Interfaces.IntegerOutput nRequested
      annotation(Placement(transformation(extent={{100,-50},{120,-30}})));
    parameter Boolean eventDispatch=true "true: review daily plus on every change";
    Integer preferred, dutyAvailable;
    discrete Boolean cover[4](each start=false,each fixed=true);
    discrete Boolean needSpare(start=false,fixed=true);
    discrete Integer dutyGoal(start=0,fixed=true);
    discrete Integer sequenceNo(start=0,fixed=true);
    discrete Integer previousLead(start=0,fixed=true);
    discrete Integer rank[5](each start=0,each fixed=true);
    discrete Integer selected(start=0,fixed=true);
    discrete Integer handled(start=0,fixed=true) "Target of the last review (catches changes inside one event iteration)";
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
          change(trip[3]),change(trip[4]),change(trip[5]),target<>pre(handled)} then
      handled:=target;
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
    annotation(Icon(graphics={Rectangle(extent={{-100,100},{100,-100}},lineColor={0,0,127},
      fillColor={235,244,250},fillPattern=FillPattern.Solid),Text(extent={{-96,40},{96,-40}},textString="Lead/lag")}));
  end BLDispatch;

  block EconomizerControl
    "WSE enable, full free-cooling trial/proof and warm-CW recovery, reviewed every dt"
    import SI=Modelica.Units.SI;
    parameter SI.Temperature setCHW=279.8166667 "CHW supply limit in 100 % free cooling", setFW=303.15;
    parameter SI.Temperature setMech=setCHW "Chiller CHW setpoint (below setCHW when CHW reset is used)";
    final parameter Real shareMin=if setCHW>setMech+0.5 then 0.75 else 0.90
      "WSE share of IT load needed to try 100 % free cooling while chillers still trim";
    final parameter Boolean reset=setCHW>setMech+0.5
      "CHW reset active: chillers hold setMech, so the WSE share is not a valid test; use the forecast instead";
    parameter Real forecastMarginK(unit="K",min=0)=1 "Extra reserve on the WSE-only forecast (reset case)";
    parameter SI.Temperature TCWFull=setCHW-2 "CW supply needed for 100 % free cooling (direct return test)";
    parameter Real airApproach(unit="K")=5 "Rejection approach to u[2] air temperature";
    parameter Real margin(unit="K")=2;
    parameter Real resetMargin(unit="K")=margin;
    parameter Boolean useWSE=true;
    parameter SI.Time dt(min=60)=300 "Review interval (was 60 s)";
    parameter Real fcBandK(unit="K",min=0.5,max=2)=1.5;
    parameter Real lowLimitC=18.3333333, releaseC=21, inletMarginC=21;
    parameter Real effectiveness(min=0,max=1)=0.83;
    parameter SI.Time warmTime=180, healthyTime=1800, qualifyTime=300, proveTime=120,
      stopTimeout=180, retryTime=1800, recoveryStep=600;
    final parameter Integer nWarm=max(1,integer(ceil(warmTime/dt)));
    final parameter Integer nHealthy=max(1,integer(ceil(healthyTime/dt)));
    final parameter Integer nQual=max(1,integer(ceil(qualifyTime/dt)));
    final parameter Integer nProve=max(1,integer(ceil(proveTime/dt)));
    final parameter Integer nStop=max(2,integer(ceil(stopTimeout/dt)));
    Modelica.Blocks.Interfaces.RealInput u[12] "IT W, air T, CWS, primary return, CHWS, FWS, WSE W, WSE CHW and CW flow, low inlet s, evaporator W, compressor W"
      annotation(Placement(transformation(extent={{-140,40},{-100,80}})));
    Modelica.Blocks.Interfaces.RealInput deliveredW(unit="W")
      annotation(Placement(transformation(extent={{-140,0},{-100,40}})));
    Modelica.Blocks.Interfaces.RealInput afterWSE(unit="K")
      annotation(Placement(transformation(extent={{-140,-40},{-100,0}})));
    Modelica.Blocks.Interfaces.RealInput inletC
      annotation(Placement(transformation(extent={{-140,-80},{-100,-40}})));
    Modelica.Blocks.Interfaces.IntegerInput runningCount
      annotation(Placement(transformation(extent={{-20,-20},{20,20}},rotation=90,origin={0,-120})));
    discrete output Boolean enabled(start=false,fixed=true), fullRequest(start=false,fixed=true),
      confirmed(start=false,fixed=true), ready(start=false,fixed=true), recovering(start=false,fixed=true);
    discrete output Real trimLoad(start=0,fixed=true), forecastC(start=0,fixed=true);
    discrete output Real recoveryLeft(start=0,fixed=true,unit="s"), holdoffLeft(start=0,fixed=true,unit="s");
    discrete output Integer warmCount(start=0,fixed=true), healthyCount(start=0,fixed=true),
      trips(start=0,fixed=true), recoveryEntries(start=0,fixed=true), candidate(start=0,fixed=true),
      stopWait(start=0,fixed=true), proving(start=0,fixed=true), attempts(start=0,fixed=true);
    discrete output Integer lastFailure(start=0,fixed=true)
      "0 none, 1 flow, 2 CHWS, 3 FWS, 4 inlet low, 5 disabled, 6 capacity, 7 stop timeout, 8 other, 9 recovery, 10 WSE outlet, 11 delivery";
  protected
    discrete Boolean unloaded(start=false,fixed=true), cold(start=false,fixed=true),
      proof(start=false,fixed=true), safe(start=false,fixed=true),
      coldFC(start=false,fixed=true), direct(start=false,fixed=true);
  algorithm
    when {initial(),sample(0,dt)} then
      unloaded:=u[11]<0.02*max(1000,u[1]) and u[12]<20000;
      cold:=u[2]+airApproach+margin<=setCHW;
      coldFC:=u[2]+airApproach+forecastMarginK<=TCWFull;
      proof:=u[8]>20 and u[9]>20 and u[7]>=0.95*u[1] and deliveredW>=0.98*u[1]
        and u[5]<=setCHW+fcBandK and afterWSE<=setCHW+fcBandK and u[6]<=setFW+0.5;
      warmCount:=if initial() or pre(recoveryLeft)<=0 or pre(runningCount)==0 or inletC<releaseC or u[10]>0
        then 0 else min(nWarm,pre(warmCount)+1);
      healthyCount:=if pre(recoveryLeft)>0 or u[10]>0 then 0 else min(nHealthy,pre(healthyCount)+1);
      trips:=if healthyCount>=nHealthy or u[1]<=1000 then 0 else pre(trips);
      recoveryEntries:=pre(recoveryEntries);
      if not useWSE or u[1]<=1000 then
        recoveryLeft:=0;
      elseif u[10]>=90 and pre(runningCount)>0 then
        if pre(recoveryLeft)<=0 then
          trips:=min(3,pre(trips)+1);
          recoveryEntries:=pre(recoveryEntries)+1;
        end if;
        recoveryLeft:=max(pre(recoveryLeft),recoveryStep*max(1,trips));
      elseif pre(recoveryLeft)>0 then
        recoveryLeft:=if warmCount>=nWarm then max(0,pre(recoveryLeft)-dt) else max(dt,pre(recoveryLeft)-dt);
      else
        recoveryLeft:=0;
      end if;
      recovering:=recoveryLeft>0;
      // Reset case, chillers on at setMech: the CHW return can be colder than the CW, so the WSE
      // may only stay on with chillers when it really cools (u[4]>u[3]). A direct return to free
      // cooling is tried from the air forecast once the holdoff has expired.
      direct:=reset and coldFC and useWSE and u[1]>1000 and not recovering and not initial()
        and pre(runningCount)>0 and pre(holdoffLeft)<=dt and u[6]<=setFW+0.2;
      enabled:=not recovering and useWSE and u[1]>1000 and (if initial() then cold else
        (u[4]-u[3]>(if pre(enabled) then 0.6 else 2) or
        (u[2]+airApproach<setCHW+3 and u[3]>setCHW+3 and pre(runningCount)==0) or
        (reset and cold and (pre(runningCount)==0 or pre(fullRequest))) or direct));
      forecastC:=afterWSE-273.15+max(0,u[1]-u[7])*max(0,
        1/max(1000,min(effectiveness*4180*max(0,min(u[8],u[9])),
        max(0,u[7])/max(0.1,u[4]-u[3])))-1/(4180*max(1,u[8])));
      safe:=enabled and u[8]>20 and u[9]>20 and deliveredW>=0.98*u[1]
        and u[5]<=setCHW+fcBandK and afterWSE<=setCHW+fcBandK and u[6]<=setFW+0.5
        and (pre(runningCount)==0 or (inletC>=lowLimitC and u[10]<=0));
      ready:=safe and pre(runningCount)>0 and inletC>=inletMarginC
        and forecastC<=setCHW-273.15+fcBandK-0.25 and u[3]<setCHW
        and u[5]<=setCHW+0.3 and u[6]<=setFW+0.2
        and ((u[7]>=shareMin*u[1] and u[11]>=0 and u[11]<=(1-shareMin)*u[1])
          or (reset and cold and u[8]>20 and u[9]>20 and forecastC<=setCHW-273.15-forecastMarginK))
        or (direct and u[5]<=setCHW+0.3);
      attempts:=pre(attempts);
      lastFailure:=pre(lastFailure);
      holdoffLeft:=max(0,pre(holdoffLeft)-dt);
      candidate:=0;
      stopWait:=0;
      proving:=0;
      fullRequest:=false;
      confirmed:=false;
      if pre(fullRequest) then
        if safe and (u[7]>=(if pre(runningCount)>0 then shareMin else 0.90)*u[1]
            or (reset and pre(runningCount)>0 and (forecastC<=setCHW-273.15+fcBandK or coldFC))) then
          if pre(runningCount)>0 then
            stopWait:=pre(stopWait)+1;
            fullRequest:=not pre(confirmed) and stopWait<nStop;
          elseif unloaded and proof then
            proving:=min(nProve+1,pre(proving)+1);
            fullRequest:=true;
            confirmed:=proving>nProve;
            stopWait:=if confirmed then 0 else pre(stopWait);
          elseif not pre(confirmed) and pre(stopWait)<nStop then
            stopWait:=pre(stopWait)+1;
            fullRequest:=true;
          end if;
        end if;
        if not fullRequest then
          holdoffLeft:=retryTime;
          lastFailure:=if recovering then 9
            elseif pre(runningCount)>0 and (inletC<lowLimitC or u[10]>0) then 4
            elseif not enabled then 5 elseif u[8]<=20 or u[9]<=20 then 1
            elseif u[5]>setCHW+fcBandK then 2 elseif u[6]>setFW+0.5 then 3
            elseif afterWSE>setCHW+fcBandK then 10 elseif u[7]<0.95*u[1] then 6
            elseif deliveredW<0.98*u[1] then 11 elseif pre(runningCount)>0 then 7 else 8;
        end if;
      elseif ready and holdoffLeft<=0 and not initial() then
        candidate:=min(nQual+1,pre(candidate)+1);
        if candidate>nQual or direct then
          fullRequest:=true;
          attempts:=pre(attempts)+1;
          candidate:=0;
        end if;
      end if;
      trimLoad:=if fullRequest or u[1]<=1000 then 0 else if not enabled then u[1]
        else max(0.25e6,u[1]-max(0,u[7]));
    end when;
    annotation(Icon(graphics={Rectangle(extent={{-100,94},{100,-94}},lineColor={0,96,112},
      fillColor={228,248,244},fillPattern=FillPattern.Solid),Text(extent={{-94,40},{94,-40}},textString="WSE")}));
  end EconomizerControl;

  block PlantSupervisor
    "Staging, dispatch, WSE, pump commands, heat-rejection fan PI and facility-water control"
    import SI=Modelica.Units.SI;
    parameter Real QNom=1175*3516.85284;
    parameter SI.Temperature TSet=279.8166667 "Mechanical CHW supply setpoint";
    parameter SI.Temperature TFWSet=303.15;
    parameter SI.Temperature TWSE=TSet "CHW supply limit for 100 % free cooling (>= TSet with CHW reset)";
    parameter SI.Temperature TCWFC=TWSE-2 "CW supply needed for 100 % free cooling";
    parameter SI.TemperatureDifference dTFW(min=1)=22*5/9;
    parameter SI.SpecificHeatCapacity cpFW=4184;
    parameter SI.PressureDifference dpTerminal=90000 "Secondary remote DP setpoint";
    parameter Integer firstRequest(min=1,max=4)=1;
    parameter Real flowPerUnit(min=10)=148;
    parameter Boolean useWSE=true;
    parameter Boolean eventDispatch=true;
    parameter SI.Time dt(min=60)=300 "WSE and mode review interval";
    parameter Real airApproach(unit="K")=5, approachReserve(unit="K")=2, resetMargin(unit="K")=2;
    parameter Real effectiveness=0.83, cwFloor=277.15, inletMarginC=21.0;
    parameter Real fcBandK(unit="K",min=0.5,max=2)=1.5;
    parameter Real mSecUnit=1710*0.0000630901964*997, cpSec=4190, dTSec=12*5/9;
    Modelica.Blocks.Interfaces.RealInput feedback[9] "IT W, CHWS K, chiller Q W, secondary DP Pa, CW target K, CWS K, capacity factor, secondary flow, common-pipe flow"
      annotation(Placement(transformation(extent={{-240,100},{-200,140}}),iconTransformation(extent={{-120,70},{-100,90}})));
    Modelica.Blocks.Interfaces.RealInput wseFeedback[12]
      annotation(Placement(transformation(extent={{-240,60},{-200,100}}),iconTransformation(extent={{-120,30},{-100,50}})));
    Modelica.Blocks.Interfaces.IntegerInput counts[3] "Running chillers, primary and condenser pump equivalents"
      annotation(Placement(transformation(extent={{-240,20},{-200,60}}),iconTransformation(extent={{-120,-10},{-100,10}})));
    Modelica.Blocks.Interfaces.BooleanInput pumpRequest[10] "1..5 rejection requests, 6..10 chiller faults/outages"
      annotation(Placement(transformation(extent={{-240,-20},{-200,20}}),iconTransformation(extent={{-120,-50},{-100,-30}})));
    Modelica.Blocks.Interfaces.RealInput aux[4] "Delivered W, after-WSE K, chiller CW inlet degC, facility supply K"
      annotation(Placement(transformation(extent={{-240,-80},{-200,-40}}),iconTransformation(extent={{-120,-90},{-100,-70}})));
    Modelica.Blocks.Interfaces.BooleanOutput request[5]
      annotation(Placement(transformation(extent={{200,120},{220,140}}),iconTransformation(extent={{100,80},{120,100}})));
    Modelica.Blocks.Interfaces.RealOutput priSpeed[7]
      annotation(Placement(transformation(extent={{200,90},{220,110}}),iconTransformation(extent={{100,60},{120,80}})));
    Modelica.Blocks.Interfaces.RealOutput secSpeed[5]
      annotation(Placement(transformation(extent={{200,60},{220,80}}),iconTransformation(extent={{100,40},{120,60}})));
    Modelica.Blocks.Interfaces.RealOutput secValve[5]
      annotation(Placement(transformation(extent={{200,30},{220,50}}),iconTransformation(extent={{100,20},{120,40}})));
    Modelica.Blocks.Interfaces.RealOutput conSpeed[5]
      annotation(Placement(transformation(extent={{200,0},{220,20}}),iconTransformation(extent={{100,0},{120,20}})));
    Modelica.Blocks.Interfaces.RealOutput towerValve[5]
      annotation(Placement(transformation(extent={{200,-30},{220,-10}}),iconTransformation(extent={{100,-20},{120,0}})));
    Modelica.Blocks.Interfaces.RealOutput towerSpeed[5]
      annotation(Placement(transformation(extent={{200,-60},{220,-40}}),iconTransformation(extent={{100,-40},{120,-20}})));
    Modelica.Blocks.Interfaces.RealOutput yValve
      annotation(Placement(transformation(extent={{200,-100},{220,-80}}),iconTransformation(extent={{100,-70},{120,-50}})));
    Modelica.Blocks.Interfaces.RealOutput mSet
      annotation(Placement(transformation(extent={{200,-140},{220,-120}}),iconTransformation(extent={{100,-95},{120,-75}})));
    parameter SI.Time tauSensor=60 "Measurement filter; breaks algebraic loops between discrete decisions and hydraulics (outputs feed only event/sampled logic)";
    Modelica.Blocks.Continuous.FirstOrder fbFilter[9](each T=tauSensor,each initType=Modelica.Blocks.Types.Init.SteadyState) "Measurement filter"
      annotation(Placement(transformation(extent={{-180,110},{-160,130}})));
    Modelica.Blocks.Continuous.FirstOrder wseFilter[12](each T=tauSensor,each initType=Modelica.Blocks.Types.Init.SteadyState)
      annotation(Placement(transformation(extent={{-180,70},{-160,90}})));
    Modelica.Blocks.Continuous.FirstOrder auxFilter[3](each T=tauSensor,each initType=Modelica.Blocks.Types.Init.SteadyState)
      annotation(Placement(transformation(extent={{-180,-70},{-160,-50}})));
    EconomizerControl economizer(setCHW=TWSE,setMech=TSet,TCWFull=TCWFC,setFW=TFWSet,airApproach=airApproach,margin=approachReserve,
      resetMargin=resetMargin,useWSE=useWSE,dt=dt,fcBandK=fcBandK,effectiveness=effectiveness,inletMarginC=inletMarginC)
      annotation(Placement(transformation(extent={{-130,50},{-90,90}})));
    Modelica.Blocks.Sources.RealExpression loadSel(y=if useWSE then economizer.trimLoad else feedback[1]) "Chiller load to stage"
      annotation(Placement(transformation(extent={{-70,110},{-50,130}})));
    StageEvent stage(QNom=QNom,TSet=TSet,firstRequest=firstRequest,useFloors=useWSE,flowPerUnit=flowPerUnit)
      annotation(Placement(transformation(extent={{-20,40},{20,80}})));
    Modelica.Blocks.Sources.IntegerExpression leadExpr(y=1+mod(integer(floor(time/604800)),4)) "Weekly lead rotation"
      annotation(Placement(transformation(extent={{10,90},{30,110}})));
    BLDispatch dispatch(eventDispatch=eventDispatch)
      annotation(Placement(transformation(extent={{60,40},{100,80}})));
    Modelica.Blocks.Sources.Constant dpSet(k=dpTerminal) "Remote DP setpoint"
      annotation(Placement(transformation(extent={{-60,-20},{-40,0}})));
    Buildings.Controls.Continuous.LimPID secPI(controllerType=Modelica.Blocks.Types.SimpleController.PI,
      k=1.5e-6,Ti=30,reverseActing=true,yMin=0,yMax=1) "Secondary pump speed"
      annotation(Placement(transformation(extent={{-20,-20},{0,0}})));
    Buildings.Controls.Continuous.LimPID towerPI(controllerType=Modelica.Blocks.Types.SimpleController.PI,
      k=0.2,Ti=300,reverseActing=false,yMin=0,yMax=1) "Heat-rejection fan speed"
      annotation(Placement(transformation(extent={{-20,-60},{0,-40}})));
    Modelica.Blocks.Sources.Constant fwSet(k=TFWSet) "Facility supply setpoint"
      annotation(Placement(transformation(extent={{-60,-110},{-40,-90}})));
    Buildings.Controls.Continuous.LimPID fwPI(controllerType=Modelica.Blocks.Types.SimpleController.PI,
      k=0.009,Ti=55,reverseActing=false,yMin=0.01,yMax=1,initType=Modelica.Blocks.Types.Init.InitialOutput,y_start=0.25)
      "CHW valve at facility HX"
      annotation(Placement(transformation(extent={{-20,-110},{0,-90}})));
    Modelica.Blocks.Math.Gain mSetGain(k=1/(cpFW*dTFW)) "Facility flow = IT/(cp dT)"
      annotation(Placement(transformation(extent={{-20,-150},{0,-130}})));
    Modelica.Blocks.Sources.RealExpression priExpr[7](y={if i<=nPrimary then 1 else 0 for i in 1:7})
      annotation(Placement(transformation(extent={{140,90},{160,110}})));
    Modelica.Blocks.Sources.RealExpression secSpeedExpr[5](y={if i<=nSecondary then max(0.15,secPI.y) else 0 for i in 1:5})
      annotation(Placement(transformation(extent={{140,60},{160,80}})));
    Modelica.Blocks.Sources.RealExpression secValveExpr[5](y={if i<=nSecondary then 1 else 0 for i in 1:5})
      annotation(Placement(transformation(extent={{140,30},{160,50}})));
    Modelica.Blocks.Sources.RealExpression conExpr[5](y={if i<=nCondenser then 1 else 0 for i in 1:5})
      annotation(Placement(transformation(extent={{140,0},{160,20}})));
    Modelica.Blocks.Sources.RealExpression towerValveExpr[5](y={if pumpRequest[i] then 1 else 0 for i in 1:5})
      annotation(Placement(transformation(extent={{140,-30},{160,-10}})));
    Modelica.Blocks.Sources.RealExpression towerSpeedExpr[5](y={(if pumpRequest[i] then 1 else 0)*towerFan for i in 1:5})
      annotation(Placement(transformation(extent={{140,-60},{160,-40}})));
    output Integer nPrimary=if counts[2]==0 then 0 else min(7,counts[2]+1);
    output Integer nCondenser=if counts[3]==0 then 0 else min(5,integer(ceil(counts[3]/2.0)));
    output Real secFraction=min(1,max(0,feedback[1]/(5*mSecUnit*cpSec*dTSec)));
    output Integer nSecondary=if feedback[1]>1000 then min(5,max(1,integer(ceil(5*secFraction)))) else 0;
    output Real towerFan=if counts[3]>0 then towerPI.y else 0;
    output Boolean wseEnabled=economizer.enabled, fullRequest=economizer.fullRequest;
    output Boolean cwRecovery=economizer.recovering;
    output Real trimLoad(unit="W")=economizer.trimLoad;
    discrete Boolean wseQualified(start=false,fixed=true), fullQualified(start=false,fixed=true);
    output Boolean wseActive=wseEnabled and wseQualified;
    output Boolean fullFC=wseActive and counts[1]==0 and fullQualified;
  equation
    connect(feedback,fbFilter.u) annotation(Line(points={{-220,120},{-182,120}},color={0,0,127}));
    connect(wseFeedback,wseFilter.u) annotation(Line(points={{-220,80},{-182,80}},color={0,0,127}));
    connect(aux[1:3],auxFilter.u) annotation(Line(points={{-220,-60},{-182,-60}},color={0,0,127}));
    connect(wseFilter.y,economizer.u) annotation(Line(points={{-159,80},{-146.5,80},{-146.5,82},{-134,82}},color={0,0,127}));
    connect(auxFilter[1].y,economizer.deliveredW) annotation(Line(points={{-159,-60},{-146.5,-60},{-146.5,74},{-134,74}},color={0,0,127}));
    connect(auxFilter[2].y,economizer.afterWSE) annotation(Line(points={{-159,-60},{-146.5,-60},{-146.5,66},{-134,66}},color={0,0,127}));
    connect(auxFilter[3].y,economizer.inletC) annotation(Line(points={{-159,-60},{-146.5,-60},{-146.5,58},{-134,58}},color={0,0,127}));
    connect(counts[1],economizer.runningCount) annotation(Line(points={{-220,40},{-165,40},{-165,46},{-110,46}},color={0,0,127}));
    connect(loadSel.y,stage.load) annotation(Line(points={{-49,120},{-36.5,120},{-36.5,76},{-24,76}},color={0,0,127}));
    connect(fbFilter[2].y,stage.TSup) annotation(Line(points={{-159,120},{-91.5,120},{-91.5,72},{-24,72}},color={0,0,127}));
    connect(fbFilter[7].y,stage.availableRatio) annotation(Line(points={{-159,120},{-91.5,120},{-91.5,68},{-24,68}},color={0,0,127}));
    connect(fbFilter[3].y,stage.QActual) annotation(Line(points={{-159,120},{-91.5,120},{-91.5,64},{-24,64}},color={0,0,127}));
    connect(fbFilter[8].y,stage.secFlow) annotation(Line(points={{-159,120},{-91.5,120},{-91.5,60},{-24,60}},color={0,0,127}));
    connect(fbFilter[9].y,stage.commonFlow) annotation(Line(points={{-159,120},{-91.5,120},{-91.5,56},{-24,56}},color={0,0,127}));
    connect(counts[1],stage.nRun) annotation(Line(points={{-220,40},{-122,40},{-122,50},{-24,50}},color={0,0,127}));
    connect(dispatch.nRequested,stage.nRequested) annotation(Line(points={{102,52},{39,52},{39,44},{-24,44}},color={0,0,127}));
    connect(pumpRequest[6:10],stage.failed) annotation(Line(points={{-220,0},{-110,0},{-110,84},{0,84}},color={0,0,127}));
    connect(stage.target,dispatch.target) annotation(Line(points={{22,60},{39,60},{39,72},{56,72}},color={0,0,127}));
    connect(leadExpr.y,dispatch.lead) annotation(Line(points={{31,100},{43.5,100},{43.5,64},{56,64}},color={0,0,127}));
    connect(pumpRequest[6:10],dispatch.trip) annotation(Line(points={{-220,0},{-82,0},{-82,52},{56,52}},color={0,0,127}));
    connect(dispatch.request,request) annotation(Line(points={{102,68},{156,68},{156,130},{210,130}},color={0,0,127}));
    connect(dpSet.y,secPI.u_s) annotation(Line(points={{-39,-10},{-22,-10}},color={0,0,127}));
    connect(feedback[4],secPI.u_m) annotation(Line(points={{-220,120},{-115,120},{-115,-22},{-10,-22}},color={0,0,127}));
    connect(feedback[5],towerPI.u_s) annotation(Line(points={{-220,120},{-121,120},{-121,-50},{-22,-50}},color={0,0,127}));
    connect(feedback[6],towerPI.u_m) annotation(Line(points={{-220,120},{-115,120},{-115,-62},{-10,-62}},color={0,0,127}));
    connect(fwSet.y,fwPI.u_s) annotation(Line(points={{-39,-100},{-22,-100}},color={0,0,127}));
    connect(aux[4],fwPI.u_m) annotation(Line(points={{-220,-60},{-115,-60},{-115,-112},{-10,-112}},color={0,0,127}));
    connect(fwPI.y,yValve) annotation(Line(points={{1,-100},{105.5,-100},{105.5,-90},{210,-90}},color={0,0,127}));
    connect(feedback[1],mSetGain.u) annotation(Line(points={{-220,120},{-121,120},{-121,-140},{-22,-140}},color={0,0,127}));
    connect(mSetGain.y,mSet) annotation(Line(points={{1,-140},{105.5,-140},{105.5,-130},{210,-130}},color={0,0,127}));
    connect(priExpr.y,priSpeed) annotation(Line(points={{161,100},{210,100}},color={0,0,127}));
    connect(secSpeedExpr.y,secSpeed) annotation(Line(points={{161,70},{210,70}},color={0,0,127}));
    connect(secValveExpr.y,secValve) annotation(Line(points={{161,40},{210,40}},color={0,0,127}));
    connect(conExpr.y,conSpeed) annotation(Line(points={{161,10},{210,10}},color={0,0,127}));
    connect(towerValveExpr.y,towerValve) annotation(Line(points={{161,-20},{210,-20}},color={0,0,127}));
    connect(towerSpeedExpr.y,towerSpeed) annotation(Line(points={{161,-50},{210,-50}},color={0,0,127}));
    when {initial(),sample(0,dt)} then
      wseQualified=wseEnabled and wseFilter[8].y>5 and wseFilter[9].y>5
        and wseFilter[7].y>0.01*max(wseFilter[1].y,1000);
      fullQualified=economizer.confirmed and fullRequest and wseQualified and wseFilter[8].y>20
        and wseFilter[9].y>20 and counts[1]==0 and wseFilter[7].y>=0.95*wseFilter[1].y
        and wseFilter[6].y<=TFWSet+0.5 and wseFilter[5].y<=TWSE+fcBandK;
    end when;
    annotation(Icon(coordinateSystem(extent={{-100,-100},{100,100}}),graphics={
      Rectangle(extent={{-100,100},{100,-100}},lineColor={0,0,127},fillColor={235,244,250},
      fillPattern=FillPattern.Solid),Text(extent={{-96,30},{96,-30}},textString="Control"),
      Text(extent={{-150,140},{150,105}},textColor={0,0,255},textString="%name")}),
      Diagram(coordinateSystem(extent={{-240,-160},{240,160}})));
  end PlantSupervisor;

  block HybridDispatch "Route each requested cell to wet (Merkel) or dry path"
    parameter Integer n(min=1)=5;
    parameter Real startWet(unit="K")=304.15, stageStep(unit="K")=1.5,
      hysteresisK(unit="K")=1.25, dryApproach(unit="K")=5;
    parameter Real stressStart=0, stressStop=0 "Water-restriction window [s]";
    parameter Integer nWetStress=n "Maximum wet cells during the window";
    Modelica.Blocks.Interfaces.RealInput u[2*n+3]
      annotation(Placement(transformation(extent={{-140,-20},{-100,20}})));
    Modelica.Blocks.Interfaces.RealOutput dryCmd[2*n+3]
      annotation(Placement(transformation(extent={{100,40},{120,60}})));
    Modelica.Blocks.Interfaces.RealOutput wetCmd[2*n+3]
      annotation(Placement(transformation(extent={{100,-60},{120,-40}})));
    Modelica.Blocks.Logical.Hysteresis wetStage[n](
      uHigh={startWet+(i-1)*stageStep for i in 1:n},
      uLow={startWet+(i-1)*stageStep-hysteresisK for i in 1:n});
    Boolean stress=time>=stressStart and time<stressStop;
    Integer slots=min(sum({if wetStage[i].y then 1 else 0 for i in 1:n}),
      if stress then nWetStress else n);
    Integer activeRank[n];
    Boolean toWet[n];
  equation
    for i in 1:n loop
      wetStage[i].u=max(u[2*n+2]+dryApproach,u[2*n+3]);
      activeRank[i]=sum({if u[n+j]>0.5 then 1 else 0 for j in 1:i});
      toWet[i]=u[n+i]>0.5 and activeRank[i]<=slots;
      dryCmd[i]=if toWet[i] then 0 else u[i];
      dryCmd[n+i]=if toWet[i] then 0 else u[n+i];
      wetCmd[i]=if toWet[i] then u[i] else 0;
      wetCmd[n+i]=if toWet[i] then u[n+i] else 0;
    end for;
    dryCmd[2*n+1:2*n+3]=u[2*n+1:2*n+3];
    wetCmd[2*n+1:2*n+3]=u[2*n+1:2*n+3];
    annotation(Icon(graphics={Rectangle(extent={{-100,100},{100,-100}},lineColor={0,85,108},
      fillColor={226,241,248},fillPattern=FillPattern.Solid),
      Text(extent={{-91,62},{91,14}},textString="DRY"),Text(extent={{-91,-14},{91,-62}},textString="WET")}));
  end HybridDispatch;
end Control;
