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
