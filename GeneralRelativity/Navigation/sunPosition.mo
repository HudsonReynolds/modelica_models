within GeneralRelativity.Navigation;
function sunPosition "Position and velocity of the Sun in the scenario frame: on a circle about the Earth (Earth-centred), or at the origin (Sun-centred)"
  input Real t(unit = "s") "Coordinate time";
  input SailScenario s;
  output Real position[3](each unit = "m");
  output Real velocity[3](each unit = "m/s");
protected
  Real angle = s.sunRate * t + s.sunPhase;
algorithm
  if s.heliocentric then
    position := zeros(3);
    velocity := zeros(3);
  else
    position := s.sunDistance * {cos(angle), sin(angle), 0.0};
    velocity := s.sunDistance * s.sunRate * {-sin(angle), cos(angle), 0.0};
  end if;
end sunPosition;
