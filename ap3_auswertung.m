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

%% 4. Bewoelkung als Zufallsprozess (500 simulierte Jahre)
n_jahre         = 500;
faktor_bewoelkt = 0.2;    % Leistungsanteil an einem trueben Tag (20 %)
seed            = 42;

[E_sim, p_monat, w_erwartet] = simuliere_bewoelkung(E_tage_opt_berg, n_jahre, faktor_bewoelkt, seed);

% Exakter analytischer Erwartungswert zum Vergleich mit dem Monte-Carlo-Mittelwert
E_erwartet = sum(E_tage_opt_berg .* w_erwartet);

% Kennzahlen der Verteilung (Basis-MATLAB, ohne Zusatz-Toolboxes)
E_mw   = mean(E_sim);
E_std  = std(E_sim);
E_med  = median(E_sim);
E_min  = min(E_sim);
E_max  = max(E_sim);
E_sort = sort(E_sim);
q05    = E_sort(max(1, round(0.05 * n_jahre)));
q95    = E_sort(min(n_jahre, round(0.95 * n_jahre)));

monat_namen = {'Jan','Feb','Mae','Apr','Mai','Jun','Jul','Aug','Sep','Okt','Nov','Dez'};
fprintf('\n=== AP3: Monatliche Bewoelkungswahrscheinlichkeit (Innsbruck-Uni) ===\n');
for m = 1:12
    fprintf('%s: %4.1f%%  ', monat_namen{m}, p_monat(m) * 100);
    if m == 6 || m == 12, fprintf('\n'); end
end

fprintf('\n=== AP3: Monte-Carlo-Simulation (%d Jahre, Wolkenfaktor %.0f%%) ===\n', ...
    n_jahre, faktor_bewoelkt * 100);
fprintf('Mittelwert (MC):          %7.1f kWh/(m^2*a)\n', E_mw);
fprintf('Erwartungswert (exakt):   %7.1f kWh/(m^2*a) (Abweichung: %+.2f%%)\n', ...
    E_erwartet, (E_mw - E_erwartet) / E_erwartet * 100);
fprintf('Standardabweichung:       %7.1f kWh/(m^2*a)\n', E_std);
fprintf('Median:                   %7.1f kWh/(m^2*a)\n', E_med);
fprintf('Min / Max:                %7.1f / %7.1f kWh/(m^2*a)\n', E_min, E_max);
fprintf('5%%- / 95%%-Quantil:        %7.1f / %7.1f kWh/(m^2*a)\n', q05, q95);
fprintf('Verlust ggue. klar+Berge: %+.1f%% (von %.1f auf %.1f kWh/(m^2*a))\n', ...
    (E_mw - E_opt_berg) / E_opt_berg * 100, E_opt_berg, E_mw);

% Histogramm der 500 simulierten Jahresertraege
figure('Name', 'AP3: Verteilung Jahresertrag mit Bewoelkung');
histogram(E_sim, 25, 'FaceColor', [0.25, 0.55, 0.80], 'EdgeColor', 'w');
hold on
xline(E_mw, 'r-', 'LineWidth', 1.8);
xline(E_erwartet, 'k--', 'LineWidth', 1.5);
xline(E_mw - E_std, 'r:', 'LineWidth', 1.3);
xline(E_mw + E_std, 'r:', 'LineWidth', 1.3);
hold off
grid on
xlabel('Jahresertrag in kWh/(m^2\cdot a)');
ylabel('Häufigkeit (Anzahl Jahre)');
title(sprintf('Verteilung des Jahresertrags (%d simulierte Jahre, Wolkenfaktor %.0f %%)', ...
    n_jahre, faktor_bewoelkt * 100));
legend('Simulierte Jahre', 'Mittelwert (MC)', 'Erwartungswert (exakt)', ...
    'Mittelwert \pm 1\sigma', 'Location', 'northwest');

% Numerik-Check: Konvergenz des Monte-Carlo-Mittelwerts
n_vec        = (1:n_jahre).';
lauf_mw      = cumsum(E_sim) ./ n_vec;
rel_err_mc   = abs(lauf_mw - E_erwartet) ./ E_erwartet * 100;
std_err_theo = E_std ./ (E_erwartet .* sqrt(n_vec)) * 100;

