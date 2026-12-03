within GeneralRelativity.Navigation;
function coordinateAcceleration "Coordinate acceleration of a sailcraft with a measured proper acceleration: Newtonian gravity plus any of the first post-Newtonian (geodesic) terms"
  input Real x[3](each unit = "m") "Position";
  input Real v[3](each unit = "m/s") "Coordinate velocity";
  input Real t(unit = "s") "Coordinate time";
  input Real alpha[3](each unit = "m/s2") "Measured proper acceleration";
  input Boolean include[4] = fill(true, 4) "Schwarzschild term, Lense-Thirring term, de Sitter term, proper-to-coordinate conversion of alpha";
  input SailScenario s;
  output Real a[3](each unit = "m/s2");
protected
  Real xs[3];
  Real vs[3];
algorithm
  a := newtonianGravity(x, t, s)
    + (if include[4] then properToCoordinateAcceleration(alpha, v, gravitationalPotential(x, t, s), s.c) else alpha);
  if include[1] then
    a := a + GeneralRelativity.Perturbation.postNewtonianAcceleration(x, v, s.GM, s.c);
  end if;
  if include[2] then
    a := a + GeneralRelativity.Perturbation.lenseThirringAcceleration(x, v, s.J, s.c);
  end if;
  if include[3] and not s.heliocentric then
    (xs, vs) := sunPosition(t, s);
    a := a + deSitterAcceleration(v, xs, vs, s.GMsun, s.c);
  end if;
  annotation(Documentation(info="<html>
<p>With every term included this is the geodesic equation of the weak-field (PPN, <code>&beta; = &gamma; = 1</code>) metric of the
central body, written for coordinate time and with the sail's force added: IERS Conventions (2010) eq. 10.12 plus
<a href=\"modelica://GeneralRelativity.Navigation.properToCoordinateAcceleration\">properToCoordinateAcceleration</a>. The
terms, in order of <code>include</code>:</p>
<ol>
<li><a href=\"modelica://GeneralRelativity.Perturbation.postNewtonianAcceleration\">Schwarzschild</a>: the
<code>g<sub>00</sub></code> and <code>g<sub>ij</sub></code> corrections of a mass, about <code>3GM/(c&sup2;r)</code> of Newtonian gravity;</li>
<li><a href=\"modelica://GeneralRelativity.Perturbation.lenseThirringAcceleration\">Lense-Thirring</a>: the gravitomagnetic
<code>g<sub>0i</sub></code> of the central body's spin;</li>
<li><a href=\"modelica://GeneralRelativity.Navigation.deSitterAcceleration\">de Sitter</a>: the geodetic precession of Earth-centred
axes carried around the Sun (Earth-centred frame only);</li>
<li>the conversion of the accelerometer's proper acceleration into coordinate acceleration.</li>
</ol>
<p>Without any of them it is Newton's second law in Euclidean space, which is what a Newtonian inertial navigator
integrates. The Moon's and the Sun's own post-Newtonian terms (smaller by their tidal ratios) are left out.</p>
</html>"));
end coordinateAcceleration;
