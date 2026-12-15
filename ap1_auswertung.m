% ap1_auswertung.m
% sonnenstand, taglaenge, sonnenvektor und leistung fuer innsbruck berechnen und pruefen

%% 1. Standort und Parameter festlegen
% geografische breite von innsbruck und untersuchte tage festlegen
breite_ibk = 47.2692;
tage = 1:365;
stichtage = [80, 172, 264, 355];
stichtag_namen = {'21. März', '21. Juni', '21. September', '21. Dezember'};

%% 2. Sonnenaufgang, Sonnenuntergang und Taglaenge mit fzero berechnen
% speicher fuer aufgang, untergang und taglaenge vorbelegen
t_auf = zeros(1, length(tage));
t_unter = zeros(1, length(tage));
taglaenge = zeros(1, length(tage));

% fuer jeden tag des jahres die nullstellen des hoehenwinkels mit fzero bestimmen
for k = 1:length(tage)
    tag = tage(k);
    % anonyme funktion fuer den hoehenwinkel in abhaengigkeit der uhrzeit anlegen
    f_alpha = @(t) sonnenstand(tag, t, breite_ibk);

    % sonnenaufgang zwischen 0 und 12 uhr und untergang zwischen 12 und 24 uhr suchen
    t_auf(k) = fzero(f_alpha, [0, 12]);
    t_unter(k) = fzero(f_alpha, [12, 24]);

    % taglaenge aus der differenz von sonnenuntergang und sonnenaufgang berechnen
    taglaenge(k) = t_unter(k) - t_auf(k);
end

%% 3. Diagramm der Taglaenge ueber ein Jahr erstellen (Mindestziel)
% taglaenge ueber das gesamte jahr plotten und stichtage markieren
figure('Name', 'AP1: Taglaenge in Innsbruck');
plot(tage, taglaenge, 'b-', 'LineWidth', 1.8);
hold on
plot([1, 365], [12, 12], 'k--', 'LineWidth', 1);
plot(stichtage, taglaenge(stichtage), 'ro', 'MarkerFaceColor', 'r', 'MarkerSize', 6);
hold off
grid on
xlim([1, 365]);
ylim([7, 17]);
xlabel('Tag des Jahres');
ylabel('Taglänge in h');
title('Taglänge in Innsbruck über ein Jahr');
legend('Taglänge (Modell)', '12 h Referenz', 'Stichtage (21.03., 21.06., 21.09., 21.12.)', ...
    'Location', 'north');

%% 4. Sonnenstand (Hoehenwinkel und Azimut) an den Stichtagen darstellen
% zeitvektor fuer einen tag anlegen und sonnenstand an den vier stichtagen plotten
uhrzeit = linspace(0, 24, 481);

figure('Name', 'AP1: Sonnenstand an den Stichtagen');
tiledlayout(2, 1);

% hoehenwinkel fuer alle vier stichtage im oberen diagramm plotten
nexttile
hold on
for i = 1:length(stichtage)
    [alpha_tag, ~] = sonnenstand(stichtage(i), uhrzeit, breite_ibk);
    plot(uhrzeit, alpha_tag, 'LineWidth', 1.5);
end
plot([0, 24], [0, 0], 'k--', 'LineWidth', 1);
hold off
grid on
xlim([0, 24]);
xlabel('Wahre Ortszeit in h');
ylabel('Höhenwinkel \alpha in °');
title('Sonnenstand in Innsbruck an den vier Stichtagen');
legend([stichtag_namen, {'Horizont (\alpha = 0°)'}], 'Location', 'northeast');

% azimut fuer alle vier stichtage im unteren diagramm plotten
nexttile
hold on
for i = 1:length(stichtage)
    [alpha_tag, azimut_tag] = sonnenstand(stichtage(i), uhrzeit, breite_ibk);
    % azimut nur anzeigen wenn die sonne ueber dem horizont steht
    azimut_tag(alpha_tag < 0) = NaN;
    plot(uhrzeit, azimut_tag, 'LineWidth', 1.5);
end
hold off
grid on
xlim([0, 24]);
ylim([0, 360]);
xlabel('Wahre Ortszeit in h');
ylabel('Azimut \alpha_Z in ° (Nord = 0°)');
legend(stichtag_namen, 'Location', 'northwest');

%% 5. Einheitsvektor zur Sonne und Leistung einer geneigten Flaeche pruefen
% flaechennormalen fuer eine horizontale und eine 35 grad nach sueden geneigte flaeche berechnen
n_horiz = flaechennormale(0, 180);
n_sued35 = flaechennormale(35, 180);

% leistungsprofil fuer die geneigte flaeche an den vier stichtagen plotten
figure('Name', 'AP1: Leistung einer geneigten Modulflaeche');
tiledlayout(1, 2);

% leistung einer 35 grad nach sueden geneigten flaeche darstellen
nexttile
hold on
for i = 1:length(stichtage)
    s_tag = sonnenvektor(stichtage(i), uhrzeit, breite_ibk);
    P_sued = leistung(n_sued35, s_tag);
    plot(uhrzeit, P_sued, 'LineWidth', 1.5);
end
hold off
grid on
xlim([4, 20]);
ylim([0, 1.05]);
xlabel('Wahre Ortszeit in h');
ylabel('Leistung P in kW/m^2');
title('Geneigte Fläche (35° Süd)');
legend(stichtag_namen, 'Location', 'northeast');

