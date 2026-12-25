function E_tag = tagesertrag(tag, neigung, azimut, methode, dt, breite)
% Tagesenergie einer Modulflaeche in kWh/m^2 fuer gegebene Tage berechnen
% Eingabe: tag      (Tag des Jahres, 1..365, Skalar oder Vektor)
%          neigung  (Neigungswinkel in Grad, 0 = horizontal, 90 = vertikal)
%          azimut   (Ausrichtung in Grad, 0=N, 90=O, 180=S, 270=W)
%          methode  ('trapz' [Standard] oder 'integral')
%          dt       (Zeitschrittweite in h fuer trapz, Standard: 1/120 = 0.5 min)
%          breite   (geografische Breite in Grad, Standard: 47.2692)

% Standard-Methode auf Trapezregel setzen, falls nicht angegeben
if nargin < 4 || isempty(methode), methode = 'trapz'; end
% Standard-Zeitschrittweite auf 0.5 min setzen, falls nicht angegeben
if nargin < 5 || isempty(dt),      dt = 1/120; end
% Standard-Breite auf Innsbruck setzen, falls nicht angegeben
if nargin < 6 || isempty(breite),  breite = 47.2692; end

% Einheitsnormalenvektor der Modulflaeche aus Neigung und Ausrichtung bestimmen
n = flaechennormale(neigung, azimut);
% Eingegebene Tage als Zeilenvektor anordnen
tage_vec = tag(:).';
% Ergebnisvektor fuer die Tagesenergien mit Nullen vorbelegen
E_tag = zeros(size(tag));

% Pruefen, ob mit der Trapezregel integriert werden soll
if strcmpi(methode, 'trapz')
    % Zeitgitter von 0 bis 24 Uhr im Abstand dt erzeugen
    t = 0:dt:24;
    % Jeden angeforderten Tag des Jahres einzeln durchlaufen
    for k = 1:length(tage_vec)
        % Sonnenvektoren fuer alle Uhrzeiten des aktuellen Tages berechnen
        s = sonnenvektor(repmat(tage_vec(k), size(t)), t, breite);
        % Momentanleistung in kW/m^2 fuer alle Uhrzeiten berechnen
        P = leistung(n, s);
        % Leistungskurve per Trapezregel zur Tagesenergie integrieren
        E_tag(k) = trapz(t, P);
    end
% Alternativ mit der adaptiven Quadratur von MATLAB integrieren
elseif strcmpi(methode, 'integral')
    % Jeden angeforderten Tag des Jahres einzeln durchlaufen
    for k = 1:length(tage_vec)
        % Aktuelle Tagnummer fuer die anonyme Funktion festhalten
        d = tage_vec(k);
        % Leistungsfunktion in Abhaengigkeit der Uhrzeit definieren
        f_P = @(t) leistung(n, sonnenvektor(repmat(d, size(t)), t, breite));
        % Tagesenergie adaptiv mit Stuetzstellen bei 6, 12 und 18 Uhr integrieren
        E_tag(k) = integral(f_P, 0, 24, 'Waypoints', [6, 12, 18], ...
            'RelTol', 1e-8, 'AbsTol', 1e-10);
    end
% Bei ungueltiger Integrationsmethode mit Fehlermeldung abbrechen
else
    % Fehlertext mit der uebergebenen Methode ausgeben
    error('Unbekannte Methode: %s', methode);
end
end
