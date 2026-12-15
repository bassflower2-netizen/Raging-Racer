# Prüfstand 0.0.35
- 0.0.2: Run 49411064647 erfolgreich (Import, Rundenregression, Headless-Start).
- 0.0.3: Run 49411549406 erfolgreich (zusätzlich Windows-x64-Export und Artefakt-Upload).
- 0.0.4: Run 49411779149 erfolgreich (zusätzlich Fahrdynamikregression).
- 0.0.5: Run 49412119152 erfolgreich (zusätzlich Kollisionsregression).
- 0.0.6: Run 49412425677 erfolgreich (zusätzlich Eingaberegression).
- 0.0.7: Run 49413047610 erfolgreich (zusätzlich RaceDirector-Regression).
- 0.0.6: Nutzer meldet keine Xbox-Steuerung unter Windows. Ursache unbestätigt; synthetische Tests bestanden zuvor.
- 0.0.8: Run 49413501926 erfolgreich; Controller-Hotfix-Regression und Windows-Export bestanden. Praktische Rückmeldung: Xbox-Steuerung funktioniert jetzt. Ursächliche Einzeländerung nicht isoliert.
- Windows-Start und grundsätzliche Xbox-Steuerung in 0.0.8 praktisch bestätigt. Keine getrennte Abnahme jeder Taste, Verbindungsmethode, Hotplug-Funktion oder weiterer Controller-Modelle; visuelle Qualität und Fahrgefühl nicht systematisch abgenommen. Gegner nutzen seit 0.0.9 das gemeinsame Fahrmodell; zuverlässige Mehrfahrzeug-Recovery, vollständige Ergebnisliste und Abkürzungsfreiheit offen. Ranking zwischen Toren ist eine Näherung.
- Keine fremden Spielassets oder Originaldaten. Markenprüfung und juristische Freigabe offen.

- 0.0.8 Dokumentationscommit 26df1843: Run 49413977094 erfolgreich.
- 0.0.9: KI-Code und Integration statisch geprüft; isolierte Rundensimulation und Szenenbewegungstests erstellt. CI Run 49414671431 fehlgeschlagen: FAIL: rival advances in physical scene. Bisherige Tests und isolierte KI-Runde ohne Fehler; Windows-Export übersprungen.

- 0.0.10: Ausweichfreiraum und Startabstand korrigiert, bisherige 3-s-Schwelle erhalten, 15-s-Mehrfahrzeugtest mit Gatefortschritt und Diagnose hinzugefügt. CI 49415582110 fehlgeschlagen: Typinferenzfehler im KI-Test; fünf vorherige Testgruppen bestanden. KI-Korrektur nicht dynamisch bewertet. Ursächliche Einzeländerung nicht nachgewiesen. Keine Impulsübertragung oder Waffen hinzugefügt. Controller unverändert.

- 0.0.11: Testtypisierung, Parse-Preflight und begrenzte KI-Diagnose ergänzt; ursprüngliche Akzeptanzkriterien unverändert. CI 49415817621 erfolgreich; Parse-Preflight, 15-s-KI-Test, übrige Regressionen, Szenenstart, Windows-Export und Artefakt-Upload bestanden.

- 0.0.11 Messwerte nach 15 s: KI 0 = 73.127 m, nächstes Tor 3, 2 Recoveries; KI 1 = 203.575 m, Tor 0; KI 2 = 229.508 m, Tor 0; noch keine abgeschlossenen Runden in diesem Szenentest.
- 0.0.12: Paarimpulse, echte Kontaktprüfung, Reset und 60-s-Langzeitregression: CI 49416204456 erfolgreich; Windows-Export bestanden. Bisherige 3-s- und 15-s-Schwellen bleiben aktiv. Spieler ohne Fahrinput ist durch Stöße beweglich. Keine vollständige Mehrfahrzeug-Abnahme; Xbox-Code unverändert.

- 0.0.12: nach 60 s 693.577 / 773.123 / 842.207 m Fahrstrecke, je drei gültige Runden, keine Recoveries. Ein Szenario ohne Spielerfahrbefehle; kein allgemeiner KI-Nachweis.
- 0.0.13: Arc Pulse, Input-Erweiterung und Szenenregression: CI 49416748850 Regression und Windows-Export bestanden; Artefakt-Upload bei erster Prüfung laufend. Bestehende Fahrbelegung bleibt erhalten; F/X sowie Effekte noch nicht praktisch abgenommen. Null Schild hatte in 0.0.13 noch keine Fahrwirkung.

