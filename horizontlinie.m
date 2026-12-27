function alpha_h = horizontlinie(azimut)
% Horizontlinie fuer Innsbruck (Hoehenwinkel der Berge in Abhaengigkeit des Azimuts)
% Schnittstelle fuer AP3 und AP4
% Standort: 47.2675 N, 11.3910 O (Innsbruck, 10 m ueber Grund)
% Quelle:   HeyWhatsThat (SRTM-Gelaendemodell), abgelesen im 10-Grad-Raster
% Eingabe:  azimut  (Winkel zur Nordrichtung ueber Osten in Grad,
%                    0=N, 90=O, 180=S, 270=W; Skalar, Vektor oder Matrix)
% Ausgabe:  alpha_h (Horizontwinkel in Grad, gleiche Groesse wie azimut)

% Azimut-Stuetzstellen im 10-Grad-Raster von 0 bis 360 Grad (periodisch geschlossen)
az_stuetz = 0:10:360;

% Abgelesene Hoehenwinkel in Grad fuer 0, 10, ..., 350 Grad
horizont_werte = [ ...
    18.57, 16.61, 15.97, 12.98,  9.97,  8.84, ... %   0 bis  50 Grad
     4.30,  2.03,  3.49,  4.14,  5.59,  6.89, ... %  60 bis 110 Grad
     9.00,  8.84, 10.62,  9.00,  5.43,  5.27, ... % 120 bis 170 Grad
     7.38,  5.43,  8.35, 10.62,  8.19,  6.89, ... % 180 bis 230 Grad
     5.43,  4.78,  5.11,  4.30, 11.10, 10.78, ... % 240 bis 290 Grad
    15.16, 17.56, 18.40, 17.26, 19.37, 18.40  ... % 300 bis 350 Grad
];

% Wert bei 360 Grad gleich Wert bei 0 Grad setzen fuer nahtlosen Uebergang
horizont_stuetz = [horizont_werte, horizont_werte(1)];

% Beliebige Azimutwinkel periodisch in das Intervall [0, 360) abbilden
az_norm = mod(azimut, 360);

% Lineare Interpolation der Horizontlinie zwischen den 10-Grad-Stuetzstellen
alpha_h = interp1(az_stuetz, horizont_stuetz, az_norm, 'linear');
end
