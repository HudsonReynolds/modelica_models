within GeneralRelativity.Navigation;
function clockRateOffset "How much slower a moving clock runs than coordinate time: 1 - dtau/dt = U/c^2 + v^2/(2c^2) to first post-Newtonian order"
  input Real x[3](each unit = "m") "Position";
  input Real v[3](each unit = "m/s") "Coordinate velocity";
  input Real t(unit = "s") "Coordinate time";
  input SailScenario s;
  output Real epsilon "1 - dtau/dt";
algorithm
  epsilon := gravitationalPotential(x, t, s) / s.c^2 + (v * v) / (2.0 * s.c^2);
  annotation(Documentation(info="<html>
<p>From the weak-field metric <code>ds&sup2; = &minus;(1 &minus; 2U/c&sup2;)c&sup2;dt&sup2; + (1 + 2U/c&sup2;)dx&sup2;</code>:
<code>d&tau;/dt = 1 &minus; U/c&sup2; &minus; v&sup2;/(2c&sup2;)</code>. In geostationary orbit
<code>&epsilon; = 1.6&times;10<sup>&minus;10</sup></code> (the clock loses 14 &micro;s per day); at the perihelion of a sundiver at 0.2 AU
it is <code>9&times;10<sup>&minus;8</sup></code>.</p>
</html>"));
end clockRateOffset;
