%% AP2: Tages- und Jahressummen, Optimierung und Nachfuehrung fuer Innsbruck

%% 1. Parameter festlegen
% Geografische Breite von Innsbruck in Grad festlegen
breite_ibk = 47.2692;
% Tagnummern der vier Stichtage (21.03., 21.06., 21.09., 21.12.) festlegen
stichtage = [80, 172, 264, 355];
% Klarnamen der vier Stichtage fuer die Tabellenausgabe definieren
stichtag_namen = {'21. Maerz', '21. Juni', '21. September', '21. Dezember'};
% Zeitschrittweite von 0.5 min aus der Schrittweitenstudie setzen
dt_std = 1/120;

%% 2. Tagesenergie horizontal und vertikal-Sued an den 4 Stichtagen
% Tagesenergien horizontal mit adaptivem integral berechnen
E_horiz_int   = tagesertrag(stichtage, 0,  180, 'integral', dt_std, breite_ibk);
% Tagesenergien horizontal mit der Trapezregel berechnen
E_horiz_trapz = tagesertrag(stichtage, 0,  180, 'trapz',    dt_std, breite_ibk);
% Tagesenergien vertikal nach Sueden mit adaptivem integral berechnen
E_vert_int    = tagesertrag(stichtage, 90, 180, 'integral', dt_std, breite_ibk);
% Tagesenergien vertikal nach Sueden mit der Trapezregel berechnen
E_vert_trapz  = tagesertrag(stichtage, 90, 180, 'trapz',    dt_std, breite_ibk);

% Ueberschrift fuer die Stichtagstabelle ausgeben
fprintf('\n=== AP2: Tagesenergien an den vier Stichtagen (kWh/m^2) ===\n');
% Spaltenkoepfe der Stichtagstabelle ausgeben
fprintf('%-13s | Horiz. (integral) | Horiz. (trapz) | Vert. S (integral) | Vert. S (trapz)\n', 'Stichtag');
% Alle vier Stichtage zeilenweise ausgeben
for i = 1:4
    % Namen und berechnete Tagesenergien des jeweiligen Stichtags drucken
    fprintf('%-13s | %17.4f | %14.4f | %18.4f | %15.4f\n', ...
        stichtag_namen{i}, E_horiz_int(i), E_horiz_trapz(i), E_vert_int(i), E_vert_trapz(i));
end

%% 3. Schrittweitenstudie (Zeitaufloesung fuer < 0.1 % Fehler)
% Verschiedene Zeitschrittweiten von 60 min bis 0.5 min festlegen
dt_min = [60, 30, 15, 10, 5, 2, 1, 0.5];
% Fehlervektor fuer die horizontale Flaeche vorbelegen
err_horiz = zeros(size(dt_min));
% Fehlervektor fuer die vertikale Suedflaeche vorbelegen
err_vert  = zeros(size(dt_min));

% Alle Zeitschrittweiten der Reihe nach untersuchen
for j = 1:length(dt_min)
    % Aktuelle Schrittweite von Minuten in Stunden umrechnen
    dt_h = dt_min(j) / 60;
    % Stichtage horizontal mit aktueller Schrittweite per Trapezregel berechnen
    Eh = tagesertrag(stichtage, 0,  180, 'trapz', dt_h, breite_ibk);
    % Stichtage vertikal-Sued mit aktueller Schrittweite per Trapezregel berechnen
    Ev = tagesertrag(stichtage, 90, 180, 'trapz', dt_h, breite_ibk);
    % Maximalen relativen Fehler horizontal gegen integral in Prozent berechnen
    err_horiz(j) = max(abs(Eh - E_horiz_int) ./ E_horiz_int) * 100;
    % Maximalen relativen Fehler vertikal-Sued gegen integral in Prozent berechnen
    err_vert(j)  = max(abs(Ev - E_vert_int)  ./ E_vert_int)  * 100;
end

% Ueberschrift fuer die Schrittweitenstudie ausgeben
fprintf('\n=== AP2: Schrittweitenstudie (max. rel. Fehler vs. integral) ===\n');
% Spaltenkoepfe der Schrittweitenstudie ausgeben
fprintf('dt (min) | Max. Fehler Horiz. (%%) | Max. Fehler Vert. S (%%)\n');
% Fehlerwerte fuer jede Schrittweite zeilenweise drucken
for j = 1:length(dt_min)
    % Schrittweite und beide Maximalfehler formatiert ausgeben
    fprintf('%8.1f | %22.4f | %23.4f\n', dt_min(j), err_horiz(j), err_vert(j));
end

