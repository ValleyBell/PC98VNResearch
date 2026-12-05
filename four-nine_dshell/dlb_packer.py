#!/usr/bin/env python3
# D-SHELL (four-nine/Yuki Narita) Archive (Un-)Packer
# Written by Valley Bell, 2026-11-20
import sys
import argparse
import struct
import pathlib

"""
D-SHELL DLB Archive Format
--------------------------
4 bytes - "DLB" + 1Ah
8 bytes - unused (sometimes 00h, sometimes 0FFh)
4 bytes - file offset of first file data (absolute, Little Endian)
?? bytes - file list (10h bytes per file)
?? bytes - file data

File Entry:
0Ch bytes - file name (padded with spaces)
4 bytes - file length (Little Endian)

Except for the file signature, all contents of the archive is encrypted.
Encryption is done by XORing all bytes with 0FFh. (or just inverting all bits, see x86 NOT instruction)
XORing with 0FFh again reverses the process.

The file list seems to be terminated by an entry that consists of just 00s.
"""

def encrypt(data: bytes) -> bytes:
	return bytes([a ^ 0xFF for a in data])

def decrypt(data: bytes) -> bytes:
	return bytes([a ^ 0xFF for a in data])

def arc_extract(config):
	basepath = config.file_path

	with config.arc_file.open("rb") as fArc:
		# read header
		hdr = fArc.read(0x10)
		if hdr[0:4] != b"DLB\x1A":
			print(f"Not a D-SHELL DLB file: {catpath}", file=sys.stderr)
			return 1

		tocEndPos = struct.unpack_from("<I", decrypt(hdr), 0x0C)[0]
		
		tocData = decrypt(fArc.read(tocEndPos - fArc.tell()))
		pos = 0x00
		fpos = tocEndPos
		fileToc = []
		while pos < len(tocData):
			if tocData[pos+0x00] == 0x00:
				break
			fname_b = tocData[pos+0x00 : pos+0x0C]
			fname_b = fname_b.rstrip(b' ')	# strip trailing spaces
			fname_s = fname_b.decode("Shift-JIS")
			flen = struct.unpack_from("<I", tocData, pos+0x0C)[0]
			fileToc.append((fname_s, fpos, flen))
			fpos += flen
			pos += 0x10
		
		basepath.mkdir(parents=True, exist_ok=True)
		with (basepath / "_fileList.txt").open("wt") as fTxt:
			fTxt.write("#filename\n")

			for (fileID, tocEntry) in enumerate(fileToc):
				(fTitle, fpos, flen) = tocEntry
				print(f"File {1 + fileID:3}: {fTitle:12} - pos 0x{fpos:06X}, len 0x{flen:04X}")
				with (basepath / fTitle).open("wb") as fOut:
					fTxt.write(f"{fTitle}\n")
					fArc.seek(fpos)
					fdata = decrypt(fArc.read(flen))
					fOut.write(fdata)

	print("Done.")
	return 0

def arc_create(config):
	catpath = config.arc_file.with_suffix(".CAT")
	libpath = config.arc_file.with_suffix(".LIB")
	basepath = config.file_path.parent

	fileToc = []
	with config.file_path.open("rt") as fTxt:
		for (lid, line) in enumerate(fTxt):
			line = line.strip()
			if len(line) == 0 or line.startswith('#'):
				continue	# ignore empty lines and comments
			litems = line.split('\t')
			if len(litems) < 1:
				continue

			# [file name, flags, pos, len]
			fileToc.append([litems[0], 0x00, -1, -1])

	print("Packing {} {} ...".format(len(fileToc), "file" if len(fileToc) == 1 else "files"), flush=True)

	fileCount = len(fileToc)
	tocData = bytearray((fileCount + 2) * 0x10)
	tocPos = 0x00

	filePos = len(tocData)
	struct.pack_into("<I", tocData, 0x0C, filePos)	# file data start offset
	tocPos += 0x10

	for fInfo in fileToc:
		inputPath = basepath / fInfo[0]

		fname_b = fInfo[0].encode("Shift-JIS")
		if len(fname_b) > 0x0C:
			fname_b = fname_b[0x00:0x0C]
		fname_b = fname_b.ljust(0x0C, b' ')	# pad up to 0x0C bytes

		fInfo[2] = filePos
		fInfo[3] = inputPath.stat().st_size
		filePos += fInfo[3]

		tocData[tocPos+0x00 : tocPos+0x0C] = fname_b
		struct.pack_into("<I", tocData, tocPos+0x0C, fInfo[3])
		tocPos += 0x10
	tocPos += 0x10	# final entry with all 00s
	tocData = bytearray(encrypt(tocData))
	tocData[0:4] = b"DLB\x1A"	# only the signature is not encrypted

	with config.arc_file.open("wb") as fArc:
		fArc.write(tocData)

		for fInfo in fileToc:
			inputPath = basepath / fInfo[0]

			with inputPath.open("rb") as fIn:
				fArc.seek(fInfo[2])
				fArc.write(encrypt(fIn.read()))

	print("Done.")
	return 0

def main(argv):
	print("D-SHELL Library (Un-)Packer")
	aparse = argparse.ArgumentParser()
	apgrp = aparse.add_mutually_exclusive_group(required=True)
	apgrp.add_argument("-x", "--extract", action="store_true", help="extract archive")
	apgrp.add_argument("-c", "--create", action="store_true", help="create archive (specify fileList.txt)")
	aparse.add_argument("arc_file", help="archive file (.DLB file)")
	aparse.add_argument("file_path", help="destination folder (extract) OR fileList.txt (create)")

	config = aparse.parse_args(argv[1:])
	config.arc_file = pathlib.Path(config.arc_file)
	config.file_path = pathlib.Path(config.file_path)

	if config.extract:
		return arc_extract(config)
	elif config.create:
		return arc_create(config)
	else:
		print("Please specify a mode!")
		return 1

if __name__ == "__main__":
	sys.exit(main(sys.argv))
