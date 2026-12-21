within PSUDC.Data;
record BaselineChillerData "Workbook chiller: 1175 tons, 767.275 kW"
  extends Buildings.Fluid.Chillers.Data.ElectricEIR.Generic(
    QEva_flow_nominal=-1175*3516.85284,
    COP_nominal=1175*3516.85284/baselineReferencePower,
    PLRMin=0.10, PLRMinUnl=0.10, PLRMax=1, etaMotor=1,
    mEva_flow_nominal=1175*3516.85284/(4190*(12*5/9)),
    mCon_flow_nominal=(1175*3516.85284+baselineReferencePower)/(4190*(10*5/9)),
    TEvaLvg_nominal=279.8166667, TConEnt_nominal=302.5944444,
    TEvaLvgMin=275.15, TEvaLvgMax=290.15,
    TConEntMin=291.4833333, TConEntMax=313.15,
    capFunT={1-capSlopeCW*cwRefC,0,0,capSlopeCW,0,0},
    EIRFunT={1-eirSlopeCW*cwRefC,0,0,eirSlopeCW,0,0},
    EIRFunPLR={0,1,0});
end BaselineChillerData;
