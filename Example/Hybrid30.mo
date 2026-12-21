within PSUDC.Example;
model Hybrid30 "Hybrid: dry first, evaporative assist, WSE, mechanical trim, 30 degC"
  extends PSUDC.Templates.Plant(TFWSet=273.15+30,redeclare model Rejector=PSUDC.BaselineComponents.HybridEquivalentBanks);
end Hybrid30;
