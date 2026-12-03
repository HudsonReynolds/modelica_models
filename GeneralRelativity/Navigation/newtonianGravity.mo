within GeneralRelativity.Navigation;
function newtonianGravity "Newtonian gravitational acceleration in the scenario frame: the central body, plus the tidal pull of the Moon and the Sun in the Earth-centred frame"
  input Real x[3](each unit = "m") "Position";
  input Real t(unit = "s") "Coordinate time (positions of the Moon and the Sun)";
  input SailScenario s;
  output Real a[3](each unit = "m/s2");
protected
  Real r = sqrt(x * x);
  Real xm[3];
  Real xs[3];
  Real vs[3];
  Real d[3];
algorithm
  a := -s.GM * x / r^3;
  if not s.heliocentric then
    // A third body accelerates the spacecraft and the Earth; in Earth-centred coordinates only the difference acts.
    xm := moonPosition(t, s);
    d := x - xm;
    a := a - s.GMmoon * (d / sqrt(d * d)^3 + xm / sqrt(xm * xm)^3);
    (xs, vs) := sunPosition(t, s);
    d := x - xs;
    a := a - s.GMsun * (d / sqrt(d * d)^3 + xs / sqrt(xs * xs)^3);
  end if;
end newtonianGravity;
