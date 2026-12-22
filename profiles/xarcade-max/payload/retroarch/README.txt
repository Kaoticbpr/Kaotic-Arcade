RetroArch payload (from the KaoticBPR mini PC, 2026-12-20). Use the MAX on rear right knob 3 (2-player XInput):
it shows up as two Xbox 360 pads, which RetroArch reads with the controller profile below.

files/       copied over the user's RetroArch folder (Linux Flatpak ~/.var/app/org.libretro.RetroArch/config/retroarch,
             Windows %APPDATA%\RetroArch, Mac ~/Library/Application Support/RetroArch):
             autoconfig/sdl2/X-Arcade Xbox 360 Controller.cfg   button layout for the MAX pads (shown as "X-Arcade")
             config/remaps/FinalBurn Neo/*.rmp                  spinner/trackball games (Tempest, Tron, Arkanoid,
                                                                Centipede, Marble Madness ...): player 1/2 = mouse, so
                                                                the MAX trackball and spinners work
             config/remaps/Flycast/*.rmp                        Dreamcast/Naomi/Atomiswave fighters and others
retroarch.cfg.linux.merge
             hotkeys merged into retroarch.cfg (sdl2 driver): hold Select (side middle button) + Start (1P) = exit,
             Select + X = menu, Select + RB/LB = save/load state. Raw button numbers are per OS, so there is no
             Windows/Mac file yet.
