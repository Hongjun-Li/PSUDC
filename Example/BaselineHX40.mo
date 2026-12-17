within PSUDC.Example;
model BaselineHX40 "Facility supply 40 degC, short startup test"
  extends PSUDC.Example.BaselineHX(TFWSet=273.15+40,firstRequest=4,reviewPeriod=60,eventDispatch=true);
  annotation(experiment(StartTime=0,StopTime=86400,Interval=30,Tolerance=0.0001,__Dymola_Algorithm="Dassl"));
end BaselineHX40;
