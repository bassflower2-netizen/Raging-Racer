# Raging Racer
Modern 3D arcade combat racing game by GameBlamer.

Version 0.0.35 — eigenständiger Greybox-Prototyp, kein Remake. Windows zuerst, isometrisch orientierte Kamera, eigene Inhalte. Der Name bleibt bis zur Markenprüfung ein Arbeitstitel.

## Start
Godot 4.5.1 Standard installieren, project.godot importieren und F5 drücken. WASD/Pfeiltasten zum Fahren; Leertaste für Handbremse/Drift; R für Neustart. Gemappter Xbox-kompatibler Controller: linker Stick oder Steuerkreuz lenkt, RT beschleunigt, LT bremst/fährt rückwärts, A Handbremse, Start Neustart.
Eigenständige Arcade-Fahrdynamik mit seitlicher Trägheit, Geschwindigkeitslenkung, Bremsen vor Rückwärtsfahrt und geringerer Traktion abseits der Strecke. Drei Runden, gerichtete Checkpoints je Fahrzeug, gestaffelte Startpositionen, 3-Sekunden-Countdown, Rennzeit, Live-Platzierung und Spielergebnis, drei fahrphysikgesteuerte KI-Gegner und eine prozedurale Teststrecke. Physische innere und äußere Leitplanken, Kollisionskörper für alle Fahrzeuge und gedämpfte Aufprallreaktion des Spielers. Gegner nutzen dieselbe Fahrphysik wie der Spieler, drei vorläufige Tempos-/Spurprofile, Kurvenvorschau, Ausweichspur und Rückwärts-Recovery. Gegenseitige planare Impulsübertragung bei Fahrzeugkontakten (gleiche Masse, gedämpfter Normalstoß), unveränderte Wandreaktion. Erste eigene Kampfmechanik Arc Pulse: F/X feuert sichtbare Energiepakete mit Abklingzeit und Schildtreffern; bei Schildverlust 2,5 s Systemausfall am selben Ort, automatischer Neustart mit vollem Schild und 1 s Trefferschutz. Noch keine explodierenden Fahrzeuge, KI-Waffen oder Audio. Nutzermeldung: Xbox-Controller in 0.0.6 ohne Funktion. 0.0.8 verbessert Geräteauswahl, Xbox-Namensfallback und Live-Diagnose (F2), RB/LB alternativ Gas/Bremse. Xbox-Steuerung im Windows-Praxistest für 0.0.8 als funktionsfähig bestätigt; einzelne Tasten, Hotplug und weitere Modelle nicht separat abgenommen.

## Windows-Testbuild
Nach erfolgreichem Main-Workflow unter Actions das Artefakt Raging-Racer-Windows-x64 herunterladen und vollständig entpacken; EXE und PCK zusammenlassen. Siehe docs/WINDOWS_BUILD.md. Kein kommerzielles Release.

## Tests
GitHub Actions: Import, Rundenlogik-Regressionstest und Headless-Szenenstart. Headless-Tests einschließlich Controller-Hotfix-Regression und Windows-x64-Export für 0.0.8 bestanden (Runs 49413501926 und 49413977094). KI-Regression 0.0.9 scheiterte an physischer Szenenbewegung (Run 49414671431); 0.0.10 erweitert Ausweichabstand, Verkehrsbewertung, Startabstände und Tests. 0.0.10 scheiterte am Typinferenzfehler im KI-Test (Run 49415582110); 0.0.11 korrigiert die Testtypisierung, ergänzt Typprüfungen und KI-Diagnose. 0.0.11 bestand sämtliche Tests und Windows-Export (Run 49415817621); alle Rivalen erreichten in 15 s gültige Tore. 0.0.12 bestand Fahrzeugimpulse, 60-s-KI-Test und Windows-Export (Run 49416204456); alle drei Rivalen erreichten drei Runden ohne Recovery. 0.0.13: Arc-Pulse-Regression und Windows-Export erfolgreich (Run 49416748850, Artefakt-Upload bei Prüfung noch laufend). 0.0.14: acht Testgruppen, Windows-Export und Artefakt-Upload bestanden (Run 49417155987). 0.0.15: neun Testgruppen und Windows-Export/Upload bestanden (Run 49419081091). Die Platzierung zwischen Toren ist eine Näherung; bei Spielerfinish wird der Lauf eingefroren. Details in docs/TEST_STATUS.md.

