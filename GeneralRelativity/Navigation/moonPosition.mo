within GeneralRelativity.Navigation;
function moonPosition "Position of the Moon (the third body) in the Earth-centred frame of a scenario"
  input Real t(unit = "s") "Coordinate time";
  input SailScenario s;
  output Real position[3](each unit = "m");
algorithm
  position := GeneralRelativity.Perturbation.Potentials.circularBodyPosition(t, s.moonDistance, s.moonRate, s.moonPhase);
  annotation(Inline = true);
end moonPosition;
