ref_in = "MetalPlate_Apperature.txt";
tgt_in = "MetalPlate.txt";
win_start = 1.12e-9;
win_end = 1.75e-9;

[t_out, y_diff, lag_s, residual_s, out] = diff_func(ref_in, tgt_in, win_start, win_end);

[i1_time, i1_amp] = get_trace("i1.txt");

%% Put i1 onto the same time grid as S1
i1_amp_resampled = interp1(i1_time,i1_amp,t_out,"pchip");
%% Take the Hilbert envelope of both i1 and S1
t = t_out;
y_i1 = i1_amp_resampled;
y_S1 = y_diff;
f_lo = 0.67e9;
f_hi = 7.5e9;
trim_s = 0.2e-9;
make_plots = false;

[t_hilbert_i1, env_i1, i1_amp_hilbert] = env_func(t, y_i1, f_lo, f_hi, trim_s, make_plots);
[t_hilbert_S1, env_S1, S1_hilbert] = env_func(t, y_S1, f_lo, f_hi, trim_s, make_plots);

[max_i1, t_maxi1] = max(abs(env_i1));
[maxS1, t_maxS1] = max(abs(env_S1));

T_ap = t(t_maxS1) - t(t_maxi1)


%% ---------------- Local functions ----------------
function [t, y] = get_trace(in)
% File name -> read CST export (ns -> s). Matrix -> already [t_s, y].
if ischar(in) || isstring(in)
    T = readtable(in);
    t = T{:,1}*10^-9;   y = T{:,2};   % ns -> s
else
    t = in(:,1);  y = in(:,2);
end
t = t(:);  y = y(:);
end