within PSUDC.Example;
model Hybrid30Annual
  "Fast annual simulation model"

  extends PSUDC.Example.Hybrid30(
    modeReviewPeriod=60,
    reviewPeriod=60,

    primary(
      pum(each energyDynamics=
        Modelica.Fluid.Types.Dynamics.SteadyState),
      aux(energyDynamics=
        Modelica.Fluid.Types.Dynamics.SteadyState)),

    secondary(
      pum(each energyDynamics=
        Modelica.Fluid.Types.Dynamics.SteadyState)),

    condenser(
      pum(each energyDynamics=
        Modelica.Fluid.Types.Dynamics.SteadyState),
      aux(energyDynamics=
        Modelica.Fluid.Types.Dynamics.SteadyState)));

  annotation(experiment(
    StartTime=0,
    StopTime=31536000,
    Interval=3600,
    Tolerance=0.001));

end Hybrid30Annual;
