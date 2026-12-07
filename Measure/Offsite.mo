within PSUDC.Measure;
block Offsite
  "Indirect water and emissions from instantaneous electric power. Intensity inputs use numerical engineering units L/kWh and kg/kWh."
  Modelica.Blocks.Interfaces.RealInput WI_L_per_kWh
    "Indirect water intensity [L/kWh]"
    annotation (Placement(transformation(extent={{-120,40},{-100,60}}), iconTransformation(extent={{-120,40},{-100,60}})));
  Modelica.Blocks.Interfaces.RealInput EF_kg_per_kWh
    "Indirect emission intensity [kg/kWh]"
    annotation (Placement(transformation(extent={{-120,-10},{-100,10}}), iconTransformation(extent={{-120,-10},{-100,10}})));
  Modelica.Blocks.Interfaces.RealInput P(unit="W")
    "Instantaneous data-center electric power [W]"
    annotation (Placement(transformation(extent={{-120,-60},{-100,-40}}), iconTransformation(extent={{-120,-60},{-100,-40}})));
  Modelica.Blocks.Interfaces.RealOutput V_flow(unit="m3/s")
    "Instantaneous indirect water volume flow [m3/s]"
    annotation (Placement(transformation(extent={{100,55},{120,75}}), iconTransformation(extent={{100,55},{120,75}})));
  Modelica.Blocks.Interfaces.RealOutput m_flow_CO2(unit="kg/s")
    "Instantaneous indirect emission mass flow [kg/s]"
    annotation (Placement(transformation(extent={{100,15},{120,35}}), iconTransformation(extent={{100,15},{120,35}})));
  Modelica.Blocks.Interfaces.RealOutput V_acc(unit="m3", start=0)
    "Cumulative indirect water volume [m3]"
    annotation (Placement(transformation(extent={{100,-35},{120,-15}}), iconTransformation(extent={{100,-35},{120,-15}})));
  Modelica.Blocks.Interfaces.RealOutput m_CO2_acc(unit="kg", start=0)
    "Cumulative emissions [kg]"
    annotation (Placement(transformation(extent={{100,-75},{120,-55}}), iconTransformation(extent={{100,-75},{120,-55}})));

initial equation 
  V_acc = 0;
  m_CO2_acc = 0;
equation 
  V_flow = WI_L_per_kWh*(P/1000)/3600/1000;
  m_flow_CO2 = EF_kg_per_kWh*(P/1000)/3600;
  der(V_acc) = V_flow;
  der(m_CO2_acc) = m_flow_CO2;
  annotation (
    Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,100}}), graphics={Rectangle(extent={{-100,100},{100,-100}}, lineColor={0,0,0}, fillColor={255,255,255}, fillPattern=FillPattern.Solid), Text(extent={{-90,30},{90,-30}}, textColor={0,0,0}, textString="offsite")}),
    Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,100}}), graphics={Rectangle(extent={{-100,100},{100,-100}}, lineColor={0,0,0}, fillColor={255,255,255}, fillPattern=FillPattern.Solid), Text(extent={{-90,30},{90,-30}}, textColor={0,0,0}, textString="offsite")}));
end Offsite;
