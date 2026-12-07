#if !defined(FMU_SOURCE_SINGLE_UNIT) && !defined(BUILDFMU) && !defined(DYMOSIM) && !defined(STANDALONE_DYMOSIM) && !defined(Matlab6)
#define DYMOSIM
#if defined(GODESS2) && !defined(GODESS)
#define GODESS
#endif
#endif
\
#include <moutil.h>
PreNonAliasDef(26)
PreNonAliasDef(27)
PreNonAliasDef(28)
PreNonAliasDef(29)
PreNonAliasDef(30)
StartNonAlias(25)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.mDyn_flow_nominal", \
"Nominal mass flow rate for dynamic momentum and energy balance [kg/s]", 2448, \
292.9051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.from_dp", "= true, use m_flow = f(dp) else dp = f(m_flow) [:#(type=Boolean)]",\
 2449, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.portFlowDirection_1", \
"Flow direction for port_1 [:#(type=Modelica.Fluid.Types.PortFlowDirection)]", 2450,\
 3, 1.0,3.0,0.0,0,517)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.portFlowDirection_2", \
"Flow direction for port_2 [:#(type=Modelica.Fluid.Types.PortFlowDirection)]", 2451,\
 3, 1.0,3.0,0.0,0,517)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.portFlowDirection_3", \
"Flow direction for port_3 [:#(type=Modelica.Fluid.Types.PortFlowDirection)]", 2452,\
 3, 1.0,3.0,0.0,0,517)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.verifyFlowReversal", \
"=true, to assert that the flow does not reverse when portFlowDirection_* does not equal Bidirectional [:#(type=Boolean)]",\
 2453, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.m_flow_small", "Small mass flow rate for checking flow reversal [kg/s]",\
 2454, 0.02929051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res1.allowFlowReversal", \
"= false to simplify equations, assuming, but not enforcing, no flow reversal [:#(type=Boolean)]",\
 2455, true, 0.0,0.0,0.0,0,515)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.res1.port_a.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.wse.heaExc.hex.port_a2.m_flow", 1, 5, 5658, 132)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.res1.port_a.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "TCHWReturn.port_a.p", 1, 5, 5418, 4)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.res1.port_a.h_outflow", \
"Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "chiWSE.wse.port_b2.h_outflow", 1, 5, 5643, 4)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.res1.port_b.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.wse.heaExc.hex.port_a2.m_flow", -1, 5, 5658, 132)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.res1.port_b.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "chiWSE.wse.heaExc.port_b2.p", 1, 5, 5652, 4)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.res1.port_b.h_outflow", \
"Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "chiWSE.wse.heaExc.hex.port_b2.h_outflow", 1, 5, 5660, 4)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res1.m_flow_nominal", \
"Nominal mass flow rate [kg/s]", 2456, 292.9051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res1.m_flow_small", \
"Small mass flow rate for regularization of zero flow [kg/s]", 2457, \
0.02929051855066175, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res1.show_T", "= true, if actual temperature at port is computed [:#(type=Boolean)]",\
 2458, false, 0.0,0.0,0.0,0,1539)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.res1.m_flow", "Mass flow rate from port_a to port_b (m_flow > 0 is design flow direction) [kg/s]",\
 "chiWSE.wse.heaExc.hex.port_a2.m_flow", 1, 5, 5658, 0)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res1.dp", "Pressure difference between port_a and port_b [Pa|Pa]",\
 5692, 0.0, 0.0,0.0,6000.0,0,512)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res1._m_flow_start", \
"Start value for m_flow, used to avoid a warning if not set in m_flow, and to avoid m_flow.start in parameter window [kg/s]",\
 2459, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res1._dp_start", "Start value for dp, used to avoid a warning if not set in dp, and to avoid dp.start in parameter window [Pa|Pa]",\
 2460, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res1.homotopyInitialization", \
"= true, use homotopy method [:#(type=Boolean)]", 2461, true, 0.0,0.0,0.0,0,1539)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res1.from_dp", "= true, use m_flow = f(dp) else dp = f(m_flow) [:#(type=Boolean)]",\
 2462, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res1.n", "Flow exponent, n=1 for laminar, n=2 for turbulent",\
 2463, 2, 1.0,2.0,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res1.dp_nominal", "Pressure drop at nominal mass flow rate [Pa|Pa]",\
 4654, 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res1.linearized", "= true, use linear relation between m_flow and dp for any flow rate [:#(type=Boolean)]",\
 2464, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res1.m_flow_turbulent", \
"Turbulent flow if |m_flow| >= m_flow_turbulent [kg/s]", 2465, 29.29051855066175,\
 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareParameter("chiWSE.wse.heaExc.thrWayVal.res1.sta_default.p", \
"Absolute pressure of medium [Pa|bar]", 44274, 300000.0, 0.0,100000000.0,\
100000.0,0,2608)
DeclareParameter("chiWSE.wse.heaExc.thrWayVal.res1.sta_default.T", \
"Temperature of medium [K;degC]", 44275, 293.15, 1.0,10000.0,300.0,0,2608)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res1.eta_default", "Dynamic viscosity, used to compute transition to turbulent flow regime [Pa.s]",\
 2466, 0.001, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res1.m_flow_nominal_pos", \
"Absolute value of nominal flow rate [kg/s]", 2467, 292.9051855066175, 0.0,0.0,\
0.0,0,2561)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res1.dp_nominal_pos", \
"Absolute value of nominal pressure difference [Pa|Pa]", 4655, 0.0, 0.0,0.0,0.0,\
0,2561)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res1.CvData", "Selection of flow coefficient [:#(type=Buildings.Fluid.Types.CvTypes)]",\
 2468, 1, 1.0,4.0,0.0,0,517)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res1.Kv", "Kv (metric) flow coefficient [m3/h/(bar)^(1/2)] []",\
 4656, 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res1.Cv", "Cv (US) flow coefficient [USG/min/(psi)^(1/2)] []",\
 4657, 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res1.Av", "Av (metric) flow coefficient [m2]",\
 4658, 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res1.deltaM", "Fraction of nominal flow rate where linearization starts, if y=1 [1]",\
 2469, 0.1, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res1.dpValve_nominal", \
"Nominal pressure drop of fully open valve, used if CvData=Buildings.Fluid.Types.CvTypes.OpPoint [Pa|Pa]",\
 4659, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareParameter("chiWSE.wse.heaExc.thrWayVal.res1.rhoStd", "Inlet density for which valve coefficients are defined [kg/m3|g/cm3]",\
 44276, 995.586, 0.0,1.7976931348623157E+308,0.0,0,560)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res1.Kv_SI", "Flow coefficient for fully open valve in SI units, Kv=m_flow/sqrt(dp) [kg/s/(Pa)^(1/2)] [m(1/2).kg(1/2)]",\
 4660, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res1.use_strokeTime", \
"Set to true to continuously open and close valve using strokeTime [:#(type=Boolean)]",\
 2470, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res1.strokeTime", "Time needed to fully open or close actuator [s]",\
 4661, 0.0, 0.0,0.0,0.0,0,513)
DeclareParameter("chiWSE.wse.heaExc.thrWayVal.res1.init", "Type of initialization (no init/steady state/initial state/initial output) [:#(type=Modelica.Blocks.Types.Init)]",\
 44277, 4, 1.0,4.0,0.0,0,564)
DeclareParameter("chiWSE.wse.heaExc.thrWayVal.res1.y_start", "Initial position of actuator",\
 44278, 1, 0.0,0.0,0.0,0,560)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.res1.y", "Actuator position (0: closed, 1: open) [1]",\
 "chiWSE.wse.heaExc.con.y", 1, 5, 5681, 0)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.res1.y_actual", "Actual actuator position [1]",\
 "chiWSE.wse.heaExc.con.y", 1, 5, 5681, 0)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res1.casePreInd", "In case of PressureIndependent the model I/O is modified [:#(type=Boolean)]",\
 2471, false, 0.0,0.0,0.0,0,2563)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.res1.y_internal", "Output connector for internal use (= y_actual if not casePreInd) [1]",\
 "chiWSE.wse.heaExc.con.y", 1, 5, 5681, 1024)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res1.dpFixed_nominal", \
"Pressure drop of pipe and other resistances that are in series [Pa|Pa]", 2472, \
0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res1.l", "Valve leakage, l=Kv(y=0)/Kv(y=1)",\
 4662, 1E-10, 1E-10,1.0,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res1.phi", "Ratio actual to nominal mass flow rate of valve, phi=Kv(y)/Kv(y=1) [1]",\
 5693, 0.0, 0.0,0.0,0.0,0,512)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res1.kFixed", "Flow coefficient of fixed resistance that may be in series with valve, k=m_flow/sqrt(dp), with unit=(kg.m)^(1/2).",\
 2473, 0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res1.kVal", "Flow coefficient of valve, k=m_flow/sqrt(dp), with unit=(kg.m)^(1/2). [m(1/2).kg(1/2)]",\
 5694, 2.2250738585072014E-308, 2.2250738585072014E-308,1.7976931348623157E+308,\
0.0,0,512)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.res1.k", "Flow coefficient of valve and pipe in series, k=m_flow/sqrt(dp), with unit=(kg.m)^(1/2). [m(1/2).kg(1/2)]",\
 "chiWSE.wse.heaExc.thrWayVal.res1.kVal", 1, 5, 5694, 0)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res1.R", "Rangeability, R=50...100 typically",\
 4663, 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res1.delta0", "Range of significant deviation from equal percentage law",\
 4664, 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res2.allowFlowReversal", \
"= false to simplify equations, assuming, but not enforcing, no flow reversal [:#(type=Boolean)]",\
 2474, true, 0.0,0.0,0.0,0,515)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.res2.port_a.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.wse.port_b2.m_flow", 1, 5, 5641, 132)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.res2.port_a.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "chiWSE.wse.heaExc.port_b2.p", 1, 5, 5652, 4)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.res2.port_a.h_outflow", \
"Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "chiWSE.wse.port_b2.h_outflow", 1, 5, 5643, 4)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.res2.port_b.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.wse.port_b2.m_flow", -1, 5, 5641, 132)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.res2.port_b.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "chiWSE.wse.heaExc.port_b2.p", 1, 5, 5652, 4)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.res2.port_b.h_outflow", \
"Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "chiWSE.senTem.port_a.h_outflow", 1, 5, 5707, 4)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res2.m_flow_nominal", \
"Nominal mass flow rate [kg/s]", 2475, 292.9051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res2.m_flow_small", \
"Small mass flow rate for regularization of zero flow [kg/s]", 2476, \
0.02929051855066175, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res2.show_T", "= true, if actual temperature at port is computed [:#(type=Boolean)]",\
 2477, false, 0.0,0.0,0.0,0,1539)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.res2.m_flow", "Mass flow rate from port_a to port_b (m_flow > 0 is design flow direction) [kg/s]",\
 "chiWSE.wse.port_b2.m_flow", 1, 5, 5641, 0)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res2.dp", "Pressure difference between port_a and port_b [Pa|Pa]",\
 2478, 0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res2._m_flow_start", \
"Start value for m_flow, used to avoid a warning if not set in m_flow, and to avoid m_flow.start in parameter window [kg/s]",\
 2479, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res2._dp_start", "Start value for dp, used to avoid a warning if not set in dp, and to avoid dp.start in parameter window [Pa|Pa]",\
 2480, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res2.from_dp", "Used to satisfy replaceable models [:#(type=Boolean)]",\
 2481, true, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res3.allowFlowReversal", \
"= false to simplify equations, assuming, but not enforcing, no flow reversal [:#(type=Boolean)]",\
 2482, true, 0.0,0.0,0.0,0,515)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.res3.port_a.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.wse.heaExc.thrWayVal.port_3.m_flow", 1, 5, 5691, 132)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.res3.port_a.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "TCHWReturn.port_a.p", 1, 5, 5418, 4)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.res3.port_a.h_outflow", \
"Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "chiWSE.wse.port_b2.h_outflow", 1, 5, 5643, 4)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.res3.port_b.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.wse.heaExc.thrWayVal.port_3.m_flow", -1, 5, 5691, 132)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.res3.port_b.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "chiWSE.wse.heaExc.port_b2.p", 1, 5, 5652, 4)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res3.port_b.h_outflow", \
"Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 5695, 83680.0, -10000000000.0,10000000000.0,83680.0,0,520)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res3.m_flow_nominal", \
"Nominal mass flow rate [kg/s]", 2483, 292.9051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res3.m_flow_small", \
"Small mass flow rate for regularization of zero flow [kg/s]", 2484, \
0.02929051855066175, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res3.show_T", "= true, if actual temperature at port is computed [:#(type=Boolean)]",\
 2485, false, 0.0,0.0,0.0,0,1539)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.res3.m_flow", "Mass flow rate from port_a to port_b (m_flow > 0 is design flow direction) [kg/s]",\
 "chiWSE.wse.heaExc.thrWayVal.port_3.m_flow", 1, 5, 5691, 0)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res3.dp", "Pressure difference between port_a and port_b [Pa|Pa]",\
 5696, 0.0, 0.0,0.0,6000.0,0,512)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res3._m_flow_start", \
"Start value for m_flow, used to avoid a warning if not set in m_flow, and to avoid m_flow.start in parameter window [kg/s]",\
 2486, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res3._dp_start", "Start value for dp, used to avoid a warning if not set in dp, and to avoid dp.start in parameter window [Pa|Pa]",\
 2487, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res3.homotopyInitialization", \
"= true, use homotopy method [:#(type=Boolean)]", 2488, true, 0.0,0.0,0.0,0,1539)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res3.from_dp", "= true, use m_flow = f(dp) else dp = f(m_flow) [:#(type=Boolean)]",\
 2489, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res3.n", "Flow exponent, n=1 for laminar, n=2 for turbulent",\
 2490, 2, 1.0,2.0,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res3.dp_nominal", "Pressure drop at nominal mass flow rate [Pa|Pa]",\
 4665, 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res3.linearized", "= true, use linear relation between m_flow and dp for any flow rate [:#(type=Boolean)]",\
 2491, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res3.m_flow_turbulent", \
"Turbulent flow if |m_flow| >= m_flow_turbulent [kg/s]", 2492, 29.29051855066175,\
 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareParameter("chiWSE.wse.heaExc.thrWayVal.res3.sta_default.p", \
"Absolute pressure of medium [Pa|bar]", 44279, 300000.0, 0.0,100000000.0,\
100000.0,0,2608)
DeclareParameter("chiWSE.wse.heaExc.thrWayVal.res3.sta_default.T", \
"Temperature of medium [K;degC]", 44280, 293.15, 1.0,10000.0,300.0,0,2608)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res3.eta_default", "Dynamic viscosity, used to compute transition to turbulent flow regime [Pa.s]",\
 2493, 0.001, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res3.m_flow_nominal_pos", \
"Absolute value of nominal flow rate [kg/s]", 2494, 292.9051855066175, 0.0,0.0,\
0.0,0,2561)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res3.dp_nominal_pos", \
"Absolute value of nominal pressure difference [Pa|Pa]", 4666, 0.0, 0.0,0.0,0.0,\
0,2561)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res3.CvData", "Selection of flow coefficient [:#(type=Buildings.Fluid.Types.CvTypes)]",\
 2495, 1, 1.0,4.0,0.0,0,517)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res3.Kv", "Kv (metric) flow coefficient [m3/h/(bar)^(1/2)] []",\
 4667, 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res3.Cv", "Cv (US) flow coefficient [USG/min/(psi)^(1/2)] []",\
 4668, 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res3.Av", "Av (metric) flow coefficient [m2]",\
 4669, 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res3.deltaM", "Fraction of nominal flow rate where linearization starts, if y=1 [1]",\
 2496, 0.1, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res3.dpValve_nominal", \
"Nominal pressure drop of fully open valve, used if CvData=Buildings.Fluid.Types.CvTypes.OpPoint [Pa|Pa]",\
 4670, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareParameter("chiWSE.wse.heaExc.thrWayVal.res3.rhoStd", "Inlet density for which valve coefficients are defined [kg/m3|g/cm3]",\
 44281, 995.586, 0.0,1.7976931348623157E+308,0.0,0,560)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res3.Kv_SI", "Flow coefficient for fully open valve in SI units, Kv=m_flow/sqrt(dp) [kg/s/(Pa)^(1/2)] [m(1/2).kg(1/2)]",\
 4671, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res3.use_strokeTime", \
"Set to true to continuously open and close valve using strokeTime [:#(type=Boolean)]",\
 2497, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res3.strokeTime", "Time needed to fully open or close actuator [s]",\
 4672, 0.0, 0.0,0.0,0.0,0,513)
DeclareParameter("chiWSE.wse.heaExc.thrWayVal.res3.init", "Type of initialization (no init/steady state/initial state/initial output) [:#(type=Modelica.Blocks.Types.Init)]",\
 44282, 4, 1.0,4.0,0.0,0,564)
DeclareParameter("chiWSE.wse.heaExc.thrWayVal.res3.y_start", "Initial position of actuator",\
 44283, 1, 0.0,0.0,0.0,0,560)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res3.y", "Actuator position (0: closed, 1: open) [1]",\
 5697, 0.0, 0.0,1.0,0.0,0,512)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.res3.y_actual", "Actual actuator position [1]",\
 "chiWSE.wse.heaExc.thrWayVal.res3.y", 1, 5, 5697, 0)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res3.casePreInd", "In case of PressureIndependent the model I/O is modified [:#(type=Boolean)]",\
 2498, false, 0.0,0.0,0.0,0,2563)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.res3.y_internal", "Output connector for internal use (= y_actual if not casePreInd) [1]",\
 "chiWSE.wse.heaExc.thrWayVal.res3.y", 1, 5, 5697, 1024)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res3.dpFixed_nominal", \
"Pressure drop of pipe and other resistances that are in series [Pa|Pa]", 2499, \
0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res3.l", "Valve leakage, l=Kv(y=0)/Kv(y=1)",\
 4673, 1E-10, 1E-10,1.0,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res3.phi", "Ratio actual to nominal mass flow rate of valve, phi=Kv(y)/Kv(y=1) [1]",\
 5698, 0.0, 0.0,0.0,0.0,0,512)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res3.kFixed", "Flow coefficient of fixed resistance that may be in series with valve, k=m_flow/sqrt(dp), with unit=(kg.m)^(1/2).",\
 2500, 0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.res3.kVal", "Flow coefficient of valve, k=m_flow/sqrt(dp), with unit=(kg.m)^(1/2). [m(1/2).kg(1/2)]",\
 5699, 2.2250738585072014E-308, 2.2250738585072014E-308,1.7976931348623157E+308,\
0.0,0,512)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.res3.k", "Flow coefficient of valve and pipe in series, k=m_flow/sqrt(dp), with unit=(kg.m)^(1/2). [m(1/2).kg(1/2)]",\
 "chiWSE.wse.heaExc.thrWayVal.res3.kVal", 1, 5, 5699, 0)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.have_controlVolume", \
"Boolean flag used to remove conditional components [:#(type=Boolean)]", 2501, \
true, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.use_strokeTime", "Set to true to continuously open and close valve using strokeTime [:#(type=Boolean)]",\
 2502, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.strokeTime", "Time needed to fully open or close actuator [s]",\
 4674, 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.init", "Type of initialization (no init/steady state/initial state/initial output) [:#(type=Modelica.Blocks.Types.Init)]",\
 2503, 4, 1.0,4.0,0.0,0,517)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.y_start", "Initial position of actuator",\
 4675, 0.0, 0.0,0.0,0.0,0,513)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.y", "Actuator position (0: closed, 1: open) [1]",\
 "chiWSE.wse.heaExc.con.y", 1, 5, 5681, 0)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.y_actual", "Actual actuator position [1]",\
 "chiWSE.wse.heaExc.con.y", 1, 5, 5681, 0)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.casePreInd", "In case of PressureIndependent the model I/O is modified [:#(type=Boolean)]",\
 2504, false, 0.0,0.0,0.0,0,2563)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.y_internal", "Output connector for internal use (= y_actual if not casePreInd) [1]",\
 "chiWSE.wse.heaExc.con.y", 1, 5, 5681, 1024)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.CvData", "Selection of flow coefficient [:#(type=Buildings.Fluid.Types.CvTypes)]",\
 2505, 1, 1.0,4.0,0.0,0,517)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.Kv", "Kv (metric) flow coefficient [m3/h/(bar)^(1/2)] []",\
 4676, 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.Cv", "Cv (US) flow coefficient [USG/min/(psi)^(1/2)] []",\
 4677, 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.Av", "Av (metric) flow coefficient [m2]",\
 4678, 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.deltaM", "Fraction of nominal flow rate where linearization starts, if y=1 [1]",\
 2506, 0.1, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.m_flow_nominal", "Nominal mass flow rate [kg/s]",\
 2507, 292.9051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.dpValve_nominal", "Nominal pressure drop of fully open valve, used if CvData=Buildings.Fluid.Types.CvTypes.OpPoint [Pa|Pa]",\
 4679, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.rhoStd", "Inlet density for which valve coefficients are defined [kg/m3|g/cm3]",\
 4680, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.Kv_SI", "Flow coefficient for fully open valve in SI units, Kv=m_flow/sqrt(dp) [kg/s/(Pa)^(1/2)] [m(1/2).kg(1/2)]",\
 4681, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.homotopyInitialization", \
"= true, use homotopy method [:#(type=Boolean)]", 2508, true, 0.0,0.0,0.0,0,1539)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.dpFixed_nominal[1]", \
"Nominal pressure drop of pipes and other equipment in flow legs at port_1 and port_3 [Pa|Pa]",\
 2509, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.dpFixed_nominal[2]", \
"Nominal pressure drop of pipes and other equipment in flow legs at port_1 and port_3 [Pa|Pa]",\
 2510, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.fraK", "Fraction Kv(port_3&rarr;port_2)/Kv(port_1&rarr;port_2) [1]",\
 4682, 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.l[1]", "Valve leakage, l=Kv(y=0)/Kv(y=1)",\
 4683, 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.l[2]", "Valve leakage, l=Kv(y=0)/Kv(y=1)",\
 4684, 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.linearized[1]", "= true, use linear relation between m_flow and dp for any flow rate [:#(type=Boolean)]",\
 2511, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.linearized[2]", "= true, use linear relation between m_flow and dp for any flow rate [:#(type=Boolean)]",\
 2512, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.inv.u1", "Commanded input [1]", 2513,\
 1.0, 0.0,0.0,0.0,0,2561)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.inv.u2", "Feedback input [1]", \
"chiWSE.wse.heaExc.con.y", 1, 5, 5681, 1024)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.inv.y", "[1]", "chiWSE.wse.heaExc.thrWayVal.res3.y", 1,\
 5, 5697, 1024)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.uni.k", "Constant output value [1]",\
 2514, 1, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.uni.y", "Connector of Real output signal [1]",\
 2515, 1.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.R", "Rangeability, R=50...100 typically",\
 4685, 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.delta0", "Range of significant deviation from equal percentage law",\
 4686, 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.energyDynamics", \
"Type of energy balance: dynamic (3 initialization options) or steady state [:#(type=Modelica.Fluid.Types.Dynamics)]",\
 2516, 2, 1.0,4.0,0.0,0,517)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.massDynamics", "Type of mass balance: dynamic (3 initialization options) or steady state, must be steady state if energyDynamics is steady state [:#(type=Modelica.Fluid.Types.Dynamics)]",\
 2517, 2, 1.0,4.0,0.0,0,517)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.substanceDynamics", \
"Type of independent mass fraction balance: dynamic (3 initialization options) or steady state [:#(type=Modelica.Fluid.Types.Dynamics)]",\
 2518, 2, 1.0,4.0,0.0,0,517)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.traceDynamics", \
"Type of trace substance balance: dynamic (3 initialization options) or steady state [:#(type=Modelica.Fluid.Types.Dynamics)]",\
 2519, 2, 1.0,4.0,0.0,0,517)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.p_start", "Start value of pressure [Pa|bar]",\
 2520, 300000.0, 0.0,100000000.0,100000.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.T_start", "Start value of temperature [K;degC]",\
 2521, 293.15, 1.0,10000.0,300.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.X_start[1]", "Start value of mass fractions m_i/m [kg/kg]",\
 4687, 0.0, 0.0,1.0,0.1,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.mSenFac", "Factor for scaling the sensible thermal mass of the volume [1]",\
 2522, 1, 1.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.wrongEnergyMassBalanceConfiguration",\
 "True if configuration of energy and mass balance is wrong. [:#(type=Boolean)]",\
 2523, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.initialize_p", "= true to set up initial equations for pressure [:#(type=Boolean)]",\
 2524, false, 0.0,0.0,0.0,0,1539)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.prescribedHeatFlowRate", \
"Set to true if the model has a prescribed heat flow at its heatPort. If the heat flow rate at the heatPort is only based on temperature difference, then set to false [:#(type=Boolean)]",\
 2525, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.simplify_mWat_flow", \
"Set to true to cause port_a.m_flow + port_b.m_flow = 0 even if mWat_flow is non-zero [:#(type=Boolean)]",\
 2526, true, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.m_flow_nominal", \
"Nominal mass flow rate [kg/s]", 2527, 292.9051855066175, 0.0,1.7976931348623157E+308,\
0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.nPorts", "Number of ports [:#(type=Integer)]",\
 2528, 3, 0.0,0.0,0.0,0,517)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.m_flow_small", "Small mass flow rate for regularization of zero flow [kg/s]",\
 2529, 0.02929051855066175, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.allowFlowReversal", \
"= false to simplify equations, assuming, but not enforcing, no flow reversal. Used only if model has two ports. [:#(type=Boolean)]",\
 2530, true, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.V", "Volume [m3]", 4688, 0.0, \
0.0,0.0,0.0,0,513)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.vol.ports[1].m_flow", \
"Mass flow rate from the connection point into the component [kg/s]", \
"chiWSE.wse.heaExc.hex.port_a2.m_flow", 1, 5, 5658, 132)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.vol.ports[1].p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "chiWSE.wse.heaExc.port_b2.p", 1, 5, 5652, 4)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.vol.ports[1].h_outflow", \
"Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "chiWSE.wse.port_b2.h_outflow", 1, 5, 5643, 4)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.vol.ports[2].m_flow", \
"Mass flow rate from the connection point into the component [kg/s]", \
"chiWSE.wse.port_b2.m_flow", 1, 5, 5641, 132)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.vol.ports[2].p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "chiWSE.wse.heaExc.port_b2.p", 1, 5, 5652, 4)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.vol.ports[2].h_outflow", \
"Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "chiWSE.wse.port_b2.h_outflow", 1, 5, 5643, 4)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.vol.ports[3].m_flow", \
"Mass flow rate from the connection point into the component [kg/s]", \
"chiWSE.wse.heaExc.thrWayVal.port_3.m_flow", 1, 5, 5691, 132)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.vol.ports[3].p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "chiWSE.wse.heaExc.port_b2.p", 1, 5, 5652, 4)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.vol.ports[3].h_outflow", \
"Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "chiWSE.wse.port_b2.h_outflow", 1, 5, 5643, 4)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.T", "Temperature of the fluid [K;degC]",\
 5700, 293.15, 1.0,10000.0,300.0,0,512)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.vol.U", "Internal energy of the component [J]",\
 "chiWSE.wse.heaExc.thrWayVal.vol.dynBal.U", 1, 1, 57, 0)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.vol.p", "Pressure of the fluid [Pa|bar]",\
 "chiWSE.wse.heaExc.port_b2.p", 1, 5, 5652, 0)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.vol.m", "Mass of the component [kg]",\
 "chiWSE.wse.heaExc.thrWayVal.vol.dynBal.m", 1, 5, 4692, 0)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.rho_start", "Density, used to compute start and guess values [kg/m3|g/cm3]",\
 2531, 995.586, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.state_default.p", \
"Absolute pressure of medium [Pa|bar]", 2532, 300000.0, 0.0,100000000.0,100000.0,\
0,2561)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.state_default.T", \
"Temperature of medium [K;degC]", 2533, 293.15, 1.0,10000.0,300.0,0,2561)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.rho_default", "Density, used to compute fluid mass [kg/m3|g/cm3]",\
 4689, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.state_start.p", \
"Absolute pressure of medium [Pa|bar]", 2534, 300000.0, 0.0,100000000.0,100000.0,\
0,2561)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.state_start.T", \
"Temperature of medium [K;degC]", 2535, 293.15, 1.0,10000.0,300.0,0,2561)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.useSteadyStateTwoPort", \
"Flag, true if the model has two ports only and uses a steady state balance [:#(type=Boolean)]",\
 2536, false, 0.0,0.0,0.0,0,2563)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.vol.hOut_internal", "Internal connector for leaving temperature of the component [J/kg]",\
 "chiWSE.wse.port_b2.h_outflow", 1, 5, 5643, 1024)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.vol.preTem.port.T", "Port temperature [K;degC]",\
 "chiWSE.wse.heaExc.thrWayVal.vol.T", 1, 5, 5700, 1028)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.preTem.port.Q_flow", \
"Heat flow rate (positive if flowing from outside into the component) [W]", 2537,\
 0.0, 0.0,0.0,0.0,0,2825)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.vol.preTem.T", "[K;]", \
"chiWSE.wse.heaExc.thrWayVal.vol.T", 1, 5, 5700, 1024)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.vol.portT.y", "Value of Real output [K;]",\
 "chiWSE.wse.heaExc.thrWayVal.vol.T", 1, 5, 5700, 1024)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.heaFloSen.Q_flow", \
"Heat flow from port_a to port_b as output signal [W]", 2538, 0.0, 0.0,0.0,0.0,0,2561)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.vol.heaFloSen.port_a.T", \
"Port temperature [K;degC]", "chiWSE.wse.heaExc.thrWayVal.vol.T", 1, 5, 5700, 1028)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.heaFloSen.port_a.Q_flow", \
"Heat flow rate (positive if flowing from outside into the component) [W]", 2539,\
 0.0, 0.0,0.0,0.0,0,2825)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.vol.heaFloSen.port_b.T", \
"Port temperature [K;degC]", "chiWSE.wse.heaExc.thrWayVal.vol.T", 1, 5, 5700, 1028)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.heaFloSen.port_b.Q_flow", \
"Heat flow rate (positive if flowing from outside into the component) [W]", 2540,\
 0.0, 0.0,0.0,0.0,0,2825)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.use_C_flow", "Set to true to enable input connector for trace substance [:#(type=Boolean)]",\
 2541, false, 0.0,0.0,0.0,0,515)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.vol.heatPort.T", "Port temperature [K;degC]",\
 "chiWSE.wse.heaExc.thrWayVal.vol.T", 1, 5, 5700, 4)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.heatPort.Q_flow", \
