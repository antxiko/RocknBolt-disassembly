# Under the hood

## Rebuilding the ROM

The image is not distributed. With yours in the root as `rocknbolt.rom` (16,384 bytes, sha1 `1edabc3226648b54ae98d524b31f37ca47c8c88b`):

    make comprueba    # the sha256 of the dump
    make              # the listing, the byte for byte rebuild and the checks
    make test         # the tests (the ones on the game need gcc and an MSX BIOS)
    make web          # the pages, with Jekyll

The listing, the names and the comments are in Spanish.

## The figures

| | |
|---|---|
| bytes | 16,384 |
| of which, code | 10,344 |
| and data, named | 6,040 |
| unidentified bytes | 0 |
| instructions | 4,981 |
| commented instructions | 2,497 (50.1%) |
| routines and labels | 565 |

## The checks

**79 floors** of the game, from level 1 to 24, painted from the ROM and compared with the cartridge running: 0 bytes of difference.

The pace is measured on our emulator, not on an MSX.

## How it moves the girders

**They are not sprites**: they are part of the background. As they are tilted at 45 degrees, moving a girder one pixel is just **changing one diagonal at each edge** and painting the holes again (`invierte_diagonal`, 0xA508). What is in between is not touched.

## It uses nothing from the computer

The cartridge does not call the MSX's routines even once. It talks directly to the screen, the sound and the keyboard. And **the whole game runs inside the interrupt**, sixty times a second.

## The relatives

It has pieces in common with other Activision cartridges. Most of all Zenji, with 858 bytes: the sound program and the reading of the controls. With Pitfall! it is 125.

## The memory

| Zone | What is there |
|---|---|
| 0xE08E | the wage |
| 0xE091 | the level |
| 0xE098 | which girder is on each square |
| 0xE129 | the prizes left |
| 0xE139 | whether the level has a plan |
| 0xE15C | six clocks, one for each thing that moves |
| 0xE2B7 | the worker's height |
