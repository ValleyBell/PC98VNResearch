# Four･Nine D-SHELL ADV/Visual Novel engine

Research on the D-SHELL engine, which was used by "Angel☆Night \~Yamiyo o Kakeru Tenshi-tachi no Monogatari\~".

## Folder contents

- `DSHELL.EXE` disassembly: [original EXE](DSHELL.EXE) / [decompressed EXE](DSHELL.DEC.EXE) / [ASM file](DSHELL.asm) / [IDB database](DSHELL.idb)
- [archive unpacking and repacking tool](dlb_packer.py) for `ANIGHT_#.DLB` files
- [scenario format description](SceneFormat.txt) for `.DSR` files
- [scenario decompiler](ScenarioDecompile.py)
- [scenario compiler](ScenarioCompile.py)
- [English MTL patch](anight-en) (via Google Translate) for the game's prologue
- Python tool to convert a ANK font file (`ANK_FONT.BIN`) to an image: [ankfont2img.py](ankfont2img.py) (supports BMP/PNG/... through Pillow library)

## Notes

- The game supports ASCII text out-of-the-box. They ship with a file `ANK_FONT.BIN` with ASCII letters to work around the difficult-to-access ANK font ROM page.
  The ASCII mirror codes are not properly supported and will draw with 1 space after each character.
- The `.DLB` archives are encrypted by XORing all bytes with `FF`.
  The encryption applies to the whole file (TOC and stored files). Only the 4-byte file signature is unencrypted.  
  All data is uncompressed.
- Unlike Four-Nine's System-98 engine, D-SHELL does not support files being stored outside of the archives.
- The scripting language seems to be developed from scratch and doesn't resemble System-98 in any way.  
  There are a few concepts that seem to be inspired by System-98 though:
  - File names are encoded using a 1-byte drive ID, followed by the name.
  - You can load additonal "submodules". (Though unlike System-98, submodules here don't share the same address space.)
- The custom font graphics (`FNV1.FNT`) are stored in the same format as System-98 and can be converted to PNG using its [../four-nine_system98/font2img.py](font2img.py tool)
- The game comes with its own dump of the font used for single-byte characters. It can be found in `ANIGHT_B.DLB/ANK_FONT.BIN`.
  I assume this is to work around issues with getting data from the font ROM for the "ANK" page.
- internal palette format:
  - 2 bytes per colour, Little Endian
  - bit 0 (mask 0001h): "unused colour" flag (0 = load colour, 1 = keep previous colour)
  - bits 2..5 (mask 003Ch): blue
  - bits 7..10 (mask 0780h): red
  - bits 12..15 (mask F000h): green
- Gaogao 4 font:
  - an [image conversion of ANK_FONT.BIN](ANK_FONT.PNG)
  - an [image conversion of FNV1.FNT](FNV1_FNT.PNG)
  - a [JIS to Unicode mapping](Fnv1-Font.txt), for use with the scenario decompiler

## Bugs

- The game engine's ASCII/half-width support is a bit less developed than its full-width support and lacks a few features:
  - Slow typewriter drawing does not work. The text is always drawn instantly. (The game scripts never use the typewriter effect though - not even for full-width text.)
  - Disabling shadows does not work. It always draws both shadows.
- Game script bugs:
  - PR00.ASM
    - When the Grim Reaper appears and announces a visitor, you have two choices:
      1. 伯爵「そうか・・・すぐに戻ろう・・・・・・」 / Count: “I see... I'll return immediately...”
          - result: The count walks into the forest. (5 sentences of talk between count and grim reaper, then he reaches the castle)
      2. 伯爵「我が吸血鬼の城に来るとは、さぞかし度胸のある方だろう・・・」 / Count: “To come to my vampire castle, you must be quite brave...”
          - result: The count goes to the palace. (1 sentence, then he reaches the castle)
      
      Although there is a chance that this might be intended, I think that the answer given for the respective choice does the opposite of what was selected.
