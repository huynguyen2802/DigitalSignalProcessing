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
E = exp(-%i*w);

X = 1 ./ (1 - 0.5*E);
H = 1 + E;
Y = H .* X;
Y_pf = -2 + 3 ./ (1 - 0.5*E);
mprintf("Ex5: sai so H.X vs dang tach phan thuc = %e\n", max(abs(Y - Y_pf)));

n = 0:15;
x = 0.5 .^ n;
hn = [1 1];
y_conv = convol(hn, x);  y_conv = y_conv(1:length(n));
y_ft = 3*(0.5 .^ n);    y_ft(1) = y_ft(1) - 2;
mprintf("     sai so y(n) (tich chap vs Fourier)  = %e\n", max(abs(y_conv - y_ft)));
mprintf("     y(0..5) = "); mprintf("%.4f  ", y_ft(1:6)'); mprintf("\n");
mprintf("     |Y(0)| = %.4f , |Y(pi)| = %.4f\n", abs(Y(501)), abs(Y(1001)));

scf(1); clf();
f = gcf(); f.figure_size = [900 850];
subplot(3,1,1); stem_plot(n, x, "b");
title("Input x(n) = 0.5^n u(n)"); xlabel("n"); ylabel("x(n)");
subplot(3,1,2); stem_plot(-2:5, [0 0 1 1 0 0 0 0], "b");
title("h(n) = d(n) + d(n-1)"); xlabel("n"); ylabel("h(n)");
subplot(3,1,3); stem_plot(n, y_ft, "r");
title("Output y(n) = 3(0.5)^n u(n) - 2d(n)"); xlabel("n"); ylabel("y(n)");

scf(2); clf();
f = gcf(); f.figure_size = [1100 900];
subplot(3,2,1); curve_plot(w/%pi, abs(X), "b-");
title("|X(w)|"); xlabel("$\omega/\pi$"); ylabel("$|X(\omega)|$");
subplot(3,2,2); curve_plot(w/%pi, phase_of(X), "r-");
title("Phase of X(w)"); xlabel("$\omega/\pi$"); ylabel("rad");
subplot(3,2,3); curve_plot(w/%pi, abs(H), "b-");
title("|H(w)|"); xlabel("$\omega/\pi$"); ylabel("$|H(\omega)|$");
subplot(3,2,4); curve_plot(w/%pi, phase_of(H), "r-");
title("Phase of H(w)"); xlabel("$\omega/\pi$"); ylabel("rad");
subplot(3,2,5); curve_plot(w/%pi, abs(Y), "b-");
title("|Y(w)|"); xlabel("$\omega/\pi$"); ylabel("$|Y(\omega)|$");
subplot(3,2,6); curve_plot(w/%pi, phase_of(Y), "r-");
title("Phase of Y(w)"); xlabel("$\omega/\pi$"); ylabel("rad");
