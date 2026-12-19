within PSUDC;
package Data
  "Hourly input tables and equipment performance record types"
  extends Modelica.Icons.Package;



  constant Real baselineOriginalKWton[5]={1.4769,-5.3528,11.0663,-10.0158,3.5019};
  constant Real baselineReferencePower=767000;
  constant Real baselineSheetEIR=0.187 "Reported spreadsheet value, not used to override capacity and power";
  constant Real baselineVerification[10,3]=[1,1050,709;0.9,945,586;0.8,840,493;0.7,735,409;0.6,630,338;0.5,525,277;0.4,420,238;0.3,315,198;0.2,210,160;0.1,105,110] "Excel curve test: PLR, tons, kW";
  // Local normalized tangent of Buildings 14 DOE_2_Centrifugal_5_50COP
  // at 44 degF leaving CHW and 85 degF entering CW. Screening proxy only.
  constant Real capSlopeCW=-0.010913758 "Fraction of rated capacity per kelvin";
  constant Real eirSlopeCW=0.022944952 "Fraction of reference EIR per kelvin";
  constant Real cwRefC=85*5/9-32*5/9;
end Data;