## Entwicklung und Rechte
Siehe AGENTS.md, SKILL.md, docs/ROADMAP.md und rules/intellectual_property.md.
Keine Original-ROMs, extrahierten Daten, fremden Spielassets oder Zugangsdaten veröffentlichen. Keine Projektlizenz ohne ausdrückliche Entscheidung. Kein kommerzielles Release ohne Rechteprüfung und Freigabe.

## Verbindlicher Zielumfang
12 vom Nutzer definierte Fahrzeuge und 12 Heimatwelten mit unterschiedlichen Antrieben, offensiven/defensiven Ausstattungen und umweltabhängigen Vor-/Nachteilen. Siehe docs/VEHICLES_AND_WORLDS.md. Der derzeitige Vierfahrer-Greybox ist eine technische Testbasis, kein finaler Fahrzeugkatalog.

0.0.15: zwölf Fahrzeug- und zwölf Weltdefinitionen als GDScript-Datenkatalog mit getrennten Offensiv-/Defensiv-/Hecksystem-IDs und vorläufiger qualitativer 144-Paar-Matrix. Noch keine Fahrzeugauswahl, unterschiedliche Fahrphysik oder neue Strecken. Siehe docs/COMPATIBILITY_MATRIX.md.

0.0.16: Startmenü mit allen zwölf Fahrzeugen und Welten, Katalogdetails, qualitativer Eignung und Auswahlübergabe an neutralen Testlauf. Esc / Xbox View zurück. Keine individuellen Fahrzeugmodelle, Waffen oder planetaren Strecken aktiv. 0.0.16: zehn Testgruppen, Windows-Export und Upload bestanden (Run 49419502446).

0.0.17: sechs aktive experimentelle Kombinationen aus Dune-Viper, Canyon-Wraith, Neon-Bastion und P01/P10; unterschiedliche Masse, Tempo, Beschleunigung, Bremsung, Grip und Lenkung. KI nutzt dieselben Profile. Andere Kombinationen bleiben neutral. Dieselbe Greybox-Strecke, keine neuen Modelle oder Spezialantriebe. Werte vorläufig; elf Testgruppen, Windows-Export und Upload bestanden (Run 49419929387).

## Fahrerkanon
Zwölf unabhängige Fahrer mit dauerhaften Bonus-/Maluswerten, frei mit den zwölf Fahrzeugen und Welten kombinierbar. 1.728 theoretische Konfigurationen. Verbindlicher Katalog: docs/DRIVERS.md und data/drivers.json. 0.0.18: unabhängige Fahrerauswahl, Biografien, Stärken/Schwächen und sechs Prozentwerte im Menü; Fahrer-ID im Rennen und beim Rückweg erhalten. JSON-Daten werden zur Laufzeit geladen. Boni noch nicht aktiv; keine neue KI- oder Physikänderung. CI ausstehend.

0.0.19: alle sechs Fahrerwerte aktiv, unveränderte kanonische Prozentwerte. Fahrwerte aus Chassis/Oberfläche oder neutraler Testbasis × Fahrerfaktor; Feuerrate, gerundeter Schaden und Schildkapazität pro Teilnehmer. Drei KI-Fahrer deterministisch unabhängig zugewiesen; keine autonome KI-Feuerentscheidung. 72 Tripel mit sechs spezifischen Fahrprofilen, 1656 mit neutraler Basis; keine neuen Spezialantriebe. 0.0.18: CI 49422203936 vollständig erfolgreich. Neue Regression ausstehend.

