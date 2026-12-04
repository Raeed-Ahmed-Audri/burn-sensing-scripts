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

if nargin < 5 || isempty(trim_s),     trim_s = 0.2e-9;   end
if nargin < 6 || isempty(make_plots), make_plots = true; end