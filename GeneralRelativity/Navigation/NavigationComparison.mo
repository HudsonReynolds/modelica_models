within GeneralRelativity.Navigation;
model NavigationComparison "A solar sail's true (geodesic) flight and seven inertial navigators fed by the same accelerometer and clock: Newtonian, geodesic, and five that each leave out one relativistic effect"
  parameter SailScenario scenario "Bodies, frame and sail";
  parameter Real x0[3](each unit = "m") "Initial position";
  parameter Real v0[3](each unit = "m/s") "Initial velocity";
  parameter Real accelerometerBias[3](each unit = "m/s2") = zeros(3) "Constant accelerometer error seen by every navigator (0: ideal sensor)";
  parameter Real stopMoonRange(unit = "m") = 0.0 "Stop on entering this distance from the Moon (0: never)";
  parameter Real stopDistance(unit = "m") = 0.0 "Stop beyond this distance from the centre (0: never)";
  parameter Boolean writeScene = true "Write a scene for the viewer's sailnav style";
  parameter String sceneFile = "sail_navigation.ndjson";
  parameter String sceneDirectory = "" "Empty: GR_SCENE_DIR, else ~/Documents/Visualization";
  parameter String title = "Solar sail navigation";
  parameter String description = "";
  parameter Real outputInterval(unit = "s") = 3600.0 "Scene sample spacing";
  constant Integer nNavigators = 7;
  constant String navigatorNames[nNavigators] = {"Newtonian", "no clock correction", "no Schwarzschild term", "no Lense-Thirring term",
    "no de Sitter term", "no force conversion", "geodesic"};
  constant String navigatorDescriptions[nNavigators] = {
    "Newton's law in Euclidean space; the clock reading is taken as time",
    "geodesic accelerations, but the clock reading is taken as coordinate time",
    "geodesic, without the post-Newtonian correction of the central mass",
    "geodesic, without the frame dragging of the central body's spin",
    "geodesic, without the precession of Earth-centred axes around the Sun",
    "geodesic, using the accelerometer reading as coordinate acceleration",
    "first post-Newtonian equations of motion (the geodesic) in coordinate time"};
  constant String navigatorColors[nNavigators] = {"#ff6b6b", "#ffb454", "#6ad0ff", "#c792ea", "#7cd992", "#f0e68c", "#e6e9ef"};
  constant Boolean usesCoordinateTime[nNavigators] = {false, false, true, true, true, true, true}
    "Converts the clock's proper time to coordinate time";
  constant Boolean includes[nNavigators, 4] = [false, false, false, false; true, true, true, true; false, true, true, true; true, false, true, true;
    true, true, false, true; true, true, true, false; true, true, true, true]
    "Schwarzschild, Lense-Thirring, de Sitter, force conversion";
  // The truth: the geodesic of the weak-field metric with the sail's force, in coordinate time.
  Real x[3](each unit = "m", start = x0, each fixed = true) "True position";
  Real v[3](each unit = "m/s", start = v0, each fixed = true) "True coordinate velocity";
  Real tau(unit = "s", start = 0.0, fixed = true) "Proper time: the spacecraft clock";
  Real alpha[3](each unit = "m/s2") "Sail acceleration: the accelerometer reading";
  Real epsilon "1 - dtau/dt of the true clock";
  Real aTrue[3](each unit = "m/s2");
  // Each navigator, as its difference from the truth at the same clock reading (Encke's method).
  Real timeError[nNavigators](each unit = "s", each start = 0.0, each fixed = true, each nominal = 1.0e-3) "Navigator's coordinate time minus the truth";
  Real positionError[nNavigators, 3](each unit = "m", each start = 0.0, each fixed = true, each nominal = 1.0) "Navigator's position minus the truth";
  Real velocityError[nNavigators, 3](each unit = "m/s", each start = 0.0, each fixed = true, each nominal = 1.0e-6) "Navigator's velocity minus the truth";
  Real positionErrorNorm[nNavigators](each unit = "m") "Size of each navigator's position error";
  Real r(unit = "m") "Distance from the centre";
  Real speed(unit = "m/s");
  Real moonRange(unit = "m") "Distance from the Moon";
protected
  Real epsilonNavigator[nNavigators] "Each navigator's estimate of 1 - dtau/dt";
  Real rateError[nNavigators] "d(timeError)/dt";
  Real aNavigator[nNavigators, 3](each unit = "m/s2") "Each navigator's coordinate acceleration, at its estimated state";
  parameter String path = GeneralRelativity.Visualization.scenePath(sceneFile, sceneDirectory);
  Real xs[3];
  Real vs[3];
initial algorithm
  if writeScene then
    GeneralRelativity.Visualization.beginScene(path, title, "cartesian", if scenario.heliocentric then GeneralRelativity.Constants.AU else scenario.moonDistance, "m", scenario.c);
    GeneralRelativity.Visualization.writeView(path, "sailnav");
    GeneralRelativity.Visualization.writeSailNavigation(path, title, description, scenario.heliocentric, scenario.radius,
      if scenario.heliocentric then 0.0 else scenario.moonDistance, 1737.4e3, stopMoonRange, scenario.characteristicAcceleration,
      navigatorNames, navigatorDescriptions, navigatorColors);
  end if;
