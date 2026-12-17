within PSUDC.Example;
model BaselineHX30 "Facility supply 30 degC, short startup test"
  extends PSUDC.Example.BaselineHX(TFWSet=273.15+30,firstRequest=4,reviewPeriod=60,eventDispatch=true);
  annotation(experiment(
      StartTime=17280000,
      StopTime=18576000,
      Interval=29.9999808,
      __Dymola_Algorithm="Dassl"));
end BaselineHX30;
