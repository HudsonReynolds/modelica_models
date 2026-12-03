within GeneralRelativity.Visualization;
impure function writeSailNavigationSample "Append one sample of a solar-sail navigation comparison: the true state and each navigator's errors"
  input String fileName;
  input Real t(unit = "s") "Coordinate time";
  input Real tau(unit = "s") "Proper time on the spacecraft clock";
  input Real x[3](each unit = "m") "True position";
  input Real v[3](each unit = "m/s") "True coordinate velocity";
  input Real moon[3](each unit = "m") "Moon position (zeros when there is none)";
  input Real sun[3](each unit = "m") "Sun position";
  input Real alpha[3](each unit = "m/s2") "Sail (proper) acceleration";
  input Boolean shadow "In the Earth's shadow";
  input Real timeError[:](each unit = "s") "Each navigator's estimate of t minus the truth, at the same clock reading";
  input Real positionError[size(timeError, 1), 3](each unit = "m") "Each navigator's position minus the truth";
  input Real velocityError[size(timeError, 1), 3](each unit = "m/s") "Each navigator's velocity minus the truth";
protected
  String dT = "[";
  String dx = "[";
  String dv = "[";
algorithm
  for k in 1:size(timeError, 1) loop
    dT := dT + (if k > 1 then "," else "") + jsonNumber(timeError[k], 8);
    dx := dx + (if k > 1 then "," else "") + jsonVector(positionError[k, :], 8);
    dv := dv + (if k > 1 then "," else "") + jsonVector(velocityError[k, :], 8);
  end for;
  Modelica.Utilities.Streams.print("{\"type\":\"sailNavSample\",\"t\":" + jsonNumber(t) + ",\"tau\":" + jsonNumber(tau)
    + ",\"x\":" + jsonVector(x, 12) + ",\"v\":" + jsonVector(v, 10) + ",\"moon\":" + jsonVector(moon, 9) + ",\"sun\":" + jsonVector(sun, 9)
    + ",\"alpha\":" + jsonVector(alpha, 6) + ",\"shadow\":" + (if shadow then "1" else "0")
    + ",\"dT\":" + dT + "],\"dx\":" + dx + "],\"dv\":" + dv + "]}", fileName);
end writeSailNavigationSample;