- 0.0.14: CI 49417155987 erfolgreich; acht Testgruppen, Windows-Export und Upload bestanden. Kein Nachweis praktischer Kampfqualität oder KI-Kampf. Keine Änderung der Eingabebelegung.

- 0.0.15: Katalog aus Nutzerkanon statisch abgeglichen, 12+12 IDs und 144 Paarungen bei Erstellung geprüft; GDScript-Katalogregression noch ausstehend. Qualitative Eignung ist Hypothese, keine gemessene Leistung; keine neuen spielbaren Fahrzeuge oder Welten.

- 0.0.15: neun Testgruppen und Windows-Export/Upload bestanden (Run 49419081091).
- 0.0.16: Auswahlmenü und Szenenübergänge statisch geprüft; automatisierte Regression erstellt, CI ausstehend. Keine reale Menünavigation oder Grafikabnahme. Neutrale Rennphysik und Waffen unverändert.

- 0.0.16: zehn Testgruppen, Windows-Export und Upload bestanden (Run 49419502446).
- 0.0.17: Fahrprofil-, Oberflächen-, Massen- und Szenenintegration statisch geprüft; neue Regression ausstehend. Vorläufige Werte, kein praktisches Balancing und keine vollständige 144-Paar-Abnahme.

- 0.0.17: Run 49419929387 erfolgreich; elf Testgruppen und Windows-Export/Upload bestanden. Fahrprofil-Praxistest weiterhin offen.
- Fahrerkanon: zwölf eindeutige IDs und sechs Werte pro Fahrer statisch geprüft; noch kein Laufzeitcode, keine Fahrerregression oder neue Spielversion. Keine neuen Spielassets.

- 0.0.18: Fahrerdaten gegen 72 kanonische Prozentwerte bei Erstellung statisch geprüft; Laufzeitkatalog und Menü-/Szenenänderungen implementiert. Neue Regression und Export ausstehend. Fahrerwahl ist Metadaten; Boni und KI-Fahrerprofile noch nicht aktiv. Menünavigation und Layout nicht praktisch abgenommen.

- 0.0.18: CI 49422203936 vollständig erfolgreich.
- 0.0.19: Komposition, individuelle Kampfparameter und Szenenanbindung statisch geprüft; neue Regression ausstehend. 72 spezifische und 1656 neutrale Tripel mathematisch testbar; keine Rennabnahme aller Kombinationen oder praktischer Hardwaretest. KI-Feuerentscheidung nicht aktiv.

- 0.0.19: CI 49422637094 erfolgreich, 13 Testgruppen und Windows-Export/Upload bestanden.
- 0.0.20: KI-Kampf-Code und neue Szenenregression statisch geprüft; CI ausstehend. Bestehende isolierte Fahr-/Schussfixtures erhalten. Keine vollständige Kampf-Rennabnahme, keine praktische Hardwareprüfung, keine fahrzeugspezifischen Waffen. Parameter für KI-Entscheidung vorläufig.

- 0.0.20: CI 49423158583 erfolgreich, 14 Testgruppen, Windows-Export und Upload bestanden.
- 0.0.21: 30 explizite Fahrpaare, 360 spezifische Fahrertripel/1368 neutrale Basis, neue Oberflächenregression statisch geprüft; CI ausstehend. Kein Nachweis praktischer Fahrqualität, Spezialantriebe oder kompletter Kampfrunden. Kanonische Fahrerwerte unverändert.

- 0.0.21: CI 49423702841 fehlgeschlagen, SCRIPT ERROR main.gd:174 bei Array[String]-Zuweisung. Runden und Motor bestanden; Kollisionstest-PASS durch Laufzeitfehler ungültig. Oberflächenregression nicht erreicht, kein Export.
- 0.0.22: typisierten Fallback korrigiert, neutrale und nicht unterstützte Szeneninitialisierung als zusätzliche Tests aufgenommen; alte Akzeptanzkriterien erhalten. Statisch geprüft, CI ausstehend.

