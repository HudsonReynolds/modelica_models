within GeneralRelativity.Navigation;
function sailAcceleration "Acceleration of an ideal flat solar sail, as its accelerometer measures it: steering law, inverse-square sunlight and the Earth's shadow"
  input Real x[3](each unit = "m") "Position";
  input Real v[3](each unit = "m/s") "Velocity";
  input Real t(unit = "s") "Coordinate time";
  input SailScenario s;
  output Real alpha[3](each unit = "m/s2") "Proper (non-gravitational) acceleration";
protected
  Real xs[3];
  Real vs[3];
  Real d[3];
  Real distance;
  Real light[3];
  Real n[3];
  Real coneAngle;
  Real cosine;
algorithm
  (xs, vs) := sunPosition(t, s);
  d := x - xs;
  distance := sqrt(d * d);
  light := d / distance;
  if inShadow(x, t, s) then
    alpha := zeros(3);
  elseif s.steering == 2 then
    // Sundiver: edge-on while falling toward the Sun, face-on from perihelion on.
    alpha := if x * v < 0.0 then zeros(3) else s.characteristicAcceleration * (GeneralRelativity.Constants.AU / distance)^2 * light;
  else
    (n, coneAngle) := locallyOptimalSailNormal(light, v / sqrt(v * v));
    cosine := max(light * n, 0.0);
    alpha := s.characteristicAcceleration * (GeneralRelativity.Constants.AU / distance)^2 * cosine^2 * n;
  end if;
  annotation(Documentation(info="<html>
<p>The ideal sail: perfect reflection, so the force is along the normal with magnitude
<code>a<sub>c</sub>(1 AU/r)&sup2;cos&sup2;&alpha;</code>, where <code>a<sub>c</sub></code> is the characteristic acceleration (facing the Sun
at 1 AU). Flown sails reach about 0.05-0.16 mm/s&sup2; (LightSail 2, NEA Scout, ACS3); cislunar mission studies assume
1-1.3 mm/s&sup2;. The steering is the scenario's: locally optimal energy gain (<a href=\"modelica://GeneralRelativity.Navigation.locallyOptimalSailNormal\">locallyOptimalSailNormal</a>
along the velocity) or a sundiver's edge-on fall and face-on exit. There is no thrust in the Earth's shadow
(<a href=\"modelica://GeneralRelativity.Navigation.inShadow\">inShadow</a>). This is what an ideal accelerometer on board reads:
gravity is not felt. Doppler and aberration of the sunlight (of order v/c) change the force slightly; they change what the
accelerometer reads, not how a navigator must use the reading, so they are left out.</p>
</html>"));
end sailAcceleration;
