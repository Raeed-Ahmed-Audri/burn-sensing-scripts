function [t, S1, S2] = Driver_func(t1_unsampled, S1_unsampled, t2_unsampled, S2_unsampled, lag_s1, lag_s2
%Essentially since we need to do some division, we do need to resampled
%The output of our difference function.
%The proper order should be lag finder to find the lag,
%Those inputs will go into the difference function, and every
%input of this function should come from the output of the difference
%function

%Comparing grids
diff_t1_unsampled = diff(t1_unsampled);
median_Ref_trace = median(diff_t1_unsampled);
nonuniformity_ref = abs((max(diff_t1_unsampled)-min(diff_t1_unsampled))/median_Ref_trace);

diff_t2_unsampled = diff(t2_unsampled);
median_tgt_trace = median(diff_t2_unsampled);
nonuniformity_tgt = abs((max(diff_t2_unsampled)-min(diff_t2_unsampled))/median_tgt_trace);

if nonuniformity_ref > 1e-3
    warning("The Reference Trace is not Uniform")
end
if nonuniformity_tgt > 1e-3
    warning("The Target Trace is not Uniform")
end

t_start = max(t1_unsampled(1), t2_unsampled(1));
t_end = min(t1_unsampled(end), t2_unsampled(end));

dt = min(median_Ref_trace, median_tgt_trace);
N = round((t_end - t_start) / dt) + 1;
t_common_rows = linspace(t_start, t_end, N);
t = t_common_rows';
dt_c = (t_end - t_start) / (N - 1); %Exact grid step that linspace used

%Resampling both traces onto t_common
S1 = pchip(t1_unsampled, S1_unsampled, t);
S2 = pchip(t2_unsampled, S2_unsampled, t);

assert(all(isfinite(S1)) && all(isfinite(S2)), "S1 or S2 contains NaN/Inf");

figure; plot(t*1e9, S1, t*1e9, S2)
legend('S1 = Sm - Sc', 'S2 = St - Sc'); xlabel('Time (ns)'); grid on

save('S1_S2.mat', 't', 'S1', 'S2', 'lag_s1', 'lag_s2', 'dt_c');