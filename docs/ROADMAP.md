# Roadmap
## M0 — Repository und Referenz
- Öffentliches Repository und Starter importieren.
- Eigenständige Designziele und Rechteprüfung dokumentieren; keine ROM erforderlich.
- [x] Erster Godot-Smoke-Test (0.0.2, Run 49411064647).
- [x] Windows-x64-Exportpipeline eingerichtet (0.0.3).
- [x] Exportlauf und Artefakt-Upload bestätigt (0.0.3, Run 49411549406).
- [ ] Manuellen Windows-Start testen.
## M1 — Fahrgefühl
- [x] Separates Arcade-Fahrmodell, Tastatur, Beschleunigung, Bremsen, Traktion und Handbremse implementiert (0.0.4; CI bestanden).
- [x] Physische Leitplanken und Fahrzeugkontakte mit Spieler-Aufprallreaktion implementiert (0.0.5; CI bestanden).
- [x] Analoge Controller-Steuerung und geräteunabhängige Eingabe implementiert (0.0.6; CI ausstehend).
- [ ] Physischer Controller-/Hotplug-Test, gegenseitige Impulsreaktion und Fahrgefühltests.
- Streckenmesh, Kollisionsgrenzen, Checkpoints, Runden und Rennende.
- Akzeptanz: drei gültige Runden möglich, keine Abkürzungen, stabiler Neustart.
## M2 — Combat-Racing Vertical Slice
- Drei echte KI-Gegner mit Überholen, Hindernisreaktion und Wiedereinstieg.
- Eigenständige Waffenmechaniken, Treffer, Schaden, Respawn.
- HUD, Countdown, Ergebnis und einfache Effekte.
- Akzeptanz: vollständiges Rennen einschließlich Kampf und Neustart.
## M3 — Moderner Grafikstil
- Neue Fahrzeugmodelle, modularer Streckenbau, Beleuchtung, Partikeleffekte, Sound.
- Grafische Qualität und Spielgefühl anhand des Vertical Slice freigeben lassen.
## M4 — Grundspiel
- Fahrzeugauswahl, Upgrades, Kampagne, mehrere Strecken, Balancing, Speichern.
- Windows-Export, Performance-Test, Regressionstests und dokumentierte Asset-Rechte.
