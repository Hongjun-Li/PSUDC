within PSUDC.Control;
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
