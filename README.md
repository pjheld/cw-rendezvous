# cw-rendezvous
 
A MATLAB spacecraft rendezvous simulator: a from-scratch LQR controller designed on Clohessy-Wiltshire relative motion dynamics, flown against a nonlinear two-body truth model and stress-tested with a 300-trial Monte Carlo dispersion analysis.
 
![Rendezvous Animation](figures/rendezvous.gif)
 
## Key Results
 
- All 300 randomized starting conditions (±15 km radial, ±50 km along-track) reach the 10 m capture radius under per-axis thrust saturation
- 51% also meet the 0.1 m/s entry-speed limit
- Delta-v ranges 20–379 m/s, scaling with starting distance
- CW propagation matches the closed-form solution to 1.48 × 10⁻⁸ km max error
- LQR gain computed via Hamiltonian eigendecomposition; matches MATLAB's `care()` to 5.2 × 10⁻¹⁷
 
## Prerequisites
 
- MATLAB (developed on R2026a)
- No additional toolboxes required to run the simulation
 
## Installation
 
```bash
git clone https://github.com/pjheld/cw-rendezvous.git
cd cw-rendezvous
```
 
Open the folder in MATLAB.
 
## Usage
 
```matlab
main    % single rendezvous, thrust profile, animation, Monte Carlo, verification
```
 
To run the pieces separately:
 
```matlab
[x0, ~, n] = orbital_params();
[A, B] = cw_dynamics(n);
K = lqr_controller(A, B);
 
[t, X] = rendezvous_sim();    % single rendezvous from the default offset
plot_thrust(t, X, K)          % thrust profile
animate_rendezvous(t, X)      % ECI animation
monte_carlo_analysis()        % 300-trial dispersion analysis
validate(x0, n, A)            % CW propagation vs. analytical solution
```
 
## Background
 
Orbital rendezvous means maneuvering a chaser spacecraft to close in on and match orbits with a target using controlled thrust. The Clohessy-Wiltshire (CW) equations linearize the chaser's relative motion about the target's circular orbit, giving a state-space model a linear controller can act on directly.
 
This project designs the controller on that linear model, then tests it on nonlinear dynamics. A chaser starts from an offset relative to a target in a 400 km circular orbit and is driven to rendezvous under saturated thrust across a wide range of starting conditions.
 
## Method
 
- **Controller design model:** Linearized CW state-space equations (`A`, `B` matrices) in the LVLH frame
- **Controller:** LQR gain matrix `K` from the algebraic Riccati equation, solved via Hamiltonian eigendecomposition
- **Cost weighting:** `Q = diag([1,1,1,1e4,1e4,1e4])`, `R = diag([1e8,1e8,1e8])`
- **Truth model:** Target and chaser each propagated in ECI under nonlinear two-body gravity
- **Control loop:** At each integration step, the ECI states are converted to the LVLH relative state, the controller computes thrust, and the saturated thrust is rotated back to ECI and applied to the chaser
- **Actuation:** Thrust saturated per-axis at `u_max = 3e-4 km/s²`
- **Propagator:** `ode45`, `RelTol=1e-9`, `AbsTol=1e-12`, 5 orbital periods per trial
 
## Verification
 
| Check | Result |
|---|---|
| Numerical vs. analytical CW solution (no thrust), max / mean position error | 1.48 × 10⁻⁸ / 5.78 × 10⁻⁹ km |
| Jacobi constant relative drift (no thrust) | 1.5 × 10⁻⁶ % |
| LQR gain vs. MATLAB `care()` (Control System Toolbox) | max difference 5.2 × 10⁻¹⁷ |
 
The first two checks confirm the CW dynamics and integrator settings; the third confirms the controller gain.
 
## Monte Carlo Dispersion Analysis
 
300 seeded trials with uniformly randomized initial offsets: radial `x0` in [-15, 15] km, along-track `y0` in [-50, 50] km, with `z0` and all initial relative velocities held at zero.
 
A trial counts as a capture if the chaser crosses the 10 m radius at 0.1 m/s or less. Entry speed is linearly interpolated to the 10 m crossing, and delta-v is summed up to that point.
 
| Metric | Value |
|---|---|
| Reached 10 m radius | 100% |
| Captured (10 m and ≤ 0.1 m/s) | 51.0% |
| Entry speed, mean / max | 0.101 / 0.162 m/s |
| Delta-v, min / mean / max | 19.8 / 187.4 / 378.7 m/s |
 
Entry speeds cluster close to the 0.1 m/s limit, so the capture rate is sensitive to where that limit is set. Delta-v scales with starting distance, since the initial offset is the only randomized input.
 
![Delta-v vs Starting Distance](figures/delta_v_vs_distance.png)
 
![Delta-v Histogram](figures/delta_v_histogram.png)
 
## Thrust Profile
 
Commanded thrust components and total magnitude for the default trial, which saturates briefly at the start and then stays below the per-axis limit.
 
![Thrust Profile](figures/thrust_profile.png)
 
## Limitations
 
- No estimator: the controller acts on the true state directly (a Kalman filter is a planned addition)
- Two-body gravity only; no J2, drag, or third-body effects
- Continuous, throttleable thrust; real thrusters are typically on/off
- Thrust cap (0.3 m/s²) is generous relative to typical proximity-operations thrusters
- Per-axis saturation, so combined thrust magnitude can exceed `u_max` when multiple axes saturate at once
- Dispersions are in-plane and position-only
- Controller is designed for circular target orbits and small relative separations
 
## License
 
MIT
 