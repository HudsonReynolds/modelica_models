within GeneralRelativity.Navigation;
function gravitationalPotential "Newtonian potential U (positive) that sets the clock rate: the central body's, plus the tidal potentials of the Moon and the Sun in the Earth-centred frame"
  input Real x[3](each unit = "m") "Position";
  input Real t(unit = "s") "Coordinate time";
  input SailScenario s;
  output Real U(unit = "m2/s2");
protected
  Real xm[3];
  Real xs[3];
  Real vs[3];
  Real R;
algorithm
  U := s.GM / sqrt(x * x);
  if not s.heliocentric then
    // Earth-centred coordinate time (TCG) keeps only the tidal part of an external body's potential:
    // U_ext(x) - U_ext(0) - x . grad U_ext(0).
    xm := moonPosition(t, s);
    R := sqrt(xm * xm);
    U := U + s.GMmoon / sqrt((x - xm) * (x - xm)) - s.GMmoon / R - s.GMmoon * (x * xm) / R^3;
    (xs, vs) := sunPosition(t, s);
    R := sqrt(xs * xs);
    U := U + s.GMsun / sqrt((x - xs) * (x - xs)) - s.GMsun / R - s.GMsun * (x * xs) / R^3;
  end if;
end gravitationalPotential;