"Heat flow rate (positive if flowing from outside into the component) [W]", 2542,\
 0.0, 0.0,0.0,0.0,0,777)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.tau", "Time constant at nominal flow [s]",\
 2543, 10, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.V_nominal", "Volume of delay element [m3]",\
 4690, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.energyDynamics", \
"Type of energy balance: dynamic (3 initialization options) or steady state [:#(type=Modelica.Fluid.Types.Dynamics)]",\
 2544, 2, 1.0,4.0,0.0,0,2565)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.massDynamics", \
"Type of mass balance: dynamic (3 initialization options) or steady state, must be steady state if energyDynamics is steady state [:#(type=Modelica.Fluid.Types.Dynamics)]",\
 2545, 2, 1.0,4.0,0.0,0,2565)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.substanceDynamics", \
"Type of independent mass fraction balance: dynamic (3 initialization options) or steady state [:#(type=Modelica.Fluid.Types.Dynamics)]",\
 2546, 2, 1.0,4.0,0.0,0,2565)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.traceDynamics", \
"Type of trace substance balance: dynamic (3 initialization options) or steady state [:#(type=Modelica.Fluid.Types.Dynamics)]",\
 2547, 2, 1.0,4.0,0.0,0,2565)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.p_start", \
"Start value of pressure [Pa|bar]", 2548, 300000.0, 0.0,100000000.0,100000.0,0,2561)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.T_start", \
"Start value of temperature [K;degC]", 2549, 293.15, 1.0,10000.0,300.0,0,2561)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.X_start[1]", \
"Start value of mass fractions m_i/m [kg/kg]", 4691, 0.0, 0.0,1.0,0.1,0,2561)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.mSenFac", \
"Factor for scaling the sensible thermal mass of the volume [1]", 2550, 1.0, 1.0,\
1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.wrongEnergyMassBalanceConfiguration",\
 "True if configuration of energy and mass balance is wrong. [:#(type=Boolean)]",\
 2551, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.initialize_p", \
"= true to set up initial equations for pressure [:#(type=Boolean)]", 2552, \
false, 0.0,0.0,0.0,0,1539)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.simplify_mWat_flow", \
"Set to true to cause port_a.m_flow + port_b.m_flow = 0 even if mWat_flow is non-zero. Used only if Medium.nX > 1 [:#(type=Boolean)]",\
 2553, true, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.nPorts", \
"Number of ports [:#(type=Integer)]", 2554, 3, 0.0,0.0,0.0,0,2565)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.use_mWat_flow", \
"Set to true to enable input connector for moisture mass flow rate [:#(type=Boolean)]",\
 2555, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.use_C_flow", \
"Set to true to enable input connector for trace substance [:#(type=Boolean)]", 2556,\
 false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.Q_flow", \
"Sensible plus latent heat flow rate transferred into the medium [W]", 2557, 0.0,\
 0.0,0.0,0.0,0,2561)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.hOut", "Leaving specific enthalpy of the component [J/kg]",\
 "chiWSE.wse.port_b2.h_outflow", 1, 5, 5643, 1024)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.UOut", "Internal energy of the component [J]",\
 "chiWSE.wse.heaExc.thrWayVal.vol.dynBal.U", 1, 1, 57, 1024)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.mOut", "Mass of the component [kg]",\
 "chiWSE.wse.heaExc.thrWayVal.vol.dynBal.m", 1, 5, 4692, 1024)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.ports[1].m_flow", \
"Mass flow rate from the connection point into the component [kg/s]", \
"chiWSE.wse.heaExc.hex.port_a2.m_flow", 1, 5, 5658, 1156)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.ports[1].p", \
"Thermodynamic pressure in the connection point [Pa|bar]", "chiWSE.wse.heaExc.port_b2.p", 1,\
 5, 5652, 1028)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.ports[1].h_outflow", \
"Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "chiWSE.wse.port_b2.h_outflow", 1, 5, 5643, 1028)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.ports[2].m_flow", \
"Mass flow rate from the connection point into the component [kg/s]", \
"chiWSE.wse.port_b2.m_flow", 1, 5, 5641, 1156)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.ports[2].p", \
"Thermodynamic pressure in the connection point [Pa|bar]", "chiWSE.wse.heaExc.port_b2.p", 1,\
 5, 5652, 1028)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.ports[2].h_outflow", \
"Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "chiWSE.wse.port_b2.h_outflow", 1, 5, 5643, 1028)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.ports[3].m_flow", \
"Mass flow rate from the connection point into the component [kg/s]", \
"chiWSE.wse.heaExc.thrWayVal.port_3.m_flow", 1, 5, 5691, 1156)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.ports[3].p", \
"Thermodynamic pressure in the connection point [Pa|bar]", "chiWSE.wse.heaExc.port_b2.p", 1,\
 5, 5652, 1028)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.ports[3].h_outflow", \
"Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "chiWSE.wse.port_b2.h_outflow", 1, 5, 5643, 1028)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.medium.preferredMediumStates",\
 "= true if StateSelect.prefer shall be used for the independent property variables of the medium [:#(type=Boolean)]",\
 2558, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.medium.standardOrderComponents",\
 "If true, and reducedX = true, the last element of X will be computed from the other ones [:#(type=Boolean)]",\
 2559, true, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.medium.d", \
"Density of medium [kg/m3|g/cm3]", 2560, 995.586, 0.0,1.7976931348623157E+308,\
0.0,0,2561)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.medium.T", \
"Temperature of medium [K;degC]", 5701, 293.15, 1.0,10000.0,300.0,0,2560)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.medium.p", \
"Absolute pressure of medium [Pa|bar]", "chiWSE.wse.heaExc.port_b2.p", 1, 5, 5652,\
 1024)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.medium.h", \
"Specific enthalpy of medium [J/kg]", "chiWSE.wse.port_b2.h_outflow", 1, 5, 5643,\
 1024)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.medium.u", \
"Specific internal energy of medium [J/kg]", "chiWSE.wse.port_b2.h_outflow", 1, 5,\
 5643, 1024)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.medium.X[1]", \
"Mass fractions (= (component mass)/total mass  m_i/m) [1]", 2561, 1, 0.0,1.0,\
0.0,0,2561)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.medium.R_s", \
"Gas constant (of mixture if applicable) [J/(kg.K)]", 2562, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.medium.MM", \
"Molar mass (of mixture or single fluid) [kg/mol]", 2563, 0.018015268, 0.0,\
1.7976931348623157E+308,0.0,0,2561)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.medium.state.p", \
"Absolute pressure of medium [Pa|bar]", "chiWSE.wse.heaExc.port_b2.p", 1, 5, 5652,\
 1024)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.medium.state.T", \
"Temperature of medium [K;degC]", "chiWSE.wse.heaExc.thrWayVal.vol.dynBal.medium.T", 1,\
 5, 5701, 1024)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.medium.T_degC", \
"Temperature of medium in [degC] [degC;]", 5702, 0.0, 0.0,0.0,0.0,0,2560)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.medium.p_bar", \
"Absolute pressure of medium in [bar] [bar]", 5703, 0.0, 0.0,0.0,0.0,0,2560)
DeclareState("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.U", "Internal energy of fluid [J]",\
 57, 0.0, 0.0,0.0,100000.0,0,2592)
DeclareDerivative("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.der(U)", \
"der(Internal energy of fluid) [W]", 57, 0.0, 0.0,0.0,0.0,0,2560)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.m", "Mass of fluid [kg]",\
 4692, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.der(m)", \
"der(Mass of fluid) [kg/s]", 2564, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.mb_flow", \
"Mass flows across boundaries [kg/s]", 2565, 0.0, 0.0,0.0,0.0,0,2561)
DeclareAlias2("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.Hb_flow", "Enthalpy flow across boundaries or energy source/sink [W]",\
 "chiWSE.wse.heaExc.thrWayVal.vol.dynBal.der(U)", 1, 6, 57, 1024)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.fluidVolume", \
"Volume [m3]", 4693, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.CSen", "Aditional heat capacity for implementing mFactor [J/K]",\
 2566, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.ports_H_flow[1]", "[W]",\
 5704, 0.0, -100000000.0,100000000.0,1000.0,0,2560)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.ports_H_flow[2]", "[W]",\
 5705, 0.0, -100000000.0,100000000.0,1000.0,0,2560)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.ports_H_flow[3]", "[W]",\
 5706, 0.0, -100000000.0,100000000.0,1000.0,0,2560)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.cp_default", \
"Heat capacity, to compute additional dry mass [J/(kg.K)]", 2567, 4184, 0.0,0.0,\
0.0,0,2561)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.rho_start", \
"Density, used to compute fluid mass [kg/m3|g/cm3]", 2568, 995.586, 0.0,\
1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.computeCSen", \
"[:#(type=Boolean)]", 2569, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.state_default.p", \
"Absolute pressure of medium [Pa|bar]", 2570, 300000.0, 0.0,100000000.0,100000.0,\
0,2561)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.state_default.T", \
"Temperature of medium [K;degC]", 2571, 293.15, 1.0,10000.0,300.0,0,2561)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.rho_default", \
"Density, used to compute fluid mass [kg/m3|g/cm3]", 2572, 995.586, 0.0,\
1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.hStart", \
"Start value for specific enthalpy [J/kg]", 2573, 83680.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.dynBal._simplify_mWat_flow", \
"If true, then port_a.m_flow + port_b.m_flow = 0 even if mWat_flow is non-zero, and equations are simplified [:#(type=Boolean)]",\
 2574, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.wse.heaExc.thrWayVal.vol.dynBal.mWat_flow_internal", \
"Needed to connect to conditional connector [kg/s]", 2575, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.senTem.allowFlowReversal", "= false to simplify equations, assuming, but not enforcing, no flow reversal [:#(type=Boolean)]",\
 2576, true, 0.0,0.0,0.0,0,515)
