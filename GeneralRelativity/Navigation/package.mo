within GeneralRelativity;
package Navigation "Inertial navigation of a solar sail with Newtonian mechanics in Euclidean space versus the geodesic equations of motion: dynamics, sail, clocks and the error between them"
  annotation(Documentation(info="<html>
<p>An inertial navigator knows where it is by integrating what its accelerometer and clock read through a model of
gravity. The model is where Newton and Einstein differ:</p>
<table>
<tr><th></th><th>Newtonian navigator</th><th>Geodesic navigator</th></tr>
<tr><td>Space and time</td><td>Euclidean space, one absolute time: the clock reading</td>
<td>Coordinates of the weak-field metric; the clock reads proper time, converted with <code>d&tau;/dt = 1 &minus; U/c&sup2; &minus; v&sup2;/(2c&sup2;)</code></td></tr>
<tr><td>Gravity</td><td><code>&minus;GM x/r&sup3;</code> and tidal third bodies</td>
<td>The same plus the first post-Newtonian geodesic terms: Schwarzschild, Lense-Thirring and (Earth-centred) de Sitter</td></tr>
<tr><td>Accelerometer</td><td>Read as coordinate acceleration</td>
<td>Proper acceleration converted to coordinate acceleration (length and time dilation, Lorentz boost)</td></tr>
</table>
<p><a href=\"modelica://GeneralRelativity.Navigation.NavigationComparison\">NavigationComparison</a> flies the true trajectory and
runs both navigators, plus five that each drop one relativistic ingredient, on identical sensor readings, and writes a scene for
the viewer's <b>sailnav</b> style (trajectory with the error vectors magnified, error against time by cause, clock offset).</p>
<h4>Results</h4>
<table>
<tr><th>Mission</th><th>Speed</th><th>Clock vs coordinate time</th><th>Newtonian navigator error</th></tr>
<tr><td><a href=\"modelica://GeneralRelativity.Examples.SolarSailCislunar\">SolarSailCislunar</a>: GEO to the Moon, 1 mm/s&sup2;, 49 days</td>
<td>0.4-4.3 km/s</td><td>&minus;0.36 ms</td><td>about 6 m</td></tr>
<tr><td><a href=\"modelica://GeneralRelativity.Examples.SolarSailSundiver\">SolarSailSundiver</a>: 0.2 AU perihelion, 2 mm/s&sup2;, 171 days</td>
<td>up to 86 km/s, leaving at 45 km/s</td><td>&minus;0.39 s</td><td>about 130 km</td></tr>
</table>
<p>The geodesic navigator has no model error in either case; with real sensors its error is the sensors' alone. In cislunar
space the relativistic error of a Newtonian navigator is smaller than what any real accelerometer bias adds; for a fast sail
deep in the Sun's potential it is not.</p>
<h4>Contents</h4>
<ul>
<li>Scenario and bodies: <a href=\"modelica://GeneralRelativity.Navigation.SailScenario\">SailScenario</a>,
<a href=\"modelica://GeneralRelativity.Navigation.sunPosition\">sunPosition</a>, <a href=\"modelica://GeneralRelativity.Navigation.moonPosition\">moonPosition</a>.</li>
<li>Gravity and clocks: <a href=\"modelica://GeneralRelativity.Navigation.newtonianGravity\">newtonianGravity</a>,
<a href=\"modelica://GeneralRelativity.Navigation.gravitationalPotential\">gravitationalPotential</a>,
<a href=\"modelica://GeneralRelativity.Navigation.clockRateOffset\">clockRateOffset</a>.</li>
<li>Sail: <a href=\"modelica://GeneralRelativity.Navigation.sailAcceleration\">sailAcceleration</a>,
<a href=\"modelica://GeneralRelativity.Navigation.locallyOptimalSailNormal\">locallyOptimalSailNormal</a>,
<a href=\"modelica://GeneralRelativity.Navigation.inShadow\">inShadow</a>.</li>
<li>Relativity: <a href=\"modelica://GeneralRelativity.Navigation.coordinateAcceleration\">coordinateAcceleration</a>,
<a href=\"modelica://GeneralRelativity.Navigation.properToCoordinateAcceleration\">properToCoordinateAcceleration</a>,
<a href=\"modelica://GeneralRelativity.Navigation.deSitterAcceleration\">deSitterAcceleration</a>, and
<a href=\"modelica://GeneralRelativity.Perturbation.postNewtonianAcceleration\">Perturbation.postNewtonianAcceleration</a> and
<a href=\"modelica://GeneralRelativity.Perturbation.lenseThirringAcceleration\">lenseThirringAcceleration</a>.</li>
</ul>
</html>"));
end Navigation;
