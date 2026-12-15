# Windows x64 development build 0.0.16
This is an unsigned technical preview, not a commercial release. No installer or Godot editor required.
1. Open the Actions tab of the Raging-Racer repository and choose a successful main run.
2. Download the Raging-Racer-Windows-x64 artifact (GitHub login required). Extract the entire archive into one folder.
3. Keep RagingRacer.exe and RagingRacer.pck together. Run RagingRacer.exe. Review BUILD_INFO.txt for the source commit.
4. WASD / arrow keys to drive, Space for handbrake/drift, R to reset. Mapped Xbox-compatible gamepad: left stick or D-pad steering, RT accelerate, LT brake/reverse, A handbrake, Start reset. RB/LB alternate gas/brake; F2 toggles controller detail. Connect before launch, focus game window, wait for countdown, test RT/LT, stick and RB/LB. If still failing, send screenshot of live gamepad values and last event; use Windows joy.cpl to verify OS input. Basic Xbox steering and control confirmed in a real Windows user test of 0.0.8. Individual bindings, hotplug and other models remain unverified. Wait for the three-second countdown, then race three laps. Current position and finish position appear in the HUD. Report any start errors and screenshots; manual Windows tests are not yet completed.
The engine and third-party notices travel with the executable; keep them. The artifact expires after 14 days. No ARM64 native export yet; this build targets the Windows x64 development PC.

New in 0.0.9: three physics-driven opponents with different pace, avoidance and reverse recovery. Report if opponents get stuck or fail to complete laps. Controller implementation unchanged since the confirmed 0.0.8 fix.

0.0.10: larger grid spacing, traffic-aware passing lanes and extended physical-scene regression. The previous 0.0.9 export was blocked by a failed AI test. Use the latest successful run; 0.0.8 is the previously confirmed hardware baseline.

0.0.11: fixed the test script type inference error; same gameplay as 0.0.10. Additional parse preflight and AI trace logs. The 0.0.10 export was also blocked. Use 0.0.8 until the new run succeeds.

0.0.11 passed all CI checks and exported a Windows build. 0.0.12 adds two-way vehicle collision impulses and extended lap checks. Use 0.0.11 as latest confirmed build until 0.0.12 succeeds. No changes to the Xbox input code.

0.0.12 passed all CI checks including three laps for every rival in 60 s; Windows export succeeded. In 0.0.13, F / Xbox X fires Arc Pulse (hold to repeat). Observe shield and hit counters; zero shield does not disable a car yet. New controller button and visual combat effects need practical testing. Use 0.0.12 until new CI succeeds.

0.0.14: zero shield now causes a 2.5-second stationary shutdown, red indicator, full shield restart and 1-second hit protection. This is a system shutdown, not a destruction animation. Values provisional. No change to driving or firing bindings. New regression pending.

0.0.14 passed CI and exported a Windows build. 0.0.15 adds the canonical vehicle/world catalog and a provisional compatibility assessment; driving scene and bindings are unchanged. Vehicle selection, specialized driving and planetary tracks are not yet available.

0.0.16: select a vehicle and world in the garage menu, review the provisional fit and start the neutral test race. Escape / Xbox View returns to the menu. The choice is retained during the session, not saved to disk. Selected vehicle and planet are metadata only; specialized driving and tracks are not active. Keyboard/controller menu navigation requires practical verification.

0.0.17: choose Dune-Viper, Canyon-Wraith or Neon-Bastion on DESERT-01 or Rubicon to activate experimental handling. Menu and HUD identify the profile. All other combinations remain neutral. Models and geometry are unchanged; no specialized propulsion or weapon loadouts yet. Parameters are provisional; practical verification pending.

0.0.18: independently select one of twelve drivers, a vehicle and a world. Driver biography, strengths, weaknesses and bonuses are shown; bonuses are not yet active. Escape/View returns to the retained selection. No driving or weapon binding changes. New tests and export pending.

0.0.19: driver bonuses now apply in all menu-started races. Unsupported vehicle/world pairs use neutral prototype handling plus driver bonuses. Shield cap, pulse damage and interval are individual; rivals have their own driver stats but do not fire autonomously yet. Direct race fixture remains neutral. New tests pending.

0.0.20: AI rivals now fire Arc Pulse at opponents in menu-started driver races when the first contact straight ahead is an eligible racer. They use their own driver cooldown and damage; no change to driving or firing controls. Shot counts appear in HUD. The direct race fixture remains driving-only for AI. New regression and practical combat balancing pending.

0.0.21: six chassis (Dune-Viper, Cryo-Fang, Mire-Crusher, Magma-Breaker, Canyon-Wraith, Neon-Bastion) now have experimental planar handling on five surfaces (sand, ice, mud, volcanic ash, gravel). 30 specific pairs; all remaining choices retain neutral handling plus driver bonuses. The same test geometry and placeholder models remain. No actual lava damage, skid/track simulation or special propulsion yet. New tests pending.