0.0.19: 13 Testgruppen, Windows-Export und Upload bestanden (Run 49422637094). 0.0.20: autonome KI-Kampfentscheidung in Menü-Rennen mit Fahrer; KI feuert dieselben Arc-Pulse-Projektile entlang der Fahrzeugrichtung, bei freier Sicht auf Spieler oder Rivalen, unter individuellen Cooldowns. Keine Zielverfolgung, keine fahrzeugspezifischen Waffen. Neutraler direkter Szenenstart weiterhin ohne KI-Feuer. Neue Regression ausstehend.

0.0.20: 14 Testgruppen, Windows-Export und Upload bestanden (Run 49423158583). 0.0.21: sechs Chassis auf fünf Oberflächen (30 Paare), darunter Cryo-Fang, Mire-Crusher, Magma-Breaker sowie Eis, Schlamm und Vulkanasche. 360 spezifische Fahrertripel, 1368 neutrale Basis. KI nutzt auf neuen Welten die drei neuen Chassis. Planare Parameter, unveränderte Greybox; keine Kufen-/Kettenmechanik, Lava-/Hitzeeffekte, neuen Modelle oder Strecken. Neue Tests ausstehend.

0.0.21: CI 49423702841 durch typisierten Array-Fallback beim Szenenstart fehlgeschlagen, Export blockiert. 0.0.22 korrigiert die Initialisierung und ergänzt neutrale/unsupported Szenenregression. 30 Fahrprofile, 360 spezifische Tripel und alle bisherigen Werte unverändert. Neuer CI-Lauf ausstehend.

0.0.22: alle 15 Testgruppen, Windows-Export und Upload bestanden (Run 49423974907). 0.0.23: Acid-Runner, Gravity-Titan und Spore-Stalker sowie Corrosia/Baryon/Mycelia ergänzt. 9 Chassis × 8 Oberflächen = 72 Paare, 864 spezifische Fahrertripel und 864 neutrale Basis. Alte 30 Paare unverändert. Nur planare Fahrwerte, keine echte Gravitation, Säureschäden oder Bewuchsinteraktion. CI ausstehend.

0.0.23: alle 15 Testgruppen, Windows-Export und Upload bestanden (Run 49424362294). 0.0.24: Hydro-Dart, Gale-Phantom, Zero-G Striker und Pelagia/Aeolus/Selene-V/Aethelgard ergänzen die vollständige 12×12-Fahrprofilmatrix. 144 planare Paare, alle 1728 Fahrertripel individuell zusammengesetzt, vorherige 72 Paare unverändert. Kein echter Amphibien-/Schwebe-/Höhenantrieb. Keine neuen Modelle, Geometrie, Gefahrmechaniken oder Waffen. CI ausstehend.

0.0.24: 15 Testgruppen, Windows-Export und Upload bestanden (Run 49424749824). 0.0.25: sichtbare Hitze-/Korrosionszonen auf Vulcanis/Corrosia, zeitabhängiger Schildverlust, fahrzeugspezifische Resistenz, separate Schadenszähler und gemeinsame Shutdown-/Schutzregeln für Spieler/KI. Siehe docs/WORLD_HAZARDS.md. Keine neue Geometrie, Lava-/Säureflüssigkeit oder Spezialtraversierung. CI ausstehend.

0.0.25: alle 16 Testgruppen, Windows-Export und Upload bestanden (Run 49425274435). 0.0.26: lokale deterministische Seitenwindzonen auf Aeolus, fahrzeugspezifische Windstabilität, HUD und sichtbare Markierungen. Dieselbe Regel für Spieler/KI, vorläufige planare Physik ohne Schweben. Titelbild als Nutzerreferenz und Musikarbeit dokumentiert (docs/TITLE_AND_AUDIO.md); keine öffentlichen Mediendateien. CI ausstehend.

0.0.26: alle 17 Testgruppen, Windows-Export und Upload bestanden (Run 49425757667). 0.0.27: begrenzte Höhenbewegung in Sprungzonen auf Baryon und Selene-V, 3g bzw. vorläufig 0,4g, fahrzeugspezifische Bodenrückführung. Gemeinsame Regel für Spieler/KI, bestehende planare Kollisionen und Tore bleiben. Keine freie Flugphysik oder echten Rampen. CI ausstehend.

