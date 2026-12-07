within PSUDC.Control;
block TowerPressureSet
  parameter Modelica.Units.SI.PressureDifference dpBranch=12000;
  parameter Modelica.Units.SI.PressureDifference dpHX=2500;
  extends Modelica.Blocks.Interfaces.SISO;
equation 
  y=if u > 0 then dpBranch+dpHX*u^2 else 0;
  annotation(Icon(graphics={Rectangle(extent={{-100,100},{100,-100}},lineColor={0,0,127},fillColor={235,245,255},fillPattern=FillPattern.Solid),Text(extent={{-90,20},{90,70}},textString="dp set"),Text(extent={{-90,-60},{90,0}},textString="0/1/2 CT")}));
end TowerPressureSet;
