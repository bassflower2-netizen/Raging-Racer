# Combat vertical slice — implementation specification v0.1
Status: initial prototype implemented in 0.0.13 after successful CI 49416204456. New regression and hardware verification pending. No original game data or assets used.

## First mechanic: Arc Pulse
A fictional industrial energy emitter installed on the car. A visible, short-lived energy packet moves forward in the horizontal plane. The driver must align the car; no automatic target lock. The initial prototype uses only original primitive geometry and emissive color. The eventual visual identity, naming and tuning are provisional.

| Parameter | Prototype hypothesis |
|---|---|
| Input | F / Xbox X (hold to repeat) |
| Cooldown | 0.6 s |
| Energy packet speed | 36 m/s (game-world units) |
| Range | 26 m |
| Shield capacity | 100 |
| Shield loss on hit | 18 |
| Ammunition | Unlimited in the first test slice |

A packet disappears on its first vehicle or barrier contact, or at maximum range. It cannot hit its owner. No wall penetration, blast area, auto-aim or inherited momentum in the first iteration. All racers have the same shield capacity. Shield depletion is recorded and clamped at zero; driving consequences, destruction and respawn are a separate later iteration. Player-only firing initially; opponents retain current driving behavior.

## Architecture
- Extend the existing typed RaceInput.Command with a fire flag; retain every existing axis, button, deadzone, fallback and active-device rule. Include deliberate firing activity in device selection, preserve existing merge/decode callers. No new mapping assumptions beyond the already established Xbox-compatible path.
- Separate ArcPulse combat controller, projectile state and per-racer shield state from track geometry and arcade motor.
- In the active race physics step, update cooldown and bounded projectile movement. Sweep between previous and current positions using the scene physics query, excluding the owning body's RID. Include wall and vehicle layers. Terminate on the nearest contact. A single projectile can apply damage at most once.
- Use scene-local state and original primitive visuals; explicitly free visuals on expiration/reset. Do not retain orphan projectile nodes across rounds.
- Keep combat disabled during countdown and after player finish. No damage or cooldown progression while the race is frozen. Reset clears projectiles, cooldown and all shield values. No changes to checkpoint logic or car collision response.

## Acceptance checks before a build
1. Existing input, collision, race and 60-second AI regressions still pass.
2. Holding fire obeys cooldown; released fire does not create packets. No firing before start or after finish.
3. Swept test hits a real vehicle even when a physics step spans it; owner excluded; barrier blocks a target behind it. Miss expires at range.
4. Exactly one shield deduction per hit; shield stays in [0,100], reset restores it.
5. Tests verify actual scene contacts as well as deterministic cooldown and damage math. Verify no remaining projectile visuals after reset.
6. HUD displays shield, cooldown readiness and hit confirmation. Keyboard and Xbox firing require separate practical tests; synthetic regression alone is not hardware evidence.

## Following iterations
A separate damage/disable/respawn lifecycle, AI firing with the same combat constraints, then the original risk-energy (Rage) mechanic and balanced counterplay. Do not implement all in one untested change. No external release or trademark clearance implied.

## Vehicle lifecycle prototype 0.0.14
Zero shield causes a temporary system shutdown rather than a physical explosion. The car remains solid, stationary and visibly marked at its last position for 2.5 seconds of active race time. It cannot drive, fire, gain checkpoints or be pushed while offline; contacts treat it as a static obstacle. Extra hits do not extend the timer. Automatic restart restores 100 shield at the same position, with 1 second of hit protection. Protection does not remove physical collision. No position advance or lap credit on restart. Countdown and finish freeze combat timers. Restart and protection timing are original provisional game-design values. Full race reset clears timers and counters. No AI firing yet. The earlier statement that zero shield has no driving effect applies only to 0.0.13.

## Vorrang des Nutzerkanons
Arc Pulse, identische Schildwerte und bisherige Parameter sind neutrale Testmechaniken, nicht die endgültige Bewaffnung aller Fahrzeuge. docs/VEHICLES_AND_WORLDS.md definiert je Fahrzeug die verbindliche offensive, defensive und Heckausrüstung. KI-Feuerlogik, Cooldowns und Effekte müssen künftig je Loadout konfigurierbar sein; individuelle Fähigkeiten schrittweise statt als ungetesteter Sammelpatch umsetzen.

## Fahrerwerte (kanonisch, noch nicht aktiv)
Offensive, Waffenstärke und Defensive aus docs/DRIVERS.md gelten dauerhaft auf jedem Fahrzeug. Vorgeschlagene separate Wirkung auf Feuerrate, Treffer-/Effektstärke und Schutzkapazität; vorläufig, keine doppelte Anwendung eines Bonus. Waffen bleiben fahrzeugspezifisch. Keine Änderungen der bisherigen Arc-Pulse-Regression durch die Datenaufnahme.

