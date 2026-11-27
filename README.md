# GA36-OS

Custom firmware for handhelds built on the **GA36-MB** board, based on [goodluckOS](https://github.com/CodeZombie/goodluckOS), with **Kennel** as the primary launcher.

> **Development build / beta.** This repository is not yet a hardware-certified release. The CI images are base images and are not independently bootable until the correct original vendor boot region is merged.

## Hardware targets

The build pipeline prepares four variants:

| SoC | Panel |
|---|---|
| Allwinner A23 | panel 1 |
| Allwinner A23 | panel 2 |
| Allwinner A33 | panel 1 |
| Allwinner A33 | panel 2 |

**A23 and A33 images are not interchangeable.** The two panel revisions also have different initialization requirements. Confirm the board and panel before installation.

## Interface: Kennel

Kennel v1.2.0 is the default interface. It includes the game carousel, favorites, recent games, game art, quick settings, file browser, statistics and battery history, plus the companion book reader, terminal, calculator, text editor and music player.

Kennel reads the existing .puppy application entries and ROM layout, so the GoodLuckOS emulator and port entries remain available. The original Puppy launcher is retained as a fallback: if Kennel exits with an error, Puppy starts.

Kennel is pinned as a Git submodule under third_party/kennel; its six ARMHF applications are rebuilt by GitHub Actions against the actual Buildroot root filesystem. The CI symbol check must pass before an image can be packaged.

## Ports, games and BIOS

The system layout supports the existing GoodLuckOS .puppy entries and HOME/roms/ports. Port packages may need their own game data. The repository does not include commercial ROMs, copyrighted BIOS dumps, or proprietary game assets; bring your own legally obtained files.

## Build

The GitHub Actions workflow builds:
1. The A23/A33 kernel and four device-tree variants.
2. The Buildroot root filesystem with glibc, SDL3, SDL3_ttf, ALSA and zlib.
3. Kennel against that root filesystem, checking its dynamic symbols.
4. The HOME overlay and four base disk images.

Run a build manually from the Actions tab with workflow_dispatch. Tags matching base-v* run CI and publish a **pre-release of base images** after all jobs pass; these assets are explicitly marked as not flashable.

## Important: preparing a bootable SD image

The raw CI images deliberately do not contain the vendor's proprietary first 128 MiB boot region. They are **not ready to write directly to an SD card**.

To prepare a bootable image, the official [GoodLuckOS Firmware Builder / Hardware Identifier](https://codezombie.github.io/goodluckOS/download.html) requires the original stock-card image from the same GA36-MB device (at least the first 128 MiB) and the matching base image. It combines the board's boot data with the base image. Select the correct A23 or A33 build and the correct panel variant. Never flash a base image by itself.

Use a spare microSD card. Keep the original card untouched.

## Source and licenses

- [goodluckOS](https://github.com/CodeZombie/goodluckOS): GPL-2.0; its kernel, Buildroot and GA36-MB support form the firmware foundation.
- [Kennel](https://github.com/rincewindcz/kennel): MIT; its original license is included with the integrated application.
- Third-party libraries, themes, icons and fonts retain their original licenses.

This project preserves upstream license and copyright notices. It does not redistribute proprietary vendor boot data.

