within ;
package PSUDC
  "15 MW (20 MW max) liquid-cooled data center plant for the ASHRAE Topical Data Center Design Competition 2026"
  extends Modelica.Icons.Package;

  annotation(uses(Modelica(version="4.1.0"),Buildings(version="14.0.0")),
    Documentation(info="<html><p>Cleaned, fast version. IT load and IAD weather tables are embedded in PSUDC.Data (no external files).
</p></html>"));
end PSUDC;
