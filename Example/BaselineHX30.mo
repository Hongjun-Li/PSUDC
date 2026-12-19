within PSUDC.Example;
model BaselineHX30 "Evaporative condenser heat rejection, 30 degC facility supply"
  extends PSUDC.Templates.BaselineHX(TFWSet=273.15+30,firstRequest=4,reviewPeriod=60,eventDispatch=true);
  annotation(experiment(StartTime=0,StopTime=600,Interval=10,Tolerance=1e-4,__Dymola_Algorithm="Dassl"));
end BaselineHX30;
