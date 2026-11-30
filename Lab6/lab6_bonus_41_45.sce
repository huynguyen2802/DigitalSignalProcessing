clear; clc; funcprot(0);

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

function c = dfs_coef(x0)
    N = length(x0); nn = 0:N-1;
    c = zeros(1, N);
    for k = 0:N-1
        c(k+1) = sum(x0 .* exp(-%i*2*%pi*k*nn/N)) / N;
    end
endfunction

A = 1; tau = 1;
t  = linspace(-tau, 2*tau, 1201);
xa = A*abs(sin(%pi*t/tau));
k  = -8:8;
ck = 2*A ./ (%pi*(1 - 4*k.^2));

kk = -20000:20000;
P_freq = sum((2*A ./ (%pi*(1 - 4*kk.^2))).^2);
mprintf("4.1: P (mien thoi gian) = A^2/2 = %.6f ; sum|ck|^2 = %.6f\n", A^2/2, P_freq);

scf(1); clf();
f = gcf(); f.figure_size = [900 850];
subplot(3,1,1); curve_plot(t/tau, xa, "b-");
title("4.1  Full-wave rectified sinusoid (A = 1)"); xlabel("$t/\tau$"); ylabel("$x_a(t)$");
subplot(3,1,2); stem_plot(k, ck, "b");
title("Fourier coefficients c_k  (line spectrum at F = k/tau)"); xlabel("k"); ylabel("$c_k$");
subplot(3,1,3); stem_plot(k, ck.^2, "r");
title("Power spectral density |c_k|^2"); xlabel("k"); ylabel("$|c_k|^2$");

A = 1; a = 1;
F = linspace(-2, 2, 1001);
Xa42 = A ./ (a + %i*2*%pi*F);
Xb42 = 2*a*A ./ (a^2 + (2*%pi*F).^2);

scf(2); clf();
f = gcf(); f.figure_size = [1100 750];
subplot(2,2,1); curve_plot(F, abs(Xa42), "b-");
title("4.2(a) |Xa(F)|, A = a = 1"); xlabel("F (Hz)"); ylabel("$|X_a(F)|$");
subplot(2,2,2); curve_plot(F, phase_of(Xa42), "r-");
title("4.2(a) Phase of Xa(F)"); xlabel("F (Hz)"); ylabel("rad");
subplot(2,2,3); curve_plot(F, abs(Xb42), "b-");
title("4.2(b) |Xa(F)|, A = a = 1"); xlabel("F (Hz)"); ylabel("$|X_a(F)|$");
subplot(2,2,4); curve_plot(F, phase_of(Xb42), "r-");
title("4.2(b) Phase of Xa(F)  (= 0)"); xlabel("F (Hz)"); ylabel("rad");

tau = 1; Tp = 4;
F  = linspace(-4, 4, 2001);
X43 = tau * sinc(%pi*F*tau).^2;

k  = -12:12;
ck_formula = (tau/Tp) * sinc(%pi*k*tau/Tp).^2;
tt = linspace(-Tp/2, Tp/2, 8001);
xt = max(1 - abs(tt)/tau, 0);
ck_num = zeros(1, length(k));
for i = 1:length(k)
    ck_num(i) = inttrap(tt, xt .* cos(2*%pi*k(i)*tt/Tp)) / Tp;
end
mprintf("4.3: sai so c_k (tich phan so) vs (1/Tp) Xa(k/Tp) = %e\n", max(abs(ck_num - ck_formula)));

scf(3); clf();
f = gcf(); f.figure_size = [900 850];
subplot(3,1,1); curve_plot(F, X43, "b-");
title("4.3(a) |Xa(F)| = tau sinc^2(F tau), tau = 1"); xlabel("F (Hz)"); ylabel("$|X_a(F)|$");
subplot(3,1,2); curve_plot(F, zeros(F), "r-");
title("4.3(a) Phase of Xa(F) (= 0, Xa real and >= 0)"); xlabel("F (Hz)"); ylabel("rad");
subplot(3,1,3);
plot(F, X43/Tp, "g-");
stem_plot(k/Tp, ck_formula, "b");
title("4.3(c) c_k (stems at F = k/Tp) and (1/Tp)Xa(F) (curve), Tp = 4"); xlabel("F (Hz)"); ylabel("$c_k$");

x0 = [3 2 1 0 1 2]; N = 6;
c44 = dfs_coef(x0);
n  = -12:12;
xn = x0(pmodulo(n, N) + 1);
kk = -6:6;
ck = c44(pmodulo(kk, N) + 1);
P_t = sum(x0.^2)/N;  P_f = sum(abs(c44).^2);
mprintf("4.4: c_k (k = 0..5) = "); mprintf("%.4f  ", real(c44)'); mprintf("\n");
mprintf("     P (thoi gian) = %.4f ; P (tan so) = %.4f  (= 19/6)\n", P_t, P_f);

scf(4); clf();
f = gcf(); f.figure_size = [900 850];
subplot(3,1,1); stem_plot(n, xn, "b");
title("4.4 Periodic signal x(n), N = 6"); xlabel("n"); ylabel("x(n)");
subplot(3,1,2); stem_plot(kk, abs(ck), "b");
title("4.4 Magnitude spectrum |c_k|"); xlabel("k"); ylabel("$|c_k|$");
subplot(3,1,3); stem_plot(kk, phase_of(ck), "r");
title("4.4 Phase spectrum of c_k (= 0)"); xlabel("k"); ylabel("rad");

N = 8; n0 = 0:N-1;
x0 = 2 + 2*cos(%pi*n0/4) + cos(%pi*n0/2) + 0.5*cos(3*%pi*n0/4);
c45 = dfs_coef(x0);
kk = -8:8;
Pk = abs(c45(pmodulo(kk, N) + 1)).^2;
mprintf("4.5: c_k (k = 0..7) = "); mprintf("%.4f  ", real(c45)'); mprintf("\n");
mprintf("     P (thoi gian) = %.4f ; P (tan so) = %.4f  (= 53/8)\n", sum(x0.^2)/N, sum(abs(c45).^2));

scf(5); clf();
f = gcf(); f.figure_size = [900 600];
subplot(2,1,1); stem_plot(-8:15, x0(pmodulo(-8:15, N) + 1), "b");
title("4.5 x(n), N = 8"); xlabel("n"); ylabel("x(n)");
subplot(2,1,2); stem_plot(kk, Pk, "r");
title("4.5 Power density spectrum |c_k|^2  (w_k = 2 pi k / 8)"); xlabel("k"); ylabel("$|c_k|^2$");
