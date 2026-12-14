# Raging Racer
Modern 3D arcade combat racing game by GameBlamer.

Version 0.0.4 — eigenständiger Greybox-Prototyp, kein Remake. Windows zuerst, isometrisch orientierte Kamera, eigene Inhalte. Der Name bleibt bis zur Markenprüfung ein Arbeitstitel.

## Start
Godot 4.5.1 Standard installieren, project.godot importieren und F5 drücken. WASD/Pfeiltasten zum Fahren; Leertaste für Handbremse/Drift; R für Neustart.
Eigenständige Arcade-Fahrdynamik mit seitlicher Trägheit, Geschwindigkeitslenkung, Bremsen vor Rückwärtsfahrt und geringerer Traktion abseits der Strecke. Drei Runden, gerichtete Checkpoints, Rennzeit, drei Wegpunkt-Platzhaltergegner und eine prozedurale Teststrecke. Noch keine Kollisionen, Waffen, echte Renn-KI, Audio oder Controller-Unterstützung.

## Windows-Testbuild
Nach erfolgreichem Main-Workflow unter Actions das Artefakt Raging-Racer-Windows-x64 herunterladen und vollständig entpacken; EXE und PCK zusammenlassen. Siehe docs/WINDOWS_BUILD.md. Kein kommerzielles Release.

## Tests
GitHub Actions: Import, Rundenlogik-Regressionstest und Headless-Szenenstart. Headless-Tests und Windows-x64-Export für 0.0.3 bestanden; Fahrdynamik-Regression für 0.0.4 ergänzt. Neuer Lauf ausstehend. Details in docs/TEST_STATUS.md.

## Entwicklung und Rechte
Siehe AGENTS.md, SKILL.md, docs/ROADMAP.md und rules/intellectual_property.md.
Keine Original-ROMs, extrahierten Daten, fremden Spielassets oder Zugangsdaten veröffentlichen. Keine Projektlizenz ohne ausdrückliche Entscheidung. Kein kommerzielles Release ohne Rechteprüfung und Freigabe.
