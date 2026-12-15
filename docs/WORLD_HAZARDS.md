# Umweltgefahren — Prototyp 0.0.25
Zwei sichtbar eingefärbte lokale Testzonen auf der bestehenden Strecke, nur P04 Vulcanis und P07 Corrosia. Kreisradius 3,2 Spielmeter; Mittelpunkte an Track-Index 20 und 52, jeweils 2 m zur Seite versetzt. Kein neues Streckenlayout, keine Kollision oder physische Flüssigkeit. Beurteilung anhand des Fahrzeugmittelpunkts am Ende eines Physikticks; keine doppelte Wirkung überlappender Zonen. Stationäre Fahrzeuge bleiben exponiert.
| Umwelt | Grundschaden/Sekunde | Fahrzeug | Effektiver Schaden/Sekunde |
|---|---:|---|---:|
| Hitze | 12 | Magma-Breaker | 3 |
| Hitze | 12 | Dune-Viper | 6 |
| Korrosion | 16 | Acid-Runner | 4 |
| Korrosion | 16 | Mire-Crusher | 10,4 |
Andere Fahrzeuge erhalten den jeweiligen Grundschaden. Alle Zahlen sind eigene vorläufige Spielwerte, aus den qualitativen Spezialisierungen des Nutzerkanons abgeleitet, keine finalen Balancingwerte. Fahrerbonus Defensive wirkt weiterhin ausschließlich über Schildkapazität, kein zusätzlicher Resistenzfaktor.
Bruchteile des Schadens werden während zusammenhängender Exposition akkumuliert; Austritt, Offline-Status, Schutz und Reset löschen den Rest. Gemeinsame Schadens-/Shutdown-Logik, individuelle Schildkapazität und Wiederanlaufschutz für alle Teilnehmer; keine Waffentreffer zählen. Countdown und Spielerfinish stoppen Exposition. Nach einem Neustart in einer Zone kann nach Schutzablauf erneuter Schaden entstehen. Bei großen Zeitschritten keine exakte zeitliche Integration von Ein-/Austritt oder Schutzwechsel; regulärer 60-Hz-Physiktick maßgeblich. KI weicht Zonen noch nicht absichtlich aus.
Nächste Abnahme: praktische Sichtbarkeit, Ausweichlinie, vollständige Rennen unter Beschuss, gefahrenabhängige KI-Wege. Weitere Weltmechaniken und echte Spezialantriebe separat.

## Aeolus 0.0.26
Zwei lokale Windzonen (Track-Index 20 und 60, Radius 7,5 Spielmeter). Gewicht linear vom Zentrum zum Rand, keine Stapelung. Wind global +X, Stärke 2,8 ± 1,4 Spiel-m/s² mit Periode 4 s; nur Projektion quer zur Chassisrichtung. Empfindlichkeit V06 20 %, V08 55 %, V04 75 %, sonst 100 %. Vorläufige eigene Spielwerte. Nach Motordämpfung und vor Kollisionssweep anwenden, Gesamttempo begrenzen; kein direkter Vorwärtsschub. Wind folgt Rennzeit; Countdown/Finish und Offline-Zustand respektiert. Kein Schildschaden, keine Höhenphysik, keine aktive Wind-Ausweich-KI. Blaue Markierungen zeigen Zonenmitten; keine genaue Randdarstellung. CI und praktische Balance offen.
