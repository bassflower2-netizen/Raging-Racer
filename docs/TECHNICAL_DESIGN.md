# Technical Design v0.1
Godot 4.5.1 Standard (gepinnt, nicht als aktuellste Version behauptet), GDScript, Windows x64 als erstes Ziel. Compatibility-Renderer für frühe Tests; Zielrenderer nach Messung.
- scenes/main.tscn: Einstieg.
- scripts/main.gd: prozedurale Szene, Eingabe, Kamera, Platzhaltergegner; später aufteilen in Track, Vehicle, RaceDirector und HUD.
- scripts/arcade_drive.gd: eigenständiges planares Geschwindigkeitsmodell mit longitudinaler Beschleunigung, lateraler Dämpfung und geschwindigkeitsabhängiger Lenkung; positionsbasierte Integration ohne Kollisionen.
- tests/test_arcade_drive.gd: deterministische Grenzfalltests.
- scripts/race_progress.gd: unabhängige zustandsbasierte Rundenlogik, sequenzielle gerichtete Tore.
- tests/test_race_progress.gd: Headless-Selbsttest.
- .github/workflows/ci.yml: Import, Regression und Start auf Standard-Linux-Runner. Nach bestandenem Smoke-Test Export mit gepinnter 4.5.1-Standardvorlage, getrennte EXE/PCK, CI-Artefakt mit Lizenzdateien und Prüfsummen. Kein Signieren oder Installer; kein nativer ARM64-Build.
Grenzen: keine physischen Kollisionen, keine Platzierung; Torlogik erkennt kein Verlassen der Strecke zwischen zwei gültigen Toren.
