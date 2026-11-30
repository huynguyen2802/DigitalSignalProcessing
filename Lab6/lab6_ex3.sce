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

n1 = 0:10;
x1 = 0.1 .^ n1;
X1 = 1 ./ (1 - 0.1*exp(-%i*w));

X1_num = dtft(0.1 .^ (0:60), 0:60, w);
mprintf("Ex3 - x1: sai so giua cong thuc va DTFT so = %e\n", max(abs(X1 - X1_num)));
mprintf("         |X1(0)| = %.4f , |X1(pi)| = %.4f\n", abs(1/(1-0.1)), abs(1/(1+0.1)));

scf(1); clf();
f = gcf(); f.figure_size = [900 850];
subplot(3,1,1);
stem_plot(n1, x1, "b");
title("x1(n) = 0.1^n u(n)"); xlabel("n"); ylabel("$x_1(n)$");
subplot(3,1,2);
curve_plot(w/%pi, abs(X1), "b-");
title("Amplitude spectrum |X1(w)|"); xlabel("$\omega/\pi$"); ylabel("$|X_1(\omega)|$");
subplot(3,1,3);
curve_plot(w/%pi, phase_of(X1), "r-");
title("Phase spectrum of X1(w)"); xlabel("$\omega/\pi$"); ylabel("Phase (rad)");

n2 = 0:3;
x2 = [1 1 1 1];
X2 = dtft(x2, n2, w);

scf(2); clf();
f = gcf(); f.figure_size = [900 850];
subplot(3,1,1);
stem_plot(-2:5, [0 0 x2 0 0], "b");
title("x2(n) = d(n)+d(n-1)+d(n-2)+d(n-3)"); xlabel("n"); ylabel("$x_2(n)$");
subplot(3,1,2);
curve_plot(w/%pi, abs(X2), "b-");
title("Amplitude spectrum |X2(w)|"); xlabel("$\omega/\pi$"); ylabel("$|X_2(\omega)|$");
subplot(3,1,3);
curve_plot(w/%pi, phase_of(X2), "r-");
title("Phase spectrum of X2(w)"); xlabel("$\omega/\pi$"); ylabel("Phase (rad)");

mprintf("Ex3 - x2: |X2(0)| = %.4f ; |X2| = 0 tai w = +-pi/2, +-pi\n", abs(X2(501)));
