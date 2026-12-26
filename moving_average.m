function y = moving_average(x, L)
% MOVING_AVERAGE Smoothing filter built using conv() instead of movmean().
    x = x(:);
    L = max(1, round(L));
    h = ones(L, 1) / L;
    y = conv(x, h, 'same');
end
