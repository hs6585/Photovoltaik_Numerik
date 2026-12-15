function [alpha, azimut] = sonnenstand(tag, uhrzeit, breite)
% hoehenwinkel und azimut der sonne aus tag, uhrzeit und geografischer breite berechnen
% eingabe: tag (tag des jahres, 1..365)
%          uhrzeit (wahre ortszeit in h, 0..24)
%          breite (geografische breite in grad, optional, standard: 47.2692 fuer innsbruck)
% ausgabe: alpha (hoehenwinkel in grad)
%          azimut (winkel zur nordrichtung ueber osten in grad, 0=N, 90=O, 180=S, 270=W)

% standardwert fuer die geografische breite von innsbruck setzen wenn nicht angegeben
if nargin < 3
    breite = 47.2692;
end

% deklination der sonne fuer den tag des jahres berechnen (in grad)
delta = 23.45 .* sin(2 * pi / 365 .* (tag + 284));

% stundenwinkel aus der uhrzeit berechnen (in grad)
H = 15 .* (uhrzeit - 12);

% sinus des hoehenwinkels berechnen und gegen rundungsfehler auf [-1, 1] begrenzen
sin_alpha = sind(breite) .* sind(delta) + cosd(breite) .* cosd(delta) .* cosd(H);
sin_alpha = max(-1, min(1, sin_alpha));

% hoehenwinkel aus dem sinuswert in grad berechnen
alpha = asind(sin_alpha);

% nenner fuer die azimutformel berechnen und division durch null abfangen
nenner = cosd(alpha) .* cosd(breite);
nenner(abs(nenner) < 1e-12) = 1e-12;

% kosinus des azimuts berechnen und gegen rundungsfehler auf [-1, 1] begrenzen
cos_az = (sind(delta) - sind(alpha) .* sind(breite)) ./ nenner;
cos_az = max(-1, min(1, cos_az));

% azimut berechnen und am nachmittag (H > 0) auf die westseite spiegeln
az_roh = acosd(cos_az);
azimut = az_roh .* (H <= 0) + (360 - az_roh) .* (H > 0);
end
