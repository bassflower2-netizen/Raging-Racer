# Raging Racer
Modern 3D arcade combat racing game by GameBlamer.

Version 0.0.8 — eigenständiger Greybox-Prototyp, kein Remake. Windows zuerst, isometrisch orientierte Kamera, eigene Inhalte. Der Name bleibt bis zur Markenprüfung ein Arbeitstitel.

## Start
Godot 4.5.1 Standard installieren, project.godot importieren und F5 drücken. WASD/Pfeiltasten zum Fahren; Leertaste für Handbremse/Drift; R für Neustart. Gemappter Xbox-kompatibler Controller: linker Stick oder Steuerkreuz lenkt, RT beschleunigt, LT bremst/fährt rückwärts, A Handbremse, Start Neustart.
Eigenständige Arcade-Fahrdynamik mit seitlicher Trägheit, Geschwindigkeitslenkung, Bremsen vor Rückwärtsfahrt und geringerer Traktion abseits der Strecke. Drei Runden, gerichtete Checkpoints je Fahrzeug, gestaffelte Startpositionen, 3-Sekunden-Countdown, Rennzeit, Live-Platzierung und Spielergebnis, drei Wegpunkt-Platzhaltergegner und eine prozedurale Teststrecke. Physische innere und äußere Leitplanken, Kollisionskörper für alle Fahrzeuge und gedämpfte Aufprallreaktion des Spielers. Gegner bleiben Wegpunkt-Platzhalter ohne gegenseitige Impulsübertragung. Noch keine Waffen, echte Renn-KI oder Audio. Nutzermeldung: Xbox-Controller in 0.0.6 ohne Funktion. 0.0.8 verbessert Geräteauswahl, Xbox-Namensfallback und Live-Diagnose (F2), RB/LB alternativ Gas/Bremse. Xbox-Steuerung im Windows-Praxistest für 0.0.8 als funktionsfähig bestätigt; einzelne Tasten, Hotplug und weitere Modelle nicht separat abgenommen.

## Windows-Testbuild
Nach erfolgreichem Main-Workflow unter Actions das Artefakt Raging-Racer-Windows-x64 herunterladen und vollständig entpacken; EXE und PCK zusammenlassen. Siehe docs/WINDOWS_BUILD.md. Kein kommerzielles Release.

## Tests
GitHub Actions: Import, Rundenlogik-Regressionstest und Headless-Szenenstart. Headless-Tests einschließlich Controller-Hotfix-Regression und Windows-x64-Export für 0.0.8 bestanden (Run 49413501926). Die Platzierung zwischen Toren ist eine Näherung; bei Spielerfinish wird der Lauf eingefroren. Details in docs/TEST_STATUS.md.

## Entwicklung und Rechte
Siehe AGENTS.md, SKILL.md, docs/ROADMAP.md und rules/intellectual_property.md.
Keine Original-ROMs, extrahierten Daten, fremden Spielassets oder Zugangsdaten veröffentlichen. Keine Projektlizenz ohne ausdrückliche Entscheidung. Kein kommerzielles Release ohne Rechteprüfung und Freigabe.