% Neues Grafikfenster fuer das Konvergenzdiagramm oeffnen
figure('Name', 'AP2: Schrittweitenstudie');
% Relative Fehler beider Flaechen doppelt-logarithmisch ueber dt plotten
loglog(dt_min, err_horiz, 'bo-', dt_min, err_vert, 'rs-', 'LineWidth', 1.5);
% Aktuelle Zeichnung fuer eine weitere Linie festhalten
hold on
% 0.1-%-Toleranzgrenze als gruene gestrichelte Linie einzeichnen
yline(0.1, 'g--', 'LineWidth', 1.5);
% Festhalten des Plots wieder beenden
hold off
% x-Achse umkehren, damit feinere Aufloesungen rechts stehen
set(gca, 'XDir', 'reverse');
% Gitternetz zur besseren Ablesbarkeit einschalten
grid on
% x-Achse mit Einheit beschriften
xlabel('Zeitschrittweite \Delta t in min');
% y-Achse mit Einheit beschriften
ylabel('Maximaler relativer Fehler in %');
% Aussagekraeftigen Titel fuer das Diagramm setzen
title('Schrittweitenstudie der Trapezregel (Stichtage)');
% Legende zur Unterscheidung der Kurven einfuegen
legend('Horizontal (stetig)', 'Vertikal-Süd (Sprung bei Auf-/Untergang im Winter)', ...
    '0,1 %-Grenze', 'Location', 'southwest');

%% 4. Jahresertrag und optimale Ausrichtung mit fminsearch
% Toleranzen fuer fminsearch festlegen und Ausgaben unterdruecken
opt_fmin = optimset('TolX', 1e-4, 'TolFun', 1e-4, 'Display', 'off');
% Startwerte [Neigung, Azimut] fuer jeden der vier Stichtage definieren
start_tage = [45 180; 5 180; 45 180; 70 180];

% Vektor fuer optimale Neigungen an den Stichtagen vorbelegen
neig_opt = zeros(1, 4);
% Vektor fuer optimale Azimute an den Stichtagen vorbelegen
az_opt   = zeros(1, 4);
% Vektor fuer maximale Tagesenergien an den Stichtagen vorbelegen
E_opt    = zeros(1, 4);

% Optimale Ausrichtung fuer jeden der vier Stichtage mit fminsearch suchen
for i = 1:4
    % Tagnummer des aktuellen Stichtags speichern
    d = stichtage(i);
    % Negativen Tagesertrag minimieren, um das Ertragsmaximum zu finden
    [x, fval] = fminsearch(@(x) -tagesertrag(d, x(1), x(2), 'trapz', dt_std, breite_ibk), ...
        start_tage(i, :), opt_fmin);
    % Gefundene optimale Neigung uebernehmen
    neig_opt(i) = x(1);
    % Gefundenen Azimut in den Bereich 0 bis 360 Grad bringen
    az_opt(i)   = mod(x(2), 360);
    % Vorzeichen umkehren fuer den maximalen Tagesertrag
    E_opt(i)    = -fval;
end

% Optionen-Struct fuer die Jahresertragsberechnung anlegen
opt_jahr = struct('breite', breite_ibk, 'dt', dt_std);
% Jahresertrag fuer eine horizontale Flaeche berechnen
E_horiz_jahr = jahresertrag(0,  180, opt_jahr);
% Jahresertrag fuer eine vertikale Suedflaeche berechnen
E_vert_jahr  = jahresertrag(90, 180, opt_jahr);
% Optimale feste Neigung und Ausrichtung fuer das gesamte Jahr suchen
[x_jahr, f_jahr] = fminsearch(@(x) -jahresertrag(x(1), x(2), opt_jahr), [40, 180], opt_fmin);
% Optimale Jahresneigung aus dem Ergebnisvektor auslesen
neig_opt_jahr = x_jahr(1);
% Optimalen Jahresazimut auf 0 bis 360 Grad normieren
az_opt_jahr   = mod(x_jahr(2), 360);
% Maximalen festen Jahresertrag mit umgekehrtem Vorzeichen speichern
E_opt_jahr    = -f_jahr;

% Tabellenueberschrift fuer die Optimierungsergebnisse ausgeben
fprintf('\n=== AP2: Optimale feste Ausrichtung (fminsearch) ===\n');
% Spaltenkoepfe der Optimierungstabelle ausgeben
fprintf('%-13s | E_horiz  | Neig_opt | Azim_opt | E_opt    | Gewinn vs. Horiz.\n', 'Zeitraum');
% Ergebnisse fuer alle vier Stichtage drucken
for i = 1:4
    % Horizontalwert, optimale Winkel, Optimalertrag und Gewinnfaktor ausgeben
    fprintf('%-13s | %8.2f | %7.2f  | %7.2f  | %8.2f | %6.3fx\n', ...
        stichtag_namen{i}, E_horiz_trapz(i), neig_opt(i), az_opt(i), E_opt(i), E_opt(i) / E_horiz_trapz(i));
end
% Zusammenfassende Zeile fuer das gesamte Jahr drucken
fprintf('%-13s | %8.1f | %7.2f  | %7.2f  | %8.1f | %6.3fx\n', ...
    'Gesamtes Jahr', E_horiz_jahr, neig_opt_jahr, az_opt_jahr, E_opt_jahr, E_opt_jahr / E_horiz_jahr);

