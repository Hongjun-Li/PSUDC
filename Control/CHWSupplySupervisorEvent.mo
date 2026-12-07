within PSUDC.Control;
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
