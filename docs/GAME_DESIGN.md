# Raging Racer – Game Design v0.1 (Entwurf)
## Festgelegt
Eigenständiges 3D-Arcade-Combat-Racing, Windows zuerst, isometrisch orientierte Kamera, eigener Code und eigene Inhalte. Öffentliches Entwicklungsrepository. Arbeitstitel vor Markenfreigabe.

## Vorgeschlagene kreative Richtung
Eine futuristische Motorsportliga auf zwölf extremen Welten gemäß verbindlichem Nutzerkatalog. Industrie- und Bergbaukomplexe sind mögliche Teilumgebungen, nicht alleinige Weltvorgabe. Lesbare, kantige Kampfwagen; markante Warnlackierungen und eigenständige Streckenarchitektur. Kein fremdes Franchise, keine übernommenen Namen oder Handlung.

## Kernschleife
Rennen vorbereiten → Fahrzeuge konfigurieren → fahren und taktisch kämpfen → Resultat → Belohnungen und neue Konfigurationen. Fokus auf Geschwindigkeit, kurze Entscheidungen und Überholmanöver. Vorgeschlagene Differenzierung: kontrollierbare Risikoenergie (Rage), die bei riskanten Manövern steigt und für offensive oder defensive Fähigkeiten genutzt werden kann. Die konkreten Regeln und Balancewerte werden unabhängig erprobt.

## Erster Vertical Slice
Eine eigene Industrie-Teststrecke, ein steuerbares Fahrzeug, drei Gegner, drei Runden, klarer Start/Ende/Neustart. Danach Kollisionsmodell, KI, Kampfmechanik, HUD und Audio. Erst dann hochwertige Fahrzeuge und Umgebung. Keine feste Zusage für Multiplayer oder Streckeneditor.

## Eigenständigkeitsprüfung
Alle Strecken, Fahrzeuge, Namen, UI, Musik, Effekte und Regeln in ihrer konkreten Ausgestaltung neu entwickeln. Keine fremden Assets oder Originaldaten als Implementierungsgrundlage. Neue Designs sind Vorschläge bis zum Nutzertest; kein Titel oder Design ist rechtlich freigegeben.

## Combat-Entwurf
Erste eigenständige Mechanik: Arc Pulse, ein fiktiver vorwärts gerichteter Energieimpuls mit sichtbarem Projektil und Abklingzeit. Erst Schildtreffer und Rückmeldung, danach Zerstörung, Wiedereinstieg, KI-Kampf und Rage. Vorläufige Regeln und Abnahmekriterien in docs/COMBAT_DESIGN.md; Umsetzung erst nach erfolgreicher KI-/Kollisionsregression.

## Verbindlicher Nutzerkanon (2026-12-15)
Die zwölf Fahrzeuge und zwölf Welten in docs/VEHICLES_AND_WORLDS.md ersetzen den offenen Fahrzeug-/Weltentwurf. Die Heimatwelt-Eignung und die individuelle Ausstattung sind zentral für Fahrzeugwahl und Rennstrategie. Alle übrigen konkreten Balancing- und Kampagnenregeln bleiben Vorschläge.

## Fahrerkanon (verbindlich)
Die zwölf Fahrer nach docs/DRIVERS.md bilden neben Fahrzeug und Planet eine eigenständige dritte Dimension der Rennstrategie. Alle sechs dauerhaften Bonus-/Maluswerte pro Fahrer gelten unabhängig vom Fahrzeug. Signaturfahrzeuge und Heimatwelten sind Hintergrund, keine Bindung. Fahrerwerte können fahrzeug-/umweltbedingte Nachteile ausgleichen oder verstärken. 1.728 theoretische Kombinationen; konkrete Komposition und Balancing getrennt entwickeln.
