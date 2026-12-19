within PSUDC.Example;
model Hybrid40 "Hybrid with primary CHW economizer, 40 degC facility supply"
  extends PSUDC.Templates.AirRejectionHX(TFWSet=273.15+40,firstRequest=4,reviewPeriod=60,eventDispatch=true,redeclare model Rejector=PSUDC.BaselineComponents.HybridBank);
  annotation(experiment(StartTime=0,StopTime=600,Interval=10,Tolerance=1e-4,__Dymola_Algorithm="Dassl"));
end Hybrid40;