- 0.0.22: CI 49423974907 erfolgreich, 15 Testgruppen und Windows-Export/Upload bestanden.
- 0.0.23: 72 Profile, 864 spezifische und 864 neutrale Fahrertripel; Wertebereich, alte 30 Paare und ausgewählte Heimatweltvergleiche bei Erstellung statisch geprüft. Erweiterte Laufzeitregression ausstehend. Keine praktische Balanceprüfung oder Spezialantriebsabnahme.

- 0.0.23: alle 15 Testgruppen, Windows-Export und Upload bestanden (Run 49424362294).
- 0.0.24: 144 Fahrprofile und 1728 Fahrertripel statisch geprüft, alte 72 Paare unverändert. Laufzeitregression, Export und praktische Balance noch ausstehend. Keine echte Spezialtraversierung, neue Strecken oder Modelle.

- 0.0.24: CI 49424749824 erfolgreich, 15 Testgruppen und Windows-Export/Upload bestanden.
- 0.0.25: Umweltzonen, Resistenz, Zeitakkumulation, gemeinsame Shutdown-Logik und separate Zähler statisch geprüft; neue Modell-/Szenenregression ausstehend. Keine visuelle Abnahme, vollständigen Kampfrennen oder KI-Ausweichprüfung.

- 0.0.25: alle 16 Testgruppen, Windows-Export und Upload bestanden (Run 49425274435).
- 0.0.26: Windfunktion, Szenenintegration und neue Regression statisch geprüft; Laufzeit/Export ausstehend. Keine visuelle oder praktische Balanceabnahme, keine neue Flug-/Höhenphysik. Titelbild nur dokumentiert.

- 0.0.26: alle 17 Testgruppen, Windows-Export und Upload bestanden (Run 49425757667).
- 0.0.27: begrenztes Höhenmodell, Chassis-Stabilisierung und Szenenintegration statisch geprüft; Laufzeitregression/Export ausstehend. Keine visuelle Abnahme, tatsächliche Rampengeometrie, volle Flug-/Vertikalkollision oder Balanceprüfung.

- 0.0.27: CI 49426223360 erfolgreich, 18 Testgruppen und Windows-Export/Upload bestanden.
- 0.0.28: Flachwasserlogik, unveränderte Basisparameter und gemeinsame Motoranbindung statisch geprüft; neue Regression/Export ausstehend. Keine praktische Balance, visuelle Abnahme, Tiefwasserfahrt oder Auftrieb.

- 0.0.28: CI 49426777046 erfolgreich, 19 Testgruppen und Windows-Export/Upload bestanden.
- 0.0.29: Höhenregler, exklusiver Vertikalmodus und Szenenanbindung statisch geprüft; Laufzeitregression/Export ausstehend. Kein Nachweis freier Flugbewegungen, Abgrundtraversierung, vollständiger Rennen oder praktischer Balance.

- 0.0.29: CI 49427448374 erfolgreich, 20 Testgruppen und Windows-Export/Upload bestanden.
- 0.0.30: lokale Geländeparameter, gemeinsame Motoranbindung und Default-Driftfaktor statisch geprüft; Laufzeitregression/Export ausstehend. Keine visuelle Abnahme, praktische Balance, tatsächliche Dünen oder Schnee-/Sichtsimulation.

- 0.0.30: CI 49428008762 erfolgreich, 21 Testgruppen und Windows-Export/Upload bestanden.
- 0.0.31: P03/P09, Regrowth, geteilte Öffnung, Marker- und Reset-Anbindung statisch geprüft; neue Laufzeitregression/Export ausstehend. Keine visuelle Abnahme, praktische Balance, Einsinken oder massive Vegetationsobjekte.

- 0.0.31: alle 22 Testgruppen, Windows-Export und Upload bestanden (Run 49428487256).
- 0.0.32: zwei weitere Weltprofile, Interpolation, einmalige Landedämpfung und Szenenanbindung statisch geprüft; Laufzeitregression/Export ausstehend. Keine visuelle Abnahme, reale Rampen, Wetter-/Reifensimulation oder vollständige Kampf-Rennbalance.

