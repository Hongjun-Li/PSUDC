within PSUDC.Medium;
package Oil
  extends Modelica.Media.Water.ConstantPropertyLiquidWater(
    mediumName="DielectricOil", cp_const=2260, cv_const=2260,
    d_const=796, eta_const=0.00406, lambda_const=0.14,
    a_const=1200, T_min=273.15, T_max=423.15, T0=313.15);
end Oil;
