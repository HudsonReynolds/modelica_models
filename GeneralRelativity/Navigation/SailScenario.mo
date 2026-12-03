within GeneralRelativity.Navigation;
record SailScenario "Bodies, frame and sail of a solar-sail navigation problem; the defaults are an Earth-centred cislunar mission"
  Boolean heliocentric = false "true: Sun-centred frame (no Moon, no Earth shadow); false: Earth-centred frame with the Moon and the Sun as third bodies";
  Real GM(unit = "m3/s2") = GeneralRelativity.Constants.GM_earth "Central body";
  Real J[3](each unit = "kg.m2/s") = {0.0, 0.0, GeneralRelativity.Constants.J_earth} "Spin angular momentum of the central body";
  Real radius(unit = "m") = GeneralRelativity.Constants.R_earth "Central body radius: shadow and collision";
  Real GMmoon(unit = "m3/s2") = GeneralRelativity.Constants.GM_moon "Third body on a circular orbit about the centre (Earth-centred frame only); 0 for none";
  Real moonDistance(unit = "m") = GeneralRelativity.Constants.earthMoonDistance;
  Real moonRate(unit = "rad/s") = GeneralRelativity.Constants.omega_moon;
  Real moonPhase(unit = "rad") = 0.0 "Moon azimuth at t = 0";
  Real GMsun(unit = "m3/s2") = GeneralRelativity.Constants.GM_sun;
  Real sunDistance(unit = "m") = GeneralRelativity.Constants.AU "Earth-Sun distance (Earth-centred frame)";
  Real sunRate(unit = "rad/s") = GeneralRelativity.Constants.omega_earthOrbit "Apparent motion of the Sun about the Earth";
  Real sunPhase(unit = "rad") = 0.0 "Sun azimuth at t = 0, seen from the Earth";
  Real characteristicAcceleration(unit = "m/s2") = 1.0e-3 "Sail acceleration facing the Sun at 1 AU";
  Integer steering = 1 "1: locally optimal energy gain (spiral outward); 2: edge-on until perihelion, then face-on (sundiver)";
  Real c(unit = "m/s") = GeneralRelativity.Constants.c;
  annotation(Documentation(info="<html>
<p>All bodies move in the <code>xy</code> plane: the Moon's 5&deg; inclination and the 23&deg; tilt between the ecliptic and the
Earth's equator are left out, so the problem is planar and the cross-track navigation error is zero. In the Earth-centred
frame the Sun and the Moon move on circular orbits and act through their tidal (direct minus indirect) accelerations, which
is what the Earth-centred coordinates of the IAU 2000 resolutions (GCRS) see. In the Sun-centred frame the Sun is the only
body.</p>
</html>"));
end SailScenario;
