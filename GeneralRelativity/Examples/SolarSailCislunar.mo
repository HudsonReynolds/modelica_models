within GeneralRelativity.Examples;
model SolarSailCislunar "Solar sail spiralling from geostationary orbit to the Moon: how far a Newtonian inertial navigator drifts from the geodesic truth"
  extends GeneralRelativity.Navigation.NavigationComparison(
    scenario(characteristicAcceleration = characteristicAcceleration, moonPhase = moonPhase0, sunPhase = sunPhase0),
    x0 = {r0, 0.0, 0.0},
    v0 = {0.0, sqrt(GeneralRelativity.Constants.GM_earth / r0), 0.0},
    stopMoonRange = GeneralRelativity.Constants.earthMoonDistance * (GeneralRelativity.Constants.GM_moon / GeneralRelativity.Constants.GM_earth)^0.4,
    sceneFile = "sail_cislunar.ndjson",
    title = "Solar sail: geostationary orbit to the Moon",
    description = "A 1 mm/s2 sail spirals out of geostationary orbit by turning its sail to push along its velocity, until it enters the Moon's sphere of influence.",
    outputInterval = 3600.0);
  parameter Real characteristicAcceleration(unit = "m/s2") = 1.0e-3 "Sail acceleration at 1 AU facing the Sun (cislunar mission studies: 1-1.3 mm/s2; flown sails: 0.05-0.16 mm/s2)";
  parameter Real r0(unit = "m") = 42164.0e3 "Initial circular orbit radius (geostationary)";
  parameter Real moonPhase0(unit = "rad") = 0.0 "Moon azimuth at the start; 0 puts it where the spiral arrives";
  parameter Real sunPhase0(unit = "rad") = 0.0 "Sun azimuth at the start";
  parameter Boolean checkResult = true "Assert the error sizes for the default parameters";
equation
  when terminal() then
    assert(not checkResult or positionErrorNorm[7] < 1.0e-6, "The geodesic navigator should match the truth exactly with ideal sensors");
    assert(not checkResult or (positionErrorNorm[1] > 2.0 and positionErrorNorm[1] < 20.0), "The Newtonian navigator's error at the Moon is not the expected few metres");
    assert(not checkResult or (time > 30.0 * 86400.0 and time < 80.0 * 86400.0), "The spiral did not reach the Moon in 30 to 80 days");
  end when;
  annotation(experiment(StartTime = 0.0, StopTime = 17280000.0, Tolerance = 1.0e-9, Interval = 3600.0),
    Documentation(info="<html>
<p>A sail with the characteristic acceleration that cislunar mission studies assume (1 mm/s&sup2;; flown sails reach
0.05-0.16 mm/s&sup2;) starts in geostationary orbit and steers to gain orbital energy as fast as it can
(<a href=\"modelica://GeneralRelativity.Navigation.locallyOptimalSailNormal\">locally optimal</a> along the velocity), coasting in the
Earth's shadow. It reaches the Moon's sphere of influence (66,000 km from the Moon) after about 49 days. A sail is not fast here:
the speed, 0.4 to 4.3 km/s, is set by Earth's gravity; the sail adds about 2 km/s of orbital energy over the whole spiral.
Entering lunar orbit from there (a capture with the sail) is not simulated.</p>
<p>Seven inertial navigators integrate the same ideal accelerometer and clock
(<a href=\"modelica://GeneralRelativity.Navigation.NavigationComparison\">NavigationComparison</a>). At arrival the Newtonian navigator
is off by about 6 m: mostly the Schwarzschild term of the Earth (about 4 m) and the de Sitter precession of Earth-centred axes (about
2 m), with the clock rate and the force conversion each reaching 2-3 m during the spiral. The geodesic navigator is exact. For
comparison, an accelerometer bias of <code>10<sup>&minus;10</sup></code> m/s&sup2; (an excellent space accelerometer) would by itself
put a navigator 900 m off in the same time: in cislunar space Newtonian navigation is limited by its sensors, not by its physics.
<a href=\"modelica://GeneralRelativity.Examples.SolarSailSundiver\">SolarSailSundiver</a> is the fast case, where it is not.</p>
<p>The scene (<code>sail_cislunar.ndjson</code>) opens in the viewer's <b>sailnav</b> style.</p>
</html>"));
end SolarSailCislunar;
