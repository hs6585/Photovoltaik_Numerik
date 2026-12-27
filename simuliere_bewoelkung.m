function [E_sim, p_monat, w_erwartet] = simuliere_bewoelkung(E_tage, n_jahre, faktor_bewoelkt, seed)
% Monte-Carlo-Simulation bewoelkter Tage fuer Innsbruck (AP3)
% Quelle:   GeoSphere Austria (ehem. ZAMG), Station Innsbruck-Uni (578 m),
%           Klimatabelle "Sonne", Spalte "trueb" (mittlere Anzahl trueber Tage/Monat)
%           [Klimaperiode aus "Datenbestand" vor Abgabe hier ergaenzen]
% Eingabe:  E_tage          (1x365 Tagesertraege bei klarem Himmel in kWh/m^2,
%                            oder [] falls nur p_monat und w_erwartet benoetigt werden)
%           n_jahre         (optional: Anzahl simulierter Jahre, Standard: 500)
%           faktor_bewoelkt (optional: Leistungsanteil an trueben Tagen, Standard: 0.2)
%           seed            (optional: Zufalls-Seed fuer Reproduzierbarkeit, Standard: 42)
% Ausgabe:  E_sim           (n_jahre x 1 Vektor der simulierten Jahresertraege in kWh/m^2)
%           p_monat         (1x12 Vektor der monatlichen Wahrscheinlichkeiten)
%           w_erwartet      (1x365 analytischer Erwartungswert des Wetterfaktors je Tag)

if nargin < 2 || isempty(n_jahre),         n_jahre         = 500; end
if nargin < 3 || isempty(faktor_bewoelkt), faktor_bewoelkt = 0.2; end
if nargin < 4 || isempty(seed),            seed            = 42;  end

% Mittlere Anzahl trueber Tage pro Monat (Jan bis Dez)
truebe_tage = [12.5, 11.2, 14.8, 14.6, 12.8, 13.2, 11.9, 11.2, 10.7, 10.4, 13.8, 13.3];

% Tage pro Monat in einem Normaljahr (Summe = 365)
tage_pro_monat = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];

% Monatliche Wahrscheinlichkeit fuer einen trueben Tag (0..1)
p_monat = truebe_tage ./ tage_pro_monat;

% Monatswahrscheinlichkeit auf alle 365 Tage des Jahres abbilden
monat_von_tag = repelem(1:12, tage_pro_monat);
p_tage = p_monat(monat_von_tag);

% Analytischer Erwartungswert des Wetterfaktors je Tag:
% E[w] = (1 - p) * 1.0 + p * faktor_bewoelkt
w_erwartet = 1 - p_tage .* (1 - faktor_bewoelkt);

% Nur Klimadaten zurueckgeben, falls keine Tagesertraege uebergeben wurden
if isempty(E_tage) || n_jahre == 0
    E_sim = [];
    return;
end

% Tagesertraege als Zeilenvektor absichern
E_tage = E_tage(:).';
if length(E_tage) ~= 365
    error('E_tage muss genau 365 Tageswerte enthalten.');
end

% Zufallsgenerator fuer reproduzierbare Ergebnisse setzen
rng(seed);

% Zufallsprozess: trueb (true) mit Wahrscheinlichkeit p_tage
bewoelkt = rand(n_jahre, 365) < p_tage;

% Wetterfaktor-Matrix aufbauen: 1.0 (klar) bzw. faktor_bewoelkt (trueb)
wetter = ones(n_jahre, 365);
wetter(bewoelkt) = faktor_bewoelkt;

% Jahresertraege aller simulierten Jahre berechnen
E_sim = wetter * E_tage(:);
end
