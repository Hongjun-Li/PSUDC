within PSUDC.Example;
model Dry30 "Dry: dry coolers + WSE + mechanical trim, 30 degC"
  extends PSUDC.Templates.Plant(TFWSet=273.15+30,redeclare model Rejector=PSUDC.BaselineComponents.EquivalentDryBank);
end Dry30;