0.0.21 export blocked by typed-array initialization error. 0.0.22 fixes the fallback without changing handling values. Use confirmed 0.0.20 until new CI succeeds.

0.0.22 passed CI and exported. 0.0.23 adds Acid-Runner, Gravity-Titan and Spore-Stalker and their three world profiles. 72 planar combinations, individual driver bonuses and AI chassis. No actual acid damage, vertical gravity physics or vegetation obstacles. Same greybox, provisional tuning. New CI pending.

0.0.24: all 12 vehicles on all 12 world handling profiles, with independent driver bonuses. Wet terrain, wind terrain and low gravity labels denote planar test parameters only. No actual water travel, hover, vertical gravity or additional tracks. Direct neutral fixture retained; new CI pending.

0.0.25: Vulcanis has orange heat zones, Corrosia green corrosion zones. Staying inside drains shields according to vehicle resistance; HUD shows exposure and environmental damage. Player and AI follow the same rules. No actual lava or acid fluid simulation, new geometry or control changes. New CI pending.

0.0.26: Aeolus has two marked wind zones with deterministic lateral gusts. Gale-Phantom is more stable, other chassis react differently. Same sweep and collision rules, no actual hover flight. New CI pending. Title artwork and music not yet included.

0.0.27: purple jump-zone markers on Baryon and Selene-V trigger bounded jumps at driving speed. Different gravity and specialist stabilization; HUD shows height and jump/landing counts. Same horizontal collision sweeps and race gates. No free flight, actual ramp meshes, or changed controls. New CI pending.

0.0.28: two blue shallow-water sections on Pelagia. Hydro-Dart automatically uses a water-jet handling mode; other vehicles wade through with additional resistance. Same controls, collisions and race gates. No buoyancy, deep water or wheel retraction models. HUD shows mode and entries. New CI pending.

0.0.29: Gale-Phantom rises automatically after countdown, on all worlds and with any driver. Baryon has a lower hover height. HUD indicates ANTIGRAV; shallow water uses HOVER WATER mode. Existing track boundaries remain. No free flight, gap crossing, final models or control changes. New CI pending.

0.0.30: two marked ice patches on Glacies and deep-sand patches on DESERT-01. Cryo-Fang retains more braking and grip on ice, Dune-Viper more speed on sand. All driver values and controls unchanged. Same geometry, no actual dunes or blizzards. New CI pending.

0.0.31: Bog-Prime has deep mud patches; Mycelia has regenerating vine patches. A moving Spore-Stalker clears a patch for all racers for five race seconds. Marker disappears while clear. No new controls, actual sinking, solid vegetation or new tracks. New CI pending.

0.0.32: Rubicon has loose gravel and purple bounded jump zones; Canyon-Wraith loses less speed on landing. Aethelgard has marked wet asphalt with increasing grip loss at higher speeds, Neon-Bastion retains more control. Same controls and greybox. No final tracks, actual ramps, rain or tyre fluid simulation. New CI pending.

0.0.33: Cryo-Fang and Hydro-Dart have individual fast energy bolt prototypes, composed with the selected driver's bonuses. AI uses the same loadout. F/X unchanged. Other ten vehicles retain Arc Pulse placeholders. No final twin mounts or rear/defense systems. New CI pending.

0.0.34: Mire-Crusher, Gale-Phantom and Zero-G Striker now have distinct plasma orb prototypes. Five individual weapon profiles; seven remaining placeholders. Same F/X controls, shield/recovery and driver bonuses. Orb size is visual only. New CI pending.

0.0.35 menu hotfix: Race Start button directly below the three pickers. D-pad/left stick left/right selects field, up/down changes value, A advances or confirms Race Start, Start launches from any picker. F5 starts directly on keyboard; mouse dropdowns retained. Esc/View returns from race. Report whether selection and launch work on physical hardware. CI pending. No gameplay changes.

0.0.36: direct previous/next mouse buttons beside all three pickers; controller controls unchanged. F2 toggles local menu diagnostics (connected gamepads, latest button/axis event, selected IDs, launch status). F5 still starts directly. On failure capture a screenshot with F2 enabled. Launch request logged locally. CI pending, physical hardware verification still needed.

0.0.37: optional local Music folder beside RagingRacer.exe. Copy MP3 files there and restart, no fixed number or new build. Music continues across garage/race; F6 next song, F7 mute/unmute. Missing folder is silent. Six GameBlamer songs in separate private ZIP, not in public artifact. CI and real audio/controller verification pending.

0.0.39: selected races show temporary test credits for confirmed opponent destruction (20 provisional credits each). Opponent returns after 1 second at the same location; orange solid wreck placeholder during downtime. Player still 2.5 seconds, existing 1-second protection. No career wallet/save, pickups or ammo limits yet. Finish shows placement points preview only. CI pending.

0.0.40: four gold value items (+15 test credits each) and four green repair crates (+35 shield maximum) at randomized road positions per attempt. Drive over them; rivals can collect too. Full shields leave repair items available. No ammo pickups yet. CI pending.
