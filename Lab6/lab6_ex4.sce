clear; clc; funcprot(0);

function X = dtft(x, n, w)
    X = x(:).' * exp(-%i * n(:) * w(:).');
endfunction

function ph = phase_of(X)
    ph = atan(imag(X), real(X));
    ph(abs(X) < 1e-9) = 0;
endfunction

function stem_plot(n, x, c)
    for k = 1:length(n)
        plot([n(k) n(k)], [0 x(k)], c + "-");
    end
    plot(n, x, c + "o");
    plot([min(n)-1, max(n)+1], [0 0], "k-");
    a = gca();
    lo = min([0, min(x)]); hi = max([0, max(x)]); d = 0.15*(hi - lo) + %eps;
    a.data_bounds = [min(n)-1, lo - d; max(n)+1, hi + d];
endfunction

function curve_plot(xx, y, c)
    plot(xx, y, c);
    xgrid();
    a = gca();
    lo = min(y); hi = max(y); d = 0.1*(hi - lo) + 0.05;
    a.data_bounds = [min(xx), lo - d; max(xx), hi + d];
endfunction

w = linspace(-%pi, %pi, 1001);

H = 1 ./ (1 + 0.1*exp(-%i*w) + 0.2*exp(-%i*2*w));

N = 40;
h = zeros(1, N);
for k = 1:N
    if k == 1 then h(k) = 1; end
    if k >= 2 then h(k) = h(k) - 0.1*h(k-1); end
    if k >= 3 then h(k) = h(k) - 0.2*h(k-2); end
end
n = 0:N-1;

z = poly(0, "z");
p = roots(z^2 + 0.1*z + 0.2);
r = abs(p(1)); th = abs(atan(imag(p(1)), real(p(1))));
h_cf = (r .^ n) .* sin((n+1)*th) / sin(th);
mprintf("Ex4: cuc p = %.4f +- j%.4f , |p| = %.4f (< 1 -> he on dinh)\n", real(p(1)), abs(imag(p(1))), r);
mprintf("     theta = %.4f rad (%.2f do)\n", th, th*180/%pi);
mprintf("     sai so h(n) de quy vs dang dong   = %e\n", max(abs(h - h_cf)));
mprintf("     sai so H(w) cong thuc vs DTFT(h)  = %e\n", max(abs(H - dtft(h, n, w))));
[Hmax, imax] = max(abs(H));
mprintf("     |H(0)| = %.4f , |H(pi)| = %.4f , |H|max = %.4f tai w = %.4f pi\n", ..
        abs(H(501)), abs(H(1001)), Hmax, abs(w(imax))/%pi);
mprintf("     h(0..5) = "); mprintf("%.4f  ", h(1:6)'); mprintf("\n");

scf(1); clf();
f = gcf(); f.figure_size = [900 850];
subplot(3,1,1);
stem_plot(0:20, h(1:21), "b");
title("Impulse response h(n)"); xlabel("n"); ylabel("h(n)");
subplot(3,1,2);
curve_plot(w/%pi, abs(H), "b-");
title("Amplitude spectrum |H(w)|"); xlabel("$\omega/\pi$"); ylabel("$|H(\omega)|$");
subplot(3,1,3);
curve_plot(w/%pi, phase_of(H), "r-");
title("Phase spectrum of H(w)"); xlabel("$\omega/\pi$"); ylabel("Phase (rad)");
