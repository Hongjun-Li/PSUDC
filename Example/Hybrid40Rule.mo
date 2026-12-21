within PSUDC.Example;
model Hybrid40Rule "Hybrid40 hardware with the workbook rule-based sequence (44 degF CHW, no WSE, constant-speed pumps)"
  extends Hybrid40(TCHWSet=273.15+(44-32)*5/9,useCHWReset=false,useWSE=false,useRecycle=false,
    usePrimaryVFD=false,useCWVFD=false);
end Hybrid40Rule;
