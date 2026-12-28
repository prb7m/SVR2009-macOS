<p align="center"><img src="assets/banner.png" alt="SvR 2009 on macOS — native Apple Silicon, 60 fps, Metal" width="100%"></p>

<p align="center">
  <img alt="macOS" src="https://img.shields.io/badge/macOS-13.3%2B-black">
  <img alt="Apple Silicon" src="https://img.shields.io/badge/Apple%20Silicon-M1%2B-blue">
  <img alt="60 fps" src="https://img.shields.io/badge/60%20fps-Metal-red">
  <img alt="Bring your own ISO" src="https://img.shields.io/badge/bring%20your%20own-ISO-grey">
</p>

# SvR 2009 on macOS

Play **WWE SmackDown vs. Raw 2009** natively on an Apple Silicon Mac — no
emulator, no CrossOver, **60 fps** in fullscreen.

This builds [nefariousjosiah's SvR 2009 recomp](https://github.com/nefariousjosiah/WWE-SVR2009-RECOMP)
(with [native macOS support](https://github.com/prb7m/WWE-SVR2009-RECOMP))
from source on your Mac, using **your own Xbox 360 disc image**. The native
renderer runs through Vulkan → MoltenVK → Metal.

> This repo contains **no game files and no port files**. You need your own
> Xbox 360 disc of the game, ripped to an `.iso`. Please don't ask for or
> share disc images.

## Requirements

- Apple Silicon Mac (M1 or newer), macOS 13.3 or newer
- Xcode Command Line Tools (`xcode-select --install`)
- [Homebrew](https://brew.sh) — the installer uses it for `cmake`, `ninja`
  and `python`
- Your WWE SmackDown vs. Raw 2009 **Xbox 360** disc image (`.iso`, USA or
  Europe; title ID `54510826`, media ID `7AFA4596`, about 7.3 GB).
  PS3, Wii, PS2 and PSP versions won't work.
- Free disk space: aim for **25–35 GB** during the build. Afterwards the
  game folder is about 6.5 GB plus build leftovers you can delete.

## Install

```bash
git clone https://github.com/prb7m/SVR2009-macOS.git
cd SVR2009-macOS
./install.sh ~/Downloads/your-svr2009.iso
```

Optional second argument chooses where the game folder goes
(default `~/Games/WWE-SVR2009-RECOMP`):

```bash
./install.sh ~/Downloads/your-svr2009.iso ~/Games/SvR2009
```

Then open **SvR 2009** from Spotlight, Launchpad or `~/Applications`.

## What the script does

1. Installs build tools with Homebrew (`cmake`, `ninja`, `python`).
2. Clones the macOS fork of the recomp.
3. Fetches the pinned ReXGlue SDK, plume and XenosRecomp, applies the
   project's patches, and builds the SDK for `mac-arm64`.
4. Extracts your ISO and recompiles the game code locally.
5. Builds a slow shader-dump version and opens it so you can collect
   shaders once (see below).
6. Builds the native shader cache and the native Apple Silicon game.
7. Packages `~/Applications/SvR 2009.app`.

## The shader step (one time only)

The native renderer needs shaders collected from your own copy. The
installer opens a shader-dump build that uses the emulated GPU — around
**10 fps is normal** there. Play through the menus, start an exhibition
match, let the entrance play, then quit. A full dump is **497 shaders**.
After that, the native build runs at 60 fps.

## Why native, not CrossOver?

- The recomp's renderer already speaks Vulkan; on macOS that goes through
  MoltenVK straight to Metal. No Windows layer, no bottle, no translation
  of the whole game.
- Fullscreen is borderless (`SDL_VIDEO_MAC_FULLSCREEN_SPACES=0`), avoiding
  the black screen native macOS fullscreen Spaces caused unless the Dock
  was set to auto-hide.
- Tested on an M1 MacBook Air: 60 fps fullscreen at 2560×1440.

## Controls

A controller works as on the console. Keyboard and mouse are on from the
start; press **F1** in game for settings and controls, **F2** toggles the
FPS counter.

## Mods

Mods go in the `mods` folder inside the app:

```bash
mkdir -p ~/Applications/"SvR 2009.app"/Contents/MacOS/mods
```

Extract each mod into its own folder in there, then switch mods on or off in game with **F5**. A mod with its own save never touches yours.

### SVR09+ by yumboy11

1. Download `SVR09+_1.1_yumboy11.7z` from [yumboy11's SmackTalks thread](https://smacktalks.org/forums/topic/79023-smackdown-vs-raw-2009-mod-xbox-360-version-11-released/).
2. Extract it, then extract the `root.7z` inside it too:

```bash
brew install p7zip
MODS=~/Applications/"SvR 2009.app"/Contents/MacOS/mods
mkdir -p "$MODS"
7z x ~/Downloads/SVR09+_1.1_yumboy11.7z -o"$MODS"
7z x "$MODS/SVR09+_1.1_yumboy11/root.7z" -o"$MODS/SVR09+_1.1_yumboy11"
```

3. Launch the game. The corner says **1 mod on**; on first start it installs the mod's DLC and save itself.

Skip the Xbox 360 steps in the mod's guide (xdelta patching, resigning the save, installing DLC, unlocking licences) — the port does those itself.

## Troubleshooting

- **First entrance hitches briefly:** MoltenVK compiling pipelines. It
  smooths out immediately; previously used pipelines are pre-compiled in
  the background on later launches.
- **Black screen in fullscreen:** make sure you're launching the packaged
  app or `tools/macos/run.sh`, which set the borderless-fullscreen flag.
- **Build ran out of disk space:** free space and rerun `./install.sh` —
  completed steps are skipped. After a successful install you can delete
  your ISO, plus `third_party/`, `out/`, `generated/`, `sdk/` and `logs/`
  inside the game folder (about 1.9 GB). Keep `assets/` and `userdata/`.
- **Don't move the game folder** after installing: the app links to its
  `assets/`. If you do move it, rerun the installer with the new path.
- Problems with the game itself go to the
  [port's GitHub](https://github.com/nefariousjosiah/WWE-SVR2009-RECOMP);
  problems with the Mac setup go to this repo's issues.

## Status

Working and tested end-to-end on an M1 MacBook Air (macOS 27, Command Line
Tools only). Native macOS support is also proposed upstream in
[PR #25](https://github.com/nefariousjosiah/WWE-SVR2009-RECOMP/pull/25).
Reports from other Apple Silicon Macs welcome.

## Credits

The recomp is by [nefariousjosiah](https://github.com/nefariousjosiah),
built with the ReXGlue SDK. macOS Apple Silicon support was prepared by
Muse (Meta AI) and tested by prb7m. This repo only automates the macOS
setup. Not affiliated with THQ, Yuke's, WWE or Microsoft.
