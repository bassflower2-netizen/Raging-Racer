# Titelbild und Musik — Nutzerreferenzen
- Titelbild RaginRacertitel.webp, vom Nutzer am 15.12.2026 bereitgestellt, 2048 × 1152, 16:9, SHA-256 07296071d82011f9df63ac7022deb4c5501158b2c099d93b8992f2066ccefa32. Unveränderte Vorlage für den späteren Titelbildschirm; Text RAGING RACER / PLANETARY COMBAT RACING / 12 WORLDS • NO RULES • TOTAL CARNAGE.
- Bilddatei bleibt außerhalb des öffentlichen Repositorys, Weitergaberechte einschließlich dargestellter Personen und zugrunde liegender Assets vor öffentlicher Nutzung klären. Keine Titel- oder Markenfreigabe durch Aufnahme in diese Liste. Keine neue Grafik als Ersatz generieren.
- Nutzer hat am 15.12.2026 sechs eigene Songs als GameBlamer bereitgestellt. Musik zunächst für Titelmenü, Auswahl und Rennen getrennt einplanen; endgültige Zuordnung erst anhand der gelieferten Stücke. Rechte, Herkunft, Loop-Punkte, Lautheit und Exportformat bei Integration dokumentieren. Keine fremden Spielsoundtracks oder ungeprüften Samples.
- Titelbildschirm mit unverzerrtem Seitenverhältnis und lesbaren UI-Elementen planen; Musik-/Effektlautstärke separat regelbar. Titelbildintegration weiterhin offen.

## 0.0.37 — GameBlamer-Soundtrack
Sechs vom Nutzer als eigene Musik bezeichnete Original-MP3-Dateien (Stereo, 48 kHz; insgesamt 1099,032 s). Eingebettete Metadaten nennen Suno als Erzeugungsdienst. Keine öffentliche Weitergabe der Audiodateien oder privaten Metadaten vor Rechteprüfung; separates privates ZIP mit unveränderten Dateien und Credits. Nutzercredit: GameBlamer. Keine Zusicherung einer kommerziellen Lizenz.

| Titel | Dauer in s | SHA-256 |
|---|---:|---|
| Cybernetic Revolution | 190.032 | 330475fb479210bf8583e18783a191b0595b9c4e1c75390e86a7d3b02336fd5c |
| Rotterdam Resistance | 210.984 | ceaaaf764c6065ed85fc8be2d870446abf71fe172bc14ac7e0f8967f29c601b6 |
| Rave Machine | 181.584 | 24a83de5404d757115e4bf4d72a1df29246bca2106aef82f806532a53170b16b |
| The Bass Invaders | 183.624 | 6c92a0e67789c4397c7edfd60770c2194ae11a046c30048455eed4f1451070c2 |
| Acid Overdose | 192.864 | 51651e40ab08138c6902393f545aac9aa4df3169ed8119fd35373f3d6810881e |
| Welcome to Rave | 139.944 | d9fd4aa424d5d01687985d75944c7b8f6ebd6ba0646fd0d16fcd206b8cab4bde |

Music neben RagingRacer.exe (Editor: Projektordner Music) wird beim Spielstart nach MP3-Dateien durchsucht. Keine feste Titelanzahl, alphabetische Wiedergabe mit Wiederholung der Liste, F6 nächster Titel, F7 stumm/an. Ein nicht-räumlicher AudioStreamPlayer im GameShell bleibt zwischen Menü und Rennen erhalten. Standardlautstärke -12 dB als vorläufige Einstellung, keine Normalisierung der Originaldateien. Fehlender Ordner bedeutet Stille. Neue Songs durch Kopieren und Neustart; keine Code- oder Buildänderung. Erste Fassung gemeinsame Playlist, noch keine Zuweisung zu Titel/Rennen/Planeten, Shuffle, Lautstärkeregler oder tatsächliche Audiowiedergabeabnahme. API: https://docs.godotengine.org/en/4.5/classes/class_audiostreammp3.html
