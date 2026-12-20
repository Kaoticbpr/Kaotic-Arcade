RetroArch payload (TO FILL from the KaoticBPR mini PC)

files/       mirrors the RetroArch config folder. Everything in here is copied over the user's RetroArch folder
             (Linux Flatpak: ~/.var/app/org.libretro.RetroArch/config/retroarch, Windows: %APPDATA%\RetroArch, Mac:
             ~/Library/Application Support/RetroArch). Put per-game remaps at files/config/remaps/<Core Name>/<game>.rmp
             and per-core/per-game overrides at files/config/<Core Name>/... . Remaps use RetroPad buttons, so they
             work on every OS.
retroarch.cfg.linux.merge / .windows.merge / .macos.merge
             key = "value" lines merged into retroarch.cfg (hotkeys such as exit = Select+Start). Hotkeys store RAW
             button numbers, which differ between Linux (udev), Windows (xinput) and Mac, so keep one file per OS.
             Only list input/hotkey settings - never paths, video drivers or anything personal.
