within GeneralRelativity.Navigation;
function inShadow "true when the spacecraft is in the central body's cylindrical shadow (Earth-centred frame only)"
  input Real x[3](each unit = "m") "Position";
  input Real t(unit = "s") "Coordinate time";
  input SailScenario s;
  output Boolean shadow;
protected
  Real xs[3];
  Real vs[3];
  Real towardEarth[3];
  Real along;
algorithm
  if s.heliocentric then
    shadow := false;
  else
    (xs, vs) := sunPosition(t, s);
    towardEarth := -xs / sqrt(xs * xs);
    along := x * towardEarth;
    shadow := along > 0.0 and (x - along * towardEarth) * (x - along * towardEarth) < s.radius^2;
  end if;
end inShadow;
