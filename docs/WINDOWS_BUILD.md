# Windows x64 development build 0.0.8
This is an unsigned technical preview, not a commercial release. No installer or Godot editor required.
1. Open the Actions tab of the Raging-Racer repository and choose a successful main run.
2. Download the Raging-Racer-Windows-x64 artifact (GitHub login required). Extract the entire archive into one folder.
3. Keep RagingRacer.exe and RagingRacer.pck together. Run RagingRacer.exe. Review BUILD_INFO.txt for the source commit.
4. WASD / arrow keys to drive, Space for handbrake/drift, R to reset. Mapped Xbox-compatible gamepad: left stick or D-pad steering, RT accelerate, LT brake/reverse, A handbrake, Start reset. RB/LB alternate gas/brake; F2 toggles controller detail. Connect before launch, focus game window, wait for countdown, test RT/LT, stick and RB/LB. If still failing, send screenshot of live gamepad values and last event; use Windows joy.cpl to verify OS input. Hardware validation pending. Wait for the three-second countdown, then race three laps. Current position and finish position appear in the HUD. Report any start errors and screenshots; manual Windows tests are not yet completed.
The engine and third-party notices travel with the executable; keep them. The artifact expires after 14 days. No ARM64 native export yet; this build targets the Windows x64 development PC.
