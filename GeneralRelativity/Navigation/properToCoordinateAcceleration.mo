within GeneralRelativity.Navigation;
function properToCoordinateAcceleration "Coordinate acceleration produced by a measured proper acceleration, to first post-Newtonian order: alpha (1 - (2 + gamma) U/c^2 - v^2/c^2) - (v . alpha) v / (2 c^2)"
  input Real alpha[3](each unit = "m/s2") "Proper acceleration (accelerometer reading, axes along the coordinate axes)";
  input Real v[3](each unit = "m/s") "Coordinate velocity";
  input Real U(unit = "m2/s2") "Newtonian potential (positive)";
  input Real c(unit = "m/s") = GeneralRelativity.Constants.c;
  input Real gamma = 1.0 "PPN space-curvature parameter";
  output Real a[3](each unit = "m/s2");
algorithm
  a := alpha * (1.0 - (2.0 + gamma) * U / c^2 - (v * v) / c^2) - (v * alpha) * v / (2.0 * c^2);
  annotation(Documentation(info="<html>
<p>An accelerometer measures proper length per proper time squared in its own rest frame. To use the reading in the
coordinate equations of motion, three factors convert it:</p>
<ul>
<li>the static observer's metre is <code>(1 + &gamma;U/c&sup2;)</code> coordinate metres, since <code>g<sub>ij</sub> = (1 + 2&gamma;U/c&sup2;)&delta;<sub>ij</sub></code>;</li>
<li>proper time runs at <code>d&tau;/dt = 1 &minus; U/c&sup2; &minus; v&sup2;/(2c&sup2;)</code>, and acceleration goes with its square;</li>
<li>the boost to the moving frame: in special relativity the coordinate acceleration of a body with proper acceleration
&alpha; is <code>&alpha;<sub>&perp;</sub>/&gamma;<sub>v</sub>&sup2;</code> across the velocity and <code>&alpha;<sub>&#8741;</sub>/&gamma;<sub>v</sub>&sup3;</code> along it.</li>
</ul>
<p>Together, to order <code>1/c&sup2;</code>:
<code>a = &alpha;[1 &minus; (2 + &gamma;)U/c&sup2; &minus; v&sup2;/c&sup2;] &minus; (v&middot;&alpha;)v/(2c&sup2;)</code>.
With <code>U = 0</code> it is the special-relativistic result to second order in <code>v/c</code>, which the tests check against the
exact formula. A Newtonian navigator uses <code>a = &alpha;</code>; the difference is about <code>10<sup>&minus;13</sup></code> m/s&sup2; for a
cislunar sail but <code>10<sup>&minus;8</sup></code> m/s&sup2; for a sundiver at perihelion.</p>
</html>"));
end properToCoordinateAcceleration;