%% 5. Ein- und zweiachsige Nachfuehrung
% Zeitgitter eines Tages als Spaltenvektor anlegen
t = (0:dt_std:24).';
% 2D-Gitter ueber alle 365 Tage und alle Uhrzeiten aufspannen
[TAG, T] = meshgrid(1:365, t);
% Sonnenazimut fuer jeden Zeitpunkt des Jahres berechnen
[~, az_sonne] = sonnenstand(TAG(:).', T(:).', breite_ibk);
% Sonnenvektoren fuer jeden Zeitpunkt des Jahres berechnen
s = sonnenvektor(TAG(:).', T(:).', breite_ibk);

% 1-achsig N-S: Sonnenvektor in die Ost-Oben-Ebene projizieren
n_1a = [s(1, :); zeros(1, size(s, 2)); max(0, s(3, :))];
% Nullvektoren (nachts) auf [0;0;1] setzen, um Division durch null zu vermeiden
n_1a(:, sum(n_1a.^2, 1) == 0) = repmat([0; 0; 1], 1, sum(sum(n_1a.^2, 1) == 0));
% Momentanleistung der horizontalen N-S-Nachfuehrung in Matrixform bringen
P_1a = reshape(leistung(n_1a, s), length(t), 365);
% Tagesenergien integrieren und zum Jahresertrag summieren
E_1a_ns = sum(trapz(t, P_1a, 1));

% Zielfunktion fuer azimutale Nachfuehrung mit fester Modulneigung definieren
f_az = @(neig) -sum(trapz(t, reshape(leistung(flaechennormale(repmat(neig, 1, size(s, 2)), az_sonne), s), length(t), 365), 1));
% Optimale feste Neigung fuer die vertikale Drehachse mit fminsearch bestimmen
[neig_1a_az, f_1a_az] = fminsearch(f_az, 60, opt_fmin);
% Maximalen Jahresertrag der azimutalen Nachfuehrung speichern
E_1a_az = -f_1a_az;

% 2-achsig: Modulnormale zeigt direkt zur Sonne (n = s) und Leistung berechnen
P_2a = reshape(leistung(s, s), length(t), 365);
% Tagesenergien der 2-achsigen Nachfuehrung zum Jahresertrag summieren
E_2a = sum(trapz(t, P_2a, 1));

% Jahresertraege aller sechs Varianten in einem Vektor zusammenfassen
werte = [E_horiz_jahr, E_vert_jahr, E_opt_jahr, E_1a_ns, E_1a_az, E_2a];
% Passende Bezeichnungen fuer die Konsolenausgabe anlegen
namen = {'Horizontal', 'Vertikal Sued', 'Optimal fest', '1-achsig (N-S)', '1-achsig (Azimut)', '2-achsig'};

% Tabellenueberschrift fuer den Nachfuehrungsvergleich ausgeben
fprintf('\n=== AP2: Nachfuehrung vs. feste Ausrichtung ===\n');
% Spaltenkoepfe fuer Ertrag sowie Faktoren gegenueber horizontal und optimal fest drucken
fprintf('%-18s | Ertrag (kWh/m^2a) | Faktor vs. Horiz. | Faktor vs. Opt. fest\n', 'Variante');
% Alle sechs Varianten mit beiden Gewinnfaktoren ausgeben
for i = 1:length(werte)
    % Namen, Jahresertrag und Vergleichsfaktoren formatiert ausgeben
    fprintf('%-18s | %17.1f | %16.3fx | %19.3fx\n', ...
        namen{i}, werte(i), werte(i) / E_horiz_jahr, werte(i) / E_opt_jahr);
end

% Neues Grafikfenster fuer das Vergleichs-Balkendiagramm oeffnen
figure('Name', 'AP2: Vergleich Jahresertraege');
% Jahresertraege aller Varianten als Balken darstellen
bar(werte);
% Gitternetz fuer leichteres Ablesen einblenden
grid on
% x-Achse mit den Variantennamen beschriften
set(gca, 'XTickLabel', {'Horizontal', 'Vertikal Süd', 'Optimal fest', '1-achsig N-S', '1-achsig Azimut', '2-achsig'});
% y-Achse mit Einheit beschriften
ylabel('Jahresertrag in kWh/(m^2\cdot a)');
% Diagrammtitel festlegen
title('Jahresertrag in Innsbruck: Feste Ausrichtung vs. Nachführung');
% Obere Grenze der y-Achse vergroessern, damit Textueberschriften Platz haben
ylim([0, max(werte) * 1.15]);
% Ueber jedem Balken den Ertrag und den Faktor gegenueber horizontal anzeigen
for i = 1:length(werte)
    % Zahlenwert und Faktor zentriert ueber den jeweiligen Balken schreiben
    text(i, werte(i) + 60, sprintf('%.0f (%.2fx)', werte(i), werte(i) / E_horiz_jahr), ...
        'HorizontalAlignment', 'center', 'FontSize', 8);
end
