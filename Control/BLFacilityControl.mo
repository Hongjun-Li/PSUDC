within PSUDC.Control;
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