equation
  alpha = sailAcceleration(x, v, time, scenario);
  epsilon = clockRateOffset(x, v, time, scenario);
  aTrue = coordinateAcceleration(x, v, time, alpha, fill(true, 4), scenario);
  der(x) = v;
  der(v) = aTrue;
  der(tau) = 1.0 - epsilon;
  for k in 1:nNavigators loop
    epsilonNavigator[k] = clockRateOffset(x + positionError[k, :], v + velocityError[k, :], time + timeError[k], scenario);
    // A navigator that converts proper time integrates in dt' = dtau/(1 - epsilon'); one that does not, in dtau. Either way
    // d(its time)/dt - 1, written without cancellation:
    rateError[k] = if usesCoordinateTime[k] then (epsilonNavigator[k] - epsilon) / (1.0 - epsilonNavigator[k]) else -epsilon;
    aNavigator[k, :] = coordinateAcceleration(x + positionError[k, :], v + velocityError[k, :], time + timeError[k],
      alpha + accelerometerBias, includes[k, :], scenario);
    der(timeError[k]) = rateError[k];
    der(positionError[k, :]) = velocityError[k, :] + rateError[k] * (v + velocityError[k, :]);
    der(velocityError[k, :]) = aNavigator[k, :] - aTrue + rateError[k] * aNavigator[k, :];
    positionErrorNorm[k] = sqrt(positionError[k, :] * positionError[k, :]);
  end for;
  r = sqrt(x * x);
  speed = sqrt(v * v);
  moonRange = if scenario.heliocentric then 0.0 else sqrt((x - moonPosition(time, scenario)) * (x - moonPosition(time, scenario)));
  (xs, vs) = sunPosition(time, scenario);
  assert(r > scenario.radius, "The sailcraft hit the central body");
  when stopMoonRange > 0.0 and moonRange < stopMoonRange then
    terminate("Reached the Moon's sphere of influence");
  end when;
  when stopDistance > 0.0 and r > stopDistance then
    terminate("Reached the end distance");
  end when;
algorithm
  when {sample(0.0, outputInterval), terminal()} then
    if writeScene then
      GeneralRelativity.Visualization.writeSailNavigationSample(path, time, tau, x, v,
        if scenario.heliocentric then zeros(3) else moonPosition(time, scenario), xs, alpha, inShadow(x, time, scenario),
        timeError, positionError, velocityError);
    end if;
  end when;
  annotation(Documentation(info="<html>
<p>One spacecraft, one accelerometer, one clock, seven ways of turning their readings into a position.</p>
<h4>The truth</h4>
<p>The sailcraft follows the geodesic of the weak-field metric of the central body, pushed by its sail:
<a href=\"modelica://GeneralRelativity.Navigation.coordinateAcceleration\">coordinateAcceleration</a> with every term, in coordinate
time <code>t</code>. Its clock keeps proper time, <code>d&tau;/dt = 1 &minus; U/c&sup2; &minus; v&sup2;/(2c&sup2;)</code>
(<a href=\"modelica://GeneralRelativity.Navigation.clockRateOffset\">clockRateOffset</a>), and its accelerometer reads the sail's
proper acceleration (<a href=\"modelica://GeneralRelativity.Navigation.sailAcceleration\">sailAcceleration</a>).</p>
<h4>The navigators</h4>
<p>Each starts from the exact initial state and dead-reckons from the two sensors alone (no tracking):</p>
<ul>
<li><b>Newtonian:</b> <code>d&sup2;x/d&tau;&sup2; = &alpha; + g(x, &tau;)</code>. Newton's law in Euclidean space, with the clock
reading as absolute time, also for the Moon's and the Sun's positions.</li>
<li><b>Geodesic:</b> converts the clock reading to coordinate time with its own estimate of
<code>d&tau;/dt</code>, and integrates the first post-Newtonian equations of motion: the Schwarzschild, Lense-Thirring and de Sitter
terms, plus the proper-to-coordinate conversion of the accelerometer reading. This is the truth model, so with ideal sensors it
makes no error at all. Its error is what the sensors put in (<code>accelerometerBias</code>).</li>
<li><b>Five more:</b> each is the geodesic navigator without exactly one of those five ingredients. Their errors split the
Newtonian navigator's error by cause.</li>
</ul>
<h4>Numerics</h4>
<p>Each navigator is integrated as its difference from the truth at the same clock reading:
<code>timeError</code> (its coordinate time minus the true one), <code>positionError</code> and <code>velocityError</code>. The right-hand
sides are differences of accelerations evaluated at nearby states, so errors of millimetres are resolved against positions of
<code>10<sup>8</sup></code> m (Encke's method). The truth's own integration error barely matters: the navigators are compared along
the same trajectory.</p>
<p>Assumptions: ideal sensors unless a bias is given, attitude known in the coordinate axes (aberration of the star tracker
corrected), steering commanded from the true state, a planar problem
(<a href=\"modelica://GeneralRelativity.Navigation.SailScenario\">SailScenario</a>), and the Moon's and the Sun's own post-Newtonian
terms left out.</p>
</html>"));
end NavigationComparison;
