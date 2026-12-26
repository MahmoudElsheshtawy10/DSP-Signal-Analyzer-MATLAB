function y = add_echo(x, Fs, delaySec, gain)
% ADD_ECHO Convolves x with h(n) = delta(n) + gain * delta(n - D).
    if nargin < 4
        gain = 0.5;
    end
    x = x(:);
    D = max(1, round(delaySec * Fs));
    h = zeros(D + 1, 1);
    h(1) = 1;
    h(D + 1) = gain;

    y_full = conv(x, h);
    y = y_full(1:length(x));
end
