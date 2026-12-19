within PSUDC.Example;
model BaselineHX40 "Evaporative condenser heat rejection, 40 degC facility supply"
  extends PSUDC.Templates.BaselineHX(TFWSet=273.15+40,firstRequest=4,reviewPeriod=60,eventDispatch=true);
  annotation(experiment(StartTime=0,StopTime=600,Interval=10,Tolerance=1e-4,__Dymola_Algorithm="Dassl"));
end BaselineHX40;
