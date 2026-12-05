# Angel☆Night - English MTL patch

This is a proof-of-concept patch that translates the prologue of the game from Japanese to English.

The translation was done using Google Translate, so it may read badly.

## Folder contents

### Scripts

- [0-unpack.bat](0-unpack.bat) - Unpack `DLB` archives. (These assumed to be placed in the parent directory.)
- [1-decompile.bat](1-decompile.bat) - Decompile all binary `DSR` scripts to `ASM` script text. (into `-JP` folders)
- [2-ASM-patches.bat](2-ASM-patches.bat) - Apply fixes to the `ASM` scripts.
- [3-dump-TSV.bat](3-dump-TSV.bat) - Dump all text from `ASM` scripts (from `-JP` folders) to `TSV` text files.
  These allow for easy editing and 
translation.
- [4-reinsertTSV.bat](4-reinsertTSV.bat) - Read the `TSV` files and insert them back into the `ASM` scripts.
  On the way, line breaks are inserted using the [tsvLineBreak.py](../../mime/tsvLineBreak.py) tool made for MIME.
  The translated scripts are written to `-EN` folders.
- [5-compile.bat](5-compile.bat) - Compile all `ASM` text scripts from `-EN` folders back to binary `DSR` format. This overwrites the existing scripts from the unpacked archives.
- [6-toHDI.bat](6-toHDI.bat) - Rebuild the `DLB` archives, then write them into the disk image `Angel Night_mod.hdi`. (The image is assumed to be placed in the parent directory.)
- [a456-re-all.bat](a456-re-all.bat) - Execute steps 4/5/6 in one go.

### Patches

- [pr00-fix.diff](pr00-fix.diff) - patch to fix a wrong selection result in one of the first scenes during the prologue

### Text dumps

- [menu-a.tsv](menu-a.tsv)
- [menu-d.tsv](menu-d.tsv)
- [demo-b.tsv](demo-b.tsv)
- [PR-a.tsv](PR-a.tsv)
- [PR-b.tsv](PR-b.tsv)

### Others

- [textbox-info.yaml](textbox-info.yaml) - text box data for the TSV dumper
