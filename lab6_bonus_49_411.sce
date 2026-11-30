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

function show_signal_spectrum(fig, n, x, w, name)
    X = dtft(x, n, w);
    scf(fig); clf();
    f = gcf(); f.figure_size = [900 850];
    subplot(3,1,1); stem_plot(n, x, "b");
    title(name); xlabel("n"); ylabel("x(n)");
    subplot(3,1,2); curve_plot(w/%pi, abs(X), "b-");
    title("Magnitude spectrum |X(w)|"); xlabel("$\omega/\pi$"); ylabel("$|X(\omega)|$");
    subplot(3,1,3); curve_plot(w/%pi, phase_of(X), "r-");
    title("Phase spectrum of X(w)"); xlabel("$\omega/\pi$"); ylabel("rad");
endfunction

w = linspace(-%pi, %pi, 1001);

show_signal_spectrum(1, -2:8, [0 0 1 1 1 1 1 1 0 0 0], w, ..
                     "4.9(a) x(n) = u(n) - u(n-6)");

nf = -4:4;
show_signal_spectrum(2, -6:6, [0 0 (2 - 0.5*nf) 0 0], w, ..
                     "4.9(f) x(n) = 2 - n/2, |n| <= 4");
Xf = dtft(2 - 0.5*nf, nf, w);
Xf_cf = 2 + 4*(cos(w) + cos(2*w) + cos(3*w) + cos(4*w)) + ..
        %i*(sin(w) + 2*sin(2*w) + 3*sin(3*w) + 4*sin(4*w));
mprintf("4.9(f): sai so cong thuc = %e\n", max(abs(Xf - Xf_cf)));

ng = -2:2;
show_signal_spectrum(3, -4:4, [0 0 -2 -1 0 1 2 0 0], w, ..
                     "4.9(g) x(n) = {-2, -1, 0, 1, 2}");
Xg = dtft([-2 -1 0 1 2], ng, w);
mprintf("4.9(g): sai so cong thuc = %e\n", max(abs(Xg - (-2*%i*(sin(w) + 2*sin(2*w))))));

n = -20:20;
d0 = double(n == 0);
w0 = %pi/4;
xa = d0 - (w0/%pi)*sinc(w0*n);
xb = 0.5*d0 + 0.25*double(abs(n) == 2);
w0c = %pi/2; dw = %pi/4;
xc = (dw/%pi)*cos(w0c*n).*sinc(dw*n/2);
xd = 2*d0 + (1/8)*sinc(%pi*n/8) + (3/8)*sinc(3*%pi*n/8) ..
          - (6/8)*sinc(6*%pi*n/8) - (7/8)*sinc(7*%pi*n/8);
mprintf("4.10(d): x(0) = %.4f (= 7/8)\n", xd(n == 0));

scf(4); clf();
f = gcf(); f.figure_size = [1100 800];
subplot(2,2,1); stem_plot(n, xa, "b");
title("4.10(a) x(n), w0 = pi/4"); xlabel("n"); ylabel("x(n)");
subplot(2,2,2); stem_plot(n, xb, "b");
title("4.10(b) x(n), X(w) = cos^2(w)"); xlabel("n"); ylabel("x(n)");
subplot(2,2,3); stem_plot(n, xc, "b");
title("4.10(c) x(n), w0 = pi/2, dw = pi/4"); xlabel("n"); ylabel("x(n)");
subplot(2,2,4); stem_plot(n, xd, "b");
title("4.10(d) x(n) of Fig. P4.10"); xlabel("n"); ylabel("x(n)");

nL = -400:400;
dL = double(nL == 0);
xdL = 2*dL + (1/8)*sinc(%pi*nL/8) + (3/8)*sinc(3*%pi*nL/8) ..
           - (6/8)*sinc(6*%pi*nL/8) - (7/8)*sinc(7*%pi*nL/8);
XdL = real(dtft(xdL, nL, w));
aw = abs(w);
Xid = 2*double(aw < %pi/8) + double(aw >= %pi/8 & aw < 3*%pi/8) ..
    + double(aw >= 6*%pi/8 & aw < 7*%pi/8) + 2*double(aw >= 7*%pi/8);
scf(5); clf();
f = gcf(); f.figure_size = [900 450];
plot(w/%pi, Xid, "r-");
curve_plot(w/%pi, XdL, "b-");
legend(["Ideal X(w) of Fig. P4.10 (red)", "DTFT of x(n), |n| <= 400 (blue)"]);
title("4.10(d) verification"); xlabel("$\omega/\pi$"); ylabel("$X(\omega)$");

m  = -5:5;
xs = [0 0 1 0 -1 2 3 0 0 0 0];
xr = xs($:-1:1);
xe = (xs + xr)/2;
xo = (xs - xr)/2;
ny = -5:3;
y  = xe(ny + 2 + 6) - %i*xo(ny + 6);

X  = dtft(xs, m, w);
Yd = imag(X) + real(X).*exp(%i*2*w);
mprintf("4.11: sai so DTFT{y} vs XI + XR e^(j2w) = %e\n", max(abs(dtft(y, ny, w) - Yd)));
mprintf("      n   Re{y(n)}  Im{y(n)}\n");
mprintf("     %2d   %6.2f   %6.2f\n", [ny' real(y)' imag(y)']);

scf(6); clf();
f = gcf(); f.figure_size = [900 850];
subplot(3,1,1); stem_plot(m, xs, "b");
title("4.11 x(n)"); xlabel("n"); ylabel("x(n)");
subplot(3,1,2); stem_plot(ny, real(y), "b");
title("4.11 Re{y(n)} = x_e(n+2)"); xlabel("n"); ylabel("Re y(n)");
subplot(3,1,3); stem_plot(ny, imag(y), "r");
title("4.11 Im{y(n)} = -x_o(n)"); xlabel("n"); ylabel("Im y(n)");
