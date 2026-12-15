function s = sonnenvektor(tag, uhrzeit, breite)
% hoehenwinkel und azimut aus sonnenstand auslesen und in einheitsvektor umwandeln
% koordinatensystem: x = ost, y = nord, z = oben (3xN-matrix)
% eingabe: tag (tag des jahres, 1..365)
%          uhrzeit (wahre ortszeit in h, 0..24)
%          breite (geografische breite in grad, optional, standard: 47.2692 fuer innsbruck)
% ausgabe: s (3xN einheitsvektor zur sonne)

% standardwert fuer die geografische breite von innsbruck setzen wenn nicht angegeben
if nargin < 3
    breite = 47.2692;
end

% hoehenwinkel und azimut fuer den angegebenen zeitpunkt berechnen
[alpha, azimut] = sonnenstand(tag, uhrzeit, breite);

% winkel als zeilenvektoren anordnen damit jeder zeitpunkt eine spalte bildet
alpha = alpha(:).';
azimut = azimut(:).';

% komponenten des einheitsvektors zur sonne in ost-nord-oben-koordinaten berechnen
sx = cosd(alpha) .* sind(azimut);
sy = cosd(alpha) .* cosd(azimut);
sz = sind(alpha);

% komponenten zu einer 3xN-matrix zusammensetzen
s = [sx; sy; sz];
end
