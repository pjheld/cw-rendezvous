function [t, X] = rendezvous_sim(x0)

% Loading Parameters
if nargin < 1
    [x0, t_span, n, a, mu] = orbital_params();
else
    [~, t_span, n, a, mu] = orbital_params();
end
[A,B] = cw_dynamics(n);
K = lqr_controller(A, B);

r_t0 = [a;0;0];
v_t0 = [0;a*n;0];
r_c0 = r_t0 + x0(1:3);
v_c0 = v_t0 + x0(4:6) + cross([0;0;n],x0(1:3));
x0_eci = [r_t0;v_t0;r_c0;v_c0];

u_max = 3e-4; %km/s^2


% ODE
options = odeset('RelTol',1e-9,'AbsTol',1e-12);
odefun = @(t,x) two_body(t, x, mu, K, u_max);
[t, X_eci] = ode45(odefun, t_span, x0_eci, options);

fprintf('=== RENDEZVOUS SIM ===\n')
fprintf('Simulaton complete\n')

X = zeros(length(t), 6);
for i = 1:length(t)
    X(i,:) = eci_to_lvlh(X_eci(i,:)')';
end

end

function xdot = two_body(t, x, mu, K, u_max)
r_t = x(1:3);
v_t = x(4:6);
r_c = x(7:9);
v_c = x(10:12);

[x_rel, C] = eci_to_lvlh(x);
u_raw = -K * x_rel;
u = saturate_thrust(u_raw, u_max);

a_t = -mu * r_t / norm(r_t)^3;
a_c = -mu * r_c / norm(r_c)^3 + C' * u;
xdot = [v_t; a_t; v_c; a_c];
end

function u = saturate_thrust(u_raw, u_max)
u = max(min(u_raw, u_max), -u_max);
end

