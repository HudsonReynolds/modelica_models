within GeneralRelativity.Navigation;
function locallyOptimalSailNormal "Sail normal that maximizes the thrust component along a desired direction (McInnes): the cone angle solves tan(theta - alpha) = 2 tan(alpha)"
  input Real light[3] "Unit vector along the sunlight, from the Sun to the sail";
  input Real desired[3] "Unit vector along which thrust is wanted, for example the velocity to gain energy";
  output Real n[3] "Unit sail normal, on the sunlit side (n . light >= 0)";
  output Real coneAngle(unit = "rad") "Angle between the normal and the sunlight";
protected
  Real cosTheta = light * desired;
  Real p[3] = desired - cosTheta * light "Part of the desired direction across the sunlight";
  Real sinTheta = sqrt(p * p);
  Real across[3];
algorithm
  // Maximize (light . n)^2 (n . desired), the thrust of a flat ideal sail along the desired direction, over the cone angle.
  coneAngle := atan2(-3.0 * cosTheta + sqrt(9.0 * cosTheta^2 + 8.0 * sinTheta^2), 4.0 * sinTheta);
  if sinTheta > 1.0e-12 then
    across := p / sinTheta;
  else
    // Desired direction along the light: any direction across it (the cone angle is then 0 or pi/2).
    across := cross({0.0, 0.0, 1.0}, light);
    across := if across * across > 1.0e-24 then across / sqrt(across * across) else {1.0, 0.0, 0.0};
  end if;
  n := cos(coneAngle) * light + sin(coneAngle) * across;
  annotation(Documentation(info="<html>
<p>A flat, perfectly reflecting sail at cone angle &alpha; to the sunlight pushes along its normal with
<code>a<sub>c</sub>(1 AU/r)&sup2;cos&sup2;&alpha;</code>. If the wanted direction makes angle &theta; with the sunlight, the useful thrust
<code>cos&sup2;&alpha; cos(&theta; &minus; &alpha;)</code> is largest when <code>tan(&theta; &minus; &alpha;) = 2 tan &alpha;</code>, that is
<code>tan &alpha; = (&minus;3cos&theta; + &radic;(9cos&sup2;&theta; + 8sin&sup2;&theta;))/(4 sin&theta;)</code> (McInnes, <i>Solar Sailing</i>,
1999, &sect;4.4). Steering along the velocity raises the orbital energy as fast as the sail allows: the classic spiral out of
Earth orbit. With the wanted direction straight back at the Sun the best a sail can do is turn edge-on (&alpha; = &pi;/2).</p>
</html>"));
end locallyOptimalSailNormal;
