function n = flaechennormale(neigung, ausrichtung)
% neigung und ausrichtung der modulflaeche in einen einheitsnormalenvektor umwandeln
% koordinatensystem: x = ost, y = nord, z = oben (3xN-matrix)
% eingabe: neigung (neigungswinkel in grad, 0 = horizontal, 90 = vertikal)
%          ausrichtung (azimut in grad, 0 = nord, 90 = ost, 180 = sued, 270 = west)
% ausgabe: n (3xN einheitsnormalenvektor der modulflaeche)

% winkel als zeilenvektoren anordnen
neigung = neigung(:).';
ausrichtung = ausrichtung(:).';

% komponenten des normalenvektors aus neigung und ausrichtung berechnen
nx = sind(neigung) .* sind(ausrichtung);
ny = sind(neigung) .* cosd(ausrichtung);
nz = cosd(neigung);

% komponenten zu einer 3xN-matrix zusammensetzen
n = [nx; ny; nz];
end