0.0.27: 18 Testgruppen, Windows-Export und Upload bestanden (Run 49426223360). 0.0.28: zwei Flachwasserzonen auf Pelagia, automatischer Hydro-Dart-Wasserstrahlmodus, fahrzeugabhängige Widerstands-/Handlingwerte, gleiche Motor- und Kollisionsregeln für KI und Spieler. Vorläufige flache Fahrmechanik ohne Auftrieb, Tiefwasser oder neue Strecken. CI ausstehend.

0.0.28: alle 19 Testgruppen, Windows-Export und Upload bestanden (Run 49426777046). 0.0.29: Gale-Phantom V06 besitzt auf allen Welten einen chassisgebundenen begrenzten Höhenregler mit vertikalem Kollisionssweep, 0,32m Normalhöhe und 0,16m auf Baryon. Keine Überlagerung mit Sprungimpulsen, eigener Flachwasser-Modusname. Dieselben Regeln für KI und Spieler, keine freie Flugbewegung oder neue Geometrie. CI ausstehend.

0.0.29: alle 20 Testgruppen, Windows-Export und Upload bestanden (Run 49427448374). 0.0.30: lokale Eis- und Tiefsandzonen auf Glacies/DESERT-01 mit unterschiedlichen Fahrwiderständen, Brems- und Gripfaktoren. Cryo-Fang und Dune-Viper behalten mehr Kontrolle. Gemeinsamer Motorpfad für Spieler/KI, keine Änderung der 144 Basisprofile oder Fahrerwerte. CI ausstehend; keine echten Dünen, Schneefall oder Wettereffekte.

0.0.30: alle 21 Testgruppen, Windows-Export und Upload bestanden (Run 49428008762). 0.0.31: Tiefschlammzonen auf Bog-Prime und nachwachsende Rankenfelder auf Mycelia. V03 behält mehr Traktion; bewegter V09 räumt ein Feld für alle Fahrer fünf Rennsekunden lang. Gemeinsame Motorlogik, Marker, Reset und Tests. Keine tatsächliche Einsinkphysik oder massive Dschungelobjekte. CI ausstehend.

0.0.31: alle 22 Testgruppen, Windows-Export und Upload bestanden (Run 49428487256). 0.0.32: Rubicon mit losen Schotterpassagen und begrenzten Sprungzonen samt einmaligem Landetempo-Verlust. Aethelgard mit geschwindigkeitsabhängiger Aquaplaning-Annäherung. Alle zwölf Welten haben nun mindestens eine lokale dynamische Mechanik auf derselben Greybox. Keine neuen Strecken, echten Rampen, Reifen-/Flüssigkeitssimulation oder Fahrzeugmodelle. CI ausstehend.

0.0.32: alle 23 Testgruppen, Windows-Export und Upload bestanden (Run 49428956235). 0.0.33: zwei individuelle Offensivprototypen V02 Cryo Twin Pulse und V05 Hydro Bow Pulse; schnell fliegende sichtbare Energieimpulse, eigene Spielwerte, gemeinsame Sweep-Kollision, Fahrerbonus und KI. Restliche zehn Fahrzeuge Arc-Pulse-Platzhalter. Keine finalen Waffenmodelle, Doppelläufe, weitere Spezialeffekte, Defensive oder Heckwaffen. CI ausstehend.

0.0.33: alle 24 Testgruppen, Windows-Export und Upload bestanden (Run 49429381808). 0.0.34: V03/V06/V11 mit eigenen Plasmaimpulsen, unterschiedlicher Kadenz, Stärke, Reichweite und sichtbarer Kugelgröße. Fünf individuelle Offensivprototypen, sieben Arc-Pulse-Platzhalter. Fahrerwerte, Fahrprofile und bisherige Laser unverändert. Keine Flächenwirkung, echten Doppelläufe, drehende Kanonen oder Heck-/Defensivsysteme. CI ausstehend.

