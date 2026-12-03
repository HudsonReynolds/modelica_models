within GeneralRelativity.Navigation;
function deSitterAcceleration "Coriolis-like acceleration from the de Sitter (geodetic) precession of Earth-centred axes as the Earth orbits the Sun"
  input Real v[3](each unit = "m/s") "Coordinate velocity of the spacecraft relative to the Earth";
  input Real sunPosition[3](each unit = "m") "Sun relative to the Earth";
  input Real sunVelocity[3](each unit = "m/s") "Sun velocity relative to the Earth";
  input Real GMsun(unit = "m3/s2") = GeneralRelativity.Constants.GM_sun;
  input Real c(unit = "m/s") = GeneralRelativity.Constants.c;
  input Real gamma = 1.0 "PPN space-curvature parameter";
  output Real a[3](each unit = "m/s2");
protected
  Real R = sqrt(sunPosition * sunPosition);
algorithm
  // IERS Conventions (2010) eq. 10.12, third term: (1 + 2 gamma) [(dR/dt x (-GM R/(c^2 R^3))) x dr/dt] with R the Earth's position
  // relative to the Sun, -sunPosition.
  a := (1.0 + 2.0 * gamma) * cross(GMsun / (c^2 * R^3) * cross(sunPosition, sunVelocity), v);
  annotation(Documentation(info="<html>
<p>Earth-centred axes that do not rotate relative to the distant stars (the GCRS) are not inertial in general relativity:
a gyroscope carried along the Earth's orbit precesses relative to them at the de Sitter rate
<code>&Omega; = (&gamma; + &frac12;)(v<sub>E</sub> &times; &nabla;U<sub>sun</sub>)/c&sup2;</code>, 19.2 milliarcseconds per year. A body moving in those
axes therefore feels a Coriolis acceleration <code>2&Omega; &times; v</code>, the third term of IERS equation 10.12. It is about
<code>2&times;10<sup>&minus;11</sup></code> m/s&sup2; for a cislunar spacecraft; it does not exist in the Sun-centred frame.</p>
</html>"));
end deSitterAcceleration;