- 0.0.32: alle 23 Testgruppen, Windows-Export und Upload bestanden (Run 49428956235).
- 0.0.33: zwei eigene Waffenprofile, unveränderte neutrale Basis, Fahrerkomposition und Szenenanbindung statisch geprüft; Laufzeitregression/Export ausstehend. Keine visuelle Abnahme, praktische Kampf-Balance oder vollständige Ausrüstung aller Fahrzeuge.

- 0.0.33: alle 24 Testgruppen, Windows-Export und Upload bestanden (Run 49429381808).
- 0.0.34: drei Plasma-Profile und Kugelgrößen statisch geprüft, bestehende Testfälle erhalten, zusätzliche Modell-/Szenenregression ausstehend. Keine visuelle Abnahme, praktische Kampf-Balance oder fertige Waffenmodelle.

- 0.0.34: CI 49429790860 erfolgreich, 25 Testgruppen und Windows-Export/Upload bestanden.
- Nutzerbericht 0.0.33: Rennstart nicht möglich, Controller fokussiert nur Felder; bisherige Signaltests deckten physische UI-Bedienung und Layout nicht ab. 0.0.35: Layout-/Viewport-Eingabetests ergänzt. CI und echte Windows-Hardwareabnahme ausstehend, genaue ursprüngliche Ursache nicht reproduziert.

- 0.0.35: CI 49430334083 erfolgreich, 26 Testgruppen einschließlich Viewport-Eingabe, Windows-Export und Upload bestanden. Hardwarebericht noch nicht auf physischem Gerät nachgetestet.
- 0.0.36: direkte Auswahlpfeile, F2-Diagnose, Fokusverlust und Start-Retry statisch geprüft; erweiterte Laufzeitregression/Export ausstehend. Physische Windows-Abnahme fehlt weiterhin.

- 0.0.36: alle 26 Testgruppen, Windows-Export und Upload bestanden (Run 49431055285). Physischer Controller weiterhin nicht bestätigt.
- 0.0.37: Soundtrack-Scan, Runtime-MP3-Loader, Playlistwechsel, Mute, Shell-Persistenz, Erweiterung und fehlender Ordner statisch geprüft; CI ausstehend. Testsignal simuliert Titelende, kein echter Hörtest auf Windows. Nutzertracks nicht in CI.

- 0.0.37: Run 49431812965 fehlgeschlagen: ungültige Base64-Testfixture, dadurch leere MP3-Testdateien. Vorherige 26 Testgruppen bestanden. Korrektur: 504-Byte-Hex-Fixture mit Längenprüfung. Erneute Regression und Export ausstehend; reale Audiowiedergabe weiterhin unbestätigt.

- 0.0.37: korrigierte Audio-Regression CI 49432481651 erfolgreich; reale Menü-/Audiowiedergabe auf Windows weiter offen. Neue Rennbelohnungen/Pickups/Respawn ausschließlich dokumentiert, noch keine Laufzeittests dafür.

- 0.0.37: CI 49433024387, 27 Gruppen und Export bestanden.
- 0.0.38: isolierte Punkte-/Ledger-/Fortschrittsregression ergänzt, CI offen. Physische Menü-/Audioabnahme weiterhin offen; keine tatsächliche Karriere-Rennabnahme.

- 0.0.38: CI 49433559113 scheiterte vor Ausführung der Regression an untypisiertem Array-Zugriff in test_career_rewards.gd. Expliziter int-Typ korrigiert; erneute vollständige Regression ausstehend.

- 0.0.38: korrigierte Regression 49434775598 erfolgreich, 28 Gruppen und Windows-Export/Upload.
- 0.0.39: Abschuss-/Respawn-Szenen- und Modellregression ergänzt, statisch geprüft; CI ausstehend. Ausgewählte Gegner 1s, Spieler/neutral 2,5s. Keine echte Hardware-/Audio-/Karriereabnahme, kein finales Wrack-/Explosionsmodell.

- 0.0.39: CI 49435291211 erfolgreich, 29 Testgruppen und Windows-Export/Upload.
- 0.0.40: neue Pickup-Modell-/Szenenregression, statische Prüfung; CI und physische Hardware-/Audioabnahme offen.

- 0.0.40: 30 Gruppen und Export/Upload bestanden (49435854834).
- 0.0.41: 31 Gruppen und Export/Upload bestanden (49436597570).
- 0.0.42: neue KI-Pickup-Regression, statische Prüfung; CI und Hardwareabnahme offen.
