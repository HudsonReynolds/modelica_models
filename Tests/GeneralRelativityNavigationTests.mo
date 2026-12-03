within Tests;
model GeneralRelativityNavigationTests "Solar-sail navigation: the post-Newtonian equations of motion against the numerical geodesic, the proper-to-coordinate acceleration against special relativity and a hovering observer, clock rate, de Sitter precession, sail steering and force"
  function run
    output Boolean passed;
  protected
    constant Real c = GeneralRelativity.Constants.c;
    constant Real pi = GeneralRelativity.Constants.pi;
    Real rs;
    Real GM;
    Real x[4];
    Real u[4];
    Real vel[3];
    Real g[4, 4];
    Real Gamma[4, 4, 4];
    Real a4[4];
    Real aCoordinate[3];
    Real aNewton[3];
    Real aPN[3];
    Real residual[3];
    Real k;
    Real alpha[3];
    Real aExact[3];
    Real aFormula[3];
    Real vhat[3];
    Real gammaV;
    Real rho;
    Real q;
    Real hover;
    Real U;
    Real epsilon;
    Real r0;
    Real xs[3];
    Real vs[3];
    Real aDS[3];
    Real rate;
    Real light[3];
    Real desired[3];
    Real n[3];
    Real cone;
    Real best;
    Real thrust;
    Real theta;
    GeneralRelativity.Navigation.SailScenario earth;
    GeneralRelativity.Navigation.SailScenario sun(heliocentric = true, GM = GeneralRelativity.Constants.GM_sun, J = {0.0, 0.0, GeneralRelativity.Constants.J_sun},
      radius = GeneralRelativity.Constants.R_sun, GMmoon = 0.0, steering = 2, characteristicAcceleration = 2.0e-3);
  algorithm
    // 1. The first post-Newtonian equations of motion are the geodesic of the weak-field metric: in a strong field (GM/(c^2 r) =
    // 5e-4) the numerical geodesic of isotropic Schwarzschild, written as d^2x/dt^2, equals Newton plus postNewtonianAcceleration
    // up to second order (2.5e-7 of Newton), while the post-Newtonian term itself is about 2e-3 of Newton.
    rs := 1.0;
    GM := 0.5 * rs * c^2;
    x := {0.0, 600.0, 800.0, 0.0};
    vel := c * {0.012, -0.016, 0.004};
    g := GeneralRelativity.Metrics.isotropicSchwarzschild(x, {rs});
    k := c / sqrt(-g[1, 1] * c^2 - g[2, 2] * (vel * vel));
    u := k * cat(1, {c}, vel);
    (a4, g, Gamma) := GeneralRelativity.Geodesics.geodesicAcceleration(GeneralRelativity.Metrics.isotropicSchwarzschild, x, {rs}, fill(1.0e-2, 4), u);
    // dx^i/dt = c u^i/u^0, so d^2x^i/dt^2 = (c/u^0)^2 (a^i - u^i a^0/u^0).
    aCoordinate := (c / u[1])^2 * (a4[2:4] - u[2:4] * a4[1] / u[1]);
    aNewton := -GM * x[2:4] / sqrt(x[2:4] * x[2:4])^3;
    aPN := GeneralRelativity.Perturbation.postNewtonianAcceleration(x[2:4], vel, GM, c);
    residual := aCoordinate - aNewton - aPN;
    assert(sqrt(aPN * aPN) > 1.0e-3 * sqrt(aNewton * aNewton), "Test setup: the post-Newtonian term should be resolvable here");
    assert(sqrt(residual * residual) < 2.0e-3 * sqrt(aPN * aPN), "Newton plus postNewtonianAcceleration is not the geodesic of isotropic Schwarzschild to first order");
    assert(sqrt((aCoordinate - aNewton) * (aCoordinate - aNewton)) > 0.5 * sqrt(aPN * aPN), "Newton alone should miss the geodesic by the post-Newtonian term");

    // 2. Special relativity: proper acceleration alpha at velocity v gives coordinate acceleration alpha_perp/gamma^2 +
    // alpha_par/gamma^3. The formula agrees to fourth order in v/c.
    vel := c * {0.006, 0.008, 0.0};
    alpha := {0.3, -0.7, 0.5};
    vhat := vel / sqrt(vel * vel);
    gammaV := 1.0 / sqrt(1.0 - (vel * vel) / c^2);
    aExact := (alpha - (alpha * vhat) * vhat) / gammaV^2 + (alpha * vhat) * vhat / gammaV^3;
    aFormula := GeneralRelativity.Navigation.properToCoordinateAcceleration(alpha, vel, 0.0, c);
    assert(sqrt((aFormula - aExact) * (aFormula - aExact)) < 1.0e-3 * sqrt((alpha - aExact) * (alpha - aExact)),
      "properToCoordinateAcceleration does not reproduce the special-relativistic transformation");

    // 3. Gravity: an observer hovering at isotropic radius rho needs the exact proper acceleration
    // GM/(rho^2 (1 - q^2)(1 + q)^2), q = rs/(4 rho). Pushed by it, its coordinate acceleration from Newton, the post-Newtonian
    // term and the converted push must vanish to second order.
    rs := 1.0;
    GM := 0.5 * rs * c^2;
    rho := 1000.0;
    q := rs / (4.0 * rho);
    hover := GM / (rho^2 * (1.0 - q^2) * (1.0 + q)^2);
    x := {0.0, rho, 0.0, 0.0};
    aNewton := -GM * x[2:4] / rho^3;
    aPN := GeneralRelativity.Perturbation.postNewtonianAcceleration(x[2:4], zeros(3), GM, c);
    aFormula := GeneralRelativity.Navigation.properToCoordinateAcceleration({hover, 0.0, 0.0}, zeros(3), GM / rho, c);
    residual := aNewton + aPN + aFormula;
    assert(abs(residual[1]) < 0.01 * abs(aPN[1] + aFormula[1] - hover), "A hovering observer does not stand still: the gravitational part of the force conversion is wrong");
    assert(abs(aFormula[1] - hover) > 1.0e-4 * hover, "Test setup: the conversion should be resolvable here");

    // 4. Clock rate in geostationary orbit: GM/(c^2 r) + v^2/(2c^2) = 1.5 GM/(c^2 r) = 1.578e-10 (the clock loses 13.6 us/day).
    r0 := 42164.0e3;
    epsilon := GeneralRelativity.Navigation.clockRateOffset({r0, 0.0, 0.0}, {0.0, sqrt(GeneralRelativity.Constants.GM_earth / r0), 0.0}, 0.0, earth);
    assert(abs(epsilon / (1.5 * GeneralRelativity.Constants.GM_earth / (c^2 * r0)) - 1.0) < 1.0e-4, "Clock rate in geostationary orbit is wrong");
    U := GeneralRelativity.Navigation.gravitationalPotential({0.2 * GeneralRelativity.Constants.AU, 0.0, 0.0}, 0.0, sun);
    assert(abs(U / (GeneralRelativity.Constants.GM_sun / (0.2 * GeneralRelativity.Constants.AU)) - 1.0) < 1.0e-12, "Heliocentric potential is wrong");

    // 5. de Sitter precession of Earth-centred axes: Omega = 1.5 GM_sun omega_E/(c^2 AU) = 19.2 mas/yr; the Coriolis acceleration
    // is 2 Omega x v.
    (xs, vs) := GeneralRelativity.Navigation.sunPosition(0.0, earth);
    aDS := GeneralRelativity.Navigation.deSitterAcceleration({1.0, 0.0, 0.0}, xs, vs);
    rate := sqrt(aDS * aDS) / 2.0 * (365.25 * 86400.0) / (GeneralRelativity.Constants.arcsec / 1000.0);
    assert(abs(rate - 19.2) < 0.2, "de Sitter precession is not 19.2 mas/yr");
    assert(abs(aDS * {1.0, 0.0, 0.0}) < 1.0e-30, "The de Sitter acceleration is not perpendicular to the velocity");

    // 6. Locally optimal steering maximizes (light . n)^2 (n . desired) over the cone angle.
    for m in 1:7 loop
      theta := m * pi / 8.0;
      light := {1.0, 0.0, 0.0};
      desired := {cos(theta), sin(theta), 0.0};
      (n, cone) := GeneralRelativity.Navigation.locallyOptimalSailNormal(light, desired);
      thrust := (light * n)^2 * (n * desired);
      best := -1.0;
      for j in 0:2000 loop
        best := max(best, cos(j * pi / 4000.0)^2 * cos(theta - j * pi / 4000.0));
      end for;
      assert(abs(thrust - best) < 1.0e-6 and abs(n * n - 1.0) < 1.0e-12 and light * n >= 0.0, "Locally optimal sail normal is not optimal");
    end for;
    (n, cone) := GeneralRelativity.Navigation.locallyOptimalSailNormal({1.0, 0.0, 0.0}, {-1.0, 0.0, 0.0});
    assert(abs(cone - pi / 2.0) < 1.0e-12, "A sail cannot thrust toward the Sun: it should turn edge-on");

    // 7. Sail force: face-on at 1 AU is the characteristic acceleration; none in the Earth's shadow; a sundiver is edge-on on the way in.
    alpha := GeneralRelativity.Navigation.sailAcceleration({GeneralRelativity.Constants.AU, 0.0, 0.0}, {0.0, 1.0, 0.0}, 0.0, sun);
    assert(abs(sqrt(alpha * alpha) / 2.0e-3 - 1.0) < 1.0e-12 and alpha[1] > 0.0, "Face-on sail at 1 AU does not give the characteristic acceleration away from the Sun");
    alpha := GeneralRelativity.Navigation.sailAcceleration({GeneralRelativity.Constants.AU, 0.0, 0.0}, {-1.0, 1.0, 0.0}, 0.0, sun);
    assert(alpha * alpha == 0.0, "A sundiver should be edge-on while falling toward the Sun");
    // The Sun is along +x from the Earth at t = 0 (sunPhase = 0), so -x is the night side.
    alpha := GeneralRelativity.Navigation.sailAcceleration({-r0, 0.0, 0.0}, {0.0, 3000.0, 0.0}, 0.0, earth);
    assert(alpha * alpha == 0.0 and GeneralRelativity.Navigation.inShadow({-r0, 0.0, 0.0}, 0.0, earth), "No thrust expected in the Earth's shadow");
    alpha := GeneralRelativity.Navigation.sailAcceleration({0.0, r0, 0.0}, {-3000.0, 0.0, 0.0}, 0.0, earth);
    assert(sqrt(alpha * alpha) > 0.0 and not GeneralRelativity.Navigation.inShadow({0.0, r0, 0.0}, 0.0, earth), "A sunlit sail should thrust");
    passed := true;
  end run;

  parameter Boolean passed = run();
equation
  assert(passed, "GeneralRelativity navigation assertions did not complete");
  annotation(experiment(StartTime = 0.0, StopTime = 1.0, Tolerance = 1.0e-8, Interval = 0.1));
end GeneralRelativityNavigationTests;