0.0.19: individual driver-based Arc-Pulse interval, rounded damage and shield capacity are implemented for all racers. Each racer has its own cooldown; a shot stores damage at launch. Recovery restores individual capacity. Direct neutral test uses original values. AI firing decisions are not implemented, only the shared per-racer API. New regression pending.

0.0.20: autonomous prototype AI uses the same forward Arc Pulse and per-driver parameters. First contact along the forward line within 20 game metres must be an eligible racer, including another rival; no steering correction or target lock. Protected, offline or finished targets block the shot decision. No autonomous firing in the neutral direct fixture. The range for AI decisions is a provisional game design parameter; full combat race testing and vehicle-specific equipment remain open.

0.0.25: environmental shield drain uses the common damage and shutdown path but does not increment weapon-hit counters. Driver defense remains capacity-only. Protection applies to both. See WORLD_HAZARDS.md.

## Erste individuelle Offensive 0.0.33
V02 Cryo Twin Pulse und V05 Hydro Bow Pulse sind eigene fiktive Arcade-Impulsprofile: Basisintervall 0,32/0,45 Spielsekunden, Schaden 10/14 Schildpunkte, Flugtempo 90/72 Spielmeter pro Sekunde, Reichweite 30/24 Spielmeter. Diese vorläufigen Parameter sind rein spielmechanisch und keine realen Waffenspezifikationen. Einzelne längliche farbige Energiebolzen, kein kontinuierlicher Strahl oder zwei separate Läufe. Fahrer-Offensive teilt Intervall, Waffenstärke skaliert Schaden gerundet, Defensive bleibt unveränderte Schildkapazität. Gemeinsame Projektil-Sweeps, Besitzer-/Wandprüfung, KI-Schussentscheidung, Schutz und Reset. KI behält vorläufig 20 Spielmeter Entscheidungsgrenze. Andere zehn Fahrzeuge Arc-Pulse-Platzhalter; keine neuen Spezialeffekte, Defensive oder Heckausrüstung. CI und praktische Balance offen.

## Plasma-Prototypen 0.0.34
Rein fiktive eigene Spielparameter: V03 Mire Heavy Plasma, V06 Gale Rotary Plasma, V11 Vacuum Twin Plasma. Basisintervall 0,95/0,22/0,55 Spielsekunden; Schaden 26/7/17 Schildpunkte; Spieltempo 32/65/56 und Reichweite 23/22/32 Spielmeter. Optische Kugelradien 0,36/0,15/0,26, ohne Kollisionsradiusänderung. Keine Flächen-/Überhitzungs-/Vakuum-Simulation, keine rotierenden oder doppelten Waffenmodelle. Fahrerbonus wie bisher, gemeinsame KI und Lifecycle. Laser V02/V05 und neutraler Arc-Pulse-Pfad unverändert; sieben weitere Chassis Platzhalter. Praktische Balance und CI offen.

## Karriere-Ausrüstung
Offensiv-, Defensiv- und Heckausrüstung werden später progressive Händler-/Upgrade-Angebote innerhalb der Karriere. Chassis-Kompatibilität, individuelle Signaturausrüstung und unveränderte Fahrerboni beachten. Freischaltung, Erwerb und Einbau trennen. Preise, Stufen und konkrete Effektwerte offen; keine neue Laufzeitmechanik. Siehe docs/CAREER_DESIGN.md.

## Neue verbindliche Lifecycle- und Ladungsanforderungen
Gegner-Respawn nach genau 1s aktiver Rennzeit am Zerstörungsort, ersetzt bisherigen 2,5s-Shutdown im Zielumfang. Bestehender Code unverändert. Abschuss-Credits mit eindeutiger Verursacherzuordnung; keine Karrierepunkte für Abschüsse. Zufällig platzierte Reparatur- und Waffenauflade-Pickups je Rennen; begrenzte Waffenladungen als vorgesehene Mechanik, konkrete Kapazitäten und Nachladeeffekte offen. Spieler-Respawn, Schutzdauer und Zustand bei Rückkehr noch nicht festgelegt. Siehe docs/RACE_REWARDS_AND_PICKUPS.md.

0.0.39: Gegner in ausgewählten Rennen genau 1s Offline, anschließende Wiederkehr am gespeicherten Ort mit vollem Schild und bisherigem 1s-Schutz. Orange solid reservierter Wrackplatzhalter, kein finales Explosionsmodell. Spieler/neutraler Fixture 2,5s unverändert. Projektil-Verursacherzuordnung per Index und RID, vorläufige Testcredits 20 pro bestätigtem gegnerischem Leben; keine Umwelt- oder Treffercredits. CI offen.
