within PSUDC.Control;
block HybridDispatch "Stage paired wet and dry condenser branches"
  parameter Integer n(min=1)=5;
  parameter Real startWet(unit="K")=304.15,stageStep(unit="K")=1.5,hysteresisK(unit="K")=1.25,dryApproach(unit="K")=11.1;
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
