within GeneralRelativity.Visualization;
impure function writeSailNavigation "Declare a solar-sail navigation comparison for the viewer's sailnav style: scenario, bodies and the navigators being compared"
  input String fileName;
  input String title = "";
  input String description = "";
  input Boolean heliocentric = false "true: Sun-centred frame; false: Earth-centred";
  input Real centralRadius(unit = "m") = GeneralRelativity.Constants.R_earth;
  input Real moonDistance(unit = "m") = GeneralRelativity.Constants.earthMoonDistance "0 for no Moon";
  input Real moonRadius(unit = "m") = 1737.4e3;
  input Real sphereOfInfluence(unit = "m") = 0.0 "Moon's sphere of influence, drawn as the arrival circle; 0 for none";
  input Real characteristicAcceleration(unit = "m/s2") = 1.0e-3;
  input String navigatorNames[:];
  input String navigatorDescriptions[size(navigatorNames, 1)];
  input String navigatorColors[size(navigatorNames, 1)];
protected
  String names = "[";
  String descriptions = "[";
  String colors = "[";
algorithm
  for i in 1:size(navigatorNames, 1) loop
    names := names + (if i > 1 then "," else "") + "\"" + navigatorNames[i] + "\"";
    descriptions := descriptions + (if i > 1 then "," else "") + "\"" + navigatorDescriptions[i] + "\"";
    colors := colors + (if i > 1 then "," else "") + "\"" + navigatorColors[i] + "\"";
  end for;
  Modelica.Utilities.Streams.print("{\"type\":\"sailNav\",\"title\":\"" + title + "\",\"description\":\"" + description
    + "\",\"frame\":\"" + (if heliocentric then "sun" else "earth") + "\",\"centralRadius\":" + jsonNumber(centralRadius)
    + ",\"moonDistance\":" + jsonNumber(moonDistance) + ",\"moonRadius\":" + jsonNumber(moonRadius)
    + ",\"sphereOfInfluence\":" + jsonNumber(sphereOfInfluence) + ",\"characteristicAcceleration\":" + jsonNumber(characteristicAcceleration)
    + ",\"au\":" + jsonNumber(GeneralRelativity.Constants.AU) + ",\"c\":" + jsonNumber(GeneralRelativity.Constants.c)
    + ",\"navigators\":" + names + "],\"navigatorDescriptions\":" + descriptions + "],\"navigatorColors\":" + colors + "]}", fileName);
end writeSailNavigation;
