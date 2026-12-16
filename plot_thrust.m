function [] = plot_thrust(t,X,K)

[captured, idx, v_entry] = check_capture(X, 0.01, 1e-4);
t = t(1:idx);
X = X(1:idx,:);

% Thrust at every timestep
u_max = 3e-4; %km/s^2
U_raw = -X * K'; % unsaturated thrust
U = max(min(U_raw, u_max), -u_max); % apply saturation
thrust_mag = vecnorm(U, 2, 2);

% Total delta-V (area under thrust-magnitude curve)
delta_v = trapz(t, thrust_mag); % km/s

fprintf('=== THRUST / CONTROL EFFORT ===\n')
fprintf('Peak thrust magnitude: %.6e km/s^2\n', max(thrust_mag))
fprintf('Total delta-v: %.6e km/s\n', delta_v)
fprintf('Captured: %d\n', captured)
fprintf('Entry speed: %.4f m/s\n', v_entry*1000)

% Plotting
figure();
subplot(2,1,1)
plot(t/3600, U(:,1), t/3600, U(:,2), t/3600, U(:,3))
xlabel('Time (hr)'); ylabel('Thrust (km/s^2)')
title('Commanded thrust components')
legend('u_x', 'u_y', 'u_z')

subplot(2,1,2)
plot(t/3600, thrust_mag)
xlabel('Time (hr)'); ylabel('|Thrust| (km/s^2)')
title('Total thrust magnitude')

saveas(gcf, 'figures/thrust_profile.png');

end

