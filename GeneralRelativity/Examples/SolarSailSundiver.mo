within GeneralRelativity.Examples;
model SolarSailSundiver "Fast solar sail: a sundiver falls to 0.2 AU, opens its sail face-on at perihelion and leaves the solar system at about 45 km/s; Newtonian versus geodesic inertial navigation"
  extends GeneralRelativity.Navigation.NavigationComparison(
    scenario(heliocentric = true, GM = GeneralRelativity.Constants.GM_sun, J = {0.0, 0.0, GeneralRelativity.Constants.J_sun},
      radius = GeneralRelativity.Constants.R_sun, GMmoon = 0.0, steering = 2, characteristicAcceleration = characteristicAcceleration),
    x0 = {GeneralRelativity.Constants.AU, 0.0, 0.0},
    v0 = {0.0, sqrt(2.0 * GeneralRelativity.Constants.GM_sun * perihelion / (GeneralRelativity.Constants.AU * (GeneralRelativity.Constants.AU + perihelion))), 0.0},
    stopDistance = 2.5 * GeneralRelativity.Constants.AU,
    sceneFile = "sail_sundiver.ndjson",
    title = "Fast solar sail: sundiver",
    description = "A 2 mm/s2 sail falls edge-on from 1 AU to 0.2 AU, turns face-on to the Sun at perihelion and leaves at about 45 km/s.",
    outputInterval = 21600.0);
  parameter Real characteristicAcceleration(unit = "m/s2") = 2.0e-3 "Sail acceleration at 1 AU facing the Sun (lightness number 0.34)";
  parameter Real perihelion(unit = "m") = 0.2 * GeneralRelativity.Constants.AU "Perihelion of the fall from 1 AU";
  parameter Boolean checkResult = true "Assert the error sizes for the default parameters";
equation
  when terminal() then
    assert(not checkResult or positionErrorNorm[7] < 1.0e-6, "The geodesic navigator should match the truth exactly with ideal sensors");
    assert(not checkResult or (positionErrorNorm[1] > 80.0e3 and positionErrorNorm[1] < 200.0e3), "The Newtonian navigator's error is not the expected 100-odd km");
    assert(not checkResult or (speed > 40.0e3 and speed < 50.0e3), "The sundiver did not leave at the expected 40-50 km/s");
  end when;
  annotation(experiment(StartTime = 0.0, StopTime = 25920000.0, Tolerance = 1.0e-9, Interval = 21600.0),
    Documentation(info="<html>
<p>The fast solar sails of the literature are heliocentric. A sundiver (Matloff; Turyshev et al. 2020) first falls toward the
Sun with its sail edge-on, then turns it face-on at perihelion, where sunlight is strongest, and is flung out: 30 km/s from
1 AU, 38 km/s from 0.7 AU, 66 km/s from 0.3 AU in simple estimates, and today's sails are credited with about 35 km/s
(7 AU/year). Here a 2 mm/s&sup2; sail (lightness number 0.34) falls from 1 AU to 0.2 AU, passes perihelion at 86 km/s and leaves
at about 45 km/s, reaching 2.5 AU after 171 days.</p>
<p>The same seven navigators as <a href=\"modelica://GeneralRelativity.Examples.SolarSailCislunar\">SolarSailCislunar</a>,
in the Sun-centred frame. Deep in the Sun's potential and at 86 km/s, the relativistic terms are
<code>10<sup>&minus;7</sup></code> of Newtonian gravity instead of <code>10<sup>&minus;10</sup></code>, and the clock loses 0.39 s against
coordinate time. The Newtonian navigator ends about 130 km off: the clock rate, the Schwarzschild term and the proper-to-coordinate
conversion of the sail's thrust each contribute 60-80 km; the Sun's frame dragging, 11 m. The geodesic navigator is exact.</p>
<p>The scene (<code>sail_sundiver.ndjson</code>) opens in the viewer's <b>sailnav</b> style.</p>
</html>"));
end SolarSailSundiver;