DeclareAlias2("chiWSE.senTem.port_a.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.wse.port_b2.m_flow", -1, 5, 5641, 132)
DeclareAlias2("chiWSE.senTem.port_a.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "chiWSE.wse.port_b2.p", 1, 5, 5642, 4)
DeclareVariable("chiWSE.senTem.port_a.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 5707, 83680.0, -10000000000.0,10000000000.0,83680.0,0,520)
DeclareAlias2("chiWSE.senTem.port_b.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.wse.port_b2.m_flow", 1, 5, 5641, 132)
DeclareAlias2("chiWSE.senTem.port_b.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "chiWSE.wse.port_b2.p", 1, 5, 5642, 4)
DeclareAlias2("chiWSE.senTem.port_b.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "chiWSE.wse.port_b2.h_outflow", 1, 5, 5643, 4)
DeclareVariable("chiWSE.senTem.m_flow_nominal", "Nominal mass flow rate, used for regularization near zero flow [kg/s]",\
 2577, 292.9051855066175, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.senTem.m_flow_small", "For bi-directional flow, temperature is regularized in the region |m_flow| < m_flow_small (m_flow_small > 0 required) [kg/s]",\
 2578, 0.02929051855066175, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.senTem.tau", "Time constant at nominal flow rate (use tau=0 for steady-state sensor, but see user guide for potential problems) [s]",\
 2579, 1.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.senTem.initType", "Type of initialization (InitialState and InitialOutput are identical) [:#(type=Modelica.Blocks.Types.Init)]",\
 2580, 3, 1.0,4.0,0.0,0,517)
DeclareVariable("chiWSE.senTem.k", "Gain to take flow rate into account for sensor time constant [1]",\
 5708, 1, 0.0,0.0,0.0,0,2560)
DeclareVariable("chiWSE.senTem.dynamic", "Flag, true if the sensor is a dynamic sensor [:#(type=Boolean)]",\
 2581, true, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.senTem.mNor_flow", "Normalized mass flow rate [1]", 5709,\
 0.0, 0.0,0.0,0.0,0,2560)
DeclareVariable("chiWSE.senTem.tauInv", "Inverse of tau [s-1]", 2582, 1.0, \
0.0,0.0,0.0,0,2561)
DeclareState("chiWSE.senTem.T", "Temperature of the passing fluid [K;degC]", 58,\
 293.15, 200.0,1.7976931348623157E+308,300.0,0,544)
DeclareDerivative("chiWSE.senTem.der(T)", "der(Temperature of the passing fluid) [K/s]",\
 58, 0.0, 0.0,0.0,0.0,0,512)
DeclareVariable("chiWSE.senTem.T_start", "Initial or guess value of output (= state) [K;degC]",\
 2583, 293.15, 0.0,1.7976931348623157E+308,300.0,0,513)
DeclareVariable("chiWSE.senTem.transferHeat", "if true, temperature T converges towards TAmb when no flow [:#(type=Boolean)]",\
 2584, false, 0.0,0.0,0.0,0,515)
DeclareParameter("chiWSE.senTem.TAmb", "Fixed ambient temperature for heat transfer [K;degC]",\
 44284, 293.15, 0.0,1.7976931348623157E+308,300.0,0,560)
DeclareParameter("chiWSE.senTem.tauHeaTra", "Time constant for heat transfer, default 20 minutes [s]",\
 44285, 1200, 1.0,1.7976931348623157E+308,0.0,0,560)
DeclareVariable("chiWSE.senTem.tauHeaTraInv", "Dummy parameter to avoid division by tauHeaTra [1/s]",\
 4694, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.senTem.ratTau", "Ratio of tau [1]", 4695, 0.0, 0.0,0.0,\
0.0,0,2561)
DeclareVariable("chiWSE.senTem.TMed", "Medium temperature to which the sensor is exposed [K;degC]",\
 5710, 293.15, 1.0,10000.0,300.0,0,2560)
DeclareVariable("chiWSE.senTem.T_a_inflow", "Temperature of inflowing fluid at port_a [K;degC]",\
 5711, 293.15, 1.0,10000.0,300.0,0,2560)
DeclareVariable("chiWSE.senTem.T_b_inflow", "Temperature of inflowing fluid at port_b, or T_a_inflow if uni-directional flow [K;degC]",\
 5712, 293.15, 1.0,10000.0,300.0,0,2560)
DeclareVariable("chiWSE.spl1.energyDynamics", "Type of energy balance: dynamic (3 initialization options) or steady state [:#(type=Modelica.Fluid.Types.Dynamics)]",\
 2585, 4, 1.0,4.0,0.0,0,517)
DeclareVariable("chiWSE.spl1.massDynamics", "Type of mass balance: dynamic (3 initialization options) or steady state, must be steady state if energyDynamics is steady state [:#(type=Modelica.Fluid.Types.Dynamics)]",\
 2586, 4, 1.0,4.0,0.0,0,517)
DeclareVariable("chiWSE.spl1.substanceDynamics", "Type of independent mass fraction balance: dynamic (3 initialization options) or steady state [:#(type=Modelica.Fluid.Types.Dynamics)]",\
 2587, 4, 1.0,4.0,0.0,0,517)
DeclareVariable("chiWSE.spl1.traceDynamics", "Type of trace substance balance: dynamic (3 initialization options) or steady state [:#(type=Modelica.Fluid.Types.Dynamics)]",\
 2588, 4, 1.0,4.0,0.0,0,517)
DeclareParameter("chiWSE.spl1.p_start", "Start value of pressure [Pa|bar]", 44286,\
 300000, 0.0,100000000.0,100000.0,0,560)
DeclareParameter("chiWSE.spl1.T_start", "Start value of temperature [K;degC]", 44287,\
 293.15, 1.0,10000.0,300.0,0,560)
DeclareParameter("chiWSE.spl1.X_start[1]", "Start value of mass fractions m_i/m [kg/kg]",\
 44288, 1, 0.0,1.0,0.1,0,560)
DeclareVariable("chiWSE.spl1.mSenFac", "Factor for scaling the sensible thermal mass of the volume",\
 2589, 1, 1.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.spl1.wrongEnergyMassBalanceConfiguration", \
"True if configuration of energy and mass balance is wrong. [:#(type=Boolean)]",\
 2590, false, 0.0,0.0,0.0,0,2563)
DeclareAlias2("chiWSE.spl1.port_1.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "pumWater.motSpe.y", 1, 1, 35, 132)
DeclareAlias2("chiWSE.spl1.port_1.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "pumWater.port_b.p", 1, 5, 5386, 4)
DeclareAlias2("chiWSE.spl1.port_1.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "senCondenserFlow.port_a.h_outflow", 1, 5, 5410, 4)
DeclareAlias2("chiWSE.spl1.port_2.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.wse.port_a1.m_flow", -1, 5, 5636, 132)
DeclareAlias2("chiWSE.spl1.port_2.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "pumWater.port_b.p", 1, 5, 5386, 4)
DeclareVariable("chiWSE.spl1.port_2.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 5713, 83680.0, -10000000000.0,10000000000.0,83680.0,0,520)
DeclareAlias2("chiWSE.spl1.port_3.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.chiPar.port_a1.m_flow", -1, 5, 5588, 132)
DeclareAlias2("chiWSE.spl1.port_3.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "pumWater.port_b.p", 1, 5, 5386, 4)
DeclareVariable("chiWSE.spl1.port_3.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 5714, 83680.0, -10000000000.0,10000000000.0,83680.0,0,520)
DeclareParameter("chiWSE.spl1.tau", "Time constant at nominal flow for dynamic energy and momentum balance [s]",\
 44289, 10, 0.0,0.0,0.0,0,560)
DeclareVariable("chiWSE.spl1.mDyn_flow_nominal", "Nominal mass flow rate for dynamic momentum and energy balance [kg/s]",\
 2591, 292.9051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.spl1.from_dp", "= true, use m_flow = f(dp) else dp = f(m_flow) [:#(type=Boolean)]",\
 2592, true, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.spl1.portFlowDirection_1", "Flow direction for port_1 [:#(type=Modelica.Fluid.Types.PortFlowDirection)]",\
 2593, 3, 1.0,3.0,0.0,0,517)
DeclareVariable("chiWSE.spl1.portFlowDirection_2", "Flow direction for port_2 [:#(type=Modelica.Fluid.Types.PortFlowDirection)]",\
 2594, 3, 1.0,3.0,0.0,0,517)
DeclareVariable("chiWSE.spl1.portFlowDirection_3", "Flow direction for port_3 [:#(type=Modelica.Fluid.Types.PortFlowDirection)]",\
 2595, 3, 1.0,3.0,0.0,0,517)
DeclareVariable("chiWSE.spl1.verifyFlowReversal", "=true, to assert that the flow does not reverse when portFlowDirection_* does not equal Bidirectional [:#(type=Boolean)]",\
 2596, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.spl1.m_flow_small", "Small mass flow rate for checking flow reversal [kg/s]",\
 2597, 0.02929051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.spl1.res1.allowFlowReversal", "= false to simplify equations, assuming, but not enforcing, no flow reversal [:#(type=Boolean)]",\
 2598, true, 0.0,0.0,0.0,0,515)
DeclareAlias2("chiWSE.spl1.res1.port_a.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "pumWater.motSpe.y", 1, 1, 35, 132)
DeclareAlias2("chiWSE.spl1.res1.port_a.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "pumWater.port_b.p", 1, 5, 5386, 4)
DeclareAlias2("chiWSE.spl1.res1.port_a.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "senCondenserFlow.port_a.h_outflow", 1, 5, 5410, 4)
DeclareAlias2("chiWSE.spl1.res1.port_b.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "pumWater.motSpe.y", -1, 1, 35, 132)
DeclareAlias2("chiWSE.spl1.res1.port_b.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "pumWater.port_b.p", 1, 5, 5386, 4)
DeclareAlias2("chiWSE.spl1.res1.port_b.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "pumWater.port_b.h_outflow", 1, 5, 5387, 4)
DeclareVariable("chiWSE.spl1.res1.m_flow_nominal", "Nominal mass flow rate [kg/s]",\
 2599, 292.9051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.spl1.res1.m_flow_small", "Small mass flow rate for regularization of zero flow [kg/s]",\
 2600, 0.02929051855066175, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.spl1.res1.show_T", "= true, if actual temperature at port is computed [:#(type=Boolean)]",\
 2601, false, 0.0,0.0,0.0,0,1539)
DeclareAlias2("chiWSE.spl1.res1.m_flow", "Mass flow rate from port_a to port_b (m_flow > 0 is design flow direction) [kg/s]",\
 "pumWater.motSpe.y", 1, 1, 35, 0)
DeclareVariable("chiWSE.spl1.res1.dp", "Pressure difference between port_a and port_b [Pa|Pa]",\
 2602, 0, 0.0,0.0,1.0,0,513)
DeclareVariable("chiWSE.spl1.res1._m_flow_start", "Start value for m_flow, used to avoid a warning if not set in m_flow, and to avoid m_flow.start in parameter window [kg/s]",\
 2603, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res1._dp_start", "Start value for dp, used to avoid a warning if not set in dp, and to avoid dp.start in parameter window [Pa|Pa]",\
 2604, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res1.homotopyInitialization", "= true, use homotopy method [:#(type=Boolean)]",\
 2605, true, 0.0,0.0,0.0,0,1539)
DeclareVariable("chiWSE.spl1.res1.from_dp", "= true, use m_flow = f(dp) else dp = f(m_flow) [:#(type=Boolean)]",\
 2606, true, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.spl1.res1.n", "Flow exponent, n=1 for laminar, n=2 for turbulent",\
 2607, 2.0, 1.0,2.0,0.0,0,513)
DeclareVariable("chiWSE.spl1.res1.dp_nominal", "Pressure drop at nominal mass flow rate [Pa|Pa]",\
 2608, 0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.spl1.res1.linearized", "= true, use linear relation between m_flow and dp for any flow rate [:#(type=Boolean)]",\
 2609, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.spl1.res1.m_flow_turbulent", "Turbulent flow if |m_flow| >= m_flow_turbulent [kg/s]",\
 2610, 0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareParameter("chiWSE.spl1.res1.sta_default.p", "Absolute pressure of medium [Pa|bar]",\
 44290, 300000.0, 0.0,100000000.0,100000.0,0,2608)
DeclareParameter("chiWSE.spl1.res1.sta_default.T", "Temperature of medium [K;degC]",\
 44291, 293.15, 1.0,10000.0,300.0,0,2608)
DeclareVariable("chiWSE.spl1.res1.eta_default", "Dynamic viscosity, used to compute transition to turbulent flow regime [Pa.s]",\
 2611, 0.001, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res1.m_flow_nominal_pos", "Absolute value of nominal flow rate [kg/s]",\
 2612, 292.9051855066175, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res1.dp_nominal_pos", "Absolute value of nominal pressure difference [Pa|Pa]",\
 2613, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res1.deltaM", "Fraction of nominal mass flow rate where transition to turbulent occurs [1]",\
 2614, 0.3, 1E-06,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.spl1.res1.k", "Flow coefficient, k=m_flow/dp^(1/n)", 2615,\
 0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.spl1.res1.disableComputeFlowResistance_internal", \
"=false to disable computation of flow resistance [:#(type=Boolean)]", 2616, \
false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.spl1.res1.computeFlowResistance", "Flag to enable/disable computation of flow resistance [:#(type=Boolean)]",\
 2617, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.spl1.res1.coeM", "Precomputed coefficient for linearized or fully laminar flow [kg/(s.Pa)]",\
 2618, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res1.coeP", "Precomputed coefficient for linearized or fully laminar flow [s.Pa/kg]",\
 2619, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res1.fullyTurbulent", "If true, fully turbulent, simpler model, is used [:#(type=Boolean)]",\
 2620, true, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.spl1.res1.fullyLaminar", "If true, fully turbulent, simpler model, is used [:#(type=Boolean)]",\
 2621, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.spl1.res1.computePowerLaw", "Flag, true if the power law model coefficients need to be computed [:#(type=Boolean)]",\
 2622, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.spl1.res1.dp_turbulent", "Pressure difference where turbulent flow occurs [Pa|Pa]",\
 4696, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res1.m", "Flow exponent for the pressure drop", 4697,\
 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res1.a1", "Polynomial coefficient for regularized implementation of flow resistance",\
 4698, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res1.a3", "Polynomial coefficient for regularized implementation of flow resistance",\
 4699, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res1.a5", "Polynomial coefficient for regularized implementation of flow resistance",\
 4700, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res1.C", "Coefficient 1/k^n, based on the definition k = m_flow / dp^(1/n)",\
 4701, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res1.b1", "Polynomial coefficient for regularized implementation of flow resistance",\
 4702, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res1.b3", "Polynomial coefficient for regularized implementation of flow resistance",\
 4703, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res1.b5", "Polynomial coefficient for regularized implementation of flow resistance",\
 4704, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res2.allowFlowReversal", "= false to simplify equations, assuming, but not enforcing, no flow reversal [:#(type=Boolean)]",\
 2623, true, 0.0,0.0,0.0,0,515)
DeclareAlias2("chiWSE.spl1.res2.port_a.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.wse.port_a1.m_flow", -1, 5, 5636, 132)
DeclareAlias2("chiWSE.spl1.res2.port_a.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "pumWater.port_b.p", 1, 5, 5386, 4)
DeclareAlias2("chiWSE.spl1.res2.port_a.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "chiWSE.spl1.port_2.h_outflow", 1, 5, 5713, 4)
DeclareAlias2("chiWSE.spl1.res2.port_b.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.wse.port_a1.m_flow", 1, 5, 5636, 132)
DeclareAlias2("chiWSE.spl1.res2.port_b.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "pumWater.port_b.p", 1, 5, 5386, 4)
DeclareAlias2("chiWSE.spl1.res2.port_b.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "chiWSE.wse.port_a1.h_outflow", 1, 5, 5637, 4)
DeclareVariable("chiWSE.spl1.res2.m_flow_nominal", "Nominal mass flow rate [kg/s]",\
 2624, -292.9051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.spl1.res2.m_flow_small", "Small mass flow rate for regularization of zero flow [kg/s]",\
 2625, 0.02929051855066175, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.spl1.res2.show_T", "= true, if actual temperature at port is computed [:#(type=Boolean)]",\
 2626, false, 0.0,0.0,0.0,0,1539)
DeclareAlias2("chiWSE.spl1.res2.m_flow", "Mass flow rate from port_a to port_b (m_flow > 0 is design flow direction) [kg/s]",\
 "chiWSE.wse.port_a1.m_flow", -1, 5, 5636, 0)
DeclareVariable("chiWSE.spl1.res2.dp", "Pressure difference between port_a and port_b [Pa|Pa]",\
 2627, 0, 0.0,0.0,1.0,0,513)
DeclareVariable("chiWSE.spl1.res2._m_flow_start", "Start value for m_flow, used to avoid a warning if not set in m_flow, and to avoid m_flow.start in parameter window [kg/s]",\
 2628, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res2._dp_start", "Start value for dp, used to avoid a warning if not set in dp, and to avoid dp.start in parameter window [Pa|Pa]",\
 2629, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res2.homotopyInitialization", "= true, use homotopy method [:#(type=Boolean)]",\
 2630, true, 0.0,0.0,0.0,0,1539)
DeclareVariable("chiWSE.spl1.res2.from_dp", "= true, use m_flow = f(dp) else dp = f(m_flow) [:#(type=Boolean)]",\
 2631, true, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.spl1.res2.n", "Flow exponent, n=1 for laminar, n=2 for turbulent",\
 2632, 2.0, 1.0,2.0,0.0,0,513)
DeclareVariable("chiWSE.spl1.res2.dp_nominal", "Pressure drop at nominal mass flow rate [Pa|Pa]",\
 2633, 0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.spl1.res2.linearized", "= true, use linear relation between m_flow and dp for any flow rate [:#(type=Boolean)]",\
 2634, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.spl1.res2.m_flow_turbulent", "Turbulent flow if |m_flow| >= m_flow_turbulent [kg/s]",\
 2635, 0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareParameter("chiWSE.spl1.res2.sta_default.p", "Absolute pressure of medium [Pa|bar]",\
 44292, 300000.0, 0.0,100000000.0,100000.0,0,2608)
DeclareParameter("chiWSE.spl1.res2.sta_default.T", "Temperature of medium [K;degC]",\
 44293, 293.15, 1.0,10000.0,300.0,0,2608)
DeclareVariable("chiWSE.spl1.res2.eta_default", "Dynamic viscosity, used to compute transition to turbulent flow regime [Pa.s]",\
 2636, 0.001, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res2.m_flow_nominal_pos", "Absolute value of nominal flow rate [kg/s]",\
 2637, 292.9051855066175, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res2.dp_nominal_pos", "Absolute value of nominal pressure difference [Pa|Pa]",\
 2638, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res2.deltaM", "Fraction of nominal mass flow rate where transition to turbulent occurs [1]",\
 2639, 0.3, 1E-06,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.spl1.res2.k", "Flow coefficient, k=m_flow/dp^(1/n)", 2640,\
 0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.spl1.res2.disableComputeFlowResistance_internal", \
"=false to disable computation of flow resistance [:#(type=Boolean)]", 2641, \
false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.spl1.res2.computeFlowResistance", "Flag to enable/disable computation of flow resistance [:#(type=Boolean)]",\
 2642, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.spl1.res2.coeM", "Precomputed coefficient for linearized or fully laminar flow [kg/(s.Pa)]",\
 2643, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res2.coeP", "Precomputed coefficient for linearized or fully laminar flow [s.Pa/kg]",\
 2644, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res2.fullyTurbulent", "If true, fully turbulent, simpler model, is used [:#(type=Boolean)]",\
 2645, true, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.spl1.res2.fullyLaminar", "If true, fully turbulent, simpler model, is used [:#(type=Boolean)]",\
 2646, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.spl1.res2.computePowerLaw", "Flag, true if the power law model coefficients need to be computed [:#(type=Boolean)]",\
 2647, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.spl1.res2.dp_turbulent", "Pressure difference where turbulent flow occurs [Pa|Pa]",\
 4705, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res2.m", "Flow exponent for the pressure drop", 4706,\
 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res2.a1", "Polynomial coefficient for regularized implementation of flow resistance",\
 4707, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res2.a3", "Polynomial coefficient for regularized implementation of flow resistance",\
 4708, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res2.a5", "Polynomial coefficient for regularized implementation of flow resistance",\
 4709, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res2.C", "Coefficient 1/k^n, based on the definition k = m_flow / dp^(1/n)",\
 4710, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res2.b1", "Polynomial coefficient for regularized implementation of flow resistance",\
 4711, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res2.b3", "Polynomial coefficient for regularized implementation of flow resistance",\
 4712, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res2.b5", "Polynomial coefficient for regularized implementation of flow resistance",\
 4713, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res3.allowFlowReversal", "= false to simplify equations, assuming, but not enforcing, no flow reversal [:#(type=Boolean)]",\
 2648, true, 0.0,0.0,0.0,0,515)
DeclareAlias2("chiWSE.spl1.res3.port_a.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.chiPar.port_a1.m_flow", -1, 5, 5588, 132)
DeclareAlias2("chiWSE.spl1.res3.port_a.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "pumWater.port_b.p", 1, 5, 5386, 4)
DeclareAlias2("chiWSE.spl1.res3.port_a.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "chiWSE.spl1.port_3.h_outflow", 1, 5, 5714, 4)
DeclareAlias2("chiWSE.spl1.res3.port_b.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.chiPar.port_a1.m_flow", 1, 5, 5588, 132)
DeclareAlias2("chiWSE.spl1.res3.port_b.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "pumWater.port_b.p", 1, 5, 5386, 4)
DeclareAlias2("chiWSE.spl1.res3.port_b.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "chiWSE.chiPar.port_a1.h_outflow", 1, 5, 5589, 4)
DeclareVariable("chiWSE.spl1.res3.m_flow_nominal", "Nominal mass flow rate [kg/s]",\
 2649, -292.9051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.spl1.res3.m_flow_small", "Small mass flow rate for regularization of zero flow [kg/s]",\
 2650, 0.02929051855066175, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.spl1.res3.show_T", "= true, if actual temperature at port is computed [:#(type=Boolean)]",\
 2651, false, 0.0,0.0,0.0,0,1539)
DeclareAlias2("chiWSE.spl1.res3.m_flow", "Mass flow rate from port_a to port_b (m_flow > 0 is design flow direction) [kg/s]",\
 "chiWSE.chiPar.port_a1.m_flow", -1, 5, 5588, 0)
DeclareVariable("chiWSE.spl1.res3.dp", "Pressure difference between port_a and port_b [Pa|Pa]",\
 2652, 0, 0.0,0.0,1.0,0,513)
DeclareVariable("chiWSE.spl1.res3._m_flow_start", "Start value for m_flow, used to avoid a warning if not set in m_flow, and to avoid m_flow.start in parameter window [kg/s]",\
 2653, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res3._dp_start", "Start value for dp, used to avoid a warning if not set in dp, and to avoid dp.start in parameter window [Pa|Pa]",\
 2654, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res3.homotopyInitialization", "= true, use homotopy method [:#(type=Boolean)]",\
 2655, true, 0.0,0.0,0.0,0,1539)
DeclareVariable("chiWSE.spl1.res3.from_dp", "= true, use m_flow = f(dp) else dp = f(m_flow) [:#(type=Boolean)]",\
 2656, true, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.spl1.res3.n", "Flow exponent, n=1 for laminar, n=2 for turbulent",\
 2657, 2.0, 1.0,2.0,0.0,0,513)
DeclareVariable("chiWSE.spl1.res3.dp_nominal", "Pressure drop at nominal mass flow rate [Pa|Pa]",\
 2658, 0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.spl1.res3.linearized", "= true, use linear relation between m_flow and dp for any flow rate [:#(type=Boolean)]",\
 2659, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.spl1.res3.m_flow_turbulent", "Turbulent flow if |m_flow| >= m_flow_turbulent [kg/s]",\
 2660, 0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareParameter("chiWSE.spl1.res3.sta_default.p", "Absolute pressure of medium [Pa|bar]",\
 44294, 300000.0, 0.0,100000000.0,100000.0,0,2608)
DeclareParameter("chiWSE.spl1.res3.sta_default.T", "Temperature of medium [K;degC]",\
 44295, 293.15, 1.0,10000.0,300.0,0,2608)
DeclareVariable("chiWSE.spl1.res3.eta_default", "Dynamic viscosity, used to compute transition to turbulent flow regime [Pa.s]",\
 2661, 0.001, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res3.m_flow_nominal_pos", "Absolute value of nominal flow rate [kg/s]",\
 2662, 292.9051855066175, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res3.dp_nominal_pos", "Absolute value of nominal pressure difference [Pa|Pa]",\
 2663, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res3.deltaM", "Fraction of nominal mass flow rate where transition to turbulent occurs [1]",\
 2664, 0.3, 1E-06,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.spl1.res3.k", "Flow coefficient, k=m_flow/dp^(1/n)", 2665,\
 0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.spl1.res3.disableComputeFlowResistance_internal", \
"=false to disable computation of flow resistance [:#(type=Boolean)]", 2666, \
false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.spl1.res3.computeFlowResistance", "Flag to enable/disable computation of flow resistance [:#(type=Boolean)]",\
 2667, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.spl1.res3.coeM", "Precomputed coefficient for linearized or fully laminar flow [kg/(s.Pa)]",\
 2668, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res3.coeP", "Precomputed coefficient for linearized or fully laminar flow [s.Pa/kg]",\
 2669, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res3.fullyTurbulent", "If true, fully turbulent, simpler model, is used [:#(type=Boolean)]",\
 2670, true, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.spl1.res3.fullyLaminar", "If true, fully turbulent, simpler model, is used [:#(type=Boolean)]",\
 2671, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.spl1.res3.computePowerLaw", "Flag, true if the power law model coefficients need to be computed [:#(type=Boolean)]",\
 2672, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.spl1.res3.dp_turbulent", "Pressure difference where turbulent flow occurs [Pa|Pa]",\
 4714, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res3.m", "Flow exponent for the pressure drop", 4715,\
 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res3.a1", "Polynomial coefficient for regularized implementation of flow resistance",\
 4716, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res3.a3", "Polynomial coefficient for regularized implementation of flow resistance",\
 4717, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res3.a5", "Polynomial coefficient for regularized implementation of flow resistance",\
 4718, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res3.C", "Coefficient 1/k^n, based on the definition k = m_flow / dp^(1/n)",\
 4719, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res3.b1", "Polynomial coefficient for regularized implementation of flow resistance",\
 4720, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res3.b3", "Polynomial coefficient for regularized implementation of flow resistance",\
 4721, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.res3.b5", "Polynomial coefficient for regularized implementation of flow resistance",\
 4722, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl1.have_controlVolume", "Boolean flag used to remove conditional components [:#(type=Boolean)]",\
 2673, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.spl1.port_internal.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 2674, 0.0, -100000.0,100000.0,0.0,0,2825)
DeclareAlias2("chiWSE.spl1.port_internal.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "pumWater.port_b.p", 1, 5, 5386, 1028)
DeclareVariable("chiWSE.spl1.port_internal.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 5715, 0.0, -10000000000.0,10000000000.0,1000000.0,0,2568)
DeclareVariable("chiWSE.spl1.homotopyInitialization", "= true, use homotopy method [:#(type=Boolean)]",\
 2675, true, 0.0,0.0,0.0,0,1539)
DeclareVariable("chiWSE.spl1.m_flow_nominal[1]", "Mass flow rate. Set negative at outflowing ports. [kg/s]",\
 2676, 292.9051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.spl1.m_flow_nominal[2]", "Mass flow rate. Set negative at outflowing ports. [kg/s]",\
 2677, -292.9051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.spl1.m_flow_nominal[3]", "Mass flow rate. Set negative at outflowing ports. [kg/s]",\
 2678, -292.9051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.spl1.dp_nominal[1]", "Pressure drop at nominal mass flow rate, set to zero or negative number at outflowing ports. [Pa|Pa]",\
 2679, 0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.spl1.dp_nominal[2]", "Pressure drop at nominal mass flow rate, set to zero or negative number at outflowing ports. [Pa|Pa]",\
 2680, 0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.spl1.dp_nominal[3]", "Pressure drop at nominal mass flow rate, set to zero or negative number at outflowing ports. [Pa|Pa]",\
 2681, 0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.spl1.n", "Flow exponent, n=1 for laminar, n=2 for turbulent",\
 2682, 2, 1.0,2.0,0.0,0,513)
DeclareVariable("chiWSE.spl1.deltaM", "Fraction of nominal mass flow rate where transition to turbulent occurs [1]",\
 2683, 0.3, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.spl1.linearized", "= true, use linear relation between m_flow and dp for any flow rate [:#(type=Boolean)]",\
 2684, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.jun1.energyDynamics", "Type of energy balance: dynamic (3 initialization options) or steady state [:#(type=Modelica.Fluid.Types.Dynamics)]",\
 2685, 4, 1.0,4.0,0.0,0,517)
DeclareVariable("chiWSE.jun1.massDynamics", "Type of mass balance: dynamic (3 initialization options) or steady state, must be steady state if energyDynamics is steady state [:#(type=Modelica.Fluid.Types.Dynamics)]",\
 2686, 4, 1.0,4.0,0.0,0,517)
DeclareVariable("chiWSE.jun1.substanceDynamics", "Type of independent mass fraction balance: dynamic (3 initialization options) or steady state [:#(type=Modelica.Fluid.Types.Dynamics)]",\
 2687, 4, 1.0,4.0,0.0,0,517)
DeclareVariable("chiWSE.jun1.traceDynamics", "Type of trace substance balance: dynamic (3 initialization options) or steady state [:#(type=Modelica.Fluid.Types.Dynamics)]",\
 2688, 4, 1.0,4.0,0.0,0,517)
DeclareParameter("chiWSE.jun1.p_start", "Start value of pressure [Pa|bar]", 44296,\
 300000, 0.0,100000000.0,100000.0,0,560)
DeclareParameter("chiWSE.jun1.T_start", "Start value of temperature [K;degC]", 44297,\
 293.15, 1.0,10000.0,300.0,0,560)
DeclareParameter("chiWSE.jun1.X_start[1]", "Start value of mass fractions m_i/m [kg/kg]",\
 44298, 1, 0.0,1.0,0.1,0,560)
DeclareVariable("chiWSE.jun1.mSenFac", "Factor for scaling the sensible thermal mass of the volume",\
 2689, 1, 1.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.jun1.wrongEnergyMassBalanceConfiguration", \
"True if configuration of energy and mass balance is wrong. [:#(type=Boolean)]",\
 2690, false, 0.0,0.0,0.0,0,2563)
DeclareAlias2("chiWSE.jun1.port_1.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.chiPar.port_a1.m_flow", 1, 5, 5588, 132)
DeclareAlias2("chiWSE.jun1.port_1.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "resWater.port_a.p", 1, 5, 5507, 4)
DeclareVariable("chiWSE.jun1.port_1.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 5716, 83680.0, -10000000000.0,10000000000.0,83680.0,0,520)
DeclareAlias2("chiWSE.jun1.port_2.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "TWaterHot.port_a.m_flow", -1, 5, 5450, 132)
DeclareAlias2("chiWSE.jun1.port_2.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "resWater.port_a.p", 1, 5, 5507, 4)
DeclareAlias2("chiWSE.jun1.port_2.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "TWaterHot.port_b.h_outflow", 1, 5, 5453, 4)
DeclareAlias2("chiWSE.jun1.port_3.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.wse.port_a1.m_flow", 1, 5, 5636, 132)
DeclareAlias2("chiWSE.jun1.port_3.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "resWater.port_a.p", 1, 5, 5507, 4)
DeclareVariable("chiWSE.jun1.port_3.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 5717, 83680.0, -10000000000.0,10000000000.0,83680.0,0,520)
DeclareParameter("chiWSE.jun1.tau", "Time constant at nominal flow for dynamic energy and momentum balance [s]",\
 44299, 10, 0.0,0.0,0.0,0,560)
DeclareVariable("chiWSE.jun1.mDyn_flow_nominal", "Nominal mass flow rate for dynamic momentum and energy balance [kg/s]",\
 2691, 292.9051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.jun1.from_dp", "= true, use m_flow = f(dp) else dp = f(m_flow) [:#(type=Boolean)]",\
 2692, true, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.jun1.portFlowDirection_1", "Flow direction for port_1 [:#(type=Modelica.Fluid.Types.PortFlowDirection)]",\
 2693, 3, 1.0,3.0,0.0,0,517)
DeclareVariable("chiWSE.jun1.portFlowDirection_2", "Flow direction for port_2 [:#(type=Modelica.Fluid.Types.PortFlowDirection)]",\
 2694, 3, 1.0,3.0,0.0,0,517)
DeclareVariable("chiWSE.jun1.portFlowDirection_3", "Flow direction for port_3 [:#(type=Modelica.Fluid.Types.PortFlowDirection)]",\
 2695, 3, 1.0,3.0,0.0,0,517)
DeclareVariable("chiWSE.jun1.verifyFlowReversal", "=true, to assert that the flow does not reverse when portFlowDirection_* does not equal Bidirectional [:#(type=Boolean)]",\
 2696, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.jun1.m_flow_small", "Small mass flow rate for checking flow reversal [kg/s]",\
 2697, 0.02929051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.jun1.res1.allowFlowReversal", "= false to simplify equations, assuming, but not enforcing, no flow reversal [:#(type=Boolean)]",\
 2698, true, 0.0,0.0,0.0,0,515)
DeclareAlias2("chiWSE.jun1.res1.port_a.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.chiPar.port_a1.m_flow", 1, 5, 5588, 132)
DeclareAlias2("chiWSE.jun1.res1.port_a.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "resWater.port_a.p", 1, 5, 5507, 4)
DeclareAlias2("chiWSE.jun1.res1.port_a.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "chiWSE.jun1.port_1.h_outflow", 1, 5, 5716, 4)
DeclareAlias2("chiWSE.jun1.res1.port_b.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.chiPar.port_a1.m_flow", -1, 5, 5588, 132)
DeclareAlias2("chiWSE.jun1.res1.port_b.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "resWater.port_a.p", 1, 5, 5507, 4)
DeclareAlias2("chiWSE.jun1.res1.port_b.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "chiWSE.chiPar.port_a1.h_outflow", 1, 5, 5589, 4)
DeclareVariable("chiWSE.jun1.res1.m_flow_nominal", "Nominal mass flow rate [kg/s]",\
 2699, 292.9051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.jun1.res1.m_flow_small", "Small mass flow rate for regularization of zero flow [kg/s]",\
 2700, 0.02929051855066175, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.jun1.res1.show_T", "= true, if actual temperature at port is computed [:#(type=Boolean)]",\
 2701, false, 0.0,0.0,0.0,0,1539)
DeclareAlias2("chiWSE.jun1.res1.m_flow", "Mass flow rate from port_a to port_b (m_flow > 0 is design flow direction) [kg/s]",\
 "chiWSE.chiPar.port_a1.m_flow", 1, 5, 5588, 0)
DeclareVariable("chiWSE.jun1.res1.dp", "Pressure difference between port_a and port_b [Pa|Pa]",\
 2702, 0, 0.0,0.0,1.0,0,513)
DeclareVariable("chiWSE.jun1.res1._m_flow_start", "Start value for m_flow, used to avoid a warning if not set in m_flow, and to avoid m_flow.start in parameter window [kg/s]",\
 2703, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res1._dp_start", "Start value for dp, used to avoid a warning if not set in dp, and to avoid dp.start in parameter window [Pa|Pa]",\
 2704, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res1.homotopyInitialization", "= true, use homotopy method [:#(type=Boolean)]",\
 2705, true, 0.0,0.0,0.0,0,1539)
DeclareVariable("chiWSE.jun1.res1.from_dp", "= true, use m_flow = f(dp) else dp = f(m_flow) [:#(type=Boolean)]",\
 2706, true, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.jun1.res1.n", "Flow exponent, n=1 for laminar, n=2 for turbulent",\
 2707, 2.0, 1.0,2.0,0.0,0,513)
DeclareVariable("chiWSE.jun1.res1.dp_nominal", "Pressure drop at nominal mass flow rate [Pa|Pa]",\
 2708, 0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.jun1.res1.linearized", "= true, use linear relation between m_flow and dp for any flow rate [:#(type=Boolean)]",\
 2709, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.jun1.res1.m_flow_turbulent", "Turbulent flow if |m_flow| >= m_flow_turbulent [kg/s]",\
 2710, 0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareParameter("chiWSE.jun1.res1.sta_default.p", "Absolute pressure of medium [Pa|bar]",\
 44300, 300000.0, 0.0,100000000.0,100000.0,0,2608)
DeclareParameter("chiWSE.jun1.res1.sta_default.T", "Temperature of medium [K;degC]",\
 44301, 293.15, 1.0,10000.0,300.0,0,2608)
DeclareVariable("chiWSE.jun1.res1.eta_default", "Dynamic viscosity, used to compute transition to turbulent flow regime [Pa.s]",\
 2711, 0.001, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res1.m_flow_nominal_pos", "Absolute value of nominal flow rate [kg/s]",\
 2712, 292.9051855066175, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res1.dp_nominal_pos", "Absolute value of nominal pressure difference [Pa|Pa]",\
 2713, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res1.deltaM", "Fraction of nominal mass flow rate where transition to turbulent occurs [1]",\
 2714, 0.3, 1E-06,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.jun1.res1.k", "Flow coefficient, k=m_flow/dp^(1/n)", 2715,\
 0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.jun1.res1.disableComputeFlowResistance_internal", \
"=false to disable computation of flow resistance [:#(type=Boolean)]", 2716, \
false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.jun1.res1.computeFlowResistance", "Flag to enable/disable computation of flow resistance [:#(type=Boolean)]",\
 2717, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.jun1.res1.coeM", "Precomputed coefficient for linearized or fully laminar flow [kg/(s.Pa)]",\
 2718, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res1.coeP", "Precomputed coefficient for linearized or fully laminar flow [s.Pa/kg]",\
 2719, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res1.fullyTurbulent", "If true, fully turbulent, simpler model, is used [:#(type=Boolean)]",\
 2720, true, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.jun1.res1.fullyLaminar", "If true, fully turbulent, simpler model, is used [:#(type=Boolean)]",\
 2721, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.jun1.res1.computePowerLaw", "Flag, true if the power law model coefficients need to be computed [:#(type=Boolean)]",\
 2722, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.jun1.res1.dp_turbulent", "Pressure difference where turbulent flow occurs [Pa|Pa]",\
 4723, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res1.m", "Flow exponent for the pressure drop", 4724,\
 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res1.a1", "Polynomial coefficient for regularized implementation of flow resistance",\
 4725, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res1.a3", "Polynomial coefficient for regularized implementation of flow resistance",\
 4726, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res1.a5", "Polynomial coefficient for regularized implementation of flow resistance",\
 4727, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res1.C", "Coefficient 1/k^n, based on the definition k = m_flow / dp^(1/n)",\
 4728, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res1.b1", "Polynomial coefficient for regularized implementation of flow resistance",\
 4729, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res1.b3", "Polynomial coefficient for regularized implementation of flow resistance",\
 4730, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res1.b5", "Polynomial coefficient for regularized implementation of flow resistance",\
 4731, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res2.allowFlowReversal", "= false to simplify equations, assuming, but not enforcing, no flow reversal [:#(type=Boolean)]",\
 2723, true, 0.0,0.0,0.0,0,515)
DeclareAlias2("chiWSE.jun1.res2.port_a.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "TWaterHot.port_a.m_flow", -1, 5, 5450, 132)
DeclareAlias2("chiWSE.jun1.res2.port_a.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "resWater.port_a.p", 1, 5, 5507, 4)
DeclareAlias2("chiWSE.jun1.res2.port_a.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "TWaterHot.port_b.h_outflow", 1, 5, 5453, 4)
DeclareAlias2("chiWSE.jun1.res2.port_b.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "TWaterHot.port_a.m_flow", 1, 5, 5450, 132)
DeclareAlias2("chiWSE.jun1.res2.port_b.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "resWater.port_a.p", 1, 5, 5507, 4)
DeclareAlias2("chiWSE.jun1.res2.port_b.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "TWaterHot.port_a.h_outflow", 1, 5, 5452, 4)
DeclareVariable("chiWSE.jun1.res2.m_flow_nominal", "Nominal mass flow rate [kg/s]",\
 2724, -292.9051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.jun1.res2.m_flow_small", "Small mass flow rate for regularization of zero flow [kg/s]",\
 2725, 0.02929051855066175, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.jun1.res2.show_T", "= true, if actual temperature at port is computed [:#(type=Boolean)]",\
 2726, false, 0.0,0.0,0.0,0,1539)
DeclareAlias2("chiWSE.jun1.res2.m_flow", "Mass flow rate from port_a to port_b (m_flow > 0 is design flow direction) [kg/s]",\
 "TWaterHot.port_a.m_flow", -1, 5, 5450, 0)
DeclareVariable("chiWSE.jun1.res2.dp", "Pressure difference between port_a and port_b [Pa|Pa]",\
 2727, 0, 0.0,0.0,1.0,0,513)
DeclareVariable("chiWSE.jun1.res2._m_flow_start", "Start value for m_flow, used to avoid a warning if not set in m_flow, and to avoid m_flow.start in parameter window [kg/s]",\
 2728, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res2._dp_start", "Start value for dp, used to avoid a warning if not set in dp, and to avoid dp.start in parameter window [Pa|Pa]",\
 2729, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res2.homotopyInitialization", "= true, use homotopy method [:#(type=Boolean)]",\
 2730, true, 0.0,0.0,0.0,0,1539)
DeclareVariable("chiWSE.jun1.res2.from_dp", "= true, use m_flow = f(dp) else dp = f(m_flow) [:#(type=Boolean)]",\
 2731, true, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.jun1.res2.n", "Flow exponent, n=1 for laminar, n=2 for turbulent",\
 2732, 2.0, 1.0,2.0,0.0,0,513)
DeclareVariable("chiWSE.jun1.res2.dp_nominal", "Pressure drop at nominal mass flow rate [Pa|Pa]",\
 2733, 0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.jun1.res2.linearized", "= true, use linear relation between m_flow and dp for any flow rate [:#(type=Boolean)]",\
 2734, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.jun1.res2.m_flow_turbulent", "Turbulent flow if |m_flow| >= m_flow_turbulent [kg/s]",\
 2735, 0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareParameter("chiWSE.jun1.res2.sta_default.p", "Absolute pressure of medium [Pa|bar]",\
 44302, 300000.0, 0.0,100000000.0,100000.0,0,2608)
DeclareParameter("chiWSE.jun1.res2.sta_default.T", "Temperature of medium [K;degC]",\
 44303, 293.15, 1.0,10000.0,300.0,0,2608)
DeclareVariable("chiWSE.jun1.res2.eta_default", "Dynamic viscosity, used to compute transition to turbulent flow regime [Pa.s]",\
 2736, 0.001, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res2.m_flow_nominal_pos", "Absolute value of nominal flow rate [kg/s]",\
 2737, 292.9051855066175, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res2.dp_nominal_pos", "Absolute value of nominal pressure difference [Pa|Pa]",\
 2738, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res2.deltaM", "Fraction of nominal mass flow rate where transition to turbulent occurs [1]",\
 2739, 0.3, 1E-06,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.jun1.res2.k", "Flow coefficient, k=m_flow/dp^(1/n)", 2740,\
 0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.jun1.res2.disableComputeFlowResistance_internal", \
"=false to disable computation of flow resistance [:#(type=Boolean)]", 2741, \
false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.jun1.res2.computeFlowResistance", "Flag to enable/disable computation of flow resistance [:#(type=Boolean)]",\
 2742, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.jun1.res2.coeM", "Precomputed coefficient for linearized or fully laminar flow [kg/(s.Pa)]",\
 2743, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res2.coeP", "Precomputed coefficient for linearized or fully laminar flow [s.Pa/kg]",\
 2744, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res2.fullyTurbulent", "If true, fully turbulent, simpler model, is used [:#(type=Boolean)]",\
 2745, true, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.jun1.res2.fullyLaminar", "If true, fully turbulent, simpler model, is used [:#(type=Boolean)]",\
 2746, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.jun1.res2.computePowerLaw", "Flag, true if the power law model coefficients need to be computed [:#(type=Boolean)]",\
 2747, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.jun1.res2.dp_turbulent", "Pressure difference where turbulent flow occurs [Pa|Pa]",\
 4732, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res2.m", "Flow exponent for the pressure drop", 4733,\
 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res2.a1", "Polynomial coefficient for regularized implementation of flow resistance",\
 4734, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res2.a3", "Polynomial coefficient for regularized implementation of flow resistance",\
 4735, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res2.a5", "Polynomial coefficient for regularized implementation of flow resistance",\
 4736, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res2.C", "Coefficient 1/k^n, based on the definition k = m_flow / dp^(1/n)",\
 4737, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res2.b1", "Polynomial coefficient for regularized implementation of flow resistance",\
 4738, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res2.b3", "Polynomial coefficient for regularized implementation of flow resistance",\
 4739, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res2.b5", "Polynomial coefficient for regularized implementation of flow resistance",\
 4740, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res3.allowFlowReversal", "= false to simplify equations, assuming, but not enforcing, no flow reversal [:#(type=Boolean)]",\
 2748, true, 0.0,0.0,0.0,0,515)
DeclareAlias2("chiWSE.jun1.res3.port_a.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.wse.port_a1.m_flow", 1, 5, 5636, 132)
DeclareAlias2("chiWSE.jun1.res3.port_a.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "resWater.port_a.p", 1, 5, 5507, 4)
DeclareAlias2("chiWSE.jun1.res3.port_a.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "chiWSE.jun1.port_3.h_outflow", 1, 5, 5717, 4)
DeclareAlias2("chiWSE.jun1.res3.port_b.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.wse.port_a1.m_flow", -1, 5, 5636, 132)
DeclareAlias2("chiWSE.jun1.res3.port_b.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "resWater.port_a.p", 1, 5, 5507, 4)
DeclareAlias2("chiWSE.jun1.res3.port_b.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "chiWSE.wse.port_b1.h_outflow", 1, 5, 5638, 4)
DeclareVariable("chiWSE.jun1.res3.m_flow_nominal", "Nominal mass flow rate [kg/s]",\
 2749, 292.9051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.jun1.res3.m_flow_small", "Small mass flow rate for regularization of zero flow [kg/s]",\
 2750, 0.02929051855066175, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.jun1.res3.show_T", "= true, if actual temperature at port is computed [:#(type=Boolean)]",\
 2751, false, 0.0,0.0,0.0,0,1539)
DeclareAlias2("chiWSE.jun1.res3.m_flow", "Mass flow rate from port_a to port_b (m_flow > 0 is design flow direction) [kg/s]",\
 "chiWSE.wse.port_a1.m_flow", 1, 5, 5636, 0)
DeclareVariable("chiWSE.jun1.res3.dp", "Pressure difference between port_a and port_b [Pa|Pa]",\
 2752, 0, 0.0,0.0,1.0,0,513)
DeclareVariable("chiWSE.jun1.res3._m_flow_start", "Start value for m_flow, used to avoid a warning if not set in m_flow, and to avoid m_flow.start in parameter window [kg/s]",\
 2753, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res3._dp_start", "Start value for dp, used to avoid a warning if not set in dp, and to avoid dp.start in parameter window [Pa|Pa]",\
 2754, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res3.homotopyInitialization", "= true, use homotopy method [:#(type=Boolean)]",\
 2755, true, 0.0,0.0,0.0,0,1539)
DeclareVariable("chiWSE.jun1.res3.from_dp", "= true, use m_flow = f(dp) else dp = f(m_flow) [:#(type=Boolean)]",\
 2756, true, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.jun1.res3.n", "Flow exponent, n=1 for laminar, n=2 for turbulent",\
 2757, 2.0, 1.0,2.0,0.0,0,513)
DeclareVariable("chiWSE.jun1.res3.dp_nominal", "Pressure drop at nominal mass flow rate [Pa|Pa]",\
 2758, 0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.jun1.res3.linearized", "= true, use linear relation between m_flow and dp for any flow rate [:#(type=Boolean)]",\
 2759, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.jun1.res3.m_flow_turbulent", "Turbulent flow if |m_flow| >= m_flow_turbulent [kg/s]",\
 2760, 0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareParameter("chiWSE.jun1.res3.sta_default.p", "Absolute pressure of medium [Pa|bar]",\
 44304, 300000.0, 0.0,100000000.0,100000.0,0,2608)
DeclareParameter("chiWSE.jun1.res3.sta_default.T", "Temperature of medium [K;degC]",\
 44305, 293.15, 1.0,10000.0,300.0,0,2608)
DeclareVariable("chiWSE.jun1.res3.eta_default", "Dynamic viscosity, used to compute transition to turbulent flow regime [Pa.s]",\
 2761, 0.001, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res3.m_flow_nominal_pos", "Absolute value of nominal flow rate [kg/s]",\
 2762, 292.9051855066175, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res3.dp_nominal_pos", "Absolute value of nominal pressure difference [Pa|Pa]",\
 2763, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res3.deltaM", "Fraction of nominal mass flow rate where transition to turbulent occurs [1]",\
 2764, 0.3, 1E-06,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.jun1.res3.k", "Flow coefficient, k=m_flow/dp^(1/n)", 2765,\
 0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.jun1.res3.disableComputeFlowResistance_internal", \
"=false to disable computation of flow resistance [:#(type=Boolean)]", 2766, \
false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.jun1.res3.computeFlowResistance", "Flag to enable/disable computation of flow resistance [:#(type=Boolean)]",\
 2767, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.jun1.res3.coeM", "Precomputed coefficient for linearized or fully laminar flow [kg/(s.Pa)]",\
 2768, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res3.coeP", "Precomputed coefficient for linearized or fully laminar flow [s.Pa/kg]",\
 2769, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res3.fullyTurbulent", "If true, fully turbulent, simpler model, is used [:#(type=Boolean)]",\
 2770, true, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.jun1.res3.fullyLaminar", "If true, fully turbulent, simpler model, is used [:#(type=Boolean)]",\
 2771, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.jun1.res3.computePowerLaw", "Flag, true if the power law model coefficients need to be computed [:#(type=Boolean)]",\
 2772, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.jun1.res3.dp_turbulent", "Pressure difference where turbulent flow occurs [Pa|Pa]",\
 4741, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res3.m", "Flow exponent for the pressure drop", 4742,\
 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res3.a1", "Polynomial coefficient for regularized implementation of flow resistance",\
 4743, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res3.a3", "Polynomial coefficient for regularized implementation of flow resistance",\
 4744, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res3.a5", "Polynomial coefficient for regularized implementation of flow resistance",\
 4745, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res3.C", "Coefficient 1/k^n, based on the definition k = m_flow / dp^(1/n)",\
 4746, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res3.b1", "Polynomial coefficient for regularized implementation of flow resistance",\
 4747, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res3.b3", "Polynomial coefficient for regularized implementation of flow resistance",\
 4748, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.res3.b5", "Polynomial coefficient for regularized implementation of flow resistance",\
 4749, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun1.have_controlVolume", "Boolean flag used to remove conditional components [:#(type=Boolean)]",\
 2773, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.jun1.port_internal.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 2774, 0.0, -100000.0,100000.0,0.0,0,2825)
DeclareAlias2("chiWSE.jun1.port_internal.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "resWater.port_a.p", 1, 5, 5507, 1028)
DeclareVariable("chiWSE.jun1.port_internal.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 5718, 0.0, -10000000000.0,10000000000.0,1000000.0,0,2568)
DeclareVariable("chiWSE.jun1.homotopyInitialization", "= true, use homotopy method [:#(type=Boolean)]",\
 2775, true, 0.0,0.0,0.0,0,1539)
DeclareVariable("chiWSE.jun1.m_flow_nominal[1]", "Mass flow rate. Set negative at outflowing ports. [kg/s]",\
 2776, 292.9051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.jun1.m_flow_nominal[2]", "Mass flow rate. Set negative at outflowing ports. [kg/s]",\
 2777, -292.9051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.jun1.m_flow_nominal[3]", "Mass flow rate. Set negative at outflowing ports. [kg/s]",\
 2778, 292.9051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.jun1.dp_nominal[1]", "Pressure drop at nominal mass flow rate, set to zero or negative number at outflowing ports. [Pa|Pa]",\
 2779, 0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.jun1.dp_nominal[2]", "Pressure drop at nominal mass flow rate, set to zero or negative number at outflowing ports. [Pa|Pa]",\
 2780, 0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.jun1.dp_nominal[3]", "Pressure drop at nominal mass flow rate, set to zero or negative number at outflowing ports. [Pa|Pa]",\
 2781, 0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.jun1.n", "Flow exponent, n=1 for laminar, n=2 for turbulent",\
 2782, 2, 1.0,2.0,0.0,0,513)
DeclareVariable("chiWSE.jun1.deltaM", "Fraction of nominal mass flow rate where transition to turbulent occurs [1]",\
 2783, 0.3, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.jun1.linearized", "= true, use linear relation between m_flow and dp for any flow rate [:#(type=Boolean)]",\
 2784, false, 0.0,0.0,0.0,0,515)
DeclareParameter("chiWSE.lVal5", "Valve leakage, l=Kv(y=0)/Kv(y=1)", 44306, \
0.0001, 1E-10,1.0,0.0,0,560)
DeclareParameter("chiWSE.lVal6", "Valve leakage, l=Kv(y=0)/Kv(y=1)", 44307, \
0.0001, 1E-10,1.0,0.0,0,560)
DeclareParameter("chiWSE.yVal5_start", "Initial value of output:0-closed, 1-fully opened",\
 44308, 0, 0.0,1.0,0.0,0,560)
DeclareVariable("chiWSE.yVal6_start", "Initial value of output:0-closed, 1-fully opened",\
 4750, 0.0, 0.0,1.0,0.0,0,513)
DeclareAlias2("chiWSE.yVal6", "Actuator position for valve 6 (0: closed, 1: open) [1]",\
 "chwSupplyController.yVal6", 1, 5, 5157, 0)
DeclareAlias2("chiWSE.yVal5", "Actuator position for valve 5(0: closed, 1: open) [1]",\
 "chwSupplyController.yVal5", 1, 5, 5156, 0)
DeclareVariable("chiWSE.val5.allowFlowReversal", "= false to simplify equations, assuming, but not enforcing, no flow reversal [:#(type=Boolean)]",\
 2785, true, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.val5.port_a.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 5719, 0.0, -100000.0,100000.0,292.9051855066175,0,776)
DeclareAlias2("chiWSE.val5.port_a.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "TCHWReturn.port_a.p", 1, 5, 5418, 4)
DeclareVariable("chiWSE.val5.port_a.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 5720, 83680.0, -10000000000.0,10000000000.0,83680.0,0,520)
DeclareAlias2("chiWSE.val5.port_b.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.val5.port_a.m_flow", -1, 5, 5719, 132)
DeclareAlias2("chiWSE.val5.port_b.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "chiWSE.wse.port_b2.p", 1, 5, 5642, 4)
DeclareVariable("chiWSE.val5.port_b.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 5721, 83680.0, -10000000000.0,10000000000.0,83680.0,0,520)
DeclareVariable("chiWSE.val5.m_flow_nominal", "Nominal mass flow rate [kg/s]", 2786,\
 292.9051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.val5.m_flow_small", "Small mass flow rate for regularization of zero flow [kg/s]",\
 2787, 0.02929051855066175, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.val5.show_T", "= true, if actual temperature at port is computed [:#(type=Boolean)]",\
 2788, false, 0.0,0.0,0.0,0,1539)
DeclareAlias2("chiWSE.val5.m_flow", "Mass flow rate from port_a to port_b (m_flow > 0 is design flow direction) [kg/s]",\
 "chiWSE.val5.port_a.m_flow", 1, 5, 5719, 0)
DeclareVariable("chiWSE.val5.dp", "Pressure difference between port_a and port_b [Pa|Pa]",\
 5722, 0.0, 0.0,0.0,6000.0,0,512)
DeclareVariable("chiWSE.val5._m_flow_start", "Start value for m_flow, used to avoid a warning if not set in m_flow, and to avoid m_flow.start in parameter window [kg/s]",\
 2789, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.val5._dp_start", "Start value for dp, used to avoid a warning if not set in dp, and to avoid dp.start in parameter window [Pa|Pa]",\
 2790, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.val5.homotopyInitialization", "= true, use homotopy method [:#(type=Boolean)]",\
 2791, true, 0.0,0.0,0.0,0,1539)
DeclareVariable("chiWSE.val5.from_dp", "= true, use m_flow = f(dp) else dp = f(m_flow) [:#(type=Boolean)]",\
 2792, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.val5.n", "Flow exponent, n=1 for laminar, n=2 for turbulent",\
 2793, 2, 1.0,2.0,0.0,0,513)
DeclareVariable("chiWSE.val5.dp_nominal", "Pressure drop at nominal mass flow rate [Pa|Pa]",\
 4751, 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.val5.linearized", "= true, use linear relation between m_flow and dp for any flow rate [:#(type=Boolean)]",\
 2794, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.val5.m_flow_turbulent", "Turbulent flow if |m_flow| >= m_flow_turbulent [kg/s]",\
 2795, 29.29051855066175, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareParameter("chiWSE.val5.sta_default.p", "Absolute pressure of medium [Pa|bar]",\
 44309, 300000.0, 0.0,100000000.0,100000.0,0,2608)
DeclareParameter("chiWSE.val5.sta_default.T", "Temperature of medium [K;degC]", 44310,\
 293.15, 1.0,10000.0,300.0,0,2608)
DeclareVariable("chiWSE.val5.eta_default", "Dynamic viscosity, used to compute transition to turbulent flow regime [Pa.s]",\
 2796, 0.001, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.val5.m_flow_nominal_pos", "Absolute value of nominal flow rate [kg/s]",\
 2797, 292.9051855066175, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.val5.dp_nominal_pos", "Absolute value of nominal pressure difference [Pa|Pa]",\
 4752, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.val5.CvData", "Selection of flow coefficient [:#(type=Buildings.Fluid.Types.CvTypes)]",\
 2798, 1, 1.0,4.0,0.0,0,517)
DeclareVariable("chiWSE.val5.Kv", "Kv (metric) flow coefficient [m3/h/(bar)^(1/2)] []",\
 4753, 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.val5.Cv", "Cv (US) flow coefficient [USG/min/(psi)^(1/2)] []",\
 4754, 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.val5.Av", "Av (metric) flow coefficient [m2]", 4755, 0.0,\
 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.val5.deltaM", "Fraction of nominal flow rate where linearization starts, if y=1 [1]",\
 2799, 0.1, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.val5.dpValve_nominal", "Nominal pressure drop of fully open valve, used if CvData=Buildings.Fluid.Types.CvTypes.OpPoint [Pa|Pa]",\
 4756, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.val5.rhoStd", "Inlet density for which valve coefficients are defined [kg/m3|g/cm3]",\
 4757, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.val5.Kv_SI", "Flow coefficient for fully open valve in SI units, Kv=m_flow/sqrt(dp) [kg/s/(Pa)^(1/2)] [m(1/2).kg(1/2)]",\
 4758, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.val5.use_strokeTime", "Set to true to continuously open and close valve using strokeTime [:#(type=Boolean)]",\
 2800, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.val5.strokeTime", "Time needed to fully open or close actuator [s]",\
 4759, 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.val5.init", "Type of initialization (no init/steady state/initial state/initial output) [:#(type=Modelica.Blocks.Types.Init)]",\
 2801, 4, 1.0,4.0,0.0,0,517)
DeclareVariable("chiWSE.val5.y_start", "Initial position of actuator", 4760, 0.0,\
 0.0,0.0,0.0,0,513)
DeclareAlias2("chiWSE.val5.y", "Actuator position (0: closed, 1: open) [1]", \
"chwSupplyController.yVal5", 1, 5, 5156, 0)
DeclareAlias2("chiWSE.val5.y_actual", "Actual actuator position [1]", \
"chwSupplyController.yVal5", 1, 5, 5156, 0)
DeclareVariable("chiWSE.val5.casePreInd", "In case of PressureIndependent the model I/O is modified [:#(type=Boolean)]",\
 2802, false, 0.0,0.0,0.0,0,2563)
DeclareAlias2("chiWSE.val5.y_internal", "Output connector for internal use (= y_actual if not casePreInd) [1]",\
 "chwSupplyController.yVal5", 1, 5, 5156, 1024)
DeclareVariable("chiWSE.val5.dpFixed_nominal", "Pressure drop of pipe and other resistances that are in series [Pa|Pa]",\
 2803, 0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.val5.l", "Valve leakage, l=Kv(y=0)/Kv(y=1)", 4761, 1E-10,\
 1E-10,1.0,0.0,0,513)
DeclareVariable("chiWSE.val5.phi", "Ratio actual to nominal mass flow rate of valve, phi=Kv(y)/Kv(y=1) [1]",\
 5178, 0.0, 0.0,0.0,0.0,0,640)
DeclareVariable("chiWSE.val5.kFixed", "Flow coefficient of fixed resistance that may be in series with valve, k=m_flow/sqrt(dp), with unit=(kg.m)^(1/2).",\
 2804, 0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.val5.kVal", "Flow coefficient of valve, k=m_flow/sqrt(dp), with unit=(kg.m)^(1/2). [m(1/2).kg(1/2)]",\
 5179, 2.2250738585072014E-308, 2.2250738585072014E-308,1.7976931348623157E+308,\
0.0,0,640)
DeclareAlias2("chiWSE.val5.k", "Flow coefficient of valve and pipe in series, k=m_flow/sqrt(dp), with unit=(kg.m)^(1/2). [m(1/2).kg(1/2)]",\
 "chiWSE.val5.kVal", 1, 5, 5179, 0)
DeclareVariable("chiWSE.val6.allowFlowReversal", "= false to simplify equations, assuming, but not enforcing, no flow reversal [:#(type=Boolean)]",\
 2805, true, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.val6.port_a.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 5723, 0.0, -1.7976931348623157E+308,100000.0,292.9051855066175,0,840)
DeclareAlias2("chiWSE.val6.port_a.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "chiWSE.chiPar.port_a2.p", 1, 5, 5591, 4)
DeclareVariable("chiWSE.val6.port_a.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 5724, 83680.0, -10000000000.0,10000000000.0,83680.0,0,520)
DeclareAlias2("chiWSE.val6.port_b.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.val6.port_a.m_flow", -1, 5, 5723, 132)
DeclareAlias2("chiWSE.val6.port_b.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "chilledWaterPressureReference.p", 1, 7, 44112, 4)
DeclareVariable("chiWSE.val6.port_b.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 5725, 83680.0, -10000000000.0,10000000000.0,83680.0,0,520)
DeclareVariable("chiWSE.val6.m_flow_nominal", "Nominal mass flow rate [kg/s]", 2806,\
 292.9051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.val6.m_flow_small", "Small mass flow rate for regularization of zero flow [kg/s]",\
 2807, 0.02929051855066175, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.val6.show_T", "= true, if actual temperature at port is computed [:#(type=Boolean)]",\
 2808, false, 0.0,0.0,0.0,0,1539)
DeclareAlias2("chiWSE.val6.m_flow", "Mass flow rate from port_a to port_b (m_flow > 0 is design flow direction) [kg/s]",\
 "chiWSE.val6.port_a.m_flow", 1, 5, 5723, 0)
DeclareVariable("chiWSE.val6.dp", "Pressure difference between port_a and port_b [Pa|Pa]",\
 5726, 0.0, 0.0,0.0,6000.0,0,512)
DeclareVariable("chiWSE.val6._m_flow_start", "Start value for m_flow, used to avoid a warning if not set in m_flow, and to avoid m_flow.start in parameter window [kg/s]",\
 2809, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.val6._dp_start", "Start value for dp, used to avoid a warning if not set in dp, and to avoid dp.start in parameter window [Pa|Pa]",\
 2810, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.val6.homotopyInitialization", "= true, use homotopy method [:#(type=Boolean)]",\
 2811, true, 0.0,0.0,0.0,0,1539)
DeclareVariable("chiWSE.val6.from_dp", "= true, use m_flow = f(dp) else dp = f(m_flow) [:#(type=Boolean)]",\
 2812, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.val6.n", "Flow exponent, n=1 for laminar, n=2 for turbulent",\
 2813, 2, 1.0,2.0,0.0,0,513)
DeclareVariable("chiWSE.val6.dp_nominal", "Pressure drop at nominal mass flow rate [Pa|Pa]",\
 4762, 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.val6.linearized", "= true, use linear relation between m_flow and dp for any flow rate [:#(type=Boolean)]",\
 2814, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.val6.m_flow_turbulent", "Turbulent flow if |m_flow| >= m_flow_turbulent [kg/s]",\
 2815, 29.29051855066175, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareParameter("chiWSE.val6.sta_default.p", "Absolute pressure of medium [Pa|bar]",\
 44311, 300000.0, 0.0,100000000.0,100000.0,0,2608)
DeclareParameter("chiWSE.val6.sta_default.T", "Temperature of medium [K;degC]", 44312,\
 293.15, 1.0,10000.0,300.0,0,2608)
DeclareVariable("chiWSE.val6.eta_default", "Dynamic viscosity, used to compute transition to turbulent flow regime [Pa.s]",\
 2816, 0.001, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.val6.m_flow_nominal_pos", "Absolute value of nominal flow rate [kg/s]",\
 2817, 292.9051855066175, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.val6.dp_nominal_pos", "Absolute value of nominal pressure difference [Pa|Pa]",\
 4763, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.val6.CvData", "Selection of flow coefficient [:#(type=Buildings.Fluid.Types.CvTypes)]",\
 2818, 1, 1.0,4.0,0.0,0,517)
DeclareVariable("chiWSE.val6.Kv", "Kv (metric) flow coefficient [m3/h/(bar)^(1/2)] []",\
 4764, 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.val6.Cv", "Cv (US) flow coefficient [USG/min/(psi)^(1/2)] []",\
 4765, 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.val6.Av", "Av (metric) flow coefficient [m2]", 4766, 0.0,\
 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.val6.deltaM", "Fraction of nominal flow rate where linearization starts, if y=1 [1]",\
 2819, 0.1, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.val6.dpValve_nominal", "Nominal pressure drop of fully open valve, used if CvData=Buildings.Fluid.Types.CvTypes.OpPoint [Pa|Pa]",\
 4767, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.val6.rhoStd", "Inlet density for which valve coefficients are defined [kg/m3|g/cm3]",\
 4768, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.val6.Kv_SI", "Flow coefficient for fully open valve in SI units, Kv=m_flow/sqrt(dp) [kg/s/(Pa)^(1/2)] [m(1/2).kg(1/2)]",\
 4769, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.val6.use_strokeTime", "Set to true to continuously open and close valve using strokeTime [:#(type=Boolean)]",\
 2820, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.val6.strokeTime", "Time needed to fully open or close actuator [s]",\
 4770, 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.val6.init", "Type of initialization (no init/steady state/initial state/initial output) [:#(type=Modelica.Blocks.Types.Init)]",\
 2821, 4, 1.0,4.0,0.0,0,517)
DeclareVariable("chiWSE.val6.y_start", "Initial position of actuator", 4771, 0.0,\
 0.0,0.0,0.0,0,513)
DeclareAlias2("chiWSE.val6.y", "Actuator position (0: closed, 1: open) [1]", \
"chwSupplyController.yVal6", 1, 5, 5157, 0)
DeclareAlias2("chiWSE.val6.y_actual", "Actual actuator position [1]", \
"chwSupplyController.yVal6", 1, 5, 5157, 0)
DeclareVariable("chiWSE.val6.casePreInd", "In case of PressureIndependent the model I/O is modified [:#(type=Boolean)]",\
 2822, false, 0.0,0.0,0.0,0,2563)
DeclareAlias2("chiWSE.val6.y_internal", "Output connector for internal use (= y_actual if not casePreInd) [1]",\
 "chwSupplyController.yVal6", 1, 5, 5157, 1024)
DeclareVariable("chiWSE.val6.dpFixed_nominal", "Pressure drop of pipe and other resistances that are in series [Pa|Pa]",\
 2823, 0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.val6.l", "Valve leakage, l=Kv(y=0)/Kv(y=1)", 4772, 1E-10,\
 1E-10,1.0,0.0,0,513)
DeclareVariable("chiWSE.val6.phi", "Ratio actual to nominal mass flow rate of valve, phi=Kv(y)/Kv(y=1) [1]",\
 5180, 0.0, 0.0,0.0,0.0,0,640)
DeclareVariable("chiWSE.val6.kFixed", "Flow coefficient of fixed resistance that may be in series with valve, k=m_flow/sqrt(dp), with unit=(kg.m)^(1/2).",\
 2824, 0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.val6.kVal", "Flow coefficient of valve, k=m_flow/sqrt(dp), with unit=(kg.m)^(1/2). [m(1/2).kg(1/2)]",\
 5181, 2.2250738585072014E-308, 2.2250738585072014E-308,1.7976931348623157E+308,\
0.0,0,640)
DeclareAlias2("chiWSE.val6.k", "Flow coefficient of valve and pipe in series, k=m_flow/sqrt(dp), with unit=(kg.m)^(1/2). [m(1/2).kg(1/2)]",\
 "chiWSE.val6.kVal", 1, 5, 5181, 0)
DeclareVariable("chiWSE.spl2.energyDynamics", "Type of energy balance: dynamic (3 initialization options) or steady state [:#(type=Modelica.Fluid.Types.Dynamics)]",\
 2825, 4, 1.0,4.0,0.0,0,517)
DeclareVariable("chiWSE.spl2.massDynamics", "Type of mass balance: dynamic (3 initialization options) or steady state, must be steady state if energyDynamics is steady state [:#(type=Modelica.Fluid.Types.Dynamics)]",\
 2826, 4, 1.0,4.0,0.0,0,517)
DeclareVariable("chiWSE.spl2.substanceDynamics", "Type of independent mass fraction balance: dynamic (3 initialization options) or steady state [:#(type=Modelica.Fluid.Types.Dynamics)]",\
 2827, 4, 1.0,4.0,0.0,0,517)
DeclareVariable("chiWSE.spl2.traceDynamics", "Type of trace substance balance: dynamic (3 initialization options) or steady state [:#(type=Modelica.Fluid.Types.Dynamics)]",\
 2828, 4, 1.0,4.0,0.0,0,517)
DeclareParameter("chiWSE.spl2.p_start", "Start value of pressure [Pa|bar]", 44313,\
 300000, 0.0,100000000.0,100000.0,0,560)
DeclareParameter("chiWSE.spl2.T_start", "Start value of temperature [K;degC]", 44314,\
 293.15, 1.0,10000.0,300.0,0,560)
DeclareParameter("chiWSE.spl2.X_start[1]", "Start value of mass fractions m_i/m [kg/kg]",\
 44315, 1, 0.0,1.0,0.1,0,560)
DeclareVariable("chiWSE.spl2.mSenFac", "Factor for scaling the sensible thermal mass of the volume",\
 2829, 1, 1.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.spl2.wrongEnergyMassBalanceConfiguration", \
"True if configuration of energy and mass balance is wrong. [:#(type=Boolean)]",\
 2830, false, 0.0,0.0,0.0,0,2563)
DeclareAlias2("chiWSE.spl2.port_1.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "mWaterActual", 1, 5, 5566, 132)
DeclareAlias2("chiWSE.spl2.port_1.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "TCHWReturn.port_a.p", 1, 5, 5418, 4)
DeclareAlias2("chiWSE.spl2.port_1.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "TCHWReturn.port_a.h_outflow", 1, 5, 5419, 4)
DeclareAlias2("chiWSE.spl2.port_2.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.val5.port_a.m_flow", -1, 5, 5719, 132)
DeclareAlias2("chiWSE.spl2.port_2.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "TCHWReturn.port_a.p", 1, 5, 5418, 4)
DeclareAlias2("chiWSE.spl2.port_2.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "chiWSE.val5.port_b.h_outflow", 1, 5, 5721, 4)
DeclareAlias2("chiWSE.spl2.port_3.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.wse.port_a2.m_flow", -1, 5, 5639, 132)
DeclareAlias2("chiWSE.spl2.port_3.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "TCHWReturn.port_a.p", 1, 5, 5418, 4)
DeclareVariable("chiWSE.spl2.port_3.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 5727, 83680.0, -10000000000.0,10000000000.0,83680.0,0,520)
DeclareParameter("chiWSE.spl2.tau", "Time constant at nominal flow for dynamic energy and momentum balance [s]",\
 44316, 10, 0.0,0.0,0.0,0,560)
DeclareVariable("chiWSE.spl2.mDyn_flow_nominal", "Nominal mass flow rate for dynamic momentum and energy balance [kg/s]",\
 2831, 292.9051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.spl2.from_dp", "= true, use m_flow = f(dp) else dp = f(m_flow) [:#(type=Boolean)]",\
 2832, true, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.spl2.portFlowDirection_1", "Flow direction for port_1 [:#(type=Modelica.Fluid.Types.PortFlowDirection)]",\
 2833, 3, 1.0,3.0,0.0,0,517)
DeclareVariable("chiWSE.spl2.portFlowDirection_2", "Flow direction for port_2 [:#(type=Modelica.Fluid.Types.PortFlowDirection)]",\
 2834, 3, 1.0,3.0,0.0,0,517)
DeclareVariable("chiWSE.spl2.portFlowDirection_3", "Flow direction for port_3 [:#(type=Modelica.Fluid.Types.PortFlowDirection)]",\
 2835, 3, 1.0,3.0,0.0,0,517)
DeclareVariable("chiWSE.spl2.verifyFlowReversal", "=true, to assert that the flow does not reverse when portFlowDirection_* does not equal Bidirectional [:#(type=Boolean)]",\
 2836, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.spl2.m_flow_small", "Small mass flow rate for checking flow reversal [kg/s]",\
 2837, 0.02929051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.spl2.res1.allowFlowReversal", "= false to simplify equations, assuming, but not enforcing, no flow reversal [:#(type=Boolean)]",\
 2838, true, 0.0,0.0,0.0,0,515)
DeclareAlias2("chiWSE.spl2.res1.port_a.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "mWaterActual", 1, 5, 5566, 132)
DeclareAlias2("chiWSE.spl2.res1.port_a.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "TCHWReturn.port_a.p", 1, 5, 5418, 4)
DeclareAlias2("chiWSE.spl2.res1.port_a.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "TCHWReturn.port_a.h_outflow", 1, 5, 5419, 4)
DeclareAlias2("chiWSE.spl2.res1.port_b.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "mWaterActual", -1, 5, 5566, 132)
DeclareAlias2("chiWSE.spl2.res1.port_b.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "TCHWReturn.port_a.p", 1, 5, 5418, 4)
DeclareAlias2("chiWSE.spl2.res1.port_b.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "TCHWReturn.port_b.h_outflow", 1, 5, 5420, 4)
DeclareVariable("chiWSE.spl2.res1.m_flow_nominal", "Nominal mass flow rate [kg/s]",\
 2839, 292.9051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.spl2.res1.m_flow_small", "Small mass flow rate for regularization of zero flow [kg/s]",\
 2840, 0.02929051855066175, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.spl2.res1.show_T", "= true, if actual temperature at port is computed [:#(type=Boolean)]",\
 2841, false, 0.0,0.0,0.0,0,1539)
DeclareAlias2("chiWSE.spl2.res1.m_flow", "Mass flow rate from port_a to port_b (m_flow > 0 is design flow direction) [kg/s]",\
 "mWaterActual", 1, 5, 5566, 0)
DeclareVariable("chiWSE.spl2.res1.dp", "Pressure difference between port_a and port_b [Pa|Pa]",\
 2842, 0, 0.0,0.0,1.0,0,513)
DeclareVariable("chiWSE.spl2.res1._m_flow_start", "Start value for m_flow, used to avoid a warning if not set in m_flow, and to avoid m_flow.start in parameter window [kg/s]",\
 2843, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res1._dp_start", "Start value for dp, used to avoid a warning if not set in dp, and to avoid dp.start in parameter window [Pa|Pa]",\
 2844, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res1.homotopyInitialization", "= true, use homotopy method [:#(type=Boolean)]",\
 2845, true, 0.0,0.0,0.0,0,1539)
DeclareVariable("chiWSE.spl2.res1.from_dp", "= true, use m_flow = f(dp) else dp = f(m_flow) [:#(type=Boolean)]",\
 2846, true, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.spl2.res1.n", "Flow exponent, n=1 for laminar, n=2 for turbulent",\
 2847, 2.0, 1.0,2.0,0.0,0,513)
DeclareVariable("chiWSE.spl2.res1.dp_nominal", "Pressure drop at nominal mass flow rate [Pa|Pa]",\
 2848, 0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.spl2.res1.linearized", "= true, use linear relation between m_flow and dp for any flow rate [:#(type=Boolean)]",\
 2849, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.spl2.res1.m_flow_turbulent", "Turbulent flow if |m_flow| >= m_flow_turbulent [kg/s]",\
 2850, 0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareParameter("chiWSE.spl2.res1.sta_default.p", "Absolute pressure of medium [Pa|bar]",\
 44317, 300000.0, 0.0,100000000.0,100000.0,0,2608)
DeclareParameter("chiWSE.spl2.res1.sta_default.T", "Temperature of medium [K;degC]",\
 44318, 293.15, 1.0,10000.0,300.0,0,2608)
DeclareVariable("chiWSE.spl2.res1.eta_default", "Dynamic viscosity, used to compute transition to turbulent flow regime [Pa.s]",\
 2851, 0.001, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res1.m_flow_nominal_pos", "Absolute value of nominal flow rate [kg/s]",\
 2852, 292.9051855066175, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res1.dp_nominal_pos", "Absolute value of nominal pressure difference [Pa|Pa]",\
 2853, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res1.deltaM", "Fraction of nominal mass flow rate where transition to turbulent occurs [1]",\
 2854, 0.3, 1E-06,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.spl2.res1.k", "Flow coefficient, k=m_flow/dp^(1/n)", 2855,\
 0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.spl2.res1.disableComputeFlowResistance_internal", \
"=false to disable computation of flow resistance [:#(type=Boolean)]", 2856, \
false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.spl2.res1.computeFlowResistance", "Flag to enable/disable computation of flow resistance [:#(type=Boolean)]",\
 2857, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.spl2.res1.coeM", "Precomputed coefficient for linearized or fully laminar flow [kg/(s.Pa)]",\
 2858, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res1.coeP", "Precomputed coefficient for linearized or fully laminar flow [s.Pa/kg]",\
 2859, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res1.fullyTurbulent", "If true, fully turbulent, simpler model, is used [:#(type=Boolean)]",\
 2860, true, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.spl2.res1.fullyLaminar", "If true, fully turbulent, simpler model, is used [:#(type=Boolean)]",\
 2861, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.spl2.res1.computePowerLaw", "Flag, true if the power law model coefficients need to be computed [:#(type=Boolean)]",\
 2862, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.spl2.res1.dp_turbulent", "Pressure difference where turbulent flow occurs [Pa|Pa]",\
 4773, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res1.m", "Flow exponent for the pressure drop", 4774,\
 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res1.a1", "Polynomial coefficient for regularized implementation of flow resistance",\
 4775, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res1.a3", "Polynomial coefficient for regularized implementation of flow resistance",\
 4776, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res1.a5", "Polynomial coefficient for regularized implementation of flow resistance",\
 4777, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res1.C", "Coefficient 1/k^n, based on the definition k = m_flow / dp^(1/n)",\
 4778, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res1.b1", "Polynomial coefficient for regularized implementation of flow resistance",\
 4779, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res1.b3", "Polynomial coefficient for regularized implementation of flow resistance",\
 4780, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res1.b5", "Polynomial coefficient for regularized implementation of flow resistance",\
 4781, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res2.allowFlowReversal", "= false to simplify equations, assuming, but not enforcing, no flow reversal [:#(type=Boolean)]",\
 2863, true, 0.0,0.0,0.0,0,515)
DeclareAlias2("chiWSE.spl2.res2.port_a.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.val5.port_a.m_flow", -1, 5, 5719, 132)
DeclareAlias2("chiWSE.spl2.res2.port_a.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "TCHWReturn.port_a.p", 1, 5, 5418, 4)
DeclareAlias2("chiWSE.spl2.res2.port_a.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "chiWSE.val5.port_b.h_outflow", 1, 5, 5721, 4)
DeclareAlias2("chiWSE.spl2.res2.port_b.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.val5.port_a.m_flow", 1, 5, 5719, 132)
DeclareAlias2("chiWSE.spl2.res2.port_b.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "TCHWReturn.port_a.p", 1, 5, 5418, 4)
DeclareAlias2("chiWSE.spl2.res2.port_b.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "chiWSE.val5.port_a.h_outflow", 1, 5, 5720, 4)
DeclareVariable("chiWSE.spl2.res2.m_flow_nominal", "Nominal mass flow rate [kg/s]",\
 2864, -292.9051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.spl2.res2.m_flow_small", "Small mass flow rate for regularization of zero flow [kg/s]",\
 2865, 0.02929051855066175, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.spl2.res2.show_T", "= true, if actual temperature at port is computed [:#(type=Boolean)]",\
 2866, false, 0.0,0.0,0.0,0,1539)
DeclareAlias2("chiWSE.spl2.res2.m_flow", "Mass flow rate from port_a to port_b (m_flow > 0 is design flow direction) [kg/s]",\
 "chiWSE.val5.port_a.m_flow", -1, 5, 5719, 0)
DeclareVariable("chiWSE.spl2.res2.dp", "Pressure difference between port_a and port_b [Pa|Pa]",\
 2867, 0, 0.0,0.0,1.0,0,513)
DeclareVariable("chiWSE.spl2.res2._m_flow_start", "Start value for m_flow, used to avoid a warning if not set in m_flow, and to avoid m_flow.start in parameter window [kg/s]",\
 2868, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res2._dp_start", "Start value for dp, used to avoid a warning if not set in dp, and to avoid dp.start in parameter window [Pa|Pa]",\
 2869, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res2.homotopyInitialization", "= true, use homotopy method [:#(type=Boolean)]",\
 2870, true, 0.0,0.0,0.0,0,1539)
DeclareVariable("chiWSE.spl2.res2.from_dp", "= true, use m_flow = f(dp) else dp = f(m_flow) [:#(type=Boolean)]",\
 2871, true, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.spl2.res2.n", "Flow exponent, n=1 for laminar, n=2 for turbulent",\
 2872, 2.0, 1.0,2.0,0.0,0,513)
DeclareVariable("chiWSE.spl2.res2.dp_nominal", "Pressure drop at nominal mass flow rate [Pa|Pa]",\
 2873, 0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.spl2.res2.linearized", "= true, use linear relation between m_flow and dp for any flow rate [:#(type=Boolean)]",\
 2874, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.spl2.res2.m_flow_turbulent", "Turbulent flow if |m_flow| >= m_flow_turbulent [kg/s]",\
 2875, 0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareParameter("chiWSE.spl2.res2.sta_default.p", "Absolute pressure of medium [Pa|bar]",\
 44319, 300000.0, 0.0,100000000.0,100000.0,0,2608)
DeclareParameter("chiWSE.spl2.res2.sta_default.T", "Temperature of medium [K;degC]",\
 44320, 293.15, 1.0,10000.0,300.0,0,2608)
DeclareVariable("chiWSE.spl2.res2.eta_default", "Dynamic viscosity, used to compute transition to turbulent flow regime [Pa.s]",\
 2876, 0.001, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res2.m_flow_nominal_pos", "Absolute value of nominal flow rate [kg/s]",\
 2877, 292.9051855066175, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res2.dp_nominal_pos", "Absolute value of nominal pressure difference [Pa|Pa]",\
 2878, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res2.deltaM", "Fraction of nominal mass flow rate where transition to turbulent occurs [1]",\
 2879, 0.3, 1E-06,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.spl2.res2.k", "Flow coefficient, k=m_flow/dp^(1/n)", 2880,\
 0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.spl2.res2.disableComputeFlowResistance_internal", \
"=false to disable computation of flow resistance [:#(type=Boolean)]", 2881, \
false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.spl2.res2.computeFlowResistance", "Flag to enable/disable computation of flow resistance [:#(type=Boolean)]",\
 2882, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.spl2.res2.coeM", "Precomputed coefficient for linearized or fully laminar flow [kg/(s.Pa)]",\
 2883, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res2.coeP", "Precomputed coefficient for linearized or fully laminar flow [s.Pa/kg]",\
 2884, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res2.fullyTurbulent", "If true, fully turbulent, simpler model, is used [:#(type=Boolean)]",\
 2885, true, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.spl2.res2.fullyLaminar", "If true, fully turbulent, simpler model, is used [:#(type=Boolean)]",\
 2886, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.spl2.res2.computePowerLaw", "Flag, true if the power law model coefficients need to be computed [:#(type=Boolean)]",\
 2887, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.spl2.res2.dp_turbulent", "Pressure difference where turbulent flow occurs [Pa|Pa]",\
 4782, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res2.m", "Flow exponent for the pressure drop", 4783,\
 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res2.a1", "Polynomial coefficient for regularized implementation of flow resistance",\
 4784, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res2.a3", "Polynomial coefficient for regularized implementation of flow resistance",\
 4785, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res2.a5", "Polynomial coefficient for regularized implementation of flow resistance",\
 4786, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res2.C", "Coefficient 1/k^n, based on the definition k = m_flow / dp^(1/n)",\
 4787, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res2.b1", "Polynomial coefficient for regularized implementation of flow resistance",\
 4788, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res2.b3", "Polynomial coefficient for regularized implementation of flow resistance",\
 4789, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res2.b5", "Polynomial coefficient for regularized implementation of flow resistance",\
 4790, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res3.allowFlowReversal", "= false to simplify equations, assuming, but not enforcing, no flow reversal [:#(type=Boolean)]",\
 2888, true, 0.0,0.0,0.0,0,515)
DeclareAlias2("chiWSE.spl2.res3.port_a.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.wse.port_a2.m_flow", -1, 5, 5639, 132)
DeclareAlias2("chiWSE.spl2.res3.port_a.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "TCHWReturn.port_a.p", 1, 5, 5418, 4)
DeclareAlias2("chiWSE.spl2.res3.port_a.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "chiWSE.spl2.port_3.h_outflow", 1, 5, 5727, 4)
DeclareAlias2("chiWSE.spl2.res3.port_b.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.wse.port_a2.m_flow", 1, 5, 5639, 132)
DeclareAlias2("chiWSE.spl2.res3.port_b.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "TCHWReturn.port_a.p", 1, 5, 5418, 4)
DeclareAlias2("chiWSE.spl2.res3.port_b.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "chiWSE.wse.port_a2.h_outflow", 1, 5, 5640, 4)
DeclareVariable("chiWSE.spl2.res3.m_flow_nominal", "Nominal mass flow rate [kg/s]",\
 2889, -292.9051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.spl2.res3.m_flow_small", "Small mass flow rate for regularization of zero flow [kg/s]",\
 2890, 0.02929051855066175, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.spl2.res3.show_T", "= true, if actual temperature at port is computed [:#(type=Boolean)]",\
 2891, false, 0.0,0.0,0.0,0,1539)
DeclareAlias2("chiWSE.spl2.res3.m_flow", "Mass flow rate from port_a to port_b (m_flow > 0 is design flow direction) [kg/s]",\
 "chiWSE.wse.port_a2.m_flow", -1, 5, 5639, 0)
DeclareVariable("chiWSE.spl2.res3.dp", "Pressure difference between port_a and port_b [Pa|Pa]",\
 2892, 0, 0.0,0.0,1.0,0,513)
DeclareVariable("chiWSE.spl2.res3._m_flow_start", "Start value for m_flow, used to avoid a warning if not set in m_flow, and to avoid m_flow.start in parameter window [kg/s]",\
 2893, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res3._dp_start", "Start value for dp, used to avoid a warning if not set in dp, and to avoid dp.start in parameter window [Pa|Pa]",\
 2894, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res3.homotopyInitialization", "= true, use homotopy method [:#(type=Boolean)]",\
 2895, true, 0.0,0.0,0.0,0,1539)
DeclareVariable("chiWSE.spl2.res3.from_dp", "= true, use m_flow = f(dp) else dp = f(m_flow) [:#(type=Boolean)]",\
 2896, true, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.spl2.res3.n", "Flow exponent, n=1 for laminar, n=2 for turbulent",\
 2897, 2.0, 1.0,2.0,0.0,0,513)
DeclareVariable("chiWSE.spl2.res3.dp_nominal", "Pressure drop at nominal mass flow rate [Pa|Pa]",\
 2898, 0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.spl2.res3.linearized", "= true, use linear relation between m_flow and dp for any flow rate [:#(type=Boolean)]",\
 2899, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.spl2.res3.m_flow_turbulent", "Turbulent flow if |m_flow| >= m_flow_turbulent [kg/s]",\
 2900, 0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareParameter("chiWSE.spl2.res3.sta_default.p", "Absolute pressure of medium [Pa|bar]",\
 44321, 300000.0, 0.0,100000000.0,100000.0,0,2608)
DeclareParameter("chiWSE.spl2.res3.sta_default.T", "Temperature of medium [K;degC]",\
 44322, 293.15, 1.0,10000.0,300.0,0,2608)
DeclareVariable("chiWSE.spl2.res3.eta_default", "Dynamic viscosity, used to compute transition to turbulent flow regime [Pa.s]",\
 2901, 0.001, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res3.m_flow_nominal_pos", "Absolute value of nominal flow rate [kg/s]",\
 2902, 292.9051855066175, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res3.dp_nominal_pos", "Absolute value of nominal pressure difference [Pa|Pa]",\
 2903, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res3.deltaM", "Fraction of nominal mass flow rate where transition to turbulent occurs [1]",\
 2904, 0.3, 1E-06,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.spl2.res3.k", "Flow coefficient, k=m_flow/dp^(1/n)", 2905,\
 0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.spl2.res3.disableComputeFlowResistance_internal", \
"=false to disable computation of flow resistance [:#(type=Boolean)]", 2906, \
false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.spl2.res3.computeFlowResistance", "Flag to enable/disable computation of flow resistance [:#(type=Boolean)]",\
 2907, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.spl2.res3.coeM", "Precomputed coefficient for linearized or fully laminar flow [kg/(s.Pa)]",\
 2908, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res3.coeP", "Precomputed coefficient for linearized or fully laminar flow [s.Pa/kg]",\
 2909, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res3.fullyTurbulent", "If true, fully turbulent, simpler model, is used [:#(type=Boolean)]",\
 2910, true, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.spl2.res3.fullyLaminar", "If true, fully turbulent, simpler model, is used [:#(type=Boolean)]",\
 2911, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.spl2.res3.computePowerLaw", "Flag, true if the power law model coefficients need to be computed [:#(type=Boolean)]",\
 2912, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.spl2.res3.dp_turbulent", "Pressure difference where turbulent flow occurs [Pa|Pa]",\
 4791, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res3.m", "Flow exponent for the pressure drop", 4792,\
 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res3.a1", "Polynomial coefficient for regularized implementation of flow resistance",\
 4793, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res3.a3", "Polynomial coefficient for regularized implementation of flow resistance",\
 4794, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res3.a5", "Polynomial coefficient for regularized implementation of flow resistance",\
 4795, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res3.C", "Coefficient 1/k^n, based on the definition k = m_flow / dp^(1/n)",\
 4796, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res3.b1", "Polynomial coefficient for regularized implementation of flow resistance",\
 4797, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res3.b3", "Polynomial coefficient for regularized implementation of flow resistance",\
 4798, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.res3.b5", "Polynomial coefficient for regularized implementation of flow resistance",\
 4799, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.spl2.have_controlVolume", "Boolean flag used to remove conditional components [:#(type=Boolean)]",\
 2913, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.spl2.port_internal.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 2914, 0.0, -100000.0,100000.0,0.0,0,2825)
DeclareAlias2("chiWSE.spl2.port_internal.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "TCHWReturn.port_a.p", 1, 5, 5418, 1028)
DeclareVariable("chiWSE.spl2.port_internal.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 5728, 0.0, -10000000000.0,10000000000.0,1000000.0,0,2568)
DeclareVariable("chiWSE.spl2.homotopyInitialization", "= true, use homotopy method [:#(type=Boolean)]",\
 2915, true, 0.0,0.0,0.0,0,1539)
DeclareVariable("chiWSE.spl2.m_flow_nominal[1]", "Mass flow rate. Set negative at outflowing ports. [kg/s]",\
 2916, 292.9051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.spl2.m_flow_nominal[2]", "Mass flow rate. Set negative at outflowing ports. [kg/s]",\
 2917, -292.9051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.spl2.m_flow_nominal[3]", "Mass flow rate. Set negative at outflowing ports. [kg/s]",\
 2918, -292.9051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.spl2.dp_nominal[1]", "Pressure drop at nominal mass flow rate, set to zero or negative number at outflowing ports. [Pa|Pa]",\
 2919, 0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.spl2.dp_nominal[2]", "Pressure drop at nominal mass flow rate, set to zero or negative number at outflowing ports. [Pa|Pa]",\
 2920, 0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.spl2.dp_nominal[3]", "Pressure drop at nominal mass flow rate, set to zero or negative number at outflowing ports. [Pa|Pa]",\
 2921, 0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.spl2.n", "Flow exponent, n=1 for laminar, n=2 for turbulent",\
 2922, 2, 1.0,2.0,0.0,0,513)
DeclareVariable("chiWSE.spl2.deltaM", "Fraction of nominal mass flow rate where transition to turbulent occurs [1]",\
 2923, 0.3, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.spl2.linearized", "= true, use linear relation between m_flow and dp for any flow rate [:#(type=Boolean)]",\
 2924, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.jun2.energyDynamics", "Type of energy balance: dynamic (3 initialization options) or steady state [:#(type=Modelica.Fluid.Types.Dynamics)]",\
 2925, 4, 1.0,4.0,0.0,0,517)
DeclareVariable("chiWSE.jun2.massDynamics", "Type of mass balance: dynamic (3 initialization options) or steady state, must be steady state if energyDynamics is steady state [:#(type=Modelica.Fluid.Types.Dynamics)]",\
 2926, 4, 1.0,4.0,0.0,0,517)
DeclareVariable("chiWSE.jun2.substanceDynamics", "Type of independent mass fraction balance: dynamic (3 initialization options) or steady state [:#(type=Modelica.Fluid.Types.Dynamics)]",\
 2927, 4, 1.0,4.0,0.0,0,517)
DeclareVariable("chiWSE.jun2.traceDynamics", "Type of trace substance balance: dynamic (3 initialization options) or steady state [:#(type=Modelica.Fluid.Types.Dynamics)]",\
 2928, 4, 1.0,4.0,0.0,0,517)
DeclareParameter("chiWSE.jun2.p_start", "Start value of pressure [Pa|bar]", 44323,\
 300000, 0.0,100000000.0,100000.0,0,560)
DeclareParameter("chiWSE.jun2.T_start", "Start value of temperature [K;degC]", 44324,\
 293.15, 1.0,10000.0,300.0,0,560)
DeclareParameter("chiWSE.jun2.X_start[1]", "Start value of mass fractions m_i/m [kg/kg]",\
 44325, 1, 0.0,1.0,0.1,0,560)
DeclareVariable("chiWSE.jun2.mSenFac", "Factor for scaling the sensible thermal mass of the volume",\
 2929, 1, 1.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.jun2.wrongEnergyMassBalanceConfiguration", \
"True if configuration of energy and mass balance is wrong. [:#(type=Boolean)]",\
 2930, false, 0.0,0.0,0.0,0,2563)
DeclareAlias2("chiWSE.jun2.port_1.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.val6.port_a.m_flow", 1, 5, 5723, 132)
DeclareAlias2("chiWSE.jun2.port_1.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "chilledWaterPressureReference.p", 1, 7, 44112, 4)
DeclareAlias2("chiWSE.jun2.port_1.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "chiWSE.val6.port_a.h_outflow", 1, 5, 5724, 4)
DeclareAlias2("chiWSE.jun2.port_2.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "mWaterActual", -1, 5, 5566, 132)
DeclareAlias2("chiWSE.jun2.port_2.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "chilledWaterPressureReference.p", 1, 7, 44112, 4)
DeclareAlias2("chiWSE.jun2.port_2.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "TCHWSupply.port_b.h_outflow", 1, 5, 5412, 4)
DeclareAlias2("chiWSE.jun2.port_3.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.chiPar.port_a2.m_flow", 1, 5, 5590, 132)
DeclareAlias2("chiWSE.jun2.port_3.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "chilledWaterPressureReference.p", 1, 7, 44112, 4)
DeclareVariable("chiWSE.jun2.port_3.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 5729, 83680.0, -10000000000.0,10000000000.0,83680.0,0,520)
DeclareParameter("chiWSE.jun2.tau", "Time constant at nominal flow for dynamic energy and momentum balance [s]",\
 44326, 10, 0.0,0.0,0.0,0,560)
DeclareVariable("chiWSE.jun2.mDyn_flow_nominal", "Nominal mass flow rate for dynamic momentum and energy balance [kg/s]",\
 2931, 292.9051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.jun2.from_dp", "= true, use m_flow = f(dp) else dp = f(m_flow) [:#(type=Boolean)]",\
 2932, true, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.jun2.portFlowDirection_1", "Flow direction for port_1 [:#(type=Modelica.Fluid.Types.PortFlowDirection)]",\
 2933, 3, 1.0,3.0,0.0,0,517)
DeclareVariable("chiWSE.jun2.portFlowDirection_2", "Flow direction for port_2 [:#(type=Modelica.Fluid.Types.PortFlowDirection)]",\
 2934, 3, 1.0,3.0,0.0,0,517)
DeclareVariable("chiWSE.jun2.portFlowDirection_3", "Flow direction for port_3 [:#(type=Modelica.Fluid.Types.PortFlowDirection)]",\
 2935, 3, 1.0,3.0,0.0,0,517)
DeclareVariable("chiWSE.jun2.verifyFlowReversal", "=true, to assert that the flow does not reverse when portFlowDirection_* does not equal Bidirectional [:#(type=Boolean)]",\
 2936, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.jun2.m_flow_small", "Small mass flow rate for checking flow reversal [kg/s]",\
 2937, 0.02929051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.jun2.res1.allowFlowReversal", "= false to simplify equations, assuming, but not enforcing, no flow reversal [:#(type=Boolean)]",\
 2938, true, 0.0,0.0,0.0,0,515)
DeclareAlias2("chiWSE.jun2.res1.port_a.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.val6.port_a.m_flow", 1, 5, 5723, 132)
DeclareAlias2("chiWSE.jun2.res1.port_a.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "chilledWaterPressureReference.p", 1, 7, 44112, 4)
DeclareAlias2("chiWSE.jun2.res1.port_a.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "chiWSE.val6.port_a.h_outflow", 1, 5, 5724, 4)
DeclareAlias2("chiWSE.jun2.res1.port_b.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.val6.port_a.m_flow", -1, 5, 5723, 132)
DeclareAlias2("chiWSE.jun2.res1.port_b.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "chilledWaterPressureReference.p", 1, 7, 44112, 4)
DeclareAlias2("chiWSE.jun2.res1.port_b.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "chiWSE.val6.port_b.h_outflow", 1, 5, 5725, 4)
DeclareVariable("chiWSE.jun2.res1.m_flow_nominal", "Nominal mass flow rate [kg/s]",\
 2939, 292.9051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.jun2.res1.m_flow_small", "Small mass flow rate for regularization of zero flow [kg/s]",\
 2940, 0.02929051855066175, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.jun2.res1.show_T", "= true, if actual temperature at port is computed [:#(type=Boolean)]",\
 2941, false, 0.0,0.0,0.0,0,1539)
DeclareAlias2("chiWSE.jun2.res1.m_flow", "Mass flow rate from port_a to port_b (m_flow > 0 is design flow direction) [kg/s]",\
 "chiWSE.val6.port_a.m_flow", 1, 5, 5723, 0)
DeclareVariable("chiWSE.jun2.res1.dp", "Pressure difference between port_a and port_b [Pa|Pa]",\
 2942, 0, 0.0,0.0,1.0,0,513)
DeclareVariable("chiWSE.jun2.res1._m_flow_start", "Start value for m_flow, used to avoid a warning if not set in m_flow, and to avoid m_flow.start in parameter window [kg/s]",\
 2943, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res1._dp_start", "Start value for dp, used to avoid a warning if not set in dp, and to avoid dp.start in parameter window [Pa|Pa]",\
 2944, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res1.homotopyInitialization", "= true, use homotopy method [:#(type=Boolean)]",\
 2945, true, 0.0,0.0,0.0,0,1539)
DeclareVariable("chiWSE.jun2.res1.from_dp", "= true, use m_flow = f(dp) else dp = f(m_flow) [:#(type=Boolean)]",\
 2946, true, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.jun2.res1.n", "Flow exponent, n=1 for laminar, n=2 for turbulent",\
 2947, 2.0, 1.0,2.0,0.0,0,513)
DeclareVariable("chiWSE.jun2.res1.dp_nominal", "Pressure drop at nominal mass flow rate [Pa|Pa]",\
 2948, 0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.jun2.res1.linearized", "= true, use linear relation between m_flow and dp for any flow rate [:#(type=Boolean)]",\
 2949, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.jun2.res1.m_flow_turbulent", "Turbulent flow if |m_flow| >= m_flow_turbulent [kg/s]",\
 2950, 0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareParameter("chiWSE.jun2.res1.sta_default.p", "Absolute pressure of medium [Pa|bar]",\
 44327, 300000.0, 0.0,100000000.0,100000.0,0,2608)
DeclareParameter("chiWSE.jun2.res1.sta_default.T", "Temperature of medium [K;degC]",\
 44328, 293.15, 1.0,10000.0,300.0,0,2608)
DeclareVariable("chiWSE.jun2.res1.eta_default", "Dynamic viscosity, used to compute transition to turbulent flow regime [Pa.s]",\
 2951, 0.001, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res1.m_flow_nominal_pos", "Absolute value of nominal flow rate [kg/s]",\
 2952, 292.9051855066175, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res1.dp_nominal_pos", "Absolute value of nominal pressure difference [Pa|Pa]",\
 2953, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res1.deltaM", "Fraction of nominal mass flow rate where transition to turbulent occurs [1]",\
 2954, 0.3, 1E-06,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.jun2.res1.k", "Flow coefficient, k=m_flow/dp^(1/n)", 2955,\
 0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.jun2.res1.disableComputeFlowResistance_internal", \
"=false to disable computation of flow resistance [:#(type=Boolean)]", 2956, \
false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.jun2.res1.computeFlowResistance", "Flag to enable/disable computation of flow resistance [:#(type=Boolean)]",\
 2957, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.jun2.res1.coeM", "Precomputed coefficient for linearized or fully laminar flow [kg/(s.Pa)]",\
 2958, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res1.coeP", "Precomputed coefficient for linearized or fully laminar flow [s.Pa/kg]",\
 2959, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res1.fullyTurbulent", "If true, fully turbulent, simpler model, is used [:#(type=Boolean)]",\
 2960, true, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.jun2.res1.fullyLaminar", "If true, fully turbulent, simpler model, is used [:#(type=Boolean)]",\
 2961, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.jun2.res1.computePowerLaw", "Flag, true if the power law model coefficients need to be computed [:#(type=Boolean)]",\
 2962, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.jun2.res1.dp_turbulent", "Pressure difference where turbulent flow occurs [Pa|Pa]",\
 4800, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res1.m", "Flow exponent for the pressure drop", 4801,\
 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res1.a1", "Polynomial coefficient for regularized implementation of flow resistance",\
 4802, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res1.a3", "Polynomial coefficient for regularized implementation of flow resistance",\
 4803, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res1.a5", "Polynomial coefficient for regularized implementation of flow resistance",\
 4804, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res1.C", "Coefficient 1/k^n, based on the definition k = m_flow / dp^(1/n)",\
 4805, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res1.b1", "Polynomial coefficient for regularized implementation of flow resistance",\
 4806, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res1.b3", "Polynomial coefficient for regularized implementation of flow resistance",\
 4807, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res1.b5", "Polynomial coefficient for regularized implementation of flow resistance",\
 4808, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res2.allowFlowReversal", "= false to simplify equations, assuming, but not enforcing, no flow reversal [:#(type=Boolean)]",\
 2963, true, 0.0,0.0,0.0,0,515)
DeclareAlias2("chiWSE.jun2.res2.port_a.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "mWaterActual", -1, 5, 5566, 132)
DeclareAlias2("chiWSE.jun2.res2.port_a.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "chilledWaterPressureReference.p", 1, 7, 44112, 4)
DeclareAlias2("chiWSE.jun2.res2.port_a.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "TCHWSupply.port_b.h_outflow", 1, 5, 5412, 4)
DeclareAlias2("chiWSE.jun2.res2.port_b.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "mWaterActual", 1, 5, 5566, 132)
DeclareAlias2("chiWSE.jun2.res2.port_b.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "chilledWaterPressureReference.p", 1, 7, 44112, 4)
DeclareAlias2("chiWSE.jun2.res2.port_b.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "TCHWSupply.port_a.h_outflow", 1, 5, 5411, 4)
DeclareVariable("chiWSE.jun2.res2.m_flow_nominal", "Nominal mass flow rate [kg/s]",\
 2964, -292.9051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.jun2.res2.m_flow_small", "Small mass flow rate for regularization of zero flow [kg/s]",\
 2965, 0.02929051855066175, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.jun2.res2.show_T", "= true, if actual temperature at port is computed [:#(type=Boolean)]",\
 2966, false, 0.0,0.0,0.0,0,1539)
DeclareAlias2("chiWSE.jun2.res2.m_flow", "Mass flow rate from port_a to port_b (m_flow > 0 is design flow direction) [kg/s]",\
 "mWaterActual", -1, 5, 5566, 0)
DeclareVariable("chiWSE.jun2.res2.dp", "Pressure difference between port_a and port_b [Pa|Pa]",\
 2967, 0, 0.0,0.0,1.0,0,513)
DeclareVariable("chiWSE.jun2.res2._m_flow_start", "Start value for m_flow, used to avoid a warning if not set in m_flow, and to avoid m_flow.start in parameter window [kg/s]",\
 2968, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res2._dp_start", "Start value for dp, used to avoid a warning if not set in dp, and to avoid dp.start in parameter window [Pa|Pa]",\
 2969, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res2.homotopyInitialization", "= true, use homotopy method [:#(type=Boolean)]",\
 2970, true, 0.0,0.0,0.0,0,1539)
DeclareVariable("chiWSE.jun2.res2.from_dp", "= true, use m_flow = f(dp) else dp = f(m_flow) [:#(type=Boolean)]",\
 2971, true, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.jun2.res2.n", "Flow exponent, n=1 for laminar, n=2 for turbulent",\
 2972, 2.0, 1.0,2.0,0.0,0,513)
DeclareVariable("chiWSE.jun2.res2.dp_nominal", "Pressure drop at nominal mass flow rate [Pa|Pa]",\
 2973, 0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.jun2.res2.linearized", "= true, use linear relation between m_flow and dp for any flow rate [:#(type=Boolean)]",\
 2974, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.jun2.res2.m_flow_turbulent", "Turbulent flow if |m_flow| >= m_flow_turbulent [kg/s]",\
 2975, 0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareParameter("chiWSE.jun2.res2.sta_default.p", "Absolute pressure of medium [Pa|bar]",\
 44329, 300000.0, 0.0,100000000.0,100000.0,0,2608)
DeclareParameter("chiWSE.jun2.res2.sta_default.T", "Temperature of medium [K;degC]",\
 44330, 293.15, 1.0,10000.0,300.0,0,2608)
DeclareVariable("chiWSE.jun2.res2.eta_default", "Dynamic viscosity, used to compute transition to turbulent flow regime [Pa.s]",\
 2976, 0.001, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res2.m_flow_nominal_pos", "Absolute value of nominal flow rate [kg/s]",\
 2977, 292.9051855066175, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res2.dp_nominal_pos", "Absolute value of nominal pressure difference [Pa|Pa]",\
 2978, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res2.deltaM", "Fraction of nominal mass flow rate where transition to turbulent occurs [1]",\
 2979, 0.3, 1E-06,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.jun2.res2.k", "Flow coefficient, k=m_flow/dp^(1/n)", 2980,\
 0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.jun2.res2.disableComputeFlowResistance_internal", \
"=false to disable computation of flow resistance [:#(type=Boolean)]", 2981, \
false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.jun2.res2.computeFlowResistance", "Flag to enable/disable computation of flow resistance [:#(type=Boolean)]",\
 2982, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.jun2.res2.coeM", "Precomputed coefficient for linearized or fully laminar flow [kg/(s.Pa)]",\
 2983, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res2.coeP", "Precomputed coefficient for linearized or fully laminar flow [s.Pa/kg]",\
 2984, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res2.fullyTurbulent", "If true, fully turbulent, simpler model, is used [:#(type=Boolean)]",\
 2985, true, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.jun2.res2.fullyLaminar", "If true, fully turbulent, simpler model, is used [:#(type=Boolean)]",\
 2986, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.jun2.res2.computePowerLaw", "Flag, true if the power law model coefficients need to be computed [:#(type=Boolean)]",\
 2987, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.jun2.res2.dp_turbulent", "Pressure difference where turbulent flow occurs [Pa|Pa]",\
 4809, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res2.m", "Flow exponent for the pressure drop", 4810,\
 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res2.a1", "Polynomial coefficient for regularized implementation of flow resistance",\
 4811, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res2.a3", "Polynomial coefficient for regularized implementation of flow resistance",\
 4812, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res2.a5", "Polynomial coefficient for regularized implementation of flow resistance",\
 4813, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res2.C", "Coefficient 1/k^n, based on the definition k = m_flow / dp^(1/n)",\
 4814, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res2.b1", "Polynomial coefficient for regularized implementation of flow resistance",\
 4815, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res2.b3", "Polynomial coefficient for regularized implementation of flow resistance",\
 4816, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res2.b5", "Polynomial coefficient for regularized implementation of flow resistance",\
 4817, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res3.allowFlowReversal", "= false to simplify equations, assuming, but not enforcing, no flow reversal [:#(type=Boolean)]",\
 2988, true, 0.0,0.0,0.0,0,515)
DeclareAlias2("chiWSE.jun2.res3.port_a.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.chiPar.port_a2.m_flow", 1, 5, 5590, 132)
DeclareAlias2("chiWSE.jun2.res3.port_a.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "chilledWaterPressureReference.p", 1, 7, 44112, 4)
DeclareAlias2("chiWSE.jun2.res3.port_a.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "chiWSE.jun2.port_3.h_outflow", 1, 5, 5729, 4)
DeclareAlias2("chiWSE.jun2.res3.port_b.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.chiPar.port_a2.m_flow", -1, 5, 5590, 132)
DeclareAlias2("chiWSE.jun2.res3.port_b.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "chilledWaterPressureReference.p", 1, 7, 44112, 4)
DeclareAlias2("chiWSE.jun2.res3.port_b.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "chiWSE.chiPar.port_a2.h_outflow", 1, 5, 5592, 4)
DeclareVariable("chiWSE.jun2.res3.m_flow_nominal", "Nominal mass flow rate [kg/s]",\
 2989, 292.9051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.jun2.res3.m_flow_small", "Small mass flow rate for regularization of zero flow [kg/s]",\
 2990, 0.02929051855066175, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.jun2.res3.show_T", "= true, if actual temperature at port is computed [:#(type=Boolean)]",\
 2991, false, 0.0,0.0,0.0,0,1539)
DeclareAlias2("chiWSE.jun2.res3.m_flow", "Mass flow rate from port_a to port_b (m_flow > 0 is design flow direction) [kg/s]",\
 "chiWSE.chiPar.port_a2.m_flow", 1, 5, 5590, 0)
DeclareVariable("chiWSE.jun2.res3.dp", "Pressure difference between port_a and port_b [Pa|Pa]",\
 2992, 0, 0.0,0.0,1.0,0,513)
DeclareVariable("chiWSE.jun2.res3._m_flow_start", "Start value for m_flow, used to avoid a warning if not set in m_flow, and to avoid m_flow.start in parameter window [kg/s]",\
 2993, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res3._dp_start", "Start value for dp, used to avoid a warning if not set in dp, and to avoid dp.start in parameter window [Pa|Pa]",\
 2994, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res3.homotopyInitialization", "= true, use homotopy method [:#(type=Boolean)]",\
 2995, true, 0.0,0.0,0.0,0,1539)
DeclareVariable("chiWSE.jun2.res3.from_dp", "= true, use m_flow = f(dp) else dp = f(m_flow) [:#(type=Boolean)]",\
 2996, true, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.jun2.res3.n", "Flow exponent, n=1 for laminar, n=2 for turbulent",\
 2997, 2.0, 1.0,2.0,0.0,0,513)
DeclareVariable("chiWSE.jun2.res3.dp_nominal", "Pressure drop at nominal mass flow rate [Pa|Pa]",\
 2998, 0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.jun2.res3.linearized", "= true, use linear relation between m_flow and dp for any flow rate [:#(type=Boolean)]",\
 2999, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.jun2.res3.m_flow_turbulent", "Turbulent flow if |m_flow| >= m_flow_turbulent [kg/s]",\
 3000, 0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareParameter("chiWSE.jun2.res3.sta_default.p", "Absolute pressure of medium [Pa|bar]",\
 44331, 300000.0, 0.0,100000000.0,100000.0,0,2608)
DeclareParameter("chiWSE.jun2.res3.sta_default.T", "Temperature of medium [K;degC]",\
 44332, 293.15, 1.0,10000.0,300.0,0,2608)
DeclareVariable("chiWSE.jun2.res3.eta_default", "Dynamic viscosity, used to compute transition to turbulent flow regime [Pa.s]",\
 3001, 0.001, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res3.m_flow_nominal_pos", "Absolute value of nominal flow rate [kg/s]",\
 3002, 292.9051855066175, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res3.dp_nominal_pos", "Absolute value of nominal pressure difference [Pa|Pa]",\
 3003, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res3.deltaM", "Fraction of nominal mass flow rate where transition to turbulent occurs [1]",\
 3004, 0.3, 1E-06,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.jun2.res3.k", "Flow coefficient, k=m_flow/dp^(1/n)", 3005,\
 0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.jun2.res3.disableComputeFlowResistance_internal", \
"=false to disable computation of flow resistance [:#(type=Boolean)]", 3006, \
false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.jun2.res3.computeFlowResistance", "Flag to enable/disable computation of flow resistance [:#(type=Boolean)]",\
 3007, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.jun2.res3.coeM", "Precomputed coefficient for linearized or fully laminar flow [kg/(s.Pa)]",\
 3008, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res3.coeP", "Precomputed coefficient for linearized or fully laminar flow [s.Pa/kg]",\
 3009, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res3.fullyTurbulent", "If true, fully turbulent, simpler model, is used [:#(type=Boolean)]",\
 3010, true, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.jun2.res3.fullyLaminar", "If true, fully turbulent, simpler model, is used [:#(type=Boolean)]",\
 3011, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.jun2.res3.computePowerLaw", "Flag, true if the power law model coefficients need to be computed [:#(type=Boolean)]",\
 3012, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.jun2.res3.dp_turbulent", "Pressure difference where turbulent flow occurs [Pa|Pa]",\
 4818, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res3.m", "Flow exponent for the pressure drop", 4819,\
 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res3.a1", "Polynomial coefficient for regularized implementation of flow resistance",\
 4820, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res3.a3", "Polynomial coefficient for regularized implementation of flow resistance",\
 4821, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res3.a5", "Polynomial coefficient for regularized implementation of flow resistance",\
 4822, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res3.C", "Coefficient 1/k^n, based on the definition k = m_flow / dp^(1/n)",\
 4823, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res3.b1", "Polynomial coefficient for regularized implementation of flow resistance",\
 4824, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res3.b3", "Polynomial coefficient for regularized implementation of flow resistance",\
 4825, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.res3.b5", "Polynomial coefficient for regularized implementation of flow resistance",\
 4826, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.jun2.have_controlVolume", "Boolean flag used to remove conditional components [:#(type=Boolean)]",\
 3013, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.jun2.port_internal.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 3014, 0.0, -100000.0,100000.0,0.0,0,2825)
DeclareAlias2("chiWSE.jun2.port_internal.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "chilledWaterPressureReference.p", 1, 7, 44112, 1028)
DeclareVariable("chiWSE.jun2.port_internal.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 5730, 0.0, -10000000000.0,10000000000.0,1000000.0,0,2568)
DeclareVariable("chiWSE.jun2.homotopyInitialization", "= true, use homotopy method [:#(type=Boolean)]",\
 3015, true, 0.0,0.0,0.0,0,1539)
DeclareVariable("chiWSE.jun2.m_flow_nominal[1]", "Mass flow rate. Set negative at outflowing ports. [kg/s]",\
 3016, 292.9051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.jun2.m_flow_nominal[2]", "Mass flow rate. Set negative at outflowing ports. [kg/s]",\
 3017, -292.9051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.jun2.m_flow_nominal[3]", "Mass flow rate. Set negative at outflowing ports. [kg/s]",\
 3018, 292.9051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.jun2.dp_nominal[1]", "Pressure drop at nominal mass flow rate, set to zero or negative number at outflowing ports. [Pa|Pa]",\
 3019, 0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.jun2.dp_nominal[2]", "Pressure drop at nominal mass flow rate, set to zero or negative number at outflowing ports. [Pa|Pa]",\
 3020, 0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.jun2.dp_nominal[3]", "Pressure drop at nominal mass flow rate, set to zero or negative number at outflowing ports. [Pa|Pa]",\
 3021, 0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.jun2.n", "Flow exponent, n=1 for laminar, n=2 for turbulent",\
 3022, 2, 1.0,2.0,0.0,0,513)
DeclareVariable("chiWSE.jun2.deltaM", "Fraction of nominal mass flow rate where transition to turbulent occurs [1]",\
 3023, 0.3, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.jun2.linearized", "= true, use linear relation between m_flow and dp for any flow rate [:#(type=Boolean)]",\
 3024, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.tauPump", "Time constant of fluid volume for nominal flow in pumps, used if energy or mass balance is dynamic [s]",\
 3025, 1, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.numPum", "Number of pumps [:#(type=Integer)]", 3026, 1, \
0.0,0.0,0.0,0,517)
DeclareVariable("chiWSE.perPum[1].pressure.V_flow[1]", "Volume flow rate at user-selected operating points [m3/s]",\
 3027, 0.0585810371013235, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.perPum[1].pressure.V_flow[2]", "Volume flow rate at user-selected operating points [m3/s]",\
 3028, 0.1757431113039705, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.perPum[1].pressure.V_flow[3]", "Volume flow rate at user-selected operating points [m3/s]",\
 3029, 0.2929051855066175, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.perPum[1].pressure.V_flow[4]", "Volume flow rate at user-selected operating points [m3/s]",\
 3030, 0.351486222607941, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.perPum[1].pressure.dp[1]", "Fan or pump total pressure at these flow rates [Pa|Pa]",\
 3031, 60000.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.perPum[1].pressure.dp[2]", "Fan or pump total pressure at these flow rates [Pa|Pa]",\
 3032, 55000.00000000001, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.perPum[1].pressure.dp[3]", "Fan or pump total pressure at these flow rates [Pa|Pa]",\
 3033, 50000.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.perPum[1].pressure.dp[4]", "Fan or pump total pressure at these flow rates [Pa|Pa]",\
 3034, 30000.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.perPum[1].V_flow_max", "Volume flow rate on the curve when pressure rise is zero [m3/s]",\
 3035, 0.4393577782599263, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.perPum[1].dpMax", "Pressure rise on the curve when flow rate is zero [Pa|Pa]",\
 3036, 62500.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.perPum[1].etaHydMet", "Efficiency computation method for the hydraulic efficiency etaHyd [:#(type=Buildings.Fluid.Movers.BaseClasses.Types.HydraulicEfficiencyMethod)]",\
 3037, 4, 1.0,4.0,0.0,0,517)
DeclareVariable("chiWSE.perPum[1].etaMotMet", "Efficiency computation method for the motor efficiency etaMot [:#(type=Buildings.Fluid.Movers.BaseClasses.Types.MotorEfficiencyMethod)]",\
 3038, 4, 1.0,4.0,0.0,0,517)
DeclareVariable("chiWSE.perPum[1].powerOrEfficiencyIsHydraulic", \
"=true if hydraulic power or efficiency is provided, instead of total [:#(type=Boolean)]",\
 3039, true, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.perPum[1].efficiency.V_flow[1]", "Volumetric flow rate at user-selected operating points [m3/s]",\
 4827, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.perPum[1].efficiency.eta[1]", "Fan or pump efficiency at these flow rates [1]",\
 4828, 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.perPum[1].motorEfficiency.V_flow[1]", "Volumetric flow rate at user-selected operating points [m3/s]",\
 4829, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.perPum[1].motorEfficiency.eta[1]", "Fan or pump efficiency at these flow rates [1]",\
 4830, 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.perPum[1].motorEfficiency_yMot.y[1]", "Part load ratio, y = PEle/PEle_nominal",\
 4831, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.perPum[1].motorEfficiency_yMot.eta[1]", "Fan or pump efficiency at these part load ratios [1]",\
 4832, 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.perPum[1].power.V_flow[1]", "Volume flow rate at user-selected operating points [m3/s]",\
 4833, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.perPum[1].power.P[1]", "Fan or pump electrical power at these flow rates [W]",\
 4834, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.perPum[1].peak.V_flow", "Volume flow rate at peak efficiency [m3/s]",\
 4835, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.perPum[1].peak.dp", "Pressure rise at peak efficiency [Pa|Pa]",\
 4836, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.perPum[1].peak.eta", "Peak efficiency [1]", 4837, 0.0, \
0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.perPum[1].peak_internal.V_flow", "Volume flow rate at peak efficiency [m3/s]",\
 4838, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.perPum[1].peak_internal.dp", "Pressure rise at peak efficiency [Pa|Pa]",\
 4839, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.perPum[1].peak_internal.eta", "Peak efficiency [1]", 4840,\
 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.perPum[1].motorCooledByFluid", "If true, then motor heat is added to fluid stream [:#(type=Boolean)]",\
 4841, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.perPum[1].WMot_nominal", "Rated motor power [W]", 4842, \
0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.perPum[1].etaMot_max", "Maximum motor efficiency [1]", 4843,\
 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.perPum[1].motorEfficiency_yMot_generic.y[1]", \
"Part load ratio, y = PEle/PEle_nominal", 4844, 0.0, 0.0,1.7976931348623157E+308,\
0.0,0,513)
DeclareVariable("chiWSE.perPum[1].motorEfficiency_yMot_generic.y[2]", \
"Part load ratio, y = PEle/PEle_nominal", 4845, 0.0, 0.0,1.7976931348623157E+308,\
0.0,0,513)
DeclareVariable("chiWSE.perPum[1].motorEfficiency_yMot_generic.y[3]", \
"Part load ratio, y = PEle/PEle_nominal", 4846, 0.0, 0.0,1.7976931348623157E+308,\
0.0,0,513)
DeclareVariable("chiWSE.perPum[1].motorEfficiency_yMot_generic.y[4]", \
"Part load ratio, y = PEle/PEle_nominal", 4847, 0.0, 0.0,1.7976931348623157E+308,\
0.0,0,513)
DeclareVariable("chiWSE.perPum[1].motorEfficiency_yMot_generic.y[5]", \
"Part load ratio, y = PEle/PEle_nominal", 4848, 0.0, 0.0,1.7976931348623157E+308,\
0.0,0,513)
DeclareVariable("chiWSE.perPum[1].motorEfficiency_yMot_generic.y[6]", \
"Part load ratio, y = PEle/PEle_nominal", 4849, 0.0, 0.0,1.7976931348623157E+308,\
0.0,0,513)
DeclareVariable("chiWSE.perPum[1].motorEfficiency_yMot_generic.y[7]", \
"Part load ratio, y = PEle/PEle_nominal", 4850, 0.0, 0.0,1.7976931348623157E+308,\
0.0,0,513)
DeclareVariable("chiWSE.perPum[1].motorEfficiency_yMot_generic.y[8]", \
"Part load ratio, y = PEle/PEle_nominal", 4851, 0.0, 0.0,1.7976931348623157E+308,\
0.0,0,513)
DeclareVariable("chiWSE.perPum[1].motorEfficiency_yMot_generic.y[9]", \
"Part load ratio, y = PEle/PEle_nominal", 4852, 0.0, 0.0,1.7976931348623157E+308,\
0.0,0,513)
DeclareVariable("chiWSE.perPum[1].motorEfficiency_yMot_generic.eta[1]", \
"Fan or pump efficiency at these part load ratios [1]", 4853, 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.perPum[1].motorEfficiency_yMot_generic.eta[2]", \
"Fan or pump efficiency at these part load ratios [1]", 4854, 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.perPum[1].motorEfficiency_yMot_generic.eta[3]", \
"Fan or pump efficiency at these part load ratios [1]", 4855, 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.perPum[1].motorEfficiency_yMot_generic.eta[4]", \
"Fan or pump efficiency at these part load ratios [1]", 4856, 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.perPum[1].motorEfficiency_yMot_generic.eta[5]", \
"Fan or pump efficiency at these part load ratios [1]", 4857, 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.perPum[1].motorEfficiency_yMot_generic.eta[6]", \
"Fan or pump efficiency at these part load ratios [1]", 4858, 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.perPum[1].motorEfficiency_yMot_generic.eta[7]", \
"Fan or pump efficiency at these part load ratios [1]", 4859, 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.perPum[1].motorEfficiency_yMot_generic.eta[8]", \
"Fan or pump efficiency at these part load ratios [1]", 4860, 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.perPum[1].motorEfficiency_yMot_generic.eta[9]", \
"Fan or pump efficiency at these part load ratios [1]", 4861, 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.perPum[1].haveWMot_nominal", "= true, if the rated motor power is provided [:#(type=Boolean)]",\
 4862, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.perPum[1].speed_nominal", "Nominal rotational speed for flow characteristic [1]",\
 4863, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.perPum[1].constantSpeed", "Normalized speed set point, used if inputType = Buildings.Fluid.Types.InputType.Constant [1]",\
 4864, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.perPum[1].speeds[1]", "Vector of normalized speed set points, used if inputType = Buildings.Fluid.Types.InputType.Stages [1]",\
 4865, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.perPum[1].havePressureCurve", "= true, if default record values are being used [:#(type=Boolean)]",\
 3040, true, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.addPowerToMedium", "Set to false to avoid any power (=heat and flow work) being added to medium (may give simpler equations) [:#(type=Boolean)]",\
 3041, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.use_riseTime", "Set to true to continuously change motor speed [:#(type=Boolean)]",\
 3042, true, 0.0,0.0,0.0,0,515)
DeclareParameter("chiWSE.riseTime", "Time needed to open or close valve [s]", 44333,\
 30, 0.0,0.0,0.0,0,560)
DeclareVariable("chiWSE.initPum", "Type of initialization (no init/steady state/initial state/initial output) [:#(type=Modelica.Blocks.Types.Init)]",\
 3043, 4, 1.0,4.0,0.0,0,517)
DeclareParameter("chiWSE.yPum_start[1]", "Initial value of output:0-closed, 1-fully opened",\
 44334, 0, 0.0,0.0,0.0,0,560)
DeclareParameter("chiWSE.yValPum_start[1]", "Initial value of output:0-closed, 1-fully opened",\
 44335, 0, 0.0,0.0,0.0,0,560)
DeclareParameter("chiWSE.lValPum", "Valve leakage, l=Kv(y=0)/Kv(y=1)", 44336, \
0.0001, 0.0,0.0,0.0,0,560)
DeclareAlias2("chiWSE.yPum[1]", "Constant normalized rotational speed [1]", \
"internalPumpSpeed.k", 1, 7, 44346, 0)
DeclareVariable("chiWSE.powPum[1]", "Electrical power consumed by the pumps [W]",\
 5731, 0.0, 0.0,0.0,0.0,0,512)
DeclareVariable("chiWSE.pum.allowFlowReversal", "= false to simplify equations, assuming, but not enforcing, no flow reversal [:#(type=Boolean)]",\
 3044, true, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.pum.port_a.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 5732, 0.0, -100000.0,100000.0,292.9051855066175,0,776)
DeclareAlias2("chiWSE.pum.port_a.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "chiWSE.wse.port_b2.p", 1, 5, 5642, 4)
DeclareVariable("chiWSE.pum.port_a.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 5733, 83680.0, -10000000000.0,10000000000.0,83680.0,0,520)
DeclareAlias2("chiWSE.pum.port_b.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.pum.port_a.m_flow", -1, 5, 5732, 132)
DeclareAlias2("chiWSE.pum.port_b.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "chiWSE.chiPar.port_a2.p", 1, 5, 5591, 4)
DeclareVariable("chiWSE.pum.port_b.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 5734, 83680.0, -10000000000.0,10000000000.0,83680.0,0,520)
DeclareVariable("chiWSE.pum.m_flow_nominal", "Nominal mass flow rate [kg/s]", 3045,\
 292.9051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.pum.m_flow_small", "Small mass flow rate for regularization of zero flow [kg/s]",\
 3046, 0.02929051855066175, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.show_T", "= true, if actual temperature at port is computed [:#(type=Boolean)]",\
 3047, false, 0.0,0.0,0.0,0,1539)
DeclareAlias2("chiWSE.pum.m_flow", "Mass flow rate from port_a to port_b (m_flow > 0 is design flow direction) [kg/s]",\
 "chiWSE.pum.port_a.m_flow", 1, 5, 5732, 0)
DeclareVariable("chiWSE.pum.dp", "Pressure difference between port_a and port_b [Pa|Pa]",\
 5735, 0.0, 0.0,0.0,0.0,0,512)
DeclareVariable("chiWSE.pum._m_flow_start", "Start value for m_flow, used to avoid a warning if not set in m_flow, and to avoid m_flow.start in parameter window [kg/s]",\
 3048, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum._dp_start", "Start value for dp, used to avoid a warning if not set in dp, and to avoid dp.start in parameter window [Pa|Pa]",\
 3049, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.CvData", "Selection of flow coefficient [:#(type=Buildings.Fluid.Types.CvTypes)]",\
 3050, 1, 1.0,4.0,0.0,0,517)
DeclareVariable("chiWSE.pum.Kv", "Kv (metric) flow coefficient [m3/h/(bar)^(1/2)] []",\
 4866, 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.pum.Cv", "Cv (US) flow coefficient [USG/min/(psi)^(1/2)] []",\
 4867, 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.pum.Av", "Av (metric) flow coefficient [m2]", 4868, 0.0,\
 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.pum.deltaM", "Fraction of nominal flow rate where linearization starts, if y=1 [1]",\
 3051, 0.1, 0.0,0.0,0.0,0,513)
DeclareParameter("chiWSE.pum.dpValve_nominal", "Nominal pressure drop of fully open valve, used if CvData=Buildings.Fluid.Types.CvTypes.OpPoint [Pa|Pa]",\
 44337, 6000, 0.0,1.7976931348623157E+308,0.0,0,560)
DeclareParameter("chiWSE.pum.rhoStd", "Inlet density for which valve coefficients are defined [kg/m3|g/cm3]",\
 44338, 995.586, 0.0,1.7976931348623157E+308,0.0,0,560)
DeclareVariable("chiWSE.pum.Kv_SI", "Flow coefficient for fully open valve in SI units, Kv=m_flow/sqrt(dp) [kg/s/(Pa)^(1/2)] [m(1/2).kg(1/2)]",\
 4869, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.homotopyInitialization", "= true, use homotopy method [:#(type=Boolean)]",\
 3052, true, 0.0,0.0,0.0,0,1539)
DeclareVariable("chiWSE.pum.num", "The number of pumps [:#(type=Integer)]", 3053,\
 1, 0.0,0.0,0.0,0,517)
DeclareVariable("chiWSE.pum.addPowerToMedium", "Set to false to avoid any power (=heat and flow work) being added to medium (may give simpler equations) [:#(type=Boolean)]",\
 3054, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.pum.tau", "Time constant at nominal flow (if energyDynamics <> SteadyState) [s]",\
 3055, 1, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.pum.use_riseTime", "Set to true to continuously change motor speed [:#(type=Boolean)]",\
 3056, true, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.pum.use_strokeTime", "Set to true to continuously change valve position [:#(type=Boolean)]",\
 3057, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.pum.riseTime", "Time needed to change motor speed [s]", 4870,\
 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.pum.init", "Type of initialization (no init/steady state/initial state/initial output) [:#(type=Modelica.Blocks.Types.Init)]",\
 3058, 4, 1.0,4.0,0.0,0,517)
DeclareVariable("chiWSE.pum.yPump_start[1]", "Initial value of pump signals", 4871,\
 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.pum.l", "Valve leakage, l=Kv(y=0)/Kv(y=1)", 4872, 0.0, \
0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.pum.strokeTime", "Time needed to open or close valve [s]",\
 4873, 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.pum.yValve_start[1]", "Initial value of valve signals", 4874,\
 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.pum.energyDynamics", "Type of energy balance: dynamic (3 initialization options) or steady state [:#(type=Modelica.Fluid.Types.Dynamics)]",\
 3059, 2, 1.0,4.0,0.0,0,517)
DeclareVariable("chiWSE.pum.p_start", "Start value of pressure [Pa|bar]", 3060, \
300000.0, 0.0,100000000.0,100000.0,0,513)
DeclareVariable("chiWSE.pum.T_start", "Start value of temperature [K;degC]", 3061,\
 293.15, 1.0,10000.0,300.0,0,513)
DeclareVariable("chiWSE.pum.X_start[1]", "Start value of mass fractions m_i/m [kg/kg]",\
 4875, 0.0, 0.0,1.0,0.1,0,513)
DeclareVariable("chiWSE.pum.from_dp", "= true, use m_flow = f(dp) else dp = f(m_flow) [:#(type=Boolean)]",\
 3062, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.pum.linearizeFlowResistance", "= true, use linear relation between m_flow and dp for any flow rate [:#(type=Boolean)]",\
 3063, false, 0.0,0.0,0.0,0,515)
DeclareParameter("chiWSE.pum.threshold", "Hysteresis threshold", 44339, 0.05, \
0.01,1.7976931348623157E+308,0.0,0,560)
DeclareAlias2("chiWSE.pum.u[1]", "Continuous input signal for the flow machine [1]",\
 "internalPumpSpeed.k", 1, 7, 44346, 0)
DeclareAlias2("chiWSE.pum.P[1]", "Electrical power consumed by the pumps [W]", \
"chiWSE.powPum[1]", 1, 5, 5731, 0)
DeclareVariable("chiWSE.pum.pum[1].energyDynamics", "Type of energy balance: dynamic (3 initialization options) or steady state [:#(type=Modelica.Fluid.Types.Dynamics)]",\
 3064, 2, 1.0,4.0,0.0,0,517)
DeclareVariable("chiWSE.pum.pum[1].massDynamics", "Type of mass balance: dynamic (3 initialization options) or steady state, must be steady state if energyDynamics is steady state [:#(type=Modelica.Fluid.Types.Dynamics)]",\
 3065, 2, 1.0,4.0,0.0,0,517)
DeclareVariable("chiWSE.pum.pum[1].substanceDynamics", "Type of independent mass fraction balance: dynamic (3 initialization options) or steady state [:#(type=Modelica.Fluid.Types.Dynamics)]",\
 3066, 2, 1.0,4.0,0.0,0,517)
DeclareVariable("chiWSE.pum.pum[1].traceDynamics", "Type of trace substance balance: dynamic (3 initialization options) or steady state [:#(type=Modelica.Fluid.Types.Dynamics)]",\
 3067, 2, 1.0,4.0,0.0,0,517)
DeclareVariable("chiWSE.pum.pum[1].p_start", "Start value of pressure [Pa|bar]",\
 3068, 300000.0, 0.0,100000000.0,100000.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].T_start", "Start value of temperature [K;degC]",\
 3069, 293.15, 1.0,10000.0,300.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].X_start[1]", "Start value of mass fractions m_i/m [kg/kg]",\
 4876, 0.0, 0.0,1.0,0.1,0,513)
DeclareVariable("chiWSE.pum.pum[1].mSenFac", "Factor for scaling the sensible thermal mass of the volume",\
 3070, 1, 1.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].wrongEnergyMassBalanceConfiguration", \
"True if configuration of energy and mass balance is wrong. [:#(type=Boolean)]",\
 3071, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.pum.pum[1].allowFlowReversal", "= false to simplify equations, assuming, but not enforcing, no flow reversal [:#(type=Boolean)]",\
 3072, true, 0.0,0.0,0.0,0,515)
DeclareAlias2("chiWSE.pum.pum[1].port_a.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.pum.port_a.m_flow", 1, 5, 5732, 132)
DeclareAlias2("chiWSE.pum.pum[1].port_a.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "chiWSE.wse.port_b2.p", 1, 5, 5642, 4)
DeclareAlias2("chiWSE.pum.pum[1].port_a.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "chiWSE.pum.port_a.h_outflow", 1, 5, 5733, 4)
DeclareAlias2("chiWSE.pum.pum[1].port_b.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.pum.port_a.m_flow", -1, 5, 5732, 132)
DeclareVariable("chiWSE.pum.pum[1].port_b.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 5736, 300000.0, 0.0,100000000.0,100000.0,0,520)
DeclareAlias2("chiWSE.pum.pum[1].port_b.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "chiWSE.pum.port_b.h_outflow", 1, 5, 5734, 4)
DeclareVariable("chiWSE.pum.pum[1].per.pressure.V_flow[1]", "Volume flow rate at user-selected operating points [m3/s]",\
 3073, 0.0585810371013235, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.pressure.V_flow[2]", "Volume flow rate at user-selected operating points [m3/s]",\
 3074, 0.1757431113039705, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.pressure.V_flow[3]", "Volume flow rate at user-selected operating points [m3/s]",\
 3075, 0.2929051855066175, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.pressure.V_flow[4]", "Volume flow rate at user-selected operating points [m3/s]",\
 3076, 0.351486222607941, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.pressure.dp[1]", "Fan or pump total pressure at these flow rates [Pa|Pa]",\
 3077, 60000.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.pressure.dp[2]", "Fan or pump total pressure at these flow rates [Pa|Pa]",\
 3078, 55000.00000000001, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.pressure.dp[3]", "Fan or pump total pressure at these flow rates [Pa|Pa]",\
 3079, 50000.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.pressure.dp[4]", "Fan or pump total pressure at these flow rates [Pa|Pa]",\
 3080, 30000.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.V_flow_max", "Volume flow rate on the curve when pressure rise is zero [m3/s]",\
 3081, 0.4393577782599263, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.dpMax", "Pressure rise on the curve when flow rate is zero [Pa|Pa]",\
 3082, 62500.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.etaHydMet", "Efficiency computation method for the hydraulic efficiency etaHyd [:#(type=Buildings.Fluid.Movers.BaseClasses.Types.HydraulicEfficiencyMethod)]",\
 3083, 4, 1.0,4.0,0.0,0,517)
DeclareVariable("chiWSE.pum.pum[1].per.etaMotMet", "Efficiency computation method for the motor efficiency etaMot [:#(type=Buildings.Fluid.Movers.BaseClasses.Types.MotorEfficiencyMethod)]",\
 3084, 4, 1.0,4.0,0.0,0,517)
DeclareVariable("chiWSE.pum.pum[1].per.powerOrEfficiencyIsHydraulic", \
"=true if hydraulic power or efficiency is provided, instead of total [:#(type=Boolean)]",\
 3085, true, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.pum.pum[1].per.efficiency.V_flow[1]", "Volumetric flow rate at user-selected operating points [m3/s]",\
 4877, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.efficiency.eta[1]", "Fan or pump efficiency at these flow rates [1]",\
 4878, 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.motorEfficiency.V_flow[1]", \
"Volumetric flow rate at user-selected operating points [m3/s]", 4879, 0.0, 0.0,\
1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.motorEfficiency.eta[1]", "Fan or pump efficiency at these flow rates [1]",\
 4880, 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.motorEfficiency_yMot.y[1]", \
"Part load ratio, y = PEle/PEle_nominal", 4881, 0.0, 0.0,1.7976931348623157E+308,\
0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.motorEfficiency_yMot.eta[1]", \
"Fan or pump efficiency at these part load ratios [1]", 4882, 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.power.V_flow[1]", "Volume flow rate at user-selected operating points [m3/s]",\
 4883, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.power.P[1]", "Fan or pump electrical power at these flow rates [W]",\
 4884, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.peak.V_flow", "Volume flow rate at peak efficiency [m3/s]",\
 4885, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.peak.dp", "Pressure rise at peak efficiency [Pa|Pa]",\
 4886, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.peak.eta", "Peak efficiency [1]", 4887, \
0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.peak_internal.V_flow", "Volume flow rate at peak efficiency [m3/s]",\
 4888, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.peak_internal.dp", "Pressure rise at peak efficiency [Pa|Pa]",\
 4889, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.peak_internal.eta", "Peak efficiency [1]",\
 4890, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.motorCooledByFluid", "If true, then motor heat is added to fluid stream [:#(type=Boolean)]",\
 4891, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.pum.pum[1].per.WMot_nominal", "Rated motor power [W]", 4892,\
 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.etaMot_max", "Maximum motor efficiency [1]",\
 4893, 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.motorEfficiency_yMot_generic.y[1]", \
"Part load ratio, y = PEle/PEle_nominal", 4894, 0.0, 0.0,1.7976931348623157E+308,\
0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.motorEfficiency_yMot_generic.y[2]", \
"Part load ratio, y = PEle/PEle_nominal", 4895, 0.0, 0.0,1.7976931348623157E+308,\
0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.motorEfficiency_yMot_generic.y[3]", \
"Part load ratio, y = PEle/PEle_nominal", 4896, 0.0, 0.0,1.7976931348623157E+308,\
0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.motorEfficiency_yMot_generic.y[4]", \
"Part load ratio, y = PEle/PEle_nominal", 4897, 0.0, 0.0,1.7976931348623157E+308,\
0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.motorEfficiency_yMot_generic.y[5]", \
"Part load ratio, y = PEle/PEle_nominal", 4898, 0.0, 0.0,1.7976931348623157E+308,\
0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.motorEfficiency_yMot_generic.y[6]", \
"Part load ratio, y = PEle/PEle_nominal", 4899, 0.0, 0.0,1.7976931348623157E+308,\
0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.motorEfficiency_yMot_generic.y[7]", \
"Part load ratio, y = PEle/PEle_nominal", 4900, 0.0, 0.0,1.7976931348623157E+308,\
0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.motorEfficiency_yMot_generic.y[8]", \
"Part load ratio, y = PEle/PEle_nominal", 4901, 0.0, 0.0,1.7976931348623157E+308,\
0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.motorEfficiency_yMot_generic.y[9]", \
"Part load ratio, y = PEle/PEle_nominal", 4902, 0.0, 0.0,1.7976931348623157E+308,\
0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.motorEfficiency_yMot_generic.eta[1]", \
"Fan or pump efficiency at these part load ratios [1]", 4903, 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.motorEfficiency_yMot_generic.eta[2]", \
"Fan or pump efficiency at these part load ratios [1]", 4904, 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.motorEfficiency_yMot_generic.eta[3]", \
"Fan or pump efficiency at these part load ratios [1]", 4905, 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.motorEfficiency_yMot_generic.eta[4]", \
"Fan or pump efficiency at these part load ratios [1]", 4906, 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.motorEfficiency_yMot_generic.eta[5]", \
"Fan or pump efficiency at these part load ratios [1]", 4907, 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.motorEfficiency_yMot_generic.eta[6]", \
"Fan or pump efficiency at these part load ratios [1]", 4908, 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.motorEfficiency_yMot_generic.eta[7]", \
"Fan or pump efficiency at these part load ratios [1]", 4909, 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.motorEfficiency_yMot_generic.eta[8]", \
"Fan or pump efficiency at these part load ratios [1]", 4910, 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.motorEfficiency_yMot_generic.eta[9]", \
"Fan or pump efficiency at these part load ratios [1]", 4911, 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.haveWMot_nominal", "= true, if the rated motor power is provided [:#(type=Boolean)]",\
 4912, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.pum.pum[1].per.speed_nominal", "Nominal rotational speed for flow characteristic [1]",\
 4913, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.constantSpeed", "Normalized speed set point, used if inputType = Buildings.Fluid.Types.InputType.Constant [1]",\
 4914, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.speeds[1]", "Vector of normalized speed set points, used if inputType = Buildings.Fluid.Types.InputType.Stages [1]",\
 4915, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].per.havePressureCurve", "= true, if default record values are being used [:#(type=Boolean)]",\
 3086, true, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.pum.pum[1].inputType", "Control input type [:#(type=Buildings.Fluid.Types.InputType)]",\
 3087, 3, 1.0,3.0,0.0,0,517)
DeclareVariable("chiWSE.pum.pum[1].constInput", "Constant input set point [1]", 4916,\
 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].stageInputs[1]", "Vector of input set points corresponding to stages [1]",\
 4917, 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].computePowerUsingSimilarityLaws", \
"= true, compute power exactly, using similarity laws. Otherwise approximate. [:#(type=Boolean)]",\
 3088, true, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.pum.pum[1].addPowerToMedium", "Set to false to avoid any power (=heat and flow work) being added to medium (may give simpler equations) [:#(type=Boolean)]",\
 3089, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.pum.pum[1].nominalValuesDefineDefaultPressureCurve", \
"Set to true to avoid warning if m_flow_nominal and dp_nominal are used to construct the default pressure curve [:#(type=Boolean)]",\
 3090, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.pum.pum[1].tau", "Time constant of fluid volume for nominal flow, used if energy or mass balance is dynamic [s]",\
 3091, 1, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].use_riseTime", "Set to true to continuously change motor speed [:#(type=Boolean)]",\
 3092, true, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.pum.pum[1].riseTime", "Time needed to change motor speed between zero and full speed [s]",\
 4918, 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].init", "Type of initialization (no init/steady state/initial state/initial output) [:#(type=Modelica.Blocks.Types.Init)]",\
 3093, 4, 1.0,4.0,0.0,0,517)
DeclareAlias2("chiWSE.pum.pum[1].y_actual", "Actual normalised fan or pump speed that is used for computations [1]",\
 "chiWSE.pum.pum[1].motSpe.y", 1, 1, 60, 0)
DeclareAlias2("chiWSE.pum.pum[1].P", "Electrical power consumed [W]", \
"chiWSE.powPum[1]", 1, 5, 5731, 0)
DeclareVariable("chiWSE.pum.pum[1].heatPort.T", "Port temperature [K;degC]", 5737,\
 293.15, 1.0,10000.0,300.0,0,520)
DeclareVariable("chiWSE.pum.pum[1].heatPort.Q_flow", "Heat flow rate (positive if flowing from outside into the component) [W]",\
 3094, 0.0, 0.0,0.0,0.0,0,777)
DeclareVariable("chiWSE.pum.pum[1].VMachine_flow", "Volume flow rate [m3/s]", 5738,\
 0.0, 0.0,0.0,0.0,0,512)
DeclareVariable("chiWSE.pum.pum[1].dpMachine", "Pressure difference [Pa|Pa]", 5739,\
 0.0, 0.0,0.0,0.0,0,512)
DeclareVariable("chiWSE.pum.pum[1].eta", "Global efficiency [1]", 5740, 0.49, \
0.0,0.0,0.0,0,512)
DeclareVariable("chiWSE.pum.pum[1].etaHyd", "Hydraulic efficiency [1]", 5741, \
0.7, 0.0,1.7976931348623157E+308,0.0,0,512)
DeclareVariable("chiWSE.pum.pum[1].etaMot", "Motor efficiency [1]", 5742, 0.7, \
0.0,0.0,0.0,0,512)
DeclareVariable("chiWSE.pum.pum[1].m_flow_small", "Small mass flow rate for regularization of zero flow [kg/s]",\
 3095, 0.02929051855066175, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.pum[1].show_T", "= true, if actual temperature at port is computed [:#(type=Boolean)]",\
 3096, false, 0.0,0.0,0.0,0,1539)
DeclareAlias2("chiWSE.pum.pum[1].m_flow", "Mass flow rate from port_a to port_b (m_flow > 0 is design flow direction) [kg/s]",\
 "chiWSE.pum.port_a.m_flow", 1, 5, 5732, 0)
DeclareVariable("chiWSE.pum.pum[1].dp", "Pressure difference between port_a and port_b [Pa|Pa]",\
 5743, 0.0, 0.0,0.0,0.0,0,512)
DeclareVariable("chiWSE.pum.pum[1]._m_flow_nominal", "Nominal mass flow rate [kg/s]",\
 3097, 349.93476242134955, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1]._m_flow_start", "Start value for m_flow, used to avoid a warning if not set in m_flow, and to avoid m_flow.start in parameter window [kg/s]",\
 3098, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1]._dp_start", "Start value for dp, used to avoid a warning if not set in dp, and to avoid dp.start in parameter window [Pa|Pa]",\
 3099, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1]._VMachine_flow", "Start value for VMachine_flow, used to avoid a warning if not specified [m3/s]",\
 3100, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].preVar", "Type of prescribed variable [:#(type=Buildings.Fluid.Movers.BaseClasses.Types.PrescribedVariable)]",\
 3101, 1, 1.0,3.0,0.0,0,2565)
DeclareVariable("chiWSE.pum.pum[1].speedIsInput", "Parameter that is true if speed is the controlled variables [:#(type=Boolean)]",\
 3102, true, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.pum.pum[1].nOri", "Number of data points for pressure curve [:#(type=Integer)]",\
 3103, 4, 0.0,0.0,0.0,0,2565)
DeclareVariable("chiWSE.pum.pum[1].haveVMax", "Flag, true if user specified data that contain V_flow_max [:#(type=Boolean)]",\
 3104, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.pum.pum[1].V_flow_max", "[m3/s]", 3105, 0.4393577782599263,\
 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].rho_default", "Default medium density [kg/m3|g/cm3]",\
 3106, 995.586, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].sta_start.p", "Absolute pressure of medium [Pa|bar]",\
 3107, 300000.0, 0.0,100000000.0,100000.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].sta_start.T", "Temperature of medium [K;degC]",\
 3108, 293.15, 1.0,10000.0,300.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].h_outflow_start", "Start value for outflowing enthalpy [J/kg]",\
 3109, 83680.0, 0.0,0.0,0.0,0,2561)
DeclareAlias2("chiWSE.pum.pum[1].inputSwitch.u", "Connector of Real input signal [1]",\
 "chiWSE.pum.val[1].y", 1, 5, 5182, 1024)
DeclareAlias2("chiWSE.pum.pum[1].inputSwitch.y", "Connector of Real output signal [1]",\
 "chiWSE.pum.val[1].y", 1, 5, 5182, 1024)
DeclareVariable("chiWSE.pum.pum[1].vol.energyDynamics", "Type of energy balance: dynamic (3 initialization options) or steady state [:#(type=Modelica.Fluid.Types.Dynamics)]",\
 3110, 2, 1.0,4.0,0.0,0,2565)
DeclareVariable("chiWSE.pum.pum[1].vol.massDynamics", "Type of mass balance: dynamic (3 initialization options) or steady state, must be steady state if energyDynamics is steady state [:#(type=Modelica.Fluid.Types.Dynamics)]",\
 3111, 2, 1.0,4.0,0.0,0,2565)
DeclareVariable("chiWSE.pum.pum[1].vol.substanceDynamics", "Type of independent mass fraction balance: dynamic (3 initialization options) or steady state [:#(type=Modelica.Fluid.Types.Dynamics)]",\
 3112, 2, 1.0,4.0,0.0,0,2565)
DeclareVariable("chiWSE.pum.pum[1].vol.traceDynamics", "Type of trace substance balance: dynamic (3 initialization options) or steady state [:#(type=Modelica.Fluid.Types.Dynamics)]",\
 3113, 2, 1.0,4.0,0.0,0,2565)
DeclareVariable("chiWSE.pum.pum[1].vol.p_start", "Start value of pressure [Pa|bar]",\
 3114, 300000.0, 0.0,100000000.0,100000.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].vol.T_start", "Start value of temperature [K;degC]",\
 3115, 293.15, 1.0,10000.0,300.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].vol.X_start[1]", "Start value of mass fractions m_i/m [kg/kg]",\
 4919, 0.0, 0.0,1.0,0.1,0,2561)
DeclareVariable("chiWSE.pum.pum[1].vol.mSenFac", "Factor for scaling the sensible thermal mass of the volume [1]",\
 3116, 1, 1.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].vol.wrongEnergyMassBalanceConfiguration", \
"True if configuration of energy and mass balance is wrong. [:#(type=Boolean)]",\
 3117, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.pum.pum[1].vol.initialize_p", "= true to set up initial equations for pressure [:#(type=Boolean)]",\
 3118, false, 0.0,0.0,0.0,0,1539)
DeclareVariable("chiWSE.pum.pum[1].vol.prescribedHeatFlowRate", "Set to true if the model has a prescribed heat flow at its heatPort. If the heat flow rate at the heatPort is only based on temperature difference, then set to false [:#(type=Boolean)]",\
 3119, true, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.pum.pum[1].vol.simplify_mWat_flow", "Set to true to cause port_a.m_flow + port_b.m_flow = 0 even if mWat_flow is non-zero [:#(type=Boolean)]",\
 3120, true, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.pum.pum[1].vol.m_flow_nominal", "Nominal mass flow rate [kg/s]",\
 3121, 349.93476242134955, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].vol.nPorts", "Number of ports [:#(type=Integer)]",\
 3122, 2, 0.0,0.0,0.0,0,2565)
DeclareVariable("chiWSE.pum.pum[1].vol.m_flow_small", "Small mass flow rate for regularization of zero flow [kg/s]",\
 3123, 0.02929051855066175, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].vol.allowFlowReversal", "= false to simplify equations, assuming, but not enforcing, no flow reversal. Used only if model has two ports. [:#(type=Boolean)]",\
 3124, true, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.pum.pum[1].vol.V", "Volume [m3]", 4920, 0.0, 0.0,0.0,0.0,\
0,2561)
DeclareAlias2("chiWSE.pum.pum[1].vol.ports[1].m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.pum.port_a.m_flow", 1, 5, 5732, 1156)
DeclareAlias2("chiWSE.pum.pum[1].vol.ports[1].p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "chiWSE.wse.port_b2.p", 1, 5, 5642, 1028)
DeclareAlias2("chiWSE.pum.pum[1].vol.ports[1].h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "chiWSE.pum.port_a.h_outflow", 1, 5, 5733, 1028)
DeclareAlias2("chiWSE.pum.pum[1].vol.ports[2].m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.pum.port_a.m_flow", -1, 5, 5732, 1156)
DeclareAlias2("chiWSE.pum.pum[1].vol.ports[2].p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "chiWSE.wse.port_b2.p", 1, 5, 5642, 1028)
DeclareAlias2("chiWSE.pum.pum[1].vol.ports[2].h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "chiWSE.pum.port_a.h_outflow", 1, 5, 5733, 1028)
DeclareAlias2("chiWSE.pum.pum[1].vol.T", "Temperature of the fluid [K;degC]", \
"chiWSE.pum.pum[1].heatPort.T", 1, 5, 5737, 1024)
DeclareAlias2("chiWSE.pum.pum[1].vol.U", "Internal energy of the component [J]",\
 "chiWSE.pum.pum[1].vol.dynBal.U", 1, 1, 59, 1024)
DeclareAlias2("chiWSE.pum.pum[1].vol.p", "Pressure of the fluid [Pa|bar]", \
"chiWSE.wse.port_b2.p", 1, 5, 5642, 1024)
DeclareAlias2("chiWSE.pum.pum[1].vol.m", "Mass of the component [kg]", \
"chiWSE.pum.pum[1].vol.dynBal.m", 1, 5, 4924, 1024)
DeclareVariable("chiWSE.pum.pum[1].vol.rho_start", "Density, used to compute start and guess values [kg/m3|g/cm3]",\
 3125, 995.586, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].vol.state_default.p", "Absolute pressure of medium [Pa|bar]",\
 3126, 300000.0, 0.0,100000000.0,100000.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].vol.state_default.T", "Temperature of medium [K;degC]",\
 3127, 293.15, 1.0,10000.0,300.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].vol.rho_default", "Density, used to compute fluid mass [kg/m3|g/cm3]",\
 4921, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].vol.state_start.p", "Absolute pressure of medium [Pa|bar]",\
 3128, 300000.0, 0.0,100000000.0,100000.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].vol.state_start.T", "Temperature of medium [K;degC]",\
 3129, 293.15, 1.0,10000.0,300.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].vol.useSteadyStateTwoPort", "Flag, true if the model has two ports only and uses a steady state balance [:#(type=Boolean)]",\
 3130, false, 0.0,0.0,0.0,0,2563)
DeclareAlias2("chiWSE.pum.pum[1].vol.hOut_internal", "Internal connector for leaving temperature of the component [J/kg]",\
 "chiWSE.pum.port_a.h_outflow", 1, 5, 5733, 1024)
DeclareAlias2("chiWSE.pum.pum[1].vol.preTem.port.T", "Port temperature [K;degC]",\
 "chiWSE.pum.pum[1].heatPort.T", 1, 5, 5737, 1028)
DeclareVariable("chiWSE.pum.pum[1].vol.preTem.port.Q_flow", "Heat flow rate (positive if flowing from outside into the component) [W]",\
 3131, 0.0, 0.0,0.0,0.0,0,2825)
DeclareAlias2("chiWSE.pum.pum[1].vol.preTem.T", "[K;]", "chiWSE.pum.pum[1].heatPort.T", 1,\
 5, 5737, 1024)
DeclareAlias2("chiWSE.pum.pum[1].vol.portT.y", "Value of Real output [K;]", \
"chiWSE.pum.pum[1].heatPort.T", 1, 5, 5737, 1024)
DeclareVariable("chiWSE.pum.pum[1].vol.heaFloSen.Q_flow", "Heat flow from port_a to port_b as output signal [W]",\
 3132, 0.0, 0.0,0.0,0.0,0,2561)
DeclareAlias2("chiWSE.pum.pum[1].vol.heaFloSen.port_a.T", "Port temperature [K;degC]",\
 "chiWSE.pum.pum[1].heatPort.T", 1, 5, 5737, 1028)
DeclareVariable("chiWSE.pum.pum[1].vol.heaFloSen.port_a.Q_flow", \
"Heat flow rate (positive if flowing from outside into the component) [W]", 3133,\
 0.0, 0.0,0.0,0.0,0,2825)
DeclareAlias2("chiWSE.pum.pum[1].vol.heaFloSen.port_b.T", "Port temperature [K;degC]",\
 "chiWSE.pum.pum[1].heatPort.T", 1, 5, 5737, 1028)
DeclareVariable("chiWSE.pum.pum[1].vol.heaFloSen.port_b.Q_flow", \
"Heat flow rate (positive if flowing from outside into the component) [W]", 3134,\
 0.0, 0.0,0.0,0.0,0,2825)
DeclareVariable("chiWSE.pum.pum[1].vol.use_C_flow", "Set to true to enable input connector for trace substance [:#(type=Boolean)]",\
 3135, false, 0.0,0.0,0.0,0,2563)
DeclareAlias2("chiWSE.pum.pum[1].vol.heatPort.T", "Port temperature [K;degC]", \
"chiWSE.pum.pum[1].heatPort.T", 1, 5, 5737, 1028)
DeclareVariable("chiWSE.pum.pum[1].vol.heatPort.Q_flow", "Heat flow rate (positive if flowing from outside into the component) [W]",\
 3136, 0.0, 0.0,0.0,0.0,0,2825)
DeclareVariable("chiWSE.pum.pum[1].vol.tau", "Time constant at nominal flow [s]",\
 3137, 1, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].vol.V_nominal", "Volume of delay element [m3]",\
 4922, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].vol.dynBal.energyDynamics", "Type of energy balance: dynamic (3 initialization options) or steady state [:#(type=Modelica.Fluid.Types.Dynamics)]",\
 3138, 2, 1.0,4.0,0.0,0,2565)
DeclareVariable("chiWSE.pum.pum[1].vol.dynBal.massDynamics", "Type of mass balance: dynamic (3 initialization options) or steady state, must be steady state if energyDynamics is steady state [:#(type=Modelica.Fluid.Types.Dynamics)]",\
 3139, 2, 1.0,4.0,0.0,0,2565)
DeclareVariable("chiWSE.pum.pum[1].vol.dynBal.substanceDynamics", \
"Type of independent mass fraction balance: dynamic (3 initialization options) or steady state [:#(type=Modelica.Fluid.Types.Dynamics)]",\
 3140, 2, 1.0,4.0,0.0,0,2565)
DeclareVariable("chiWSE.pum.pum[1].vol.dynBal.traceDynamics", "Type of trace substance balance: dynamic (3 initialization options) or steady state [:#(type=Modelica.Fluid.Types.Dynamics)]",\
 3141, 2, 1.0,4.0,0.0,0,2565)
DeclareVariable("chiWSE.pum.pum[1].vol.dynBal.p_start", "Start value of pressure [Pa|bar]",\
 3142, 300000.0, 0.0,100000000.0,100000.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].vol.dynBal.T_start", "Start value of temperature [K;degC]",\
 3143, 293.15, 1.0,10000.0,300.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].vol.dynBal.X_start[1]", "Start value of mass fractions m_i/m [kg/kg]",\
 4923, 0.0, 0.0,1.0,0.1,0,2561)
DeclareVariable("chiWSE.pum.pum[1].vol.dynBal.mSenFac", "Factor for scaling the sensible thermal mass of the volume [1]",\
 3144, 1.0, 1.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].vol.dynBal.wrongEnergyMassBalanceConfiguration",\
 "True if configuration of energy and mass balance is wrong. [:#(type=Boolean)]",\
 3145, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.pum.pum[1].vol.dynBal.initialize_p", "= true to set up initial equations for pressure [:#(type=Boolean)]",\
 3146, false, 0.0,0.0,0.0,0,1539)
DeclareVariable("chiWSE.pum.pum[1].vol.dynBal.simplify_mWat_flow", \
"Set to true to cause port_a.m_flow + port_b.m_flow = 0 even if mWat_flow is non-zero. Used only if Medium.nX > 1 [:#(type=Boolean)]",\
 3147, true, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.pum.pum[1].vol.dynBal.nPorts", "Number of ports [:#(type=Integer)]",\
 3148, 2, 0.0,0.0,0.0,0,2565)
DeclareVariable("chiWSE.pum.pum[1].vol.dynBal.use_mWat_flow", "Set to true to enable input connector for moisture mass flow rate [:#(type=Boolean)]",\
 3149, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.pum.pum[1].vol.dynBal.use_C_flow", "Set to true to enable input connector for trace substance [:#(type=Boolean)]",\
 3150, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.pum.pum[1].vol.dynBal.Q_flow", "Sensible plus latent heat flow rate transferred into the medium [W]",\
 3151, 0.0, 0.0,0.0,0.0,0,2561)
DeclareAlias2("chiWSE.pum.pum[1].vol.dynBal.hOut", "Leaving specific enthalpy of the component [J/kg]",\
 "chiWSE.pum.port_a.h_outflow", 1, 5, 5733, 1024)
DeclareAlias2("chiWSE.pum.pum[1].vol.dynBal.UOut", "Internal energy of the component [J]",\
 "chiWSE.pum.pum[1].vol.dynBal.U", 1, 1, 59, 1024)
DeclareAlias2("chiWSE.pum.pum[1].vol.dynBal.mOut", "Mass of the component [kg]",\
 "chiWSE.pum.pum[1].vol.dynBal.m", 1, 5, 4924, 1024)
DeclareAlias2("chiWSE.pum.pum[1].vol.dynBal.ports[1].m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.pum.port_a.m_flow", 1, 5, 5732, 1156)
DeclareAlias2("chiWSE.pum.pum[1].vol.dynBal.ports[1].p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "chiWSE.wse.port_b2.p", 1, 5, 5642, 1028)
DeclareAlias2("chiWSE.pum.pum[1].vol.dynBal.ports[1].h_outflow", \
"Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "chiWSE.pum.port_a.h_outflow", 1, 5, 5733, 1028)
DeclareAlias2("chiWSE.pum.pum[1].vol.dynBal.ports[2].m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.pum.port_a.m_flow", -1, 5, 5732, 1156)
DeclareAlias2("chiWSE.pum.pum[1].vol.dynBal.ports[2].p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "chiWSE.wse.port_b2.p", 1, 5, 5642, 1028)
DeclareAlias2("chiWSE.pum.pum[1].vol.dynBal.ports[2].h_outflow", \
"Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "chiWSE.pum.port_a.h_outflow", 1, 5, 5733, 1028)
DeclareVariable("chiWSE.pum.pum[1].vol.dynBal.medium.preferredMediumStates", \
"= true if StateSelect.prefer shall be used for the independent property variables of the medium [:#(type=Boolean)]",\
 3152, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.pum.pum[1].vol.dynBal.medium.standardOrderComponents", \
"If true, and reducedX = true, the last element of X will be computed from the other ones [:#(type=Boolean)]",\
 3153, true, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.pum.pum[1].vol.dynBal.medium.d", "Density of medium [kg/m3|g/cm3]",\
 3154, 995.586, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].vol.dynBal.medium.T", "Temperature of medium [K;degC]",\
 5744, 293.15, 1.0,10000.0,300.0,0,2560)
DeclareAlias2("chiWSE.pum.pum[1].vol.dynBal.medium.p", "Absolute pressure of medium [Pa|bar]",\
 "chiWSE.wse.port_b2.p", 1, 5, 5642, 1024)
DeclareAlias2("chiWSE.pum.pum[1].vol.dynBal.medium.h", "Specific enthalpy of medium [J/kg]",\
 "chiWSE.pum.port_a.h_outflow", 1, 5, 5733, 1024)
DeclareAlias2("chiWSE.pum.pum[1].vol.dynBal.medium.u", "Specific internal energy of medium [J/kg]",\
 "chiWSE.pum.port_a.h_outflow", 1, 5, 5733, 1024)
DeclareVariable("chiWSE.pum.pum[1].vol.dynBal.medium.X[1]", "Mass fractions (= (component mass)/total mass  m_i/m) [1]",\
 3155, 1, 0.0,1.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].vol.dynBal.medium.R_s", "Gas constant (of mixture if applicable) [J/(kg.K)]",\
 3156, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].vol.dynBal.medium.MM", "Molar mass (of mixture or single fluid) [kg/mol]",\
 3157, 0.018015268, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareAlias2("chiWSE.pum.pum[1].vol.dynBal.medium.state.p", "Absolute pressure of medium [Pa|bar]",\
 "chiWSE.wse.port_b2.p", 1, 5, 5642, 1024)
DeclareAlias2("chiWSE.pum.pum[1].vol.dynBal.medium.state.T", "Temperature of medium [K;degC]",\
 "chiWSE.pum.pum[1].vol.dynBal.medium.T", 1, 5, 5744, 1024)
DeclareVariable("chiWSE.pum.pum[1].vol.dynBal.medium.T_degC", "Temperature of medium in [degC] [degC;]",\
 5745, 0.0, 0.0,0.0,0.0,0,2560)
DeclareVariable("chiWSE.pum.pum[1].vol.dynBal.medium.p_bar", "Absolute pressure of medium in [bar] [bar]",\
 5746, 0.0, 0.0,0.0,0.0,0,2560)
DeclareState("chiWSE.pum.pum[1].vol.dynBal.U", "Internal energy of fluid [J]", 59,\
 0.0, 0.0,0.0,100000.0,0,2592)
DeclareDerivative("chiWSE.pum.pum[1].vol.dynBal.der(U)", "der(Internal energy of fluid) [W]",\
 59, 0.0, 0.0,0.0,0.0,0,2560)
DeclareVariable("chiWSE.pum.pum[1].vol.dynBal.m", "Mass of fluid [kg]", 4924, \
0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].vol.dynBal.der(m)", "der(Mass of fluid) [kg/s]",\
 3158, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].vol.dynBal.mb_flow", "Mass flows across boundaries [kg/s]",\
 3159, 0.0, 0.0,0.0,0.0,0,2561)
DeclareAlias2("chiWSE.pum.pum[1].vol.dynBal.Hb_flow", "Enthalpy flow across boundaries or energy source/sink [W]",\
 "chiWSE.pum.pum[1].vol.dynBal.der(U)", 1, 6, 59, 1024)
DeclareVariable("chiWSE.pum.pum[1].vol.dynBal.fluidVolume", "Volume [m3]", 4925,\
 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].vol.dynBal.CSen", "Aditional heat capacity for implementing mFactor [J/K]",\
 3160, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].vol.dynBal.ports_H_flow[1]", "[W]", 5747, 0.0,\
 -100000000.0,100000000.0,1000.0,0,2560)
DeclareVariable("chiWSE.pum.pum[1].vol.dynBal.ports_H_flow[2]", "[W]", 5748, 0.0,\
 -100000000.0,100000000.0,1000.0,0,2560)
DeclareVariable("chiWSE.pum.pum[1].vol.dynBal.cp_default", "Heat capacity, to compute additional dry mass [J/(kg.K)]",\
 3161, 4184, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].vol.dynBal.rho_start", "Density, used to compute fluid mass [kg/m3|g/cm3]",\
 3162, 995.586, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].vol.dynBal.computeCSen", "[:#(type=Boolean)]",\
 3163, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.pum.pum[1].vol.dynBal.state_default.p", "Absolute pressure of medium [Pa|bar]",\
 3164, 300000.0, 0.0,100000000.0,100000.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].vol.dynBal.state_default.T", "Temperature of medium [K;degC]",\
 3165, 293.15, 1.0,10000.0,300.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].vol.dynBal.rho_default", "Density, used to compute fluid mass [kg/m3|g/cm3]",\
 3166, 995.586, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].vol.dynBal.hStart", "Start value for specific enthalpy [J/kg]",\
 3167, 83680.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].vol.dynBal._simplify_mWat_flow", \
"If true, then port_a.m_flow + port_b.m_flow = 0 even if mWat_flow is non-zero, and equations are simplified [:#(type=Boolean)]",\
 3168, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.pum.pum[1].vol.dynBal.mWat_flow_internal", \
"Needed to connect to conditional connector [kg/s]", 3169, 0, 0.0,0.0,0.0,0,2561)
DeclareAlias2("chiWSE.pum.pum[1].motSpe.u", "Connector of Real input signal [1]",\
 "chiWSE.pum.val[1].y", 1, 5, 5182, 1024)
DeclareState("chiWSE.pum.pum[1].motSpe.y", "Connector of Real output signal [1]",\
 60, 0.0, 0.0,0.0,0.0,0,2592)
DeclareDerivative("chiWSE.pum.pum[1].motSpe.der(y)", "der(Connector of Real output signal) [s-1]",\
 60, 0.0, 0.0,0.0,0.0,0,2560)
DeclareVariable("chiWSE.pum.pum[1].motSpe.Rising", "Maximum rising slew rate [+small..+inf) [1/s] [s-1]",\
 4926, 2.2250738585072014E-308, 2.2250738585072014E-308,1.7976931348623157E+308,\
0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].motSpe.Falling", "Maximum falling slew rate (-inf..-small] [1/s] [s-1]",\
 4927, -2.2250738585072014E-308, -1.7976931348623157E+308,-2.2250738585072014E-308,\
0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].motSpe.Td", "Derivative time constant [s]", 4928,\
 2.2250738585072014E-308, 2.2250738585072014E-308,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].motSpe.initType", "Type of initialization (SteadyState implies y = u) [:#(type=Modelica.Blocks.Types.Init)]",\
 3170, 4, 1.0,4.0,0.0,0,2565)
DeclareVariable("chiWSE.pum.pum[1].motSpe.y_start", "Initial or guess value of output (= state) [1]",\
 4929, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].motSpe.strict", "= true, if strict limits with noEvent(..) [:#(type=Boolean)]",\
 3171, true, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.pum.pum[1].motSpe.val", "[s-1]", 5749, 0.0, 0.0,0.0,0.0,\
0,2560)
DeclareVariable("chiWSE.pum.pum[1].preSou.allowFlowReversal", "= false to simplify equations, assuming, but not enforcing, no flow reversal [:#(type=Boolean)]",\
 3172, true, 0.0,0.0,0.0,0,2563)
DeclareAlias2("chiWSE.pum.pum[1].preSou.port_a.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.pum.port_a.m_flow", 1, 5, 5732, 1156)
DeclareAlias2("chiWSE.pum.pum[1].preSou.port_a.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "chiWSE.wse.port_b2.p", 1, 5, 5642, 1028)
DeclareAlias2("chiWSE.pum.pum[1].preSou.port_a.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "chiWSE.pum.val[1].port_a.h_outflow", 1, 5, 5756, 1028)
DeclareAlias2("chiWSE.pum.pum[1].preSou.port_b.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.pum.port_a.m_flow", -1, 5, 5732, 1156)
DeclareAlias2("chiWSE.pum.pum[1].preSou.port_b.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "chiWSE.pum.pum[1].port_b.p", 1, 5, 5736, 1028)
DeclareAlias2("chiWSE.pum.pum[1].preSou.port_b.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "chiWSE.pum.port_a.h_outflow", 1, 5, 5733, 1028)
DeclareParameter("chiWSE.pum.pum[1].preSou.dp_start", "Guess value of dp = port_a.p - port_b.p [Pa|Pa]",\
 44340, 0, 0.0,0.0,0.0,0,2608)
DeclareParameter("chiWSE.pum.pum[1].preSou.m_flow_start", "Guess value of m_flow = port_a.m_flow [kg/s]",\
 44341, 0, -100000.0,100000.0,0.0,0,2608)
DeclareVariable("chiWSE.pum.pum[1].preSou.m_flow_small", "Small mass flow rate for regularization of zero flow [kg/s]",\
 3173, 0.02929051855066175, -100000.0,100000.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].preSou.show_T", "= true, if temperatures at port_a and port_b are computed [:#(type=Boolean)]",\
 3174, false, 0.0,0.0,0.0,0,1539)
DeclareVariable("chiWSE.pum.pum[1].preSou.show_V_flow", "= true, if volume flow rate at inflowing port is computed [:#(type=Boolean)]",\
 3175, true, 0.0,0.0,0.0,0,1539)
DeclareAlias2("chiWSE.pum.pum[1].preSou.m_flow", "Mass flow rate in design flow direction [kg/s]",\
 "chiWSE.pum.port_a.m_flow", 1, 5, 5732, 1024)
DeclareAlias2("chiWSE.pum.pum[1].preSou.dp", "Pressure difference between port_a and port_b (= port_a.p - port_b.p) [Pa|Pa]",\
 "chiWSE.pum.pum[1].dpMachine", -1, 5, 5739, 1024)
DeclareVariable("chiWSE.pum.pum[1].preSou.V_flow", "Volume flow rate at inflowing port (positive when flow from port_a to port_b) [m3/s]",\
 5750, 0.0, 0.0,0.0,0.0,0,2560)
DeclareVariable("chiWSE.pum.pum[1].preSou.control_m_flow", "if true, then the mass flow rate is equal to the value of m_flow_in [:#(type=Boolean)]",\
 3176, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.pum.pum[1].preSou.control_dp", "if true, then the head is equal to the value of dp_in [:#(type=Boolean)]",\
 3177, true, 0.0,0.0,0.0,0,2563)
DeclareAlias2("chiWSE.pum.pum[1].preSou.dp_in", "Prescribed pressure difference port_a.p-port_b.p [Pa]",\
 "chiWSE.pum.pum[1].dpMachine", -1, 5, 5739, 1024)
DeclareVariable("chiWSE.pum.pum[1].preSou.m_flow_internal", "Needed to connect to conditional connector [kg/s]",\
 3178, 0, 0.0,0.0,0.0,0,2561)
DeclareAlias2("chiWSE.pum.pum[1].preSou.dp_internal", "Needed to connect to conditional connector [Pa]",\
 "chiWSE.pum.pum[1].dpMachine", -1, 5, 5739, 1024)
DeclareVariable("chiWSE.pum.pum[1].rho_inlet.y", "Value of Real output [kg/m3]",\
 3179, 995.586, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].senMasFlo.allowFlowReversal", \
"= false to simplify equations, assuming, but not enforcing, no flow reversal [:#(type=Boolean)]",\
 3180, true, 0.0,0.0,0.0,0,2563)
DeclareAlias2("chiWSE.pum.pum[1].senMasFlo.port_a.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.pum.port_a.m_flow", 1, 5, 5732, 1156)
DeclareAlias2("chiWSE.pum.pum[1].senMasFlo.port_a.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "chiWSE.wse.port_b2.p", 1, 5, 5642, 1028)
DeclareAlias2("chiWSE.pum.pum[1].senMasFlo.port_a.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "chiWSE.pum.val[1].port_a.h_outflow", 1, 5, 5756, 1028)
DeclareAlias2("chiWSE.pum.pum[1].senMasFlo.port_b.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.pum.port_a.m_flow", -1, 5, 5732, 1156)
DeclareAlias2("chiWSE.pum.pum[1].senMasFlo.port_b.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "chiWSE.wse.port_b2.p", 1, 5, 5642, 1028)
DeclareAlias2("chiWSE.pum.pum[1].senMasFlo.port_b.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "chiWSE.pum.port_a.h_outflow", 1, 5, 5733, 1028)
DeclareVariable("chiWSE.pum.pum[1].senMasFlo.m_flow_nominal", "Nominal mass flow rate, used for regularization near zero flow [kg/s]",\
 3181, 0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].senMasFlo.m_flow_small", "For bi-directional flow, temperature is regularized in the region |m_flow| < m_flow_small (m_flow_small > 0 required) [kg/s]",\
 3182, 0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareAlias2("chiWSE.pum.pum[1].senMasFlo.m_flow", "Mass flow rate from port_a to port_b [kg/s]",\
 "chiWSE.pum.port_a.m_flow", 1, 5, 5732, 1024)
DeclareVariable("chiWSE.pum.pum[1].senRelPre.port_a.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 3183, 0, 0.0,100000.0,0.0,0,2825)
DeclareAlias2("chiWSE.pum.pum[1].senRelPre.port_a.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "chiWSE.pum.pum[1].port_b.p", 1, 5, 5736, 1028)
DeclareVariable("chiWSE.pum.pum[1].senRelPre.port_a.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 3184, 0, -10000000000.0,10000000000.0,1000000.0,0,2569)
DeclareVariable("chiWSE.pum.pum[1].senRelPre.port_b.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 3185, 0, 0.0,100000.0,0.0,0,2825)
DeclareAlias2("chiWSE.pum.pum[1].senRelPre.port_b.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "chiWSE.wse.port_b2.p", 1, 5, 5642, 1028)
DeclareVariable("chiWSE.pum.pum[1].senRelPre.port_b.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 3186, 0, -10000000000.0,10000000000.0,1000000.0,0,2569)
DeclareVariable("chiWSE.pum.pum[1].senRelPre.p_rel", "Relative pressure of port_a minus port_b [Pa|Pa]",\
 5751, 0.0, 0.0,0.0,0.0,0,2560)
DeclareVariable("chiWSE.pum.pum[1].eff.homotopyInitialization", "= true, use homotopy method [:#(type=Boolean)]",\
 3187, true, 0.0,0.0,0.0,0,1539)
DeclareVariable("chiWSE.pum.pum[1].eff.per.pressure.V_flow[1]", "Volume flow rate at user-selected operating points [m3/s]",\
 3188, 0.0585810371013235, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.pressure.V_flow[2]", "Volume flow rate at user-selected operating points [m3/s]",\
 3189, 0.1757431113039705, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.pressure.V_flow[3]", "Volume flow rate at user-selected operating points [m3/s]",\
 3190, 0.2929051855066175, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.pressure.V_flow[4]", "Volume flow rate at user-selected operating points [m3/s]",\
 3191, 0.351486222607941, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.pressure.dp[1]", "Fan or pump total pressure at these flow rates [Pa|Pa]",\
 3192, 60000.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.pressure.dp[2]", "Fan or pump total pressure at these flow rates [Pa|Pa]",\
 3193, 55000.00000000001, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.pressure.dp[3]", "Fan or pump total pressure at these flow rates [Pa|Pa]",\
 3194, 50000.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.pressure.dp[4]", "Fan or pump total pressure at these flow rates [Pa|Pa]",\
 3195, 30000.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.V_flow_max", "Volume flow rate on the curve when pressure rise is zero [m3/s]",\
 3196, 0.4393577782599263, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.dpMax", "Pressure rise on the curve when flow rate is zero [Pa|Pa]",\
 3197, 62500.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.etaHydMet", "Efficiency computation method for the hydraulic efficiency etaHyd [:#(type=Buildings.Fluid.Movers.BaseClasses.Types.HydraulicEfficiencyMethod)]",\
 3198, 4, 1.0,4.0,0.0,0,2565)
DeclareVariable("chiWSE.pum.pum[1].eff.per.etaMotMet", "Efficiency computation method for the motor efficiency etaMot [:#(type=Buildings.Fluid.Movers.BaseClasses.Types.MotorEfficiencyMethod)]",\
 3199, 4, 1.0,4.0,0.0,0,2565)
DeclareVariable("chiWSE.pum.pum[1].eff.per.powerOrEfficiencyIsHydraulic", \
"=true if hydraulic power or efficiency is provided, instead of total [:#(type=Boolean)]",\
 3200, true, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.pum.pum[1].eff.per.efficiency.V_flow[1]", \
"Volumetric flow rate at user-selected operating points [m3/s]", 4930, 0.0, 0.0,\
1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.efficiency.eta[1]", "Fan or pump efficiency at these flow rates [1]",\
 4931, 0.0, 0.0,1.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.motorEfficiency.V_flow[1]", \
"Volumetric flow rate at user-selected operating points [m3/s]", 4932, 0.0, 0.0,\
1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.motorEfficiency.eta[1]", \
"Fan or pump efficiency at these flow rates [1]", 4933, 0.0, 0.0,1.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.motorEfficiency_yMot.y[1]", \
"Part load ratio, y = PEle/PEle_nominal", 4934, 0.0, 0.0,1.7976931348623157E+308,\
0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.motorEfficiency_yMot.eta[1]", \
"Fan or pump efficiency at these part load ratios [1]", 4935, 0.0, 0.0,1.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.power.V_flow[1]", "Volume flow rate at user-selected operating points [m3/s]",\
 4936, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.power.P[1]", "Fan or pump electrical power at these flow rates [W]",\
 4937, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.peak.V_flow", "Volume flow rate at peak efficiency [m3/s]",\
 4938, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.peak.dp", "Pressure rise at peak efficiency [Pa|Pa]",\
 4939, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.peak.eta", "Peak efficiency [1]", 4940,\
 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.peak_internal.V_flow", \
"Volume flow rate at peak efficiency [m3/s]", 4941, 0.0, 0.0,1.7976931348623157E+308,\
0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.peak_internal.dp", "Pressure rise at peak efficiency [Pa|Pa]",\
 4942, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.peak_internal.eta", "Peak efficiency [1]",\
 4943, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.motorCooledByFluid", "If true, then motor heat is added to fluid stream [:#(type=Boolean)]",\
 4944, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.pum.pum[1].eff.per.WMot_nominal", "Rated motor power [W]",\
 4945, 0.0, 0.0,0.0,0.0,0,2561)
DeclareParameter("chiWSE.pum.pum[1].eff.per.etaMot_max", "Maximum motor efficiency [1]",\
 44342, 0.7, 0.0,1.0,0.0,0,2608)
DeclareVariable("chiWSE.pum.pum[1].eff.per.motorEfficiency_yMot_generic.y[1]", \
"Part load ratio, y = PEle/PEle_nominal", 4946, 0.0, 0.0,1.7976931348623157E+308,\
0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.motorEfficiency_yMot_generic.y[2]", \
"Part load ratio, y = PEle/PEle_nominal", 4947, 0.0, 0.0,1.7976931348623157E+308,\
0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.motorEfficiency_yMot_generic.y[3]", \
"Part load ratio, y = PEle/PEle_nominal", 4948, 0.0, 0.0,1.7976931348623157E+308,\
0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.motorEfficiency_yMot_generic.y[4]", \
"Part load ratio, y = PEle/PEle_nominal", 4949, 0.0, 0.0,1.7976931348623157E+308,\
0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.motorEfficiency_yMot_generic.y[5]", \
"Part load ratio, y = PEle/PEle_nominal", 4950, 0.0, 0.0,1.7976931348623157E+308,\
0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.motorEfficiency_yMot_generic.y[6]", \
"Part load ratio, y = PEle/PEle_nominal", 4951, 0.0, 0.0,1.7976931348623157E+308,\
0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.motorEfficiency_yMot_generic.y[7]", \
"Part load ratio, y = PEle/PEle_nominal", 4952, 0.0, 0.0,1.7976931348623157E+308,\
0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.motorEfficiency_yMot_generic.y[8]", \
"Part load ratio, y = PEle/PEle_nominal", 4953, 0.0, 0.0,1.7976931348623157E+308,\
0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.motorEfficiency_yMot_generic.y[9]", \
"Part load ratio, y = PEle/PEle_nominal", 4954, 0.0, 0.0,1.7976931348623157E+308,\
0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.motorEfficiency_yMot_generic.eta[1]",\
 "Fan or pump efficiency at these part load ratios [1]", 4955, 0.0, 0.0,1.0,0.0,\
0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.motorEfficiency_yMot_generic.eta[2]",\
 "Fan or pump efficiency at these part load ratios [1]", 4956, 0.0, 0.0,1.0,0.0,\
0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.motorEfficiency_yMot_generic.eta[3]",\
 "Fan or pump efficiency at these part load ratios [1]", 4957, 0.0, 0.0,1.0,0.0,\
0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.motorEfficiency_yMot_generic.eta[4]",\
 "Fan or pump efficiency at these part load ratios [1]", 4958, 0.0, 0.0,1.0,0.0,\
0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.motorEfficiency_yMot_generic.eta[5]",\
 "Fan or pump efficiency at these part load ratios [1]", 4959, 0.0, 0.0,1.0,0.0,\
0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.motorEfficiency_yMot_generic.eta[6]",\
 "Fan or pump efficiency at these part load ratios [1]", 4960, 0.0, 0.0,1.0,0.0,\
0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.motorEfficiency_yMot_generic.eta[7]",\
 "Fan or pump efficiency at these part load ratios [1]", 4961, 0.0, 0.0,1.0,0.0,\
0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.motorEfficiency_yMot_generic.eta[8]",\
 "Fan or pump efficiency at these part load ratios [1]", 4962, 0.0, 0.0,1.0,0.0,\
0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.motorEfficiency_yMot_generic.eta[9]",\
 "Fan or pump efficiency at these part load ratios [1]", 4963, 0.0, 0.0,1.0,0.0,\
0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.haveWMot_nominal", "= true, if the rated motor power is provided [:#(type=Boolean)]",\
 4964, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.pum.pum[1].eff.per.speed_nominal", "Nominal rotational speed for flow characteristic [1]",\
 3201, 0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.constantSpeed", "Normalized speed set point, used if inputType = Buildings.Fluid.Types.InputType.Constant [1]",\
 3202, 0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.speeds[1]", "Vector of normalized speed set points, used if inputType = Buildings.Fluid.Types.InputType.Stages [1]",\
 3203, 0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.per.havePressureCurve", "= true, if default record values are being used [:#(type=Boolean)]",\
 3204, true, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.pum.pum[1].eff.preVar", "Type of prescribed variable [:#(type=Buildings.Fluid.Movers.BaseClasses.Types.PrescribedVariable)]",\
 3205, 1, 1.0,3.0,0.0,0,2565)
DeclareVariable("chiWSE.pum.pum[1].eff.computePowerUsingSimilarityLaws", \
"= true, compute power exactly, using similarity laws. Otherwise approximate. [:#(type=Boolean)]",\
 3206, true, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.pum.pum[1].eff.V_flow_nominal", "Nominal volume flow rate, used for homotopy [m3/s]",\
 3207, 0.351486222607941, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.rho_default", "Fluid density at medium default state [kg/m3|g/cm3]",\
 3208, 995.586, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.haveVMax", "Flag, true if user specified data that contain V_flow_max [:#(type=Boolean)]",\
 3209, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.pum.pum[1].eff.V_flow_max", "Maximum volume flow rate, used for smoothing [m3/s]",\
 3210, 0.4393577782599263, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.nOri", "Number of data points for pressure curve [:#(type=Integer)]",\
 3211, 4, 1.0,1.7976931348623157E+308,0.0,0,2565)
DeclareAlias2("chiWSE.pum.pum[1].eff.y_out", "Mover speed (prescribed or computed) [1]",\
 "chiWSE.pum.pum[1].motSpe.y", 1, 1, 60, 1024)
DeclareAlias2("chiWSE.pum.pum[1].eff.m_flow", "Mass flow rate [kg/s]", \
"chiWSE.pum.port_a.m_flow", 1, 5, 5732, 1024)
DeclareVariable("chiWSE.pum.pum[1].eff.rho", "Medium density [kg/m3]", 3212, \
995.586, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareAlias2("chiWSE.pum.pum[1].eff.V_flow", "Volume flow rate [m3/s]", \
"chiWSE.pum.pum[1].VMachine_flow", 1, 5, 5738, 1024)
DeclareVariable("chiWSE.pum.pum[1].eff.WFlo", "Flow work [W]", 5752, 0.0, \
0.0,0.0,0.0,0,2560)
DeclareVariable("chiWSE.pum.pum[1].eff.WHyd", "Hydraulic work (shaft work, brake horsepower) [W]",\
 5753, 0.0, 0.0,0.0,0.0,0,2560)
DeclareAlias2("chiWSE.pum.pum[1].eff.PEle", "Electrical power consumed [W]", \
"chiWSE.powPum[1]", 1, 5, 5731, 1024)
DeclareAlias2("chiWSE.pum.pum[1].eff.eta", "Overall efficiency [1]", \
"chiWSE.pum.pum[1].eta", 1, 5, 5740, 1024)
DeclareAlias2("chiWSE.pum.pum[1].eff.etaHyd", "Hydraulic efficiency [1]", \
"chiWSE.pum.pum[1].etaHyd", 1, 5, 5741, 1024)
DeclareAlias2("chiWSE.pum.pum[1].eff.etaMot", "Motor efficiency [1]", \
"chiWSE.pum.pum[1].etaMot", 1, 5, 5742, 1024)
DeclareAlias2("chiWSE.pum.pum[1].eff.r_N", "Ratio N_actual/N_nominal [1]", \
"chiWSE.pum.pum[1].motSpe.y", 1, 1, 60, 1024)
DeclareVariable("chiWSE.pum.pum[1].eff.r_V", "Ratio V_flow/V_flow_max [1]", 5754,\
 0.351486222607941, 0.0,0.0,0.0,0,2560)
DeclareVariable("chiWSE.pum.pum[1].eff.preSpe", "True if speed is a prescribed variable of this block [:#(type=Boolean)]",\
 3213, true, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.pum.pum[1].eff.prePre", "True if pressure head is a prescribed variable of this block [:#(type=Boolean)]",\
 3214, false, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.pum.pum[1].eff.etaDer[1]", "Coefficients for cubic spline of total or hydraulic efficiency vs. volume flow rate",\
 3215, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.motDer[1]", "Coefficients for cubic spline of motor efficiency vs. volume flow rate",\
 3216, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.motDer_yMot[1]", "Coefficients for cubic spline of motor efficiency vs. motor PLR",\
 3217, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.motDer_yMot_generic[1]", "Coefficients for cubic spline of motor efficiency vs. motor PLR with generic curves",\
 4965, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.motDer_yMot_generic[2]", "Coefficients for cubic spline of motor efficiency vs. motor PLR with generic curves",\
 4966, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.motDer_yMot_generic[3]", "Coefficients for cubic spline of motor efficiency vs. motor PLR with generic curves",\
 4967, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.motDer_yMot_generic[4]", "Coefficients for cubic spline of motor efficiency vs. motor PLR with generic curves",\
 4968, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.motDer_yMot_generic[5]", "Coefficients for cubic spline of motor efficiency vs. motor PLR with generic curves",\
 4969, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.motDer_yMot_generic[6]", "Coefficients for cubic spline of motor efficiency vs. motor PLR with generic curves",\
 4970, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.motDer_yMot_generic[7]", "Coefficients for cubic spline of motor efficiency vs. motor PLR with generic curves",\
 4971, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.motDer_yMot_generic[8]", "Coefficients for cubic spline of motor efficiency vs. motor PLR with generic curves",\
 4972, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.motDer_yMot_generic[9]", "Coefficients for cubic spline of motor efficiency vs. motor PLR with generic curves",\
 4973, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.dpMax", "Maximum head [Pa|Pa]", 3218, \
62500.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.delta", "Small value used to for regularization and to approximate an internal flow resistance of the fan [1]",\
 3219, 0.05, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.kRes", "Coefficient for internal pressure drop of the fan or pump [kg/(s.m4)]",\
 3220, 35.56327160493828, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.curve", "Flag, used to pick the right representation of the fan or pump's pressure curve [:#(type=Integer)]",\
 3221, 3, 0.0,0.0,0.0,0,2565)
DeclareVariable("chiWSE.pum.pum[1].eff.pCur1.n", "Number of elements in each array [:#(type=Integer)]",\
 3222, 4, 0.0,0.0,0.0,0,2565)
DeclareVariable("chiWSE.pum.pum[1].eff.pCur1.V_flow[1]", "Volume flow rate at user-selected operating points [m3/s]",\
 3223, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.pCur1.V_flow[2]", "Volume flow rate at user-selected operating points [m3/s]",\
 3224, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.pCur1.V_flow[3]", "Volume flow rate at user-selected operating points [m3/s]",\
 3225, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.pCur1.V_flow[4]", "Volume flow rate at user-selected operating points [m3/s]",\
 3226, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.pCur1.dp[1]", "Fan or pump total pressure at these flow rates [Pa|Pa]",\
 3227, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.pCur1.dp[2]", "Fan or pump total pressure at these flow rates [Pa|Pa]",\
 3228, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.pCur1.dp[3]", "Fan or pump total pressure at these flow rates [Pa|Pa]",\
 3229, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.pCur1.dp[4]", "Fan or pump total pressure at these flow rates [Pa|Pa]",\
 3230, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.pCur2.n", "Number of elements in each array [:#(type=Integer)]",\
 3231, 5, 0.0,0.0,0.0,0,2565)
DeclareVariable("chiWSE.pum.pum[1].eff.pCur2.V_flow[1]", "Volume flow rate at user-selected operating points [m3/s]",\
 3232, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.pCur2.V_flow[2]", "Volume flow rate at user-selected operating points [m3/s]",\
 3233, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.pCur2.V_flow[3]", "Volume flow rate at user-selected operating points [m3/s]",\
 3234, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.pCur2.V_flow[4]", "Volume flow rate at user-selected operating points [m3/s]",\
 3235, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.pCur2.V_flow[5]", "Volume flow rate at user-selected operating points [m3/s]",\
 3236, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.pCur2.dp[1]", "Fan or pump total pressure at these flow rates [Pa|Pa]",\
 3237, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.pCur2.dp[2]", "Fan or pump total pressure at these flow rates [Pa|Pa]",\
 3238, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.pCur2.dp[3]", "Fan or pump total pressure at these flow rates [Pa|Pa]",\
 3239, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.pCur2.dp[4]", "Fan or pump total pressure at these flow rates [Pa|Pa]",\
 3240, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.pCur2.dp[5]", "Fan or pump total pressure at these flow rates [Pa|Pa]",\
 3241, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.pCur3.n", "Number of elements in each array [:#(type=Integer)]",\
 3242, 6, 0.0,0.0,0.0,0,2565)
DeclareVariable("chiWSE.pum.pum[1].eff.pCur3.V_flow[1]", "Volume flow rate at user-selected operating points [m3/s]",\
 3243, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.pCur3.V_flow[2]", "Volume flow rate at user-selected operating points [m3/s]",\
 3244, 0.0585810371013235, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.pCur3.V_flow[3]", "Volume flow rate at user-selected operating points [m3/s]",\
 3245, 0.1757431113039705, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.pCur3.V_flow[4]", "Volume flow rate at user-selected operating points [m3/s]",\
 3246, 0.2929051855066175, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.pCur3.V_flow[5]", "Volume flow rate at user-selected operating points [m3/s]",\
 3247, 0.351486222607941, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.pCur3.V_flow[6]", "Volume flow rate at user-selected operating points [m3/s]",\
 3248, 0.4393577782599263, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.pCur3.dp[1]", "Fan or pump total pressure at these flow rates [Pa|Pa]",\
 4974, 62500.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.pCur3.dp[2]", "Fan or pump total pressure at these flow rates [Pa|Pa]",\
 4975, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.pCur3.dp[3]", "Fan or pump total pressure at these flow rates [Pa|Pa]",\
 4976, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.pCur3.dp[4]", "Fan or pump total pressure at these flow rates [Pa|Pa]",\
 4977, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.pCur3.dp[5]", "Fan or pump total pressure at these flow rates [Pa|Pa]",\
 4978, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.pCur3.dp[6]", "Fan or pump total pressure at these flow rates [Pa|Pa]",\
 4979, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.preDer1[1]", "Derivatives of flow rate vs. pressure at the support points",\
 4980, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.preDer1[2]", "Derivatives of flow rate vs. pressure at the support points",\
 4981, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.preDer1[3]", "Derivatives of flow rate vs. pressure at the support points",\
 4982, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.preDer1[4]", "Derivatives of flow rate vs. pressure at the support points",\
 4983, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.preDer2[1]", "Derivatives of flow rate vs. pressure at the support points",\
 4984, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.preDer2[2]", "Derivatives of flow rate vs. pressure at the support points",\
 4985, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.preDer2[3]", "Derivatives of flow rate vs. pressure at the support points",\
 4986, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.preDer2[4]", "Derivatives of flow rate vs. pressure at the support points",\
 4987, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.preDer2[5]", "Derivatives of flow rate vs. pressure at the support points",\
 4988, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.preDer3[1]", "Derivatives of flow rate vs. pressure at the support points",\
 4989, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.preDer3[2]", "Derivatives of flow rate vs. pressure at the support points",\
 4990, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.preDer3[3]", "Derivatives of flow rate vs. pressure at the support points",\
 4991, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.preDer3[4]", "Derivatives of flow rate vs. pressure at the support points",\
 4992, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.preDer3[5]", "Derivatives of flow rate vs. pressure at the support points",\
 4993, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.preDer3[6]", "Derivatives of flow rate vs. pressure at the support points",\
 4994, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powDer[1]", "Coefficients for polynomial of power vs. flow rate",\
 3249, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu_internal.V_flow[1]", \
"Volume flow rate at user-selected operating points [m3/s]", 4995, 0.0, 0.0,\
1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu_internal.V_flow[2]", \
"Volume flow rate at user-selected operating points [m3/s]", 4996, 0.0, 0.0,\
1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu_internal.V_flow[3]", \
"Volume flow rate at user-selected operating points [m3/s]", 4997, 0.0, 0.0,\
1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu_internal.V_flow[4]", \
"Volume flow rate at user-selected operating points [m3/s]", 4998, 0.0, 0.0,\
1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu_internal.V_flow[5]", \
"Volume flow rate at user-selected operating points [m3/s]", 4999, 0.0, 0.0,\
1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu_internal.V_flow[6]", \
"Volume flow rate at user-selected operating points [m3/s]", 5000, 0.0, 0.0,\
1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu_internal.V_flow[7]", \
"Volume flow rate at user-selected operating points [m3/s]", 5001, 0.0, 0.0,\
1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu_internal.V_flow[8]", \
"Volume flow rate at user-selected operating points [m3/s]", 5002, 0.0, 0.0,\
1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu_internal.V_flow[9]", \
"Volume flow rate at user-selected operating points [m3/s]", 5003, 0.0, 0.0,\
1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu_internal.V_flow[10]", \
"Volume flow rate at user-selected operating points [m3/s]", 5004, 0.0, 0.0,\
1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu_internal.V_flow[11]", \
"Volume flow rate at user-selected operating points [m3/s]", 5005, 0.0, 0.0,\
1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu_internal.P[1]", "Fan or pump electrical power at these flow rates [W]",\
 5006, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu_internal.P[2]", "Fan or pump electrical power at these flow rates [W]",\
 5007, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu_internal.P[3]", "Fan or pump electrical power at these flow rates [W]",\
 5008, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu_internal.P[4]", "Fan or pump electrical power at these flow rates [W]",\
 5009, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu_internal.P[5]", "Fan or pump electrical power at these flow rates [W]",\
 5010, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu_internal.P[6]", "Fan or pump electrical power at these flow rates [W]",\
 5011, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu_internal.P[7]", "Fan or pump electrical power at these flow rates [W]",\
 5012, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu_internal.P[8]", "Fan or pump electrical power at these flow rates [W]",\
 5013, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu_internal.P[9]", "Fan or pump electrical power at these flow rates [W]",\
 5014, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu_internal.P[10]", "Fan or pump electrical power at these flow rates [W]",\
 5015, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu_internal.P[11]", "Fan or pump electrical power at these flow rates [W]",\
 5016, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu_internal.d[1]", "Derivative of power with respect to volume flow rate [J/m3]",\
 5017, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu_internal.d[2]", "Derivative of power with respect to volume flow rate [J/m3]",\
 5018, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu_internal.d[3]", "Derivative of power with respect to volume flow rate [J/m3]",\
 5019, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu_internal.d[4]", "Derivative of power with respect to volume flow rate [J/m3]",\
 5020, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu_internal.d[5]", "Derivative of power with respect to volume flow rate [J/m3]",\
 5021, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu_internal.d[6]", "Derivative of power with respect to volume flow rate [J/m3]",\
 5022, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu_internal.d[7]", "Derivative of power with respect to volume flow rate [J/m3]",\
 5023, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu_internal.d[8]", "Derivative of power with respect to volume flow rate [J/m3]",\
 5024, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu_internal.d[9]", "Derivative of power with respect to volume flow rate [J/m3]",\
 5025, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu_internal.d[10]", "Derivative of power with respect to volume flow rate [J/m3]",\
 5026, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu_internal.d[11]", "Derivative of power with respect to volume flow rate [J/m3]",\
 5027, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu.V_flow[1]", "Volume flow rate at user-selected operating points [m3/s]",\
 5028, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu.V_flow[2]", "Volume flow rate at user-selected operating points [m3/s]",\
 5029, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu.V_flow[3]", "Volume flow rate at user-selected operating points [m3/s]",\
 5030, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu.V_flow[4]", "Volume flow rate at user-selected operating points [m3/s]",\
 5031, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu.V_flow[5]", "Volume flow rate at user-selected operating points [m3/s]",\
 5032, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu.V_flow[6]", "Volume flow rate at user-selected operating points [m3/s]",\
 5033, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu.V_flow[7]", "Volume flow rate at user-selected operating points [m3/s]",\
 5034, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu.V_flow[8]", "Volume flow rate at user-selected operating points [m3/s]",\
 5035, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu.V_flow[9]", "Volume flow rate at user-selected operating points [m3/s]",\
 5036, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu.V_flow[10]", "Volume flow rate at user-selected operating points [m3/s]",\
 5037, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu.V_flow[11]", "Volume flow rate at user-selected operating points [m3/s]",\
 5038, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu.P[1]", "Fan or pump electrical power at these flow rates [W]",\
 5039, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu.P[2]", "Fan or pump electrical power at these flow rates [W]",\
 5040, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu.P[3]", "Fan or pump electrical power at these flow rates [W]",\
 5041, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu.P[4]", "Fan or pump electrical power at these flow rates [W]",\
 5042, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu.P[5]", "Fan or pump electrical power at these flow rates [W]",\
 5043, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu.P[6]", "Fan or pump electrical power at these flow rates [W]",\
 5044, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu.P[7]", "Fan or pump electrical power at these flow rates [W]",\
 5045, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu.P[8]", "Fan or pump electrical power at these flow rates [W]",\
 5046, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu.P[9]", "Fan or pump electrical power at these flow rates [W]",\
 5047, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu.P[10]", "Fan or pump electrical power at these flow rates [W]",\
 5048, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEu.P[11]", "Fan or pump electrical power at these flow rates [W]",\
 5049, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEuDer[1]", "Power derivative with respect to volumetric flow rate computed from Euler number [J/m3]",\
 5050, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEuDer[2]", "Power derivative with respect to volumetric flow rate computed from Euler number [J/m3]",\
 5051, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEuDer[3]", "Power derivative with respect to volumetric flow rate computed from Euler number [J/m3]",\
 5052, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEuDer[4]", "Power derivative with respect to volumetric flow rate computed from Euler number [J/m3]",\
 5053, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEuDer[5]", "Power derivative with respect to volumetric flow rate computed from Euler number [J/m3]",\
 5054, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEuDer[6]", "Power derivative with respect to volumetric flow rate computed from Euler number [J/m3]",\
 5055, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEuDer[7]", "Power derivative with respect to volumetric flow rate computed from Euler number [J/m3]",\
 5056, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEuDer[8]", "Power derivative with respect to volumetric flow rate computed from Euler number [J/m3]",\
 5057, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEuDer[9]", "Power derivative with respect to volumetric flow rate computed from Euler number [J/m3]",\
 5058, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEuDer[10]", "Power derivative with respect to volumetric flow rate computed from Euler number [J/m3]",\
 5059, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.powEuDer[11]", "Power derivative with respect to volumetric flow rate computed from Euler number [J/m3]",\
 5060, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.haveMinimumDecrease", "Flag used for reporting [:#(type=Boolean)]",\
 3250, true, 0.0,0.0,0.0,0,2563)
DeclareVariable("chiWSE.pum.pum[1].eff.haveDPMax", "Flag, true if user specified data that contain dpMax [:#(type=Boolean)]",\
 3251, false, 0.0,0.0,0.0,0,2563)
DeclareAlias2("chiWSE.pum.pum[1].eff.dp_internal", "If dp is prescribed, use dp_in and solve for r_N, otherwise compute dp using r_N [Pa]",\
 "chiWSE.pum.pum[1].dpMachine", 1, 5, 5739, 1024)
DeclareAlias2("chiWSE.pum.pum[1].eff.eta_internal", "Either eta or etaHyd [1]", \
"chiWSE.pum.pum[1].etaHyd", 1, 5, 5741, 1024)
DeclareAlias2("chiWSE.pum.pum[1].eff.P_internal", "Either PEle or WHyd [W]", \
"chiWSE.pum.pum[1].eff.WHyd", 1, 5, 5753, 1024)
DeclareVariable("chiWSE.pum.pum[1].eff.deltaP", "Small value for regularisation of power",\
 3252, 2.7459861141245394, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.pum[1].eff.yMot", "Motor part load ratio [1]", 5755,\
 0.833, 0.0,1.7976931348623157E+308,0.0,0,2560)
DeclareAlias2("chiWSE.pum.pum[1].eff.y_in", "Prescribed mover speed [1]", \
"chiWSE.pum.pum[1].motSpe.y", 1, 1, 60, 1024)
DeclareAlias2("chiWSE.pum.pum[1].eff.dp", "Pressure increase (computed or prescribed) [Pa]",\
 "chiWSE.pum.pum[1].dpMachine", 1, 5, 5739, 1024)
DeclareVariable("chiWSE.pum.pum[1].y_start", "Initial value of speed [1]", 5061,\
 0.0, 0.0,1.0,0.0,0,513)
DeclareAlias2("chiWSE.pum.pum[1].y", "Constant normalized rotational speed [1]",\
 "chiWSE.pum.val[1].y", 1, 5, 5182, 0)
DeclareVariable("chiWSE.pum.pum[1].gain.k", "Gain value multiplied with input signal [1]",\
 3253, -1, 0.0,0.0,0.0,0,2561)
DeclareAlias2("chiWSE.pum.pum[1].gain.u", "Input signal connector [Pa]", \
"chiWSE.pum.pum[1].dpMachine", 1, 5, 5739, 1024)
DeclareAlias2("chiWSE.pum.pum[1].gain.y", "Output signal connector [Pa]", \
"chiWSE.pum.pum[1].dpMachine", -1, 5, 5739, 1024)
DeclareVariable("chiWSE.pum.val[1].allowFlowReversal", "= false to simplify equations, assuming, but not enforcing, no flow reversal [:#(type=Boolean)]",\
 3254, true, 0.0,0.0,0.0,0,515)
DeclareAlias2("chiWSE.pum.val[1].port_a.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.pum.port_a.m_flow", 1, 5, 5732, 132)
DeclareAlias2("chiWSE.pum.val[1].port_a.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "chiWSE.pum.pum[1].port_b.p", 1, 5, 5736, 4)
DeclareVariable("chiWSE.pum.val[1].port_a.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 5756, 83680.0, -10000000000.0,10000000000.0,83680.0,0,520)
DeclareAlias2("chiWSE.pum.val[1].port_b.m_flow", "Mass flow rate from the connection point into the component [kg/s]",\
 "chiWSE.pum.port_a.m_flow", -1, 5, 5732, 132)
DeclareAlias2("chiWSE.pum.val[1].port_b.p", "Thermodynamic pressure in the connection point [Pa|bar]",\
 "chiWSE.chiPar.port_a2.p", 1, 5, 5591, 4)
DeclareAlias2("chiWSE.pum.val[1].port_b.h_outflow", "Specific thermodynamic enthalpy close to the connection point if m_flow < 0 [J/kg]",\
 "chiWSE.pum.port_b.h_outflow", 1, 5, 5734, 4)
DeclareVariable("chiWSE.pum.val[1].m_flow_nominal", "Nominal mass flow rate [kg/s]",\
 3255, 292.9051855066175, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.pum.val[1].m_flow_small", "Small mass flow rate for regularization of zero flow [kg/s]",\
 3256, 0.02929051855066175, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.val[1].show_T", "= true, if actual temperature at port is computed [:#(type=Boolean)]",\
 3257, false, 0.0,0.0,0.0,0,1539)
DeclareAlias2("chiWSE.pum.val[1].m_flow", "Mass flow rate from port_a to port_b (m_flow > 0 is design flow direction) [kg/s]",\
 "chiWSE.pum.port_a.m_flow", 1, 5, 5732, 0)
DeclareVariable("chiWSE.pum.val[1].dp", "Pressure difference between port_a and port_b [Pa|Pa]",\
 5757, 0.0, 0.0,0.0,6000.0,0,512)
DeclareVariable("chiWSE.pum.val[1]._m_flow_start", "Start value for m_flow, used to avoid a warning if not set in m_flow, and to avoid m_flow.start in parameter window [kg/s]",\
 3258, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.val[1]._dp_start", "Start value for dp, used to avoid a warning if not set in dp, and to avoid dp.start in parameter window [Pa|Pa]",\
 3259, 0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.val[1].homotopyInitialization", "= true, use homotopy method [:#(type=Boolean)]",\
 3260, true, 0.0,0.0,0.0,0,1539)
DeclareVariable("chiWSE.pum.val[1].from_dp", "= true, use m_flow = f(dp) else dp = f(m_flow) [:#(type=Boolean)]",\
 3261, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.pum.val[1].n", "Flow exponent, n=1 for laminar, n=2 for turbulent",\
 3262, 2, 1.0,2.0,0.0,0,513)
DeclareVariable("chiWSE.pum.val[1].dp_nominal", "Pressure drop at nominal mass flow rate [Pa|Pa]",\
 5062, 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.pum.val[1].linearized", "= true, use linear relation between m_flow and dp for any flow rate [:#(type=Boolean)]",\
 3263, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.pum.val[1].m_flow_turbulent", "Turbulent flow if |m_flow| >= m_flow_turbulent [kg/s]",\
 3264, 29.29051855066175, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareParameter("chiWSE.pum.val[1].sta_default.p", "Absolute pressure of medium [Pa|bar]",\
 44343, 300000.0, 0.0,100000000.0,100000.0,0,2608)
DeclareParameter("chiWSE.pum.val[1].sta_default.T", "Temperature of medium [K;degC]",\
 44344, 293.15, 1.0,10000.0,300.0,0,2608)
DeclareVariable("chiWSE.pum.val[1].eta_default", "Dynamic viscosity, used to compute transition to turbulent flow regime [Pa.s]",\
 3265, 0.001, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.val[1].m_flow_nominal_pos", "Absolute value of nominal flow rate [kg/s]",\
 3266, 292.9051855066175, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.val[1].dp_nominal_pos", "Absolute value of nominal pressure difference [Pa|Pa]",\
 5063, 0.0, 0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.val[1].CvData", "Selection of flow coefficient [:#(type=Buildings.Fluid.Types.CvTypes)]",\
 3267, 1, 1.0,4.0,0.0,0,517)
DeclareVariable("chiWSE.pum.val[1].Kv", "Kv (metric) flow coefficient [m3/h/(bar)^(1/2)] []",\
 5064, 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.pum.val[1].Cv", "Cv (US) flow coefficient [USG/min/(psi)^(1/2)] []",\
 5065, 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.pum.val[1].Av", "Av (metric) flow coefficient [m2]", 5066,\
 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.pum.val[1].deltaM", "Fraction of nominal flow rate where linearization starts, if y=1 [1]",\
 3268, 0.1, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.pum.val[1].dpValve_nominal", "Nominal pressure drop of fully open valve, used if CvData=Buildings.Fluid.Types.CvTypes.OpPoint [Pa|Pa]",\
 5067, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.val[1].rhoStd", "Inlet density for which valve coefficients are defined [kg/m3|g/cm3]",\
 5068, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.val[1].Kv_SI", "Flow coefficient for fully open valve in SI units, Kv=m_flow/sqrt(dp) [kg/s/(Pa)^(1/2)] [m(1/2).kg(1/2)]",\
 5069, 0.0, 0.0,1.7976931348623157E+308,0.0,0,2561)
DeclareVariable("chiWSE.pum.val[1].use_strokeTime", "Set to true to continuously open and close valve using strokeTime [:#(type=Boolean)]",\
 3269, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.pum.val[1].strokeTime", "Time needed to fully open or close actuator [s]",\
 5070, 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.pum.val[1].init", "Type of initialization (no init/steady state/initial state/initial output) [:#(type=Modelica.Blocks.Types.Init)]",\
 3270, 4, 1.0,4.0,0.0,0,517)
DeclareVariable("chiWSE.pum.val[1].y_start", "Initial position of actuator", 5071,\
 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.pum.val[1].y", "Actuator position (0: closed, 1: open) [1]",\
 5182, 0.0, 0.0,1.0,0.0,0,640)
DeclareAlias2("chiWSE.pum.val[1].y_actual", "Actual actuator position [1]", \
"chiWSE.pum.val[1].y", 1, 5, 5182, 0)
DeclareVariable("chiWSE.pum.val[1].casePreInd", "In case of PressureIndependent the model I/O is modified [:#(type=Boolean)]",\
 3271, false, 0.0,0.0,0.0,0,2563)
DeclareAlias2("chiWSE.pum.val[1].y_internal", "Output connector for internal use (= y_actual if not casePreInd) [1]",\
 "chiWSE.pum.val[1].y", 1, 5, 5182, 1024)
DeclareVariable("chiWSE.pum.val[1].dpFixed_nominal", "Pressure drop of pipe and other resistances that are in series [Pa|Pa]",\
 3272, 0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.val[1].l", "Valve leakage, l=Kv(y=0)/Kv(y=1)", 5072,\
 1E-10, 1E-10,1.0,0.0,0,513)
DeclareVariable("chiWSE.pum.val[1].phi", "Ratio actual to nominal mass flow rate of valve, phi=Kv(y)/Kv(y=1) [1]",\
 5183, 0.0, 0.0,0.0,0.0,0,640)
DeclareVariable("chiWSE.pum.val[1].kFixed", "Flow coefficient of fixed resistance that may be in series with valve, k=m_flow/sqrt(dp), with unit=(kg.m)^(1/2).",\
 3273, 0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.val[1].kVal", "Flow coefficient of valve, k=m_flow/sqrt(dp), with unit=(kg.m)^(1/2). [m(1/2).kg(1/2)]",\
 5184, 2.2250738585072014E-308, 2.2250738585072014E-308,1.7976931348623157E+308,\
0.0,0,640)
DeclareAlias2("chiWSE.pum.val[1].k", "Flow coefficient of valve and pipe in series, k=m_flow/sqrt(dp), with unit=(kg.m)^(1/2). [m(1/2).kg(1/2)]",\
 "chiWSE.pum.val[1].kVal", 1, 5, 5184, 0)
DeclareVariable("chiWSE.pum.hys[1].uLow", "if y=true and u<uLow, switch to y=false",\
 5073, 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.pum.hys[1].uHigh", "if y=false and u>uHigh, switch to y=true",\
 5074, 0.0, 0.0,0.0,0.0,0,513)
DeclareParameter("chiWSE.pum.hys[1].pre_y_start", "Value of pre(y) at initial time [:#(type=Boolean)]",\
 44345, false, 0.0,0.0,0.0,0,562)
DeclareAlias2("chiWSE.pum.hys[1].u", "Input to be compared against hysteresis values [1]",\
 "internalPumpSpeed.k", 1, 7, 44346, 0)
DeclareVariable("chiWSE.pum.hys[1].y", "Output value of comparison [:#(type=Boolean)]",\
 5185, false, 0.0,0.0,0.0,0,642)
DeclareVariable("chiWSE.pum.swi[1].u1", "Input u1", 3274, 1.0, 0.0,0.0,0.0,0,513)
DeclareAlias2("chiWSE.pum.swi[1].u2", "Boolean switch input signal, if true, y=u1, else y=u3 [:#(type=Boolean)]",\
 "chiWSE.pum.hys[1].y", 1, 5, 5185, 65)
DeclareVariable("chiWSE.pum.swi[1].u3", "Input u3", 3275, 0.0, 0.0,0.0,0.0,0,513)
DeclareAlias2("chiWSE.pum.swi[1].y", "Output with u1 if u2 is true, else u3 [1]",\
 "chiWSE.pum.val[1].y", 1, 5, 5182, 0)
DeclareVariable("chiWSE.pum.zer[1].k", "Constant output value", 3276, 0.0, \
0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.zer[1].y", "Constant output signal", 3277, 0.0, \
0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.one[1].k", "Constant output value", 3278, 1.0, \
0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.one[1].y", "Constant output signal", 3279, 1.0, \
0.0,0.0,0.0,0,2561)
DeclareVariable("chiWSE.pum.per[1].pressure.V_flow[1]", "Volume flow rate at user-selected operating points [m3/s]",\
 3280, 0.0585810371013235, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].pressure.V_flow[2]", "Volume flow rate at user-selected operating points [m3/s]",\
 3281, 0.1757431113039705, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].pressure.V_flow[3]", "Volume flow rate at user-selected operating points [m3/s]",\
 3282, 0.2929051855066175, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].pressure.V_flow[4]", "Volume flow rate at user-selected operating points [m3/s]",\
 3283, 0.351486222607941, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].pressure.dp[1]", "Fan or pump total pressure at these flow rates [Pa|Pa]",\
 3284, 60000.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].pressure.dp[2]", "Fan or pump total pressure at these flow rates [Pa|Pa]",\
 3285, 55000.00000000001, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].pressure.dp[3]", "Fan or pump total pressure at these flow rates [Pa|Pa]",\
 3286, 50000.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].pressure.dp[4]", "Fan or pump total pressure at these flow rates [Pa|Pa]",\
 3287, 30000.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].V_flow_max", "Volume flow rate on the curve when pressure rise is zero [m3/s]",\
 3288, 0.4393577782599263, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].dpMax", "Pressure rise on the curve when flow rate is zero [Pa|Pa]",\
 3289, 62500.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].etaHydMet", "Efficiency computation method for the hydraulic efficiency etaHyd [:#(type=Buildings.Fluid.Movers.BaseClasses.Types.HydraulicEfficiencyMethod)]",\
 3290, 4, 1.0,4.0,0.0,0,517)
DeclareVariable("chiWSE.pum.per[1].etaMotMet", "Efficiency computation method for the motor efficiency etaMot [:#(type=Buildings.Fluid.Movers.BaseClasses.Types.MotorEfficiencyMethod)]",\
 3291, 4, 1.0,4.0,0.0,0,517)
DeclareVariable("chiWSE.pum.per[1].powerOrEfficiencyIsHydraulic", \
"=true if hydraulic power or efficiency is provided, instead of total [:#(type=Boolean)]",\
 3292, true, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.pum.per[1].efficiency.V_flow[1]", "Volumetric flow rate at user-selected operating points [m3/s]",\
 5075, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].efficiency.eta[1]", "Fan or pump efficiency at these flow rates [1]",\
 5076, 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].motorEfficiency.V_flow[1]", "Volumetric flow rate at user-selected operating points [m3/s]",\
 5077, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].motorEfficiency.eta[1]", "Fan or pump efficiency at these flow rates [1]",\
 5078, 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].motorEfficiency_yMot.y[1]", "Part load ratio, y = PEle/PEle_nominal",\
 5079, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].motorEfficiency_yMot.eta[1]", \
"Fan or pump efficiency at these part load ratios [1]", 5080, 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].power.V_flow[1]", "Volume flow rate at user-selected operating points [m3/s]",\
 5081, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].power.P[1]", "Fan or pump electrical power at these flow rates [W]",\
 5082, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].peak.V_flow", "Volume flow rate at peak efficiency [m3/s]",\
 5083, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].peak.dp", "Pressure rise at peak efficiency [Pa|Pa]",\
 5084, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].peak.eta", "Peak efficiency [1]", 5085, 0.0, \
0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].peak_internal.V_flow", "Volume flow rate at peak efficiency [m3/s]",\
 5086, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].peak_internal.dp", "Pressure rise at peak efficiency [Pa|Pa]",\
 5087, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].peak_internal.eta", "Peak efficiency [1]", 5088,\
 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].motorCooledByFluid", "If true, then motor heat is added to fluid stream [:#(type=Boolean)]",\
 5089, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.pum.per[1].WMot_nominal", "Rated motor power [W]", 5090,\
 0.0, 0.0,0.0,0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].etaMot_max", "Maximum motor efficiency [1]", 5091,\
 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].motorEfficiency_yMot_generic.y[1]", \
"Part load ratio, y = PEle/PEle_nominal", 5092, 0.0, 0.0,1.7976931348623157E+308,\
0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].motorEfficiency_yMot_generic.y[2]", \
"Part load ratio, y = PEle/PEle_nominal", 5093, 0.0, 0.0,1.7976931348623157E+308,\
0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].motorEfficiency_yMot_generic.y[3]", \
"Part load ratio, y = PEle/PEle_nominal", 5094, 0.0, 0.0,1.7976931348623157E+308,\
0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].motorEfficiency_yMot_generic.y[4]", \
"Part load ratio, y = PEle/PEle_nominal", 5095, 0.0, 0.0,1.7976931348623157E+308,\
0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].motorEfficiency_yMot_generic.y[5]", \
"Part load ratio, y = PEle/PEle_nominal", 5096, 0.0, 0.0,1.7976931348623157E+308,\
0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].motorEfficiency_yMot_generic.y[6]", \
"Part load ratio, y = PEle/PEle_nominal", 5097, 0.0, 0.0,1.7976931348623157E+308,\
0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].motorEfficiency_yMot_generic.y[7]", \
"Part load ratio, y = PEle/PEle_nominal", 5098, 0.0, 0.0,1.7976931348623157E+308,\
0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].motorEfficiency_yMot_generic.y[8]", \
"Part load ratio, y = PEle/PEle_nominal", 5099, 0.0, 0.0,1.7976931348623157E+308,\
0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].motorEfficiency_yMot_generic.y[9]", \
"Part load ratio, y = PEle/PEle_nominal", 5100, 0.0, 0.0,1.7976931348623157E+308,\
0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].motorEfficiency_yMot_generic.eta[1]", \
"Fan or pump efficiency at these part load ratios [1]", 5101, 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].motorEfficiency_yMot_generic.eta[2]", \
"Fan or pump efficiency at these part load ratios [1]", 5102, 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].motorEfficiency_yMot_generic.eta[3]", \
"Fan or pump efficiency at these part load ratios [1]", 5103, 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].motorEfficiency_yMot_generic.eta[4]", \
"Fan or pump efficiency at these part load ratios [1]", 5104, 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].motorEfficiency_yMot_generic.eta[5]", \
"Fan or pump efficiency at these part load ratios [1]", 5105, 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].motorEfficiency_yMot_generic.eta[6]", \
"Fan or pump efficiency at these part load ratios [1]", 5106, 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].motorEfficiency_yMot_generic.eta[7]", \
"Fan or pump efficiency at these part load ratios [1]", 5107, 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].motorEfficiency_yMot_generic.eta[8]", \
"Fan or pump efficiency at these part load ratios [1]", 5108, 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].motorEfficiency_yMot_generic.eta[9]", \
"Fan or pump efficiency at these part load ratios [1]", 5109, 0.0, 0.0,1.0,0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].haveWMot_nominal", "= true, if the rated motor power is provided [:#(type=Boolean)]",\
 5110, false, 0.0,0.0,0.0,0,515)
DeclareVariable("chiWSE.pum.per[1].speed_nominal", "Nominal rotational speed for flow characteristic [1]",\
 5111, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].constantSpeed", "Normalized speed set point, used if inputType = Buildings.Fluid.Types.InputType.Constant [1]",\
 5112, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].speeds[1]", "Vector of normalized speed set points, used if inputType = Buildings.Fluid.Types.InputType.Stages [1]",\
 5113, 0.0, 0.0,1.7976931348623157E+308,0.0,0,513)
DeclareVariable("chiWSE.pum.per[1].havePressureCurve", "= true, if default record values are being used [:#(type=Boolean)]",\
 3293, true, 0.0,0.0,0.0,0,515)
DeclareParameter("internalPumpSpeed.k", "Constant output value [1]", 44346, 1, \
0.0,1.0,0.0,0,560)
DeclareAlias2("internalPumpSpeed.y", "Connector of Real output signal [1]", \
"internalPumpSpeed.k", 1, 7, 44346, 0)
EndNonAlias(25)
PreNonAliasNew(26)