figure('Name', 'AP3: Monte-Carlo-Konvergenz');
subplot(2, 1, 1);
plot(n_vec, lauf_mw, 'b-', 'LineWidth', 1.4);
hold on
yline(E_erwartet, 'k--', 'LineWidth', 1.3);
hold off
grid on
ylabel('Laufender Mittelwert');
title('Konvergenz des Monte-Carlo-Mittelwerts über N simulierte Jahre');
legend('Laufender Mittelwert (MC)', 'Analytischer Erwartungswert', 'Location', 'best');

subplot(2, 1, 2);
loglog(n_vec, max(rel_err_mc, 1e-4), 'b-', n_vec, std_err_theo, 'r--', 'LineWidth', 1.3);
grid on
xlabel('Anzahl simulierter Jahre N');
ylabel('Relativer Fehler in %');
legend('|MC - Exakt| / Exakt', 'Theoretischer Standardfehler ~ 1/\surdN', 'Location', 'southwest');

% Sensitivitaetsanalyse fuer den Leistungsanteil an trueben Tagen
faktoren = [0.10, 0.20, 0.30, 0.40];
fprintf('\n--- Sensitivitaet: Erwartungswert je Bewoelkungsfaktor ---\n');
for i = 1:length(faktoren)
    [~, ~, w_f] = simuliere_bewoelkung([], 0, faktoren(i));
    E_f = sum(E_tage_opt_berg .* w_f);
    fprintf('Faktor %2.0f%%: %7.1f kWh/(m^2*a) (%+.1f%% ggue. klar+Berge)\n', ...
        faktoren(i) * 100, E_f, (E_f - E_opt_berg) / E_opt_berg * 100);
end

%% 5. Aendert sich die optimale Ausrichtung? Lohnt sich Nachfuehrung noch?
opt_bw = struct('breite', breite_ibk, 'dt', dt_std, ...
    'horizont', @horizontlinie, 'wetterfaktor', w_erwartet);

E_horiz_bw = jahresertrag(0,  180, opt_bw);
E_vert_bw  = jahresertrag(90, 180, opt_bw);

[x_bw, f_bw] = fminsearch(@(x) -jahresertrag(x(1), x(2), opt_bw), ...
    [neig_opt_berg, az_opt_berg], opt_fmin);
neig_opt_bw = x_bw(1);
az_opt_bw   = mod(x_bw(2), 360);
E_opt_bw    = -f_bw;

fprintf('\n=== AP3: Vergleich der optimalen festen Ausrichtung ===\n');
fprintf('%-26s | Neigung | Azimut | Ertrag (kWh/m^2a)\n', 'Szenario');
fprintf('%-26s | %6.2f° | %5.2f° | %17.1f\n', 'Ohne Bergschatten (klar)', neig_opt_frei, az_opt_frei, E_opt_frei);
fprintf('%-26s | %6.2f° | %5.2f° | %17.1f\n', 'Mit Bergschatten (klar)',  neig_opt_berg, az_opt_berg, E_opt_berg);
fprintf('%-26s | %6.2f° | %5.2f° | %17.1f\n', 'Berge + Bewoelkung (Erw.)', neig_opt_bw, az_opt_bw, E_opt_bw);

% Nachfuehrung (analog zu AP2) fuer alle drei Szenarien berechnen
t = (0:dt_std:24).';
[TAG, T] = meshgrid(tage, t);
[alpha_s, az_s] = sonnenstand(TAG(:).', T(:).', breite_ibk);
s = sonnenvektor(TAG(:).', T(:).', breite_ibk);
sichtbar = alpha_s > horizontlinie(az_s);

% 1-achsig N-S
n_1a = [s(1, :); zeros(1, size(s, 2)); max(0, s(3, :))];
null_idx = sum(n_1a.^2, 1) == 0;
n_1a(:, null_idx) = repmat([0; 0; 1], 1, sum(null_idx));
P_1a = leistung(n_1a, s);
E_tag_1a_frei = trapz(t, reshape(P_1a, length(t), 365), 1);
E_tag_1a_berg = trapz(t, reshape(P_1a .* sichtbar, length(t), 365), 1);
E_1a_ns_frei  = sum(E_tag_1a_frei);
E_1a_ns_berg  = sum(E_tag_1a_berg);
E_1a_ns_bw    = sum(E_tag_1a_berg .* w_erwartet);

