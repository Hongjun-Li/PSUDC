within PSUDC.Example;
model Hybrid40RuleStress "Combined stress on Hybrid40, rule-based baseline sequence"
  extends Hybrid40Rule(stressStart=4704*3600,stressStop=4776*3600,nWetStress=2,nChillerOutStress=1);
  annotation(experiment(StartTime=16848000,StopTime=17280000,Interval=3600,Tolerance=1e-4,__Dymola_Algorithm="Dassl"));
end Hybrid40RuleStress;
