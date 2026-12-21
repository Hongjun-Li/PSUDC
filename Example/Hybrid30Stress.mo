within PSUDC.Example;
model Hybrid30Stress "Combined stress: 72 h July grid emergency (1 duty chiller out) with 50 % wet-cell restriction"
  extends Hybrid30(stressStart=4704*3600,stressStop=4776*3600,nWetStress=2,nChillerOutStress=1);
  annotation(experiment(StartTime=16848000,StopTime=17280000,Interval=3600,Tolerance=1e-4,__Dymola_Algorithm="Dassl"));
end Hybrid30Stress;
