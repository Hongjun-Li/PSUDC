within PSUDC.Example;
model BaselineHX30Day200 "30 degC facility supply, day 200 startup check"
  extends PSUDC.Example.BaselineHX30;
  annotation(experiment(StartTime=17280000,StopTime=17366400,Interval=10,Tolerance=0.0001,__Dymola_Algorithm="Dassl"));
end BaselineHX30Day200;
