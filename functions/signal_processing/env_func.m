function [t_out, env, y_filt] = env_func(t, y, f_lo, f_hi, trim_s, make_plots)
%ENV_FUNC  Band-pass a trace and extract its Hilbert envelope.
%
%   [t_out, env, y_filt] = env_func(t, y, f_lo, f_hi)
%   [...] = env_func(t, y, f_lo, f_hi, trim_s, make_plots)
%
%   t, y       : uniform time vector (s) and trace (e.g. outputs of diff_func)
%   f_lo, f_hi : band-pass edges in Hz (e.g. 0.67e9, 7.5e9)
%   trim_s     : time trimmed from each end, s   (default 0.2e-9)
%   make_plots : true/false                       (default true)
%
%   env        : Hilbert envelope of the band-passed trace
%   y_filt     : band-passed trace (zero phase, filtfilt)

if nargin < 6 || isempty(make_plots), make_plots = true; end
if nargin < 5 || isempty(trim_s), trim_s = 0.2e-9; end

t = t(:); y = y(:);

dt = t(2) - t(1); % uniform grid from diff_func
fs = 1/dt;  % about 0.9 to 1.2 THz, depending on the pair

[z, p, k] = butter(4, [f_lo f_hi]/(fs/2), 'bandpass');
[sos, g]   = zp2sos(z, p, k);
S2_filt    = filtfilt(sos, g, y);   % zero phase, so no added time shift

% Evaluate specifically from 0 to 20 GHz (convert to GHz for clean plotting)
f_eval = linspace(0, 20e9, 4000);
[h, f] = freqz(sos, f_eval, fs);

h = g * h;                                % include the SOS gain
mag_single_db   = mag2db(abs(h));% Single-pass filter response
mag_filtfilt_db = mag2db(abs(h).^2);% Effective filtfilt response




%A causal filter only uses current and past samples, so its output lags. Each frequency gets delayed by some amount, called the group delay.
%For a Butterworth band-pass, that delay isn't the same at every frequency. It's largest near the band edges (4 and 9 GHz) and smaller in the middle.

%Why filtfilt
%1. Forward pass: filter the signal normally. The output is cleaned up but delayed by some amount, call it tau.
%2. Flip the result in time, so the end becomes the start.
%3. Filter it again. In the flipped signal, the filter delays things by tau again. But since time is reversed, "later" 
    %in the flipped signal means earlier in the real signal.
%4. Flip it back. The second pass pulled everything earlier by tau, cancelling the first pass's tau of delay. Net shift: zero.

%Walking 3 steps forward, turning around, and walking 3 steps forward again puts you back where you started. 
%The filtering got done twice, but the position change cancels.


S2_env = abs(hilbert(S2_filt));

t_initial = t(1);
t_end = t(end);

idx = (t >= trim_s + t_initial) & (t<= t_end - trim_s);

[pks, locs] = findpeaks(S2_env(idx), t(idx));

t_out = t(idx);
env = S2_env(idx);
y_filt = S2_filt(idx);

if make_plots
    figure('Name', 'Filter response'); clf
    p1 = plot(f/1e9, mag_single_db,   'b-',  'LineWidth', 1.5); hold on
    p2 = plot(f/1e9, mag_filtfilt_db, 'r--', 'LineWidth', 1.5);
    yline(-3, 'k:', '-3 dB (single pass)');
    yline(-6, 'm:', '-6 dB (filtfilt)');
    xline([f_lo f_hi]/1e9, 'g--');
    hold off
    grid on
    xlim([0 20]); ylim([-40 3])
    xlabel('Frequency (GHz)'); ylabel('Magnitude (dB)')
    legend([p1 p2], {'Single pass', 'Zero phase (filtfilt)'}, 'Location', 'southeast')
    title(sprintf('%.2f-%.2f GHz Butterworth Bandpass Response', f_lo/1e9, f_hi/1e9))
end

if make_plots
    figure('Name', 'env_func'); clf
    q1 = plot(t_out*1e9, y_filt, 'b-'); hold on
    q2 = plot(t_out*1e9, env,  'r-', 'LineWidth', 1.2);
    plot(t_out*1e9, -env, 'r-', 'LineWidth', 1.2);
    hold off; grid on
    xlabel('Time (ns)'); ylabel('Amplitude (W^{1/2})')
    legend([q1 q2], {'Filtered trace', 'Envelope'}, 'Location', 'northeast')
    title(sprintf('Hilbert envelope (%.2f-%.2f GHz band-pass)', f_lo/1e9, f_hi/1e9))
end
end