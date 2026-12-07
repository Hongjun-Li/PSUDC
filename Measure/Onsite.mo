within PSUDC.Measure;
block Onsite
  "Cooling tower evaporation and makeup: V_flow_evap = eta_lat*Q_CT/(rho_w*h_fg); V_flow_DCW = N_CoC/(N_CoC-1)*V_flow_evap. Inputs are supplied externally."
  Modelica.Blocks.Interfaces.RealInput N_CoC(min=1)
    "Cycles of concentration; must exceed 1"
    annotation (Placement(transformation(extent={{-120,70},{-100,90}}), iconTransformation(extent={{-120,70},{-100,90}})));
  Modelica.Blocks.Interfaces.RealInput eta_lat(min=0, max=1)
    "Latent heat fraction"
    annotation (Placement(transformation(extent={{-120,30},{-100,50}}), iconTransformation(extent={{-120,30},{-100,50}})));
  Modelica.Blocks.Interfaces.RealInput Q_CT(unit="W")
    "Instantaneous cooling-tower heat rejection [W]"
    annotation (Placement(transformation(extent={{-120,-10},{-100,10}}), iconTransformation(extent={{-120,-10},{-100,10}})));
  Modelica.Blocks.Interfaces.RealInput rho_w(unit="kg/m3")
    "Water density [kg/m3]"
    annotation (Placement(transformation(extent={{-120,-50},{-100,-30}}), iconTransformation(extent={{-120,-50},{-100,-30}})));
  Modelica.Blocks.Interfaces.RealInput h_fg(unit="J/kg")
    "Latent heat of vaporization [J/kg]"
    annotation (Placement(transformation(extent={{-120,-90},{-100,-70}}), iconTransformation(extent={{-120,-90},{-100,-70}})));
  Modelica.Blocks.Interfaces.RealOutput V_flow_evap(unit="m3/s")
    "Instantaneous evaporation volume flow [m3/s]"
    annotation (Placement(transformation(extent={{100,55},{120,75}}), iconTransformation(extent={{100,55},{120,75}})));
  Modelica.Blocks.Interfaces.RealOutput V_flow_DCW(unit="m3/s")
    "Instantaneous makeup volume flow [m3/s]"
    annotation (Placement(transformation(extent={{100,15},{120,35}}), iconTransformation(extent={{100,15},{120,35}})));
  Modelica.Blocks.Interfaces.RealOutput V_evap_acc(unit="m3", start=0)
    "Cumulative evaporation volume [m3]"
    annotation (Placement(transformation(extent={{100,-35},{120,-15}}), iconTransformation(extent={{100,-35},{120,-15}})));
  Modelica.Blocks.Interfaces.RealOutput V_DCW_acc(unit="m3", start=0)
    "Cumulative makeup volume [m3]"
    annotation (Placement(transformation(extent={{100,-75},{120,-55}}), iconTransformation(extent={{100,-75},{120,-55}})));

initial equation 
  V_evap_acc = 0;
  V_DCW_acc = 0;
equation 
  assert(N_CoC > 1, "Onsite: N_CoC must be greater than 1");
  assert(rho_w > 0, "Onsite: rho_w must be positive");
  assert(h_fg > 0, "Onsite: h_fg must be positive");
  V_flow_evap = eta_lat*Q_CT/(rho_w*h_fg);
  V_flow_DCW = N_CoC/(N_CoC - 1)*V_flow_evap;
  der(V_evap_acc) = V_flow_evap;
  der(V_DCW_acc) = V_flow_DCW;
  annotation (
    Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,100}}), graphics={Rectangle(extent={{-100,100},{100,-100}}, lineColor={0,0,0}, fillColor={255,255,255}, fillPattern=FillPattern.Solid), Text(extent={{-90,30},{90,-30}}, textColor={0,0,0}, textString="onsite")}),
    Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,100}}), graphics={Rectangle(extent={{-100,100},{100,-100}}, lineColor={0,0,0}, fillColor={255,255,255}, fillPattern=FillPattern.Solid), Text(extent={{-90,30},{90,-30}}, textColor={0,0,0}, textString="onsite")}));
end Onsite;