0.0.34: 25 Testgruppen, Windows-Export und Upload bestanden (Run 49429790860). 0.0.35 Hotfix nach Nutzer-Hardwarebericht: Rennstart in 0.0.33 nicht möglich, Controller fokussiert Felder, ändert aber keine Auswahl. Menülayout explizit viewportfüllend, Startbutton direkt unter Feldern, kurze Hinweise, Details scrollbar. Rohereignisse: links/rechts Feld, hoch/runter Wert, A weiter/bestätigen, Start direkt, F5 direkt. Echte synthetische Viewport-Eingaben und Layouttest ergänzen bisherige Signalsimulation. CI und Hardwareabnahme offen. Keine Waffen-/Fahrphysikänderungen.

0.0.35: alle 26 Testgruppen und Windows-Export/Upload bestanden (Run 49430334083). 0.0.36: sichtbare direkte Maus-Pfeile neben allen drei Auswahlfeldern, letzter Feldfokus als Rückfall, F2-Menüdiagnose mit lokal erkannten Geräten, letzten Tasten-/Achsenereignissen, IDs und Startstatus; Startanforderung im lokalen Log. Zusätzliche Viewport-Tests für Pfeile, Diagnose, Fokusverlust und erneuten Start nach ungültiger Konfiguration. Keine Gameplay-Änderung; CI und physische Hardwareabnahme offen.

0.0.36: alle 26 Testgruppen und Windows-Export/Upload bestanden (Run 49431055285). 0.0.37: erweiterbare lokale MP3-Bibliothek Music neben EXE, automatische alphabetische Playlist, F6/F7, gleicher Player über Menü/Rennen. Sechs Nutzertracks separat als privates Paket, keine öffentlichen Audiodateien. CI/Hardwareabnahme offen, keine neue Waffen-/Fahrphysik.

## Hauptspiel: Karriere
Verbindliche Nutzerentscheidung 15.12.2026: fortlaufende Karriere mit Rennpunkten, Planetenqualifikation, neuen Fahrzeugen, Waffen und Motor-/Reifen-/Defensivupgrades. Freie Auswahl bleibt Entwicklungsmodus und spätere Grundlage für Netzwerk-Matches. Siehe [Karrieredesign](docs/CAREER_DESIGN.md). Aktuell noch nicht implementiert; 0.0.37-Laufzeit unverändert.

0.0.37: Audio-Testkorrektur erfolgreich, CI 49432481651. Erweiterter Nutzerkanon: Credits durch gegnerische Zerstörung und Wert-Pickups; Karrierepunkte nur Plätze 1–3; zufällige Reparatur-/Waffenlade-/Wert-Pickups je Rennen; Gegner nach 1s am Zerstörungsort. Siehe [Rennbelohnungen und Pickups](docs/RACE_REWARDS_AND_PICKUPS.md). Noch nicht implementiert.

0.0.38: CI der 0.0.37 einschließlich Audio bestanden (Run 49433024387). Nutzerentscheidung: Platzierungspunkte 10/9/8/0, vorläufig 50 je Welt. Isolierte Punkte-, Credit-Ledger- und In-Memory-Fortschrittslogik, einmalige Verbuchung, getrennte Modi, keine Rang-Credits. Noch nicht mit Rennen, Pickups, Respawn, Garage oder Save verbunden. CI ausstehend.

0.0.38: alle 28 Testgruppen und Windows-Export/Upload bestanden (Run 49434775598). 0.0.39: tatsächliche Projektil-Verursacherzuordnung bei Zerstörung, vorläufig 20 Credits im Test-Rennledger je Gegnerleben, keine Karriereauszahlung. Gegner in gewählten Rennen nach 1s exakt am Zerstörungsort wieder aktiv; Fahrzeugmesh verborgen, orange Wrackmarkierung und feste Kollisionshülle bleiben bis Respawn. Spieler und neutraler Testfixture behalten 2,5s, Schutz 1s unverändert. HUD zeigt Testcredits und Punkte-Vorschau. Neue Regression, CI offen. Pickups, Waffenladungen, Save, fertige Zerstörungseffekte und Hardwareabnahme offen.
