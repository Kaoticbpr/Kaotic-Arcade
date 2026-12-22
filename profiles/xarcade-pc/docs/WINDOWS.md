# Windows 11 setup

> The installer is `profiles/xarcade-pc/install/windows/Setup.cmd` in this repo.

`install/windows/` is a complete, one-click installer. Full instructions: [README.txt](../install/windows/README.txt).

## In short
1. Download `Kaotic-Arcade-…-xarcade-pc.zip` from the [releases page](https://github.com/Kaoticbpr/Kaotic-Arcade/releases/latest),
   right-click it > **Extract All**, open `profiles\xarcade-pc\install\windows`, double-click **Setup.cmd**
   (if Windows says "Windows protected your PC": More info → Run anyway; allow the Visual C++ install).
2. It installs Visual Pinball X 10.9 (Beta 2, the build the arcade runs) + ES-DE into `C:\Pinball` and puts three shortcuts on the desktop:
   - **Start Pinball** – the ES-DE game menu
   - **Pinball Table Installer** – drag a table's downloads in, check the name, press INSTALL TABLE
   - **Pinball Display Mode** – switch between a sideways (landscape) and upright (portrait) TV
3. Add tables from [TABLES.md](../vpx/TABLES.md).

4. X-Arcade Arcade2TV-XR MAX: start one table with the rear right knob on **5**, quit, then run `Map-XArcade.cmd` from the
   [XR MAX section](../../xarcade-max/).

**Updating from kit 1.0?** Run the new Setup.cmd and answer Yes to the update. Tables and settings are kept, and the old VPX
stays in a folder next to the new one. Serum colorizations now need a `.cROMc` file (`.cRZ` no longer loads).

## Same as the Bazzite build
- Graphics: SMAA anti-aliasing, screen-space reflections, no supersampling, FPS counter off
- Black DMD (unlit dots off + black DMD glass)
- Backglass + DMD placed next to the table; table cameras are never changed (portrait mode uses each table's own
  cabinet view)

## Different on Windows
- **Haptic kit:** VPX can send table sounds to a second sound device by itself – see [HAPTICS.md](HAPTICS.md#windows).
  The filtered haptics for other pinball games and the loudness leveler are Linux-only.
- **Linux script fixes** ([LINUX-FIXES.md](LINUX-FIXES.md)) are not needed – Windows runs table scripts natively.
  The volume tips (machine volume via the coin door, per-table gain) apply to both.
