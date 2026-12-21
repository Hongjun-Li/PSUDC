within PSUDC.Example;
model Baseline30 "Workbook baseline: water-cooled chillers, towers, 44 degF CHW, no WSE, 30 degC FW"
  extends PSUDC.Templates.Plant(TFWSet=273.15+30,TCHWSet=273.15+(44-32)*5/9,useCHWReset=false,useWSE=false,useRecycle=false,
    usePrimaryVFD=false,useCWVFD=false,redeclare model Rejector=PSUDC.BaselineComponents.EquivalentWetBank);
end Baseline30;
