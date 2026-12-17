within PSUDC.Example;
model BaselineFast "Short diagnostic with fewer scheduled events and four initial requests"
  extends PSUDC.Example.Baseline(reviewPeriod=60,firstRequest=4,eventDispatch=true);
  annotation(experiment(StartTime=0,StopTime=86400,Interval=30,Tolerance=0.0001,__Dymola_Algorithm="Dassl"),
    Documentation(info="<html><p>Diagnostic only. Four initial requests for the supplied 15 MW IT trace. All flow proofs and pump startup delays remain active. Further staging is evaluated at 60 s intervals. Dispatch on target or trip changes plus a daily reconciliation at 1 s past midnight. Set firstRequest=1 to isolate dispatch and sampling changes. No year-long performance or competition compliance claims.</p></html>"));
end BaselineFast;
