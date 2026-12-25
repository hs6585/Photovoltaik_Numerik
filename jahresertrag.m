function [E, E_tage] = jahresertrag(neigung, azimut, optionen)
% Jahresenergieertrag in kWh/(m^2*a) berechnen (Schnittstelle fuer AP3 und AP4)
% Eingabe: neigung   (Neigungswinkel in Grad, 0 = horizontal, 90 = vertikal)
%          azimut    (Ausrichtung in Grad, 0=N, 90=O, 180=S, 270=W)
%          optionen  (optionales Struct: .breite, .tage, .dt, .horizont,
%                     .wetterfaktor, .wirkungsgrad)

% Leeres Optionen-Struct anlegen, falls kein drittes Argument uebergeben wurde
if nargin < 3 || isempty(optionen)
    % Leere Struktur initialisieren
    optionen = struct();
end

% Standard-Breite fuer Innsbruck festlegen
breite = 47.2692;
% Standardmaessig alle 365 Tage des Jahres auswerten
tage   = 1:365;
% Standard-Zeitschrittweite auf 0.5 min aus der Schrittweitenstudie setzen
dt     = 1/120;
% Optionale geografische Breite uebernehmen, falls gesetzt
if isfield(optionen, 'breite') && ~isempty(optionen.breite), breite = optionen.breite; end
% Optionalen Tagesvektor uebernehmen, falls gesetzt
if isfield(optionen, 'tage')   && ~isempty(optionen.tage),   tage   = optionen.tage;   end
% Optionale Zeitschrittweite uebernehmen, falls gesetzt
if isfield(optionen, 'dt')     && ~isempty(optionen.dt),     dt     = optionen.dt;     end

% Zeitgitter eines Tages von 0 bis 24 Uhr als Spaltenvektor anlegen
t = (0:dt:24).';
% 2D-Gitter aus allen Tagen und allen Uhrzeiten erzeugen
[TAG, T] = meshgrid(tage, t);
% Sonnenvektoren fuer saemtliche Zeitpunkte vektorisiert berechnen
s = sonnenvektor(TAG(:).', T(:).', breite);
% Flaechennormale der Modulflaeche berechnen
n = flaechennormale(neigung, azimut);
% Momentanleistung in kW/m^2 fuer alle Zeitpunkte berechnen
P = leistung(n, s);

% Pruefen, ob eine Horizontlinie fuer Bergschatten (AP3) uebergeben wurde
if isfield(optionen, 'horizont') && ~isempty(optionen.horizont)
    % Sonnenhoehe und Azimut fuer die Schattenpruefung berechnen
    [alpha, az] = sonnenstand(TAG(:).', T(:).', breite);
    % Leistung auf null setzen, sobald die Sonne unter dem Horizont liegt
    P = P .* (alpha > optionen.horizont(az));
end

% Leistungsvektor in eine Matrix mit Uhrzeiten als Zeilen und Tagen als Spalten umformen
P_mat = reshape(P, length(t), length(tage));
% Jede Tagesspalte mit der Trapezregel zur Tagesenergie integrieren
E_tage = trapz(t, P_mat, 1);

% Pruefen, ob Bewolkt-Faktoren aus AP3 uebergeben wurden
if isfield(optionen, 'wetterfaktor') && ~isempty(optionen.wetterfaktor)
    % Tagesertraege mit dem jeweiligen Wetterfaktor skalieren
    E_tage = E_tage .* reshape(optionen.wetterfaktor, size(E_tage));
end
% Pruefen, ob ein Systemwirkungsgrad aus AP4 uebergeben wurde
if isfield(optionen, 'wirkungsgrad') && ~isempty(optionen.wirkungsgrad)
    % Tagesertraege mit dem Systemwirkungsgrad multiplizieren
    E_tage = E_tage .* optionen.wirkungsgrad;
end

% Alle Tagesertraege zum gesamten Jahresertrag in kWh/(m^2*a) summieren
E = sum(E_tage);
end
