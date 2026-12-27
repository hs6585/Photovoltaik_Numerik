%% AP3: Bergschatten und Bewoelkung fuer Innsbruck

%% 1. Parameter festlegen
breite_ibk = 47.2692;
dt_std     = 1/120;           % 0.5 min aus der Schrittweitenstudie (AP2)
tage       = 1:365;
opt_fmin   = optimset('TolX', 1e-4, 'TolFun', 1e-4, 'Display', 'off');

% Optionen-Structs fuer die bestehende Schnittstelle jahresertrag.m (AP2)
opt_frei = struct('breite', breite_ibk, 'dt', dt_std);
opt_berg = struct('breite', breite_ibk, 'dt', dt_std, 'horizont', @horizontlinie);

%% 2. Horizontlinie und Sonnenbahnen darstellen (Plausibilitaetspruefung)
az_plot = 0:1:360;
h_plot  = horizontlinie(az_plot);
t_bahn  = 0:0.05:24;

figure('Name', 'AP3: Horizontlinie und Sonnenbahnen');
area(az_plot, h_plot, 'FaceColor', [0.75, 0.75, 0.75], 'EdgeColor', 'k', 'LineWidth', 1.4);
hold on
farben    = {'r', [0.9, 0.55, 0], 'b'};
bahn_tage = [172, 80, 355];
for k = 1:length(bahn_tage)
    [alpha_b, az_b] = sonnenstand(bahn_tage(k), t_bahn, breite_ibk);
    ueber_null = alpha_b >= 0;
    plot(az_b(ueber_null), alpha_b(ueber_null), 'Color', farben{k}, 'LineWidth', 1.6);
end
hold off
grid on
xlim([0, 360]);
ylim([0, 70]);
set(gca, 'XTick', 0:30:360);
xlabel('Azimut in Grad (0 = N, 90 = O, 180 = S, 270 = W)');
ylabel('Höhenwinkel in Grad');
title('Horizontlinie Innsbruck und Sonnenbahnen an den Stichtagen');
legend('Bergsilhouette (Horizont)', '21. Juni', '21. März / Sept.', '21. Dezember', ...
    'Location', 'northwest');

%% 3. Jahresertrag und optimale feste Ausrichtung: ohne vs. mit Bergschatten
E_horiz_frei = jahresertrag(0,  180, opt_frei);
E_horiz_berg = jahresertrag(0,  180, opt_berg);
E_vert_frei  = jahresertrag(90, 180, opt_frei);
E_vert_berg  = jahresertrag(90, 180, opt_berg);

% Optimale feste Ausrichtung ohne Bergschatten
[x_frei, f_frei] = fminsearch(@(x) -jahresertrag(x(1), x(2), opt_frei), [40, 180], opt_fmin);
neig_opt_frei = x_frei(1);
az_opt_frei   = mod(x_frei(2), 360);
E_opt_frei    = -f_frei;

% Optimale feste Ausrichtung mit Bergschatten
[x_berg, f_berg] = fminsearch(@(x) -jahresertrag(x(1), x(2), opt_berg), [40, 180], opt_fmin);
neig_opt_berg = x_berg(1);
az_opt_berg   = mod(x_berg(2), 360);
E_opt_berg    = -f_berg;

% Tagesertraege der optimalen Ausrichtung mit Bergschatten (Basis fuer AP3.3)
[~, E_tage_opt_berg] = jahresertrag(neig_opt_berg, az_opt_berg, opt_berg);

fprintf('\n=== AP3: Einfluss des Bergschattens (klarer Himmel) ===\n');
fprintf('%-16s | Ohne Berge | Mit Bergen | Verlust (%%) | Neig. | Azimut\n', 'Variante');
fprintf('%-16s | %10.1f | %10.1f | %10.2f%% | %5.1f | %6.1f\n', 'Horizontal', ...
    E_horiz_frei, E_horiz_berg, (E_horiz_berg - E_horiz_frei) / E_horiz_frei * 100, 0, 180);
fprintf('%-16s | %10.1f | %10.1f | %10.2f%% | %5.1f | %6.1f\n', 'Vertikal Sued', ...
    E_vert_frei, E_vert_berg, (E_vert_berg - E_vert_frei) / E_vert_frei * 100, 90, 180);
fprintf('%-16s | %10.1f | %10.1f | %10.2f%% | %5.1f | %6.1f\n', 'Optimal fest', ...
    E_opt_frei, E_opt_berg, (E_opt_berg - E_opt_frei) / E_opt_frei * 100, neig_opt_berg, az_opt_berg);
fprintf('Ohne Bergschatten lag das Optimum bei Neigung %.2f Grad, Azimut %.2f Grad.\n', ...
    neig_opt_frei, az_opt_frei);
fprintf('Gewinnfaktor opt. fest vs. horiz.: %.3fx (ohne Berge) | %.3fx (mit Bergen)\n', ...
    E_opt_frei / E_horiz_frei, E_opt_berg / E_horiz_berg);