% 1-achsig Azimut (feste Neigung je Szenario optimieren)
f_az_frei = @(neig) -sum(trapz(t, reshape(leistung(flaechennormale(repmat(neig, 1, size(s, 2)), az_s), s), length(t), 365), 1));
[neig_az_frei, f_az1] = fminsearch(f_az_frei, 60, opt_fmin);
E_1a_az_frei = -f_az1;

f_az_berg = @(neig) -sum(trapz(t, reshape(leistung(flaechennormale(repmat(neig, 1, size(s, 2)), az_s), s) .* sichtbar, length(t), 365), 1));
[neig_az_berg, f_az2] = fminsearch(f_az_berg, neig_az_frei, opt_fmin);
E_1a_az_berg = -f_az2;

f_az_bw = @(neig) -sum(trapz(t, reshape(leistung(flaechennormale(repmat(neig, 1, size(s, 2)), az_s), s) .* sichtbar, length(t), 365), 1) .* w_erwartet);
[neig_az_bw, f_az3] = fminsearch(f_az_bw, neig_az_berg, opt_fmin);
E_1a_az_bw = -f_az3;

% 2-achsig
P_2a = leistung(s, s);
E_tag_2a_frei = trapz(t, reshape(P_2a, length(t), 365), 1);
E_tag_2a_berg = trapz(t, reshape(P_2a .* sichtbar, length(t), 365), 1);
E_2a_frei     = sum(E_tag_2a_frei);
E_2a_berg     = sum(E_tag_2a_berg);
E_2a_bw       = sum(E_tag_2a_berg .* w_erwartet);

werte_vgl = [ ...
    E_horiz_frei, E_horiz_berg, E_horiz_bw; ...
    E_vert_frei,  E_vert_berg,  E_vert_bw;  ...
    E_opt_frei,   E_opt_berg,   E_opt_bw;   ...
    E_1a_ns_frei, E_1a_ns_berg, E_1a_ns_bw; ...
    E_1a_az_frei, E_1a_az_berg, E_1a_az_bw; ...
    E_2a_frei,    E_2a_berg,    E_2a_bw     ...
];
namen_vgl = {'Horizontal', 'Vertikal Sued', 'Optimal fest', '1-achsig (N-S)', '1-achsig (Azimut)', '2-achsig'};

fprintf('\n=== AP3: Nachfuehrung vs. Optimal fest in allen drei Szenarien ===\n');
fprintf('%-18s | Frei (Faktor)      | Berge (Faktor)     | Berge+Wolken (Faktor)\n', 'Variante');
for i = 1:length(namen_vgl)
    fprintf('%-18s | %6.1f (%5.3fx)    | %6.1f (%5.3fx)    | %6.1f (%5.3fx)\n', ...
        namen_vgl{i}, ...
        werte_vgl(i, 1), werte_vgl(i, 1) / E_opt_frei, ...
        werte_vgl(i, 2), werte_vgl(i, 2) / E_opt_berg, ...
        werte_vgl(i, 3), werte_vgl(i, 3) / E_opt_bw);
end
fprintf('(Optimale Neigung 1-achsig Azimut: %.1f° frei | %.1f° Berge | %.1f° Berge+Wolken)\n', ...
    neig_az_frei, neig_az_berg, neig_az_bw);

figure('Name', 'AP3: Nachfuehrung mit Bergschatten und Bewoelkung');
bar(werte_vgl);
grid on
set(gca, 'XTickLabel', {'Horizontal', 'Vertikal Süd', 'Optimal fest', '1-achsig N-S', '1-achsig Azimut', '2-achsig'});
ylabel('Jahresertrag in kWh/(m^2\cdot a)');
title('Jahresertrag in Innsbruck: Einfluss von Bergschatten und Bewölkung');
legend('Ohne Bergschatten (klar)', 'Mit Bergschatten (klar)', 'Mit Bergschatten + Bewölkung', ...
    'Location', 'northwest');
