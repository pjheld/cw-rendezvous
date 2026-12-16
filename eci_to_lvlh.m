function [x_rel, C] = eci_to_lvlh(x)
r_t = x(1:3);
v_t = x(4:6);
r_c = x(7:9);
v_c = x(10:12);

r_rel = r_c - r_t;
v_rel = v_c - v_t;

h = cross(r_t, v_t);
x_hat = r_t / norm(r_t);
z_hat = h / norm(h);
y_hat = cross(z_hat, x_hat);
C = [x_hat'; y_hat'; z_hat'];

omega = [0; 0; norm(h)/norm(r_t)^2];
r = C * r_rel;
v = C * v_rel - cross(omega, r);
x_rel = [r; v];
end   