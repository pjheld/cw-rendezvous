function [captured, idx, v_entry] = check_capture(X, r_cap, v_cap)

rel_dist = vecnorm(X(:,1:3), 2, 2);
idx = find(rel_dist <= r_cap, 1, 'first');

if isempty(idx)
    captured = false; idx = size(X,1); v_entry = NaN;
    return
end

w = (rel_dist(idx-1)-r_cap) / (rel_dist(idx-1)-rel_dist(idx));
v_entry = norm(X(idx-1,4:6)+w*(X(idx,4:6) - X(idx-1,4:6)));
captured = v_entry <= v_cap;

end