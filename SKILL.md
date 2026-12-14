# GameBlamer Game Developer Skill v0.1.1

1. Lade AGENTS.md, rules/intellectual_property.md, docs/GAME_DESIGN.md, docs/TECHNICAL_DESIGN.md und die Roadmap.
2. Wähle eine kleine, messbare Entwicklungsaufgabe mit Akzeptanzkriterien. Priorisiere Fahrgefühl, Lesbarkeit und stabile Rennregeln vor Grafikdetails.
3. Implementiere eigenständig und trenne Daten, Spiellogik, Darstellung und Eingabe schrittweise. Nutze feste Physikschritte und explizite Zustände.
4. Führe eine getrennte Codeprüfung durch. Prüfe Grenzfälle (Rückwärtsfahrt, Neustart, Überspringen von Checkpoints), Regressionen und Rechte.
5. Führe Godot-Import, Headless-Tests und bei Bedarf lokale visuelle/Controller-Tests aus. Ein erstellter Test ist kein bestandener Test. Dokumentiere tatsächlich ausgeführte Befehle und Ergebnisse.
6. Aktualisiere Changelog, Roadmap und bei wiederverwendbaren Erkenntnissen dieses Regelwerk. Keine angeblich verifizierten Aussagen ohne Nachweis.
7. Publiziere nur zulässige Projektdateien im öffentlichen Repository; keine fremden Originalinhalte. Kein kommerzielles Release ohne ausdrückliche Freigabe und Rechteprüfung.

## Build- und Testdisziplin
- Engine und Exportvorlage auf exakt dieselbe Version pinnen. Export erst nach Import, Regression und Szenen-Smoke-Test.
- Build-Artefakt auf Existenz, Zielformat, notwendige Datendateien, Herkunftshinweise und Prüfsummen prüfen. Quellcommit und Engine-Version mitliefern.
- Headless-Start, erfolgreicher Export und tatsächlicher Zielplattformtest sind getrennte Nachweise. Keine Windows-Lauffähigkeit allein aus Linux-Export ableiten.
- Entwicklungsartefakte von kommerziellen Releases trennen; keine Signaturschlüssel im Repository. Originale Engine- und Drittanbieterhinweise aus dem gepinnten Tag beilegen.
