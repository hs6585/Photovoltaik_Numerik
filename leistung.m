function P = leistung(n, s)
% leistung einer modulflaeche aus flaechennormale und sonnenvektor berechnen
% formel: P = 1 kW/m^2 * max(0, n * s) bei sonne ueber dem horizont
% eingabe: n (3x1 oder 3xN flaechennormale)
%          s (3x1 oder 3xN einheitsvektor zur sonne)
% ausgabe: P (leistung in kW/m^2 als skalar oder 1xN-zeilenvektor)

% einzelne zeilenvektoren bei bedarf in spaltenvektoren umwandeln
if size(n, 1) == 1 && size(n, 2) == 3
    n = n.';
end
if size(s, 1) == 1 && size(s, 2) == 3
    s = s.';
end

% flaechennormale und sonnenvektor auf einheitslaenge normieren
n = n ./ sqrt(sum(n.^2, 1));
s = s ./ sqrt(sum(s.^2, 1));

% skalarprodukt aus flaechennormale und sonnenvektor spaltenweise berechnen
skalarprodukt = sum(n .* s, 1);

% pruefen ob die sonne ueber dem horizont steht (z-komponente groesser null)
sonne_oben = s(3, :) > 0;

% flaechenspezifische leistung in kW/m^2 berechnen (1 kW/m^2 bei senkrechtem einfall)
P_max = 1;
P = P_max .* max(0, skalarprodukt) .* sonne_oben;
end
