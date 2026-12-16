clc; close all; clear;

[x0,t_span,n,a,mu]=orbital_params();
[A,B] = cw_dynamics(n);
K = lqr_controller(A, B);
[t, X] = rendezvous_sim();

plot_thrust(t,X,K);
animate_rendezvous(t,X);
monte_carlo_analysis();

validate(x0,n,A)
