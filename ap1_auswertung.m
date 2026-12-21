%% Sonnenstand und taglaenge fuer innsbruck berechnen und pruefen

%% 1. Standort und Parameter festlegen
% geografische breite von innsbruck und untersuchte tage festlegen
breite_ibk = 47.2692;
tage = 1:365;
stichtage = [80, 172, 264, 355];

%% 2. Sonnenaufgang, Sonnenuntergang und Tageslaenge mit fzero berechnen
% speicher fuer aufgang, untergang und taglaenge vorbelegen
t_auf = zeros(1, length(tage));
t_unter = zeros(1, length(tage));
taglaenge = zeros(1, length(tage));

% fuer jeden tag des jahres die nullstellen des hoehenwinkels mit fzero bestimmen
for k = 1:length(tage)
    tag = tage(k);
    % funktion fuer den hoehenwinkel in abhaengigkeit der uhrzeit anlegen
    f_alpha = @(t) sonnenstand(tag, t, breite_ibk);

    % sonnenaufgang zwischen 0 und 12 uhr und untergang zwischen 12 und 24 uhr suchen
    t_auf(k) = fzero(f_alpha, [0, 12]);
    t_unter(k) = fzero(f_alpha, [12, 24]);

    % taglaenge aus der differenz von sonnenuntergang und sonnenaufgang berechnen
    taglaenge(k) = t_unter(k) - t_auf(k);
end

%% 3. Diagramm der Taglaenge ueber ein Jahr erstellen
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

%% 4. Pruefung: Tagundnachtgleiche und Vergleich mit Tabellenwerten fuer Innsbruck
% taglaenge an den tagundnachtgleichen ausgeben (soll rund 12 h betragen)
fprintf('--- Pruefung Tagundnachtgleiche (Soll: ca. 12 h) ---\n');
fprintf('21. Maerz (Tag 80):      %.2f h\n', taglaenge(80));
fprintf('22. Maerz (Tag 81):      %.2f h\n', taglaenge(81));
fprintf('21. September (Tag 264): %.2f h\n\n', taglaenge(264));

% tabellenwerte fuer innsbruck in dezimalstunden anlegen (06:15, 05:19, 07:00, 07:58)
tab_namen = {'21. Maerz', '21. Juni', '21. September', '21. Dezember'};
tab_auf = [6 + 15/60, 5 + 19/60, 7 + 0/60, 7 + 58/60];
tab_unter = [18 + 28/60, 21 + 15/60, 19 + 14/60, 16 + 26/60];
tab_zone = {'MEZ ', 'MESZ', 'MESZ', 'MEZ '};

% modellwerte (wahre ortszeit) mit realen tabellenwerten in stunden vergleichen
fprintf('--- Vergleich Modell (WOZ) vs. Tabellenwerte Innsbruck (MEZ/MESZ) ---\n');
for i = 1:length(stichtage)
    d = stichtage(i);
    tl_tab = tab_unter(i) - tab_auf(i);
    fprintf('%-13s | Modell: %5.2f - %5.2f h (%5.2f h) | Tabelle: %5.2f - %5.2f h %s (%5.2f h)\n', ...
        tab_namen{i}, t_auf(d), t_unter(d), taglaenge(d), ...
        tab_auf(i), tab_unter(i), tab_zone{i}, tl_tab);
end

% ursachen fuer die abweichungen zwischen modell und tabellenwerten ausgeben
fprintf('\nAbweichungen entstehen durch:\n');
fprintf('- Sommerzeit (MESZ): +1 h im Sommer (21.06. und 21.09.)\n');
fprintf('- Laengengrad Innsbruck (11.40 Grad O statt 15 Grad O): ca. +14 min\n');
fprintf('- Zeitgleichung: Schwankung von ca. -14 bis +16 min im Jahr\n');
fprintf('- Atmosphaerische Refraktion: reale Tage sind ca. 8 bis 12 min laenger\n');
