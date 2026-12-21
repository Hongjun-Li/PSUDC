within PSUDC;
package Data "Competition data (workbook) and equipment records"
  extends Modelica.Icons.Package;
  constant Real baselineOriginalKWton[5]={1.476929201310153,-5.352779877383037,
    11.06627851865943,-10.015827793605528,3.5018596923358682}
    "Workbook kW/ton polynomial in PLR";
  constant Real baselineReferencePower=767275 "Workbook reference power [W] at 1175 tons";
  // Local normalized tangent of Buildings DOE_2_Centrifugal_5_50COP at 44 degF CHW / 85 degF CW.
  constant Real capSlopeCW=-0.010913758 "Fraction of rated capacity per K";
  constant Real eirSlopeCW=0.022944952 "Fraction of reference EIR per K";
  constant Real cwRefC=(85-32)*5/9;
end Data;
