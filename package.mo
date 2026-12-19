within ;
package PSUDC
  "15 MW immersion cooling system library"
  extends Modelica.Icons.Package;
  annotation(uses(Modelica(version="4.1.0"), Buildings(version="14.0.0")),
    Documentation(info="<html><p>The four alternatives use an MBL IntegratedPrimaryPlantSide module in the primary circuit with external primary and secondary pumps. Dry rating per cell 5.4 MW at 33 C air, 38 C leaving water. Retained original CW design flow. Operating target ceiling is 35 C, not a clamp on measured water temperature. These are design assumptions, not a catalog selection. Dry and hybrid share this coil. All six examples use 600 s tests by default.</p>
    <p>The capacity and EIR slopes are normalized local derivatives of the Buildings 14 DOE_2_Centrifugal_5_50COP curves at 44/85 F. This is a proxy. Its original condenser inlet interval is 24 to 35 C. Values outside that range are extrapolations. Monitor proxyExcess_K and overLimit_K. No high-pressure safety trip is simulated.</p>
    <p>The Excel polynomial uses actual cooling divided by rated capacity. A relative EIR multiplier compares actual entering CW with the sheet CW at that same load. This preserves the Excel trajectory. The condenser receives only the residual power correction relative to ElectricEIR. Set useLiftCorrection=false to disable both temperature corrections.</p></html>"));
end PSUDC;
