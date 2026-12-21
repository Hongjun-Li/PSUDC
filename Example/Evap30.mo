within PSUDC.Example;
model Evap30 "Evaporative: cooling towers + WSE + water-cooled chillers, 30 degC"
  extends PSUDC.Templates.Plant(TFWSet=273.15+30,redeclare model Rejector=PSUDC.BaselineComponents.EquivalentWetBank);
end Evap30;