% leistung einer horizontalen flaeche zum vergleich darstellen
nexttile
hold on
for i = 1:length(stichtage)
    s_tag = sonnenvektor(stichtage(i), uhrzeit, breite_ibk);
    P_horiz = leistung(n_horiz, s_tag);
    plot(uhrzeit, P_horiz, 'LineWidth', 1.5);
end
hold off
grid on
xlim([4, 20]);
ylim([0, 1.05]);
xlabel('Wahre Ortszeit in h');
ylabel('Leistung P in kW/m^2');
title('Horizontale Fläche (0°)');
legend(stichtag_namen, 'Location', 'northeast');

%% 6. Plausibilitaetspruefung und Vergleich mit Tabellenwerten fuer Innsbruck
% pruefen ob der sonnenvektor einheitslaenge hat und leistungsgrenzen stimmen
s_test = sonnenvektor(172, 12, breite_ibk);
s_nacht = sonnenvektor(172, 0, breite_ibk);
P_senkrecht = leistung(s_test, s_test);
P_nacht = leistung(n_sued35, s_nacht);

fprintf('=== AP 1: Plausibilitaetspruefung (Innsbruck, Breite %.4f Grad) ===\n', breite_ibk);
fprintf('Norm des Sonnenvektors (Soll = 1.0000):        %.6f\n', norm(s_test));
fprintf('Leistung bei senkrechtem Einfall (Soll = 1):   %.4f kW/m^2\n', P_senkrecht);
fprintf('Leistung um Mitternacht (Soll = 0):            %.4f kW/m^2\n\n', P_nacht);

% taglaenge an den tagundnachtgleichen pruefen (soll rund 12 h betragen)
fprintf('--- Pruefung Tagundnachtgleiche (Soll: ca. 12 h) ---\n');
fprintf('21. Maerz (Tag 80):      %.2f h (%s bis %s WOZ)\n', ...
    taglaenge(80), stunden_zu_text(t_auf(80)), stunden_zu_text(t_unter(80)));
fprintf('22. Maerz (Tag 81):      %.2f h (%s bis %s WOZ)\n', ...
    taglaenge(81), stunden_zu_text(t_auf(81)), stunden_zu_text(t_unter(81)));
fprintf('21. September (Tag 264): %.2f h (%s bis %s WOZ)\n', ...
    taglaenge(264), stunden_zu_text(t_auf(264)), stunden_zu_text(t_unter(264)));
fprintf('23. September (Tag 266): %.2f h (%s bis %s WOZ)\n\n', ...
    taglaenge(266), stunden_zu_text(t_auf(266)), stunden_zu_text(t_unter(266)));

% minimale und maximale taglaenge im jahresverlauf ausgeben
[min_tl, min_tag] = min(taglaenge);
[max_tl, max_tag] = max(taglaenge);
fprintf('Kuerzester Tag: Tag %d mit %.2f h\n', min_tag, min_tl);
fprintf('Laengster Tag:  Tag %d mit %.2f h\n\n', max_tag, max_tl);

% tabellenwerte fuer innsbruck (flacher horizont, MEZ bzw. MESZ) zum vergleich anlegen
tab_namen = {'21. Maerz', '21. Juni', '21. September', '21. Dezember'};
tab_auf = [6 + 15/60, 5 + 19/60, 7 + 0/60, 7 + 58/60];
tab_unter = [18 + 28/60, 21 + 15/60, 19 + 14/60, 16 + 26/60];
tab_zone = {'MEZ ', 'MESZ', 'MESZ', 'MEZ '};

% modellwerte (wahre ortszeit) mit realen tabellenwerten tabellarisch vergleichen
fprintf('--- Vergleich Modell (WOZ) vs. Tabellenwerte Innsbruck (MEZ/MESZ) ---\n');
fprintf('%-14s | %-15s | %-18s | %-11s | %-11s\n', ...
    'Datum', 'Modell (WOZ)', 'Tabelle (Uhrzeit)', 'Tagl. Mod.', 'Tagl. Tab.');
fprintf('%s\n', repmat('-', 1, 80));
for i = 1:length(stichtage)
    d = stichtage(i);
    tl_tab = tab_unter(i) - tab_auf(i);
    fprintf('%-14s | %s - %s   | %s - %s %s | %6.2f h    | %6.2f h\n', ...
        tab_namen{i}, ...
        stunden_zu_text(t_auf(d)), stunden_zu_text(t_unter(d)), ...
        stunden_zu_text(tab_auf(i)), stunden_zu_text(tab_unter(i)), tab_zone{i}, ...
        taglaenge(d), tl_tab);
end

% gruende fuer die abweichungen zwischen modell und tabellenwerten ausgeben
fprintf('\nUrsachen fuer Abweichungen zwischen Modell und Tabellenwerten:\n');
fprintf('1. Sommerzeit (MESZ): +60 min Verschiebung im Sommer (21.06. und 21.09.).\n');
fprintf('2. Laengengrad/Zeitzone: Innsbruck liegt auf 11.40 Grad Ost statt 15 Grad Ost (+14.4 min).\n');
fprintf('3. Zeitgleichung: Schwankung durch elliptische Erdbahn und Erdneigung (-14 bis +16 min).\n');
fprintf('4. Refraktion & Sonnenradius: Lichtbrechung verlaengert reale Tage um ca. 8 bis 12 min.\n');

%% Lokale Hilfsfunktion
function txt = stunden_zu_text(t_h)
% dezimalstunden in das uhrzeitformat hh:mm umwandeln
stunden = floor(t_h);
minuten = round((t_h - stunden) * 60);
if minuten == 60
    stunden = stunden + 1;
    minuten = 0;
end
txt = sprintf('%02d:%02d', stunden, minuten);
end
