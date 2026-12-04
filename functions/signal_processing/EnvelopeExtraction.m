%% Theory
% The envelope of a signal is a smooth curve outlining its extremes.
% In DSP we can estimate the envelope by employing the Hilbert Transform.
%
% Hilbert transform:
%   H{x}(t) = (1/pi) * p.v. integral of x(tau) / (t - tau) dtau
%   In the frequency domain it shifts every positive frequency by -90 deg
%   and every negative frequency by +90 deg:
%       H{x} <-> -j*sgn(f) * X(f)
%   So a cosine becomes a sine of the same frequency and amplitude.
%
% Analytic signal:
%   x_a(t) = x(t) + j*H{x}(t)
%   Equivalent to keeping only the positive frequencies of x (doubled)
%   and removing the negative ones:
%       X_a(f) = 2*X(f) for f > 0,  X(0) for f = 0,  0 for f < 0
%   For a pulse x(t) = A(t)*cos(2*pi*f0*t + phi(t)), the analytic signal is
%       x_a(t) = A(t) * exp(j*(2*pi*f0*t + phi(t)))
%   so the oscillation is moved into the phase and the amplitude is isolated.
%
% Envelope:
%   A(t) = |x_a(t)| = sqrt( x(t)^2 + H{x}(t)^2 )
%   The instantaneous phase is angle(x_a(t)).
%
% Why it is used here:
%   The difference traces (S1 = Sm - Sc, S2 = St - Sc) oscillate at the
%   UWB carrier frequencies, which makes individual echoes hard to read.
%   The envelope turns each reflection into a single smooth peak, so the
%   arrival time of the reflection from each tissue boundary can be read
%   off directly. The time between peaks gives layer thickness:
%       d = v * dt / 2,   v = c / sqrt(eps_r)
%
% Conditions and limitations:
%   1. Band-limited input: A(t) = |x_a(t)| is only a true envelope when the
%      amplitude varies slowly compared with the carrier (Bedrosian's
%      theorem). Band-pass the signal (about 4 to 9 GHz) first, or
%      low-frequency drift and out-of-band ringing distort the envelope.
%   2. Edge effects: the Hilbert transform is computed with the FFT, which
%      treats the record as periodic. Abrupt start/end values cause
%      ripple near the edges, so taper or ignore the first and last samples.
%   3. Overlapping echoes: reflections closer together in time than the
%      pulse width merge into one envelope peak and cannot be separated.
%   4. Timing only: the envelope discards phase, so it locates reflections
%      in time but cannot give permittivity. That still comes from the
%      complex ratio Gamma_t(f) (Eq. 18).
%
% MATLAB note:
%   hilbert(x) returns the ANALYTIC SIGNAL x_a, not H{x}.
%   Envelope = abs(hilbert(x));   H{x} = imag(hilbert(x)).

%% Difference function
signal1 = readtable(".txt");
signal1_time = signal1{:,1};
signal1_amp  = i1{:,2};

signal2 = readtable(".txt");
signal2_time = signal2{:,1};
signal2_amp  = signal2{:,2};

% Plot both on their own time grids to pick the lag window by eye
figure
plot(i1_time, i1_amp, exc_time, exc_amp)
legend('i1', 'Excitation signal')
xlabel('Time (ns)'); ylabel('Amplitude'); grid on

%% Run the difference function
clc; close all

% CST exports (same folder)
Sc_file = "MetalPlate_Apperature.txt";   % reference, always Sc
sc = readtable("MetalPlate_Apperature.txt");
Sm_file = "MetalPlate.txt";
St_file = "FullStack.txt";

% Lag window in SECONDS
win_start = 1.17e-9;
win_end   = 2.04e-9;

% S1 = Sm - Sc
[t1, S1, lag1, res1] = diff_func(Sc_file, Sm_file, win_start, win_end);

% S2 = St - Sc
[t2, S2, lag2, res2] = diff_func(Sc_file, St_file, win_start, win_end);

%% Hilbert Function Test
dt = t2(2) - t2(1);          % uniform grid from diff_func
fs = 1/dt;                   % about 0.9 to 1.2 THz, depending on the pair

[z, p, k]  = butter(4, [0.67e9 7.5e9]/(fs/2), 'bandpass'); % Returns Filter Coefficients
[sos, g]   = zp2sos(z, p, k); 
S2_filt    = filtfilt(sos, g, S2);   % zero phase, so no added time shift

% Evaluate specifically from 0 to 20 GHz (convert to GHz for clean plotting)
f_eval = linspace(0, 20e9, 4000);
[h, f] = freqz(sos, f_eval, fs);

h = g * h;                                % include the SOS gain
mag_single_db   = mag2db(abs(h));% Single-pass filter response
mag_filtfilt_db = mag2db(abs(h).^2);% Effective filtfilt response


figure('Name', 'Filter response'); clf
p1 = plot(f/1e9, mag_single_db,   'b-',  'LineWidth', 1.5); hold on
p2 = plot(f/1e9, mag_filtfilt_db, 'r--', 'LineWidth', 1.5);
yline(-3, 'k:', '-3 dB (single pass)');
yline(-6, 'm:', '-6 dB (filtfilt)');
xline([0.67 7.5], 'g--');
hold off
grid on
xlim([0 20]); ylim([-40 3])
xlabel('Frequency (GHz)'); ylabel('Magnitude (dB)')
legend([p1 p2], {'Single pass', 'Zero phase (filtfilt)'}, 'Location', 'southeast')
title('0.67-7.5 GHz Butterworth Bandpass Response')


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

[h,w] = freqz(b,a,'ctf');


% plot(t2*1e9, S2, t2*1e9, S2_env)
% legend('S2', 'Envelope'); xlabel('Time (ns)'); grid on