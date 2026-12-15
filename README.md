# Photovoltaik_Numerik

Repository von Stefan (AP1), Ilian (AP2), Felix (AP3) und Pit (AP4) – Projekt 10: Photovoltaik (Ausrichtung, Nachführung und Verschattung) für Innsbruck.

## Dateien (AP 1 – Stefan)

| Datei | Zweck |
|---|---|
| `sonnenstand.m` | Berechnet Höhenwinkel `alpha` und Azimut `azimut` aus Tag, Uhrzeit und Breite. |
| `sonnenvektor.m` | Berechnet den Einheitsvektor `s` zur Sonne (ruft `sonnenstand` auf). |
| `flaechennormale.m` | Berechnet den Einheitsnormalenvektor `n` einer Modulfläche aus Neigung und Ausrichtung. |
| `leistung.m` | Berechnet die spezifische Leistung `P(n, s)` in kW/m². |
| `ap1_auswertung.m` | Berechnet Sonnenauf-/-untergang (`fzero`), Taglänge fürs Jahr, erstellt Diagramme und prüft die Werte gegen Innsbruck-Tabellenwerte. |
| `main.m` | Hauptskript, ruft alle Arbeitspakete der Reihe nach auf. |

## Schnittstellen für AP 2 – AP 4

### Konventionen & Einheiten
- **Standort (Standard):** Innsbruck, geografische Breite `breite = 47.2692` (in Grad, optionaler 3. Parameter).
- **Zeit:** `tag` = Tag des Jahres (`1..365`), `uhrzeit` = wahre Ortszeit in Stunden (`0..24`).
- **Winkel (alle in Grad):**
  - `alpha`: Höhenwinkel über dem Horizont (`-90..90`).
  - `azimut` / `ausrichtung`: Winkel zur Nordrichtung über Osten (`0° = Nord`, `90° = Ost`, `180° = Süd`, `270° = West`).
  - `neigung`: Modulneigung gegen die Horizontale (`0° = horizontal`, `90° = vertikal`).
- **Koordinatensystem (ENU):** `x = Ost`, `y = Nord`, `z = Oben` (Zenit).
- **Vektorformat:** Alle Funktionen arbeiten vektorisiert. Für einen Zeitvektor `uhrzeit` der Länge `N` gibt `sonnenvektor` eine `3×N`-Matrix zurück (jede Spalte ist ein Zeitpunkt), und `leistung(n, s)` liefert einen `1×N`-Zeilenvektor (direkt nutzbar für `trapz` und `integral`).

### Funktionssignaturen & Beispiele

```matlab
% 1. Hoehenwinkel und Azimut (z. B. fuer Horizontlinie in AP 3)
[alpha, azimut] = sonnenstand(tag, uhrzeit);            % Standard: Innsbruck
[alpha, azimut] = sonnenstand(tag, uhrzeit, breite);    % beliebige Breite

% 2. Einheitsvektor zur Sonne (3xN)
s = sonnenvektor(tag, uhrzeit);

% 3. Flaechennormale fuer Modul (z. B. 35 Grad Neigung, Ausrichtung Sued = 180 Grad)
n = flaechennormale(35, 180);

% 4. Spezifische Leistung in kW/m^2 (1 kW/m^2 * max(0, n * s), nur wenn s(3,:) > 0)
P = leistung(n, s);

% Beispiel: Tagesenergie in kWh/m^2 mit integral (AP 2)
E_tag = integral(@(t) leistung(n, sonnenvektor(172, t)), 0, 24);
```
