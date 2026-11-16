within PSUDC.Control;
block CHWSupplySupervisor
  extends Modelica.Blocks.Icons.Block;
  import SI = Modelica.Units.SI;
  parameter SI.TemperatureDifference dTOn=1.0
    "Mechanical cooling when CHW supply exceeds setpoint by this amount";
  parameter SI.TemperatureDifference dTOff=0.3
    "Maximum CHW excess permitted before attempting free cooling";
  parameter SI.TemperatureDifference ambientMarginOn=12
    "Free cooling candidate when outdoor dry bulb is this much below CHW setpoint";
  parameter SI.TemperatureDifference ambientMarginOff=9
    "Mechanical cooling required when dry bulb approaches CHW setpoint";
  parameter SI.Time minimumDwell=1800
    "Minimum time between mode changes";
  parameter SI.Time samplePeriod=300
    "Supervisory evaluation period";
  Modelica.Blocks.Interfaces.RealInput TSet(unit="K")
    "CHW supply setpoint" annotation(Placement(transformation(extent={{-140,62},
            {-100,102}}), iconTransformation(extent={{-140,62},{-100,102}})));
  Modelica.Blocks.Interfaces.RealInput TSup(unit="K")
    "Measured CHW supply" annotation(Placement(transformation(extent={{-140,-18},
            {-100,22}}), iconTransformation(extent={{-140,-18},{-100,22}})));
  Modelica.Blocks.Interfaces.RealInput TAmb(unit="K")
    "Outdoor dry-bulb" annotation(Placement(transformation(extent={{-140,-98},
            {-100,-58}}), iconTransformation(extent={{-140,-98},{-100,-58}})));
  Modelica.Blocks.Interfaces.BooleanOutput onChiller
    "Mechanical cooling enable" annotation(Placement(transformation(extent={{100,60},
            {140,100}}), iconTransformation(extent={{100,60},{140,100}})));
  Modelica.Blocks.Interfaces.BooleanOutput onWSE
    "Waterside economizer enable" annotation(Placement(transformation(extent={{100,15},
            {140,55}}), iconTransformation(extent={{100,15},{140,55}})));
  Modelica.Blocks.Interfaces.RealOutput yVal5
    "FMC valve" annotation(Placement(transformation(extent={{100,-40},{140,0}}),
        iconTransformation(extent={{100,-40},{140,0}})));
  Modelica.Blocks.Interfaces.RealOutput yVal6
    "FC valve" annotation(Placement(transformation(extent={{100,-98},{140,-58}}),
        iconTransformation(extent={{100,-98},{140,-58}})));
  discrete Boolean mechanical(start=true, fixed=true)
    "Start with compressor enabled until plant temperatures are established";
  discrete SI.Time lastSwitch(start=-1800, fixed=true);
  SI.TemperatureDifference supplyError=TSup-TSet;
equation 
  // The chiller is demanded by measured supply-temperature violation,
  // independently of the weather estimate. Switch back only if both
  // the outdoor margin and measured supply are suitable.
  when sample(0,samplePeriod) then
    mechanical = if pre(mechanical) then 
      not (TSup <= TSet+dTOff and 
           TAmb <= TSet-ambientMarginOn and 
           time-pre(lastSwitch) >= minimumDwell)
      else 
      (TSup >= TSet+dTOn or 
       TAmb >= TSet-ambientMarginOff) and 
       time-pre(lastSwitch) >= minimumDwell;
    lastSwitch=if mechanical <> pre(mechanical) then time else pre(lastSwitch);
  end when;
  onChiller=mechanical;
  onWSE=not mechanical;
  yVal5=if mechanical then 1 else 0;
  yVal6=if mechanical then 0 else 1;
  annotation(Icon(graphics={
    Rectangle(extent={{-80,60},{80,-60}},lineColor={0,0,127}),
    Text(extent={{-76,30},{76,8}},textString="CHW supply"),
    Text(extent={{-76,-6},{76,-30}},textString="FC / FMC")}),
    Documentation(info="<html><p>Explicit sampled FC/FMC mode supervisor with measured CHW supply feedback and minimum mode dwell time. Internal chiller PI retains continuous modulation.</p></html>"));
end CHWSupplySupervisor;
