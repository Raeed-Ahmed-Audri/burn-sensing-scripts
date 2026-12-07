function x = Lag_finder_func(signal1_txt, signal2_txt)
% Pass in signal1 and signal2 as the text files
%Have to manually find the points where the function shape stays the same.
signal1 = readtable(signal1_txt);
signal1_time = signal1{:,1};
signal1_amp  = signal1{:,2};

signal2 = readtable(signal2_txt);
signal2_time = signal2{:,1};
signal2_amp  = signal2{:,2};

% Plot both on their own time grids to pick the lag window by eye
figure
x = plot(signal1_time, signal1_amp, signal2_time, signal2_amp);
legend('Signal 1', 'Signal 2')
xlabel('Time (ns)'); ylabel('Amplitude'); grid on