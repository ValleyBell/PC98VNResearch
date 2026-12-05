#!/usr/bin/env python3
# Written by Valley Bell, 2026-10-30
# based on MIME Scenario Decompiler
# TODO: improve string handling
#	- variant 1: "abdfeg"
#	- variant 2: [0, "abdfeg", j7751]
# TODO: decompile 2nd parameter of "CMP" to something readable (0 == cEQ, 1 == eNE, ...)
import sys
import os
import struct
import typing
import argparse
import nec_jis_conv


# Script Command Parameter Types
SCPT_MASK = 0xF0
SCPTM_VAL = 0x00	# immediate value
SCPTM_PTR = 0x10	# pointer
SCPTM_DATA = 0x20	# misc data
SCPTM_REG = 0x80	# register

SCPT_BYTE = 0x01	# "byte" (2-byte parameter, high byte ignored)
SCPT_INT = 0x02		# 2-byte integer
SCPT_LONG = 0x03	# 4-byte integer
SCPT_HEX = 0x08		# integer, output as hexadecimal
SCPT_BYTEH = SCPT_BYTE | SCPT_HEX
SCPT_INTH = SCPT_INT | SCPT_HEX

SCPT_JUMP = 0x10	# jump destination pointer
SCPT_CALL = 0x11	# subroutine call destination pointer
SCPT_PSTR = 0x12	# pointer to string, string data is terminated with 00h
SCPT_PSTRS = 0x13	# pointer to list of strings, string data is terminated with 00h, a single 00h byte terminates the list
SCPT_DATA1 = 0x20	# data array (1-byte groups)
SCPT_DATA2 = 0x21	# data array (2-byte groups)
SCPT_STR = 0x22		# string, 1 byte per charater, terminated with 00h
SCPT_FNAME = 0x23	# string, 1 byte per charater, terminated with 00h
SCPT_PTRS = 0x24	# list of pointers (2 bytes per pointer)

SCPT_REG = 0x80		# register ID
SCPT_REGVAL_B = 0x81	# byte value or register ID
SCPT_REGVAL_I = 0x82	# integer value or register ID

SC_EXEC_END = 0x01	# terminate script execution here
SC_EXEC_SPC = 0xFF	# special handling

LBLFLG_UNREF = 0x01
LBLFLG_JP = 0x02
LBLFLG_CALL = 0x04
LBLFLG_MAINREF = 0x10
LBLFLG_UNUSEDREF = 0x20

SCRIPT_CMD_LIST = {
	0x00: ("DOSEXIT", [], SC_EXEC_END),
	0x01: ("LDSCR",   [SCPT_FNAME]),
	0x02: ("LDSCRS",  [SCPT_REGVAL_I, SCPT_FNAME]),
	0x03: ("DUMMY03", []),
	0x04: ("CALLSCR", [SCPT_REGVAL_I]),
	0x05: ("JP",      [SCPT_JUMP], SC_EXEC_END),
	0x06: ("JPT",     [SCPT_JUMP]),	# conditional jump
	0x07: ("JPF",     [SCPT_JUMP]),	# conditional jump
	0x08: ("JPIDX",   [SCPT_REGVAL_I, SCPT_INT, SCPT_PTRS]),	# no SC_EXEC_END, because out-of-range indices cause execution to continue after the list
	0x09: ("CALL",    [SCPT_CALL]),
	0x0A: ("CALLT",   [SCPT_CALL]),
	0x0B: ("CALLF",   [SCPT_CALL]),
	0x0C: ("CALLIDX", [SCPT_REGVAL_I, SCPT_INT, SCPT_PTRS]),
	0x0D: ("RET",     [], SC_EXEC_END),
	0x0E: ("MOV",     [SCPT_REG, SCPT_REGVAL_I]),
	0x0F: ("MOVI",    [SCPT_REG, SCPT_INT]),
	0x10: ("MOVM",    [SCPT_REG, SCPT_REG, SCPT_REGVAL_I]),
	0x11: ("INC",     [SCPT_REG]),
	0x12: ("DEC",     [SCPT_REG]),
	0x13: ("ADD",     [SCPT_REG, SCPT_REGVAL_I]),
	0x14: ("SUB",     [SCPT_REG, SCPT_REGVAL_I]),
	0x15: ("MUL",     [SCPT_REGVAL_I, SCPT_REGVAL_I, SCPT_REG]),
	0x16: ("DIV",     [SCPT_REGVAL_I, SCPT_REGVAL_I, SCPT_REG]),
	0x17: ("MOD",     [SCPT_REGVAL_I, SCPT_REGVAL_I, SCPT_REG]),
	0x18: ("OR",      [SCPT_REG, SCPT_REGVAL_I | SCPT_HEX]),
	0x19: ("AND",     [SCPT_REG, SCPT_REGVAL_I | SCPT_HEX]),
	0x1A: ("XOR",     [SCPT_REG, SCPT_REGVAL_I | SCPT_HEX]),
	0x1B: ("SHL",     [SCPT_REG, SCPT_REGVAL_I]),
	0x1C: ("SHR",     [SCPT_REG, SCPT_REGVAL_I]),
	0x1D: ("BCLR",    [SCPT_REG, SCPT_REGVAL_I]),
	0x1E: ("BSET",    [SCPT_REG, SCPT_REGVAL_I]),
	0x1F: ("CMP",     [SCPT_REGVAL_I, SCPT_BYTE, SCPT_REGVAL_I]),
	0x20: ("WAITSW",  []),
	0x21: ("GPASET",  [SCPT_REGVAL_I]),
	0x22: ("CMD22",   [SCPT_REGVAL_I]),
	0x23: ("CMD23",   [SCPT_REGVAL_I, SCPT_REGVAL_I, SCPT_REGVAL_I, SCPT_REGVAL_I, SCPT_REGVAL_I]),
	0x24: ("CMD24",   [SCPT_REGVAL_I, SCPT_REGVAL_I, SCPT_REGVAL_I]),
	0x25: ("DUMMY25", []),
	0x26: ("CMD26",   [SCPT_REGVAL_I]),
	0x27: ("DUMMY27", []),
	0x28: ("CMD28",   []),
	0x29: ("GCLEAR",  []),
	0x2A: ("CMD2A",   [SCPT_REGVAL_I, SCPT_REGVAL_I, SCPT_REGVAL_I, SCPT_REGVAL_I, SCPT_REGVAL_I]),
	0x2B: ("DUMMY2B", []),
	0x2C: ("DUMMY2C", []),
	0x2D: ("IMGLD0",  [SCPT_FNAME]),
	0x2E: ("IMGDRW0", [SCPT_REGVAL_I, SCPT_REGVAL_I, SCPT_REGVAL_I]),
	0x2F: ("IMGFRE0", []),
	0x30: ("IMGLD",   [SCPT_REGVAL_I, SCPT_FNAME]),
	0x31: ("IMGDRAW", [SCPT_REGVAL_I, SCPT_REGVAL_I, SCPT_REGVAL_I, SCPT_REGVAL_I]),
	0x32: ("IMGFREE", [SCPT_REGVAL_I]),
	0x33: ("CMD33",   [SCPT_REGVAL_I, SCPT_REGVAL_I]),
	0x34: ("LDTBSTY", [SCPT_REGVAL_I, SCPT_FNAME]),
	0x35: ("TBSTYLE", [SCPT_REGVAL_I]),
	0x36: ("TB36",    [SCPT_REGVAL_I, SCPT_REGVAL_I, SCPT_REGVAL_I, SCPT_REGVAL_I, SCPT_REGVAL_I, SCPT_REGVAL_I, SCPT_REGVAL_I]),
	0x37: ("TBACTV",  [SCPT_REGVAL_I]),
	0x38: ("TBCOORD", [SCPT_REGVAL_I, SCPT_REGVAL_I, SCPT_REGVAL_I, SCPT_REGVAL_I]),
	0x39: ("TBOPN",   []),
	0x3A: ("TBCLS",   []),
	0x3B: ("TPOSRES", []),
	0x3C: ("TPOSSET", [SCPT_REGVAL_I, SCPT_REGVAL_I]),
	0x3D: ("TCOLOR",  [SCPT_REGVAL_I, SCPT_REGVAL_I, SCPT_REGVAL_I]),
	0x3E: ("TBOLD",   [SCPT_REGVAL_I]),
	0x3F: ("CHRDLY",  [SCPT_REGVAL_I]),
	0x40: ("PRINT",   [SCPT_STR]),
	0x41: ("CMD41",   []),
	0x42: ("CMD42",   []),
	0x43: ("DUMMY43", []),
	0x44: ("CMD44",   []),
	0x45: ("CMD45",   [SCPT_FNAME]),
	0x46: ("CMD46",   []),
	0x47: ("CMD47",   []),
	0x48: ("CMD48",   [SCPT_REGVAL_I, SCPT_REGVAL_I]),
	0x49: ("CMD49",   [SCPT_REGVAL_I, SCPT_REGVAL_I]),
	0x4A: ("CMD4A",   [SCPT_REGVAL_I, SCPT_REGVAL_I, SCPT_REGVAL_I, SCPT_REGVAL_I]),
	0x4B: ("KEYGET2", [SCPT_REGVAL_I]),
	0x4C: ("KEYPRST", [SCPT_REGVAL_I, SCPT_REGVAL_I]),
	0x4D: ("CMD4D",   [SCPT_REGVAL_I]),
	0x4E: ("SMODGET", [SCPT_REG]),
	0x4F: ("WAIT1",   []),
	0x50: ("WAITN",   [SCPT_REGVAL_I]),
	0x51: ("FRMSET",  [SCPT_REGVAL_I]),
	0x52: ("FRMGET",  [SCPT_REG]),
	0x53: ("SMODSET", [SCPT_REGVAL_I]),
	0x54: ("BGMLOAD", [SCPT_FNAME]),
	0x55: ("BGMPLAY", []),
	0x56: ("BGMSTOP", []),
	0x57: ("BGMFADE", [SCPT_REGVAL_I]),
	0x58: ("SELOAD",  [SCPT_FNAME]),
	0x59: ("SEPLAY",  [SCPT_REGVAL_I]),
	0x5A: ("SESTOP",  []),
	0x5B: ("DUMMY5B", []),
	0x5C: ("DUMMY5C", []),
	0x5D: ("DUMMY5D", []),
	0x5E: ("DUMMY5E", []),
	0x5F: ("DUMMY5F", []),
	0x60: ("DUMMY60", [SCPT_INT]),
	0x61: ("DUMMY61", []),
	0x62: ("DUMMY62", []),
	0x63: ("CMD63",   [SCPT_REG]),
	0x64: ("KEYGET",  [SCPT_REG]),
	0x65: ("CMD65",   []),
	0x66: ("BTST",    [SCPT_REG, SCPT_REGVAL_I]),
	0x67: ("MTST",    [SCPT_REG, SCPT_REGVAL_I | SCPT_HEX]),
	0x68: ("CALLPOP", []),
	0x69: ("CMD69",   [SCPT_FNAME]),
	0x6A: ("CMD6A",   []),
	0x6B: ("CMD6B",   [SCPT_REGVAL_I, SCPT_REGVAL_I]),
	0x6C: ("CMD6C",   [SCPT_REGVAL_I, SCPT_STR]),
	0x6D: ("CMD6D",   [SCPT_REGVAL_I, SCPT_REG]),
	0x6E: ("CMD6E",   [SCPT_REGVAL_I, SCPT_REG]),
	0x6F: ("OUTB",    [SCPT_REGVAL_I, SCPT_REGVAL_I]),
	0x70: ("OUTW",    [SCPT_REGVAL_I, SCPT_REGVAL_I]),
	0x71: ("INB",     [SCPT_REGVAL_I, SCPT_REGVAL_I]),
	0x72: ("INW",     [SCPT_REGVAL_I, SCPT_REGVAL_I]),
	0x73: ("IMGBLIT", [SCPT_REGVAL_I, SCPT_REGVAL_I, SCPT_REGVAL_I, SCPT_REGVAL_I]),
	0x74: ("CMD74",   [SCPT_PSTRS]),
	0x75: ("MOVS",    [SCPT_REG, SCPT_STR]),
	0x76: ("PRINTV",  [SCPT_REG]),
	0x77: ("GAMSAVE", [SCPT_REG]),
	0x78: ("GAMLOAD", [SCPT_REG]),
	0x79: ("CMD79",   [SCPT_FNAME]),
	0x7A: ("VAR2SAV", []),
	0x7B: ("SAV2VAR", []),
	0x7C: ("GAMCHK",  [SCPT_REGVAL_I, SCPT_REG]),
	0x7D: ("LDFNT8",  []),
	0x7E: ("KEYDWNT", [SCPT_REG, SCPT_REGVAL_I]),
	0x7F: ("CFGSAVE", []),
	0x80: ("CFGLOAD", []),
}

MODULE_PATH = os.path.dirname(__file__)
JISCHR_COMMENTS = {}
necjis = nec_jis_conv.JISConverter()
config = {}


def load_additional_font_table(filepath: str) -> int:
	global necjis
	global JISCHR_COMMENTS
	
	with open(filepath, "rt", encoding="utf-8") as f:
		for line in f:
			line = line.rstrip()
			items = line.split('\t')
			for (iid, item) in enumerate(items):
				if item.lstrip().startswith('#'):
					items = items[0:iid]
					break
			if len(items) <= 1:
				continue
			
			# parse table
			jis_code = int(items[0], 0)
			ucode_str = items[1]
			if ucode_str.startswith('U'):
				ucodes_strs = ucode_str.split('+')[1:]
				ucodes = [int(uc, 0x10) for uc in ucodes_strs]
				
				if config.use_emojis:
					ins = necjis.add_character(jis_code, ucodes)
					if not ins:
						print(f"Warning: Replacing JIS character 0x{jis_code:04X}.")
			elif (len(ucode_str) == 0) or (ucode_str.startswith('-')):
				pass	# undefined character (comment only)
			else:
				print(f"Error in line: {line}")
				continue
			if len(items) > 2:
				JISCHR_COMMENTS[jis_code] = items[2]
	necjis.recalc_decode_lut()

def load_scene_binary(fn_in: str) -> bytes:
	with open(fn_in, "rb") as f:
		return f.read()

def scene_read_array(scenedata: bytes, usage_mask: list, pos: int, array_size: int, mask: int = 0x01) -> bytes:
	try:
		for ofs in range(array_size):
			usage_mask[pos + ofs] |= mask
		return scenedata[pos : pos + array_size]
	except Exception as e:
		print(f"Error in scene_read_array(pos 0x{pos:04X}, array size 0x{array_size:04X}, file size 0x{len(scenedata):04X}): {e}")
		raise e

def scene_read_byte(scenedata: bytes, usage_mask: list, pos: int, mask: int = 0x01) -> int:
	usage_mask[pos] |= mask
	return scenedata[pos]

def scene_read_int(scenedata: bytes, usage_mask: list, pos: int, mask: int = 0x01) -> int:
	usage_mask[pos + 0x00] |= mask
	usage_mask[pos + 0x01] |= mask
	return struct.unpack_from("<H", scenedata, pos)[0]

def scene_read_str(scenedata: bytes, usage_mask: list, startpos: int, end_chr: int, mask: int = 0x01) -> typing.Tuple[bytes, int]:
	pos = startpos
	while pos < len(scenedata):
		c = scenedata[pos]
		pos += 1
		if c == end_chr:
			break
	strlen = pos - startpos
	return (scene_read_array(scenedata, usage_mask, startpos, strlen)[:-1], strlen)

def find_next_label(labels: dict, pos: int) -> int:
	for lblpos in sorted(labels.keys()):
		if lblpos >= pos:
			return lblpos
	return -1

def is_sjis_str(data: bytes) -> bool:
	sjis_2nd = False
	for c in data:
		if not sjis_2nd:
			if c >= 0x20 and c <= 0x7E:
				pass
			elif c >= 0xA1 and c <= 0xDF:
				pass	# used for halfwidth Katakana
			elif c == 0x00:
				break
			elif (c >= 0x81 and c <= 0x9F) or (c >= 0xE0 and c <= 0xEF):
				sjis_2nd = True
			else:
				return False
		else:
			sjis_2nd = False
			if c >= 0x40 and c <= 0x7E:
				pass
			elif c >= 0x80 and c <= 0xFE:
				pass
			else:
				return False
	return True

def guess_data_type(scenedata: bytes, startpos: int, endpos: int) -> int:
	# try to guess what type of data this is
	data = scenedata[startpos : endpos]
	
	nullpos = data.find(0)
	if nullpos > 1:	# need at least 1 character
		dstr = data[0 : nullpos]
		if sum([1 for c in dstr[0:] if not (c >= 0x20 and c <= 0x7E)]) == 0:
			return SCPT_FNAME
		if is_sjis_str(dstr):
			return SCPT_STR
	return -1

def get_string_size(scenedata: bytes, startpos: int, endpos: int, dtype: int) -> int:
	pos = startpos
	if dtype == SCPT_FNAME:
		if scenedata[pos] < 0x20:	# archive ID
			pos += 1
		while (pos < endpos) and (scenedata[pos] != 0x00):
			pos += 1
		pos += 1	# also count terminator character
	elif dtype == SCPT_STR:
		while pos < endpos:
			c = scenedata[pos]
			pos += 1
			if c == 0x00:	# end
				break
	return min([pos, endpos]) - startpos

def find_possible_code(scenedata: bytes, file_usage: list, label_list: dict, start_ofs: int) -> int:
	# --- scan all unreferenced data sections and return the position of a potential (unused) code section ---
	curpos = start_ofs
	
	# search for next unparsed section
	while (curpos < len(scenedata)) and (file_usage[curpos] != 0x00):
		curpos += 1
	if curpos >= len(scenedata):
		return -1
	
	if scenedata[curpos] == 0x20:
		return -1	# detect spaces
	if scenedata[curpos] in SCRIPT_CMD_LIST:
		return curpos	# assume code
	return -1	# TODO: proper code/data detection

def parse_scene_binary(scenedata: bytes) -> tuple:
	start_ofs = 0x0000
	
	cmd_list = []	# list[ tuple(file offset, command ID, list[params] ) ]
	file_usage = [0x00] * len(scenedata)
	label_list = {}	# dict{ file offset: (label type, flags, label name) }
	
	# --- parse code sections ---
	label_list[start_ofs] = (SCPT_JUMP, LBLFLG_MAINREF, f"start_{start_ofs:04X}")
	ref_flags = None	# keeps track of markings for used/unused code
	last_cmd = None
	remaining_code_locs = [start_ofs]
	curpos = None
	while True:
		# Note: The code for deciding what to parse next is a bit complex,
		#       but I can not just parse the file once from start to end.
		#       The script can do arbitrary jumps forward and backward
		#       and I need to follow them in order to reach all code.
		if curpos is None:
			if len(remaining_code_locs) > 0:
				curpos = remaining_code_locs.pop(0)
				#print(remaining_code_locs, curpos, len(scenedata))
			else:
				# This part is for finding unreferenced code sections.
				curpos = find_possible_code(scenedata, file_usage, label_list, start_ofs)
				if curpos >= 0:
					label_list[curpos] = (SCPT_JUMP, LBLFLG_UNREF | LBLFLG_UNUSEDREF, None)
				else:
					curpos = None
			ref_flags = 0x00
			last_cmd = None
		if curpos is None:
			break	# exit loop when no more code sections are found
		if curpos >= len(scenedata):
			curpos = None
			continue
		if (file_usage[curpos] & 0x0F) != 0x00:
			curpos = None
			continue
		
		if curpos in label_list:
			ref_flags |= (label_list[curpos][1] & 0xF0)
			if label_list[curpos][1] & LBLFLG_UNREF:
				ref_flags |= LBLFLG_UNUSEDREF
		cmd_pos = curpos
		cmd_id = scene_read_byte(scenedata, file_usage, curpos, 0x11)
		curpos += 0x01
		if cmd_id not in SCRIPT_CMD_LIST:
			# These commands will crash the game.
			print(f"Found invalid command ID 0x{cmd_id:02X} at offset 0x{cmd_pos:04X}!")
			cmd_list += [(cmd_pos, -1, [cmd_id])]
			continue
		
		cmd_info = SCRIPT_CMD_LIST[cmd_id]
		if cmd_info[0] is None:
			# The game engine will quit with an error message for these commands.
			print(f"Found reserved command ID 0x{cmd_id:02X} at offset 0x{cmd_pos:04X}!")
			cmd_list += [(cmd_pos, -1, [cmd_id])]
			continue
		
		# parse command parameters
		#print(f"Pos 0x{cmd_pos:04X}, Command 0x{cmd_id:02X}")
		params = []
		for par_type in cmd_info[1]:
			#print(f"Pos 0x{curpos:04X}, ParType 0x{par_type:02X}")
			if (par_type & SCPT_MASK) == SCPTM_VAL:
				if par_type == SCPT_LONG:
					par_data = scene_read_array(scenedata, file_usage, curpos, 0x04)
					par_val = struct.unpack("<I", par_data)[0]
					curpos += 0x04
				elif par_type == SCPT_INT:
					par_val = scene_read_int(scenedata, file_usage, curpos)
					curpos += 0x02
				else:
					par_val = scene_read_byte(scenedata, file_usage, curpos)
					curpos += 0x01
			elif (par_type & SCPT_MASK) == SCPTM_REG:
				if (par_type & ~SCPT_HEX) == SCPT_REG:
					par_val = scene_read_int(scenedata, file_usage, curpos)
					if par_val >= 0x8000 and par_val <= 0xBFFF:
						par_type = SCPT_REG
						par_val &= 0x3FFF
					else:
						print(f"Error: Invalid variable number code 0x{par_val:04X} in command 0x{cmd_id:02X} at offset 0x{cmd_pos:04X}!")
						#return 1
					curpos += 0x02
				elif (par_type & ~SCPT_HEX) == SCPT_REGVAL_B:
					par_val = scene_read_byte(scenedata, file_usage, curpos)
					if par_val & 0x80:
						par_type = SCPT_REG
						par_val &= 0x7F
					else:
						par_type = SCPT_BYTE | (par_type & SCPT_HEX)
					curpos += 0x01
				elif (par_type & ~SCPT_HEX) == SCPT_REGVAL_I:
					par_val = scene_read_int(scenedata, file_usage, curpos)
					if par_val >= 0x8000 and par_val <= 0xBFFF:
						par_type = SCPT_REG
						par_val &= 0x3FFF
					else:
						par_type = SCPT_INT | (par_type & SCPT_HEX)
					curpos += 0x02
			elif par_type in [SCPT_JUMP, SCPT_CALL]:
				# This pointer is relative to the offset where the pointer begins.
				par_val = scene_read_int(scenedata, file_usage, curpos)
				if par_val & 0x8000:
					par_val |= ~0xFFFF	# make signed
				par_val += curpos
				curpos += 0x02
			elif par_type == SCPT_FNAME:
				strlen = get_string_size(scenedata, curpos, len(scenedata), par_type)
				par_val = scene_read_array(scenedata, file_usage, curpos, strlen)[:-1]
				curpos += strlen
			elif par_type == SCPT_STR:
				(par_val, strlen) = scene_read_str(scenedata, file_usage, curpos, 0x00)
				curpos += strlen
			elif par_type == SCPT_PSTR or par_type == SCPT_PSTRS:
				# This pointer is absolute.
				par_val = scene_read_int(scenedata, file_usage, curpos)
				curpos += 0x02
				
				# pointer parameter: add label for string list
				if par_val >= start_ofs:
					label_list[par_val] = (SCPT_STR, 0x00, None)
				
				# parse series of string lists
				datapos = par_val
				while datapos < len(scenedata):
					if (file_usage[datapos] & 0x01) != 0x00:
						break
					(d_par_val, d_strlen) = scene_read_str(scenedata, file_usage, datapos, 0x00)
					if d_strlen > 1:
						# non-empty string (length > 1)
						cmd_list += [(datapos, -12, d_par_val)]
					else:
						# an empty string ('\x00') terminates the list
						d_par_val = scene_read_array(scenedata, file_usage, datapos, d_strlen)
						cmd_list += [(datapos, -10, d_par_val)]
						break
					datapos += d_strlen
			elif par_type in [SCPT_DATA1, SCPT_DATA2, SCPT_PTRS]:
				if cmd_id == 0x08 or cmd_id == 0x0C:	# JPIDX/CALLIDX
					dlen = params[-1][1] * 0x02
					darray = scene_read_array(scenedata, file_usage, curpos, dlen)
					# These pointers are relative to beginning of the pointer list.
					par_val = [curpos + v[0] for v in struct.iter_unpack("<h", darray)]	# signed pointers
					
					# In case of the sequence "INC r123 ; JTBL r123" need the first pointer to be ignored,
					# because it is a garbage value.
					# (It is usually an absolute pointer to the offset after the pointer table.)
					ignore_ptrs = []
					if (last_cmd is not None) and (last_cmd[1] in SCRIPT_CMD_LIST):
						# In order to detect this,  we check for the last command being "INC"
						# and the register ID matching the JTBL register ID.
						last_cmd_info = SCRIPT_CMD_LIST[last_cmd[1]]
						last_cmd_params = last_cmd[2]
						if last_cmd_info[0] == "INC" and params[0] == last_cmd_params[0]:
							ignore_ptrs = [0]
					
					if cmd_id == 0x08:	# JTBL
						flags = LBLFLG_JP
					elif cmd_id == 0x0C:	# CALTBL
						flags = LBLFLG_CALL
					for (ptid, ptr) in enumerate(par_val):
						if ptid in ignore_ptrs:
							par_val[ptid] -= curpos	# restore original value
							continue	# ignore pointers that are known to be garbage
						if ptr not in label_list:
							label_list[ptr] = (par_type, flags | ref_flags, None)
						else:
							lbl = label_list[ptr]
							label_list[ptr] = (lbl[0], lbl[1] | flags | ref_flags, lbl[2])
						if ptr >= start_ofs and ptr < len(scenedata):
							remaining_code_locs.append(ptr)
					
					curpos += dlen
				else:
					print(f"Error: Unhandled data in command 0x{cmd_id:02X} at offset 0x{cmd_pos:04X}!")
					return 1
			else:
				print(f"Error: Unhandled data type 0x{par_type:02X} in command 0x{cmd_id:02X} at offset 0x{cmd_pos:04X}!")
				return 1
			
			if (par_type & SCPT_MASK) == SCPTM_PTR:
				# pointer parameters: add label for them
				if par_val >= start_ofs:
					flags = 0x00
					if par_type == SCPT_CALL:
						flags |= LBLFLG_CALL
					elif par_type == SCPT_JUMP:
						flags |= LBLFLG_JP
					if par_val not in label_list:
						label_list[par_val] = (par_type, flags | ref_flags, None)
					else:
						lbl = label_list[par_val]
						label_list[par_val] = (lbl[0], lbl[1] | flags | ref_flags, lbl[2])
			if par_type in [SCPT_JUMP, SCPT_CALL]:
				# add jump destination to list of locations to be processed
				if par_val >= start_ofs and par_val < len(scenedata):
					remaining_code_locs.append(par_val)
				else:
					print(f"Warning: Found invalid jump to invalid offset 0x{par_val:04X} at offset 0x{cmd_pos:04X}!")
			
			params += [(par_type, par_val)]
		cmd_list += [(cmd_pos, cmd_id, params)]
		last_cmd = cmd_list[-1]	# save reference to previous command
		
		if len(cmd_info) >= 3:
			# special handling
			if cmd_info[2] == SC_EXEC_END:
				curpos = None	# stop processing here
	
	
	# --- parse data sections ---
	MODE_UNKNOWN = 0x00
	MODE_DATA = 0x10
	MODE_STR = 0x11
	
	mode = MODE_UNKNOWN
	curpos = start_ofs
	while True:
		# search for next unparsed section
		while (curpos < len(scenedata)) and ((file_usage[curpos] & 0x0F) != 0x00):
			curpos += 1
		if curpos >= len(scenedata):
			break
		
		endpos = find_next_label(label_list, curpos + 1)
		if endpos < 0:
			endpos = len(scenedata)
		elif endpos > len(scenedata):
			endpos = len(scenedata)
		
		cmd_mode = -1	# default to 1-byte data
		if mode == MODE_UNKNOWN:
			if curpos not in label_list:
				# try to detect data type for unused data
				dtype = guess_data_type(scenedata, curpos, endpos)
				# Note: accept "-1" as dtype to indicate unknown data types that are also labelled
				label_list[curpos] = (dtype, LBLFLG_UNUSEDREF, None)
			
			if curpos in label_list:
				if label_list[curpos][0] == SCPT_JUMP:
					#mode = MODE_CMD
					print(f"Warning: found unparsed code section at 0x{curpos:04X}!")
				elif label_list[curpos][0] in [SCPT_STR, SCPT_FNAME]:
					mode = MODE_STR
				elif label_list[curpos][0] == SCPT_DATA1:
					mode = MODE_DATA
					cmd_mode = -10	# 1-byte data
				elif label_list[curpos][0] == SCPT_DATA2:
					mode = MODE_DATA
					cmd_mode = -20	# 2-byte data
				else:
					mode = MODE_DATA
		
		if mode == MODE_STR:
			# terminate strings at '\0'
			if curpos in label_list:
				dtype = label_list[curpos][0]
			else:
				dtype = SCPT_STR
			strsize = get_string_size(scenedata, curpos, endpos, dtype)
			if strsize > 0:
				endpos = curpos + strsize
			str_arr = scene_read_array(scenedata, file_usage, curpos, endpos - curpos)
			if dtype == SCPT_STR:
				cmd_list += [(curpos, -12, str_arr[:-1])]	# omit \0 terminator here
			else:
				cmd_list += [(curpos, -10, str_arr)]
		elif cmd_mode in [-2, -20]:
			# do 2-byte word parsing
			darray = scene_read_array(scenedata, file_usage, curpos, endpos - curpos)
			iterat = struct.iter_unpack("<H", darray)
			cmd_list += [(curpos, cmd_mode, [v[0] for v in iterat])]
		else:
			# just include the data as bytes
			cmd_list += [(curpos, cmd_mode, scene_read_array(scenedata, file_usage, curpos, endpos - curpos))]
		mode = MODE_UNKNOWN
		curpos = endpos
	
	cmd_list.sort(key=lambda cmd: cmd[0])
	return (cmd_list, file_usage, label_list)

def generate_label_names(label_list: dict) -> None:
	for lbl_pos in label_list:
		(par_type, lbl_flags, lbl_name) = label_list[lbl_pos]
		if not (lbl_name is None or lbl_name == ""):
			continue
		if lbl_flags & LBLFLG_CALL:
			lbl_prefix = "sub"
		elif (lbl_flags & LBLFLG_JP) or (par_type == SCPT_JUMP):
			lbl_prefix = "loc"
		elif par_type in [SCPT_DATA1, SCPT_DATA2]:
			lbl_prefix = "data"
		elif par_type == SCPT_STR:
			lbl_prefix = "str"
		elif par_type == SCPT_FNAME:
			lbl_prefix = "file"
		else:
			lbl_prefix = "unk"
		lbl_name = f"{lbl_prefix}_{lbl_pos:04X}"
		if (lbl_flags & (LBLFLG_MAINREF|LBLFLG_UNUSEDREF)) == LBLFLG_UNUSEDREF:
			lbl_name = "u" + lbl_name	# add "u" prefix (usub/uloc) for unused code
		label_list[lbl_pos] = (par_type, lbl_flags, lbl_name)
	return

def str2asm_sjis(str_data: bytes) -> typing.List[str]:
	global necjis
	
	# convert binary array to ASM string
	# This also takes care of converting Shift-JIS characters to UTF-8 where possible.
	# Unrepresentable characters are escaped with "\x##".
	res_chrs = []
	sjis_1st = None
	for c in str_data:
		if sjis_1st is not None:
			# 2nd byte of a 2-byte Shift-JIS character
			sjis_code = (sjis_1st << 8) | (c << 0)
			sjis_str = necjis.sjis_decode_chr(sjis_code)
			if type(sjis_str) is str:
				res_chrs.append(sjis_str)
			else:
				jis_code = necjis.sjis2jis(sjis_code)
				if jis_code is not None:
					res_chrs.append(jis_code)
				else:
					res_chrs.append(sjis_1st)
					res_chrs.append(c)
			sjis_1st = None
		else:
			if (c >= 0x81 and c <= 0x9F) or (c >= 0xE0 and c <= 0xFC):
				sjis_1st = c
			elif c >= 0xA1 and c <= 0xDF:
				# special halfwidth Katakana codes
				sjis_str = necjis.sjis_decode_chr(0x859F + (c - 0xA1))
				if type(sjis_str) is str:
					res_chrs.append(sjis_str)
				else:
					res_chrs.append(c)
			elif c >= 0x20 and c <= 0x7E:
				res_chrs.append(chr(c))	# ASCII character - print as actual text character
			else:
				res_chrs.append(c)	# control code - print byte as number
	
	res_items = ""
	mode = 0
	for c in res_chrs:
		if type(c) is str:
			if c in ['"', '\\']:	# escape some special characters
				c_add = '\\' + c
			else:
				c_add = c
		elif c < 0x100:
			if c == 0x0A:
				c_add = "\\n"
			elif c == 0x0D:
				c_add = "\\r"
			else:
				c_add = f"\\x{c:02X}"	# raw byte code
		else:
			c_add = f"\\j{c:04X}"	# JIS code
		res_items += c_add
	return f'"{res_items}"'

def write_asm(cmd_list, label_list, fn_out: str) -> None:
	cmd_pos_map = {}
	for (cid, cmd) in enumerate(cmd_list):
		(cmd_pos, cmd_id, params) = cmd
		cmd_pos_map[cmd_pos] = cid
	
	lbls_no_cmd = [ptr for ptr in label_list if ptr not in cmd_pos_map]
	if len(lbls_no_cmd) > 0:
		print(f"Warning: Removing labels with improper references")
		for ptr in lbls_no_cmd:
			lbl = label_list[ptr]
			print(f"\t{lbl[2]}")
			label_list.pop(ptr)
	
	with open(fn_out, "wt", encoding="utf-8") as f:
		last_mode = None
		for cmd in cmd_list:
			(cmd_pos, cmd_id, params) = cmd
			
			if last_mode is not None:
				# insert empty line when changing between data and code
				new_mode = 1 if cmd_id < 0 else 0
				if last_mode != new_mode:
					f.write("\n")
					last_mode = None
			
			if cmd_pos in label_list:
				# insert labels before commands when references exist
				lbl_name = label_list[cmd_pos][2]
				f.write(f"{lbl_name}:")
				if label_list[cmd_pos][1] & LBLFLG_UNREF:
					f.write("\t; unused")
				#elif label_list[cmd_pos][1] & LBLFLG_UNUSEDREF:
				#	f.write("\t; used by unreferenced code")
				f.write("\n")
			
			if cmd_id < 0:
				# output raw data (byte arrays, word arrays, strings, ...)
				group_size = 8
				group_list = None
				show_idx = False
				comment = None
				if cmd_pos in label_list:
					lbl_flags = label_list[cmd_pos][1]
				if cmd_id == -20:
					cmd_name = "DW"	# Data: word (decimal)
					data_strs = [f"{val}" for val in params]
				elif cmd_id == -2:
					cmd_name = "DW"	# Data: word (hex)
					data_strs = [f"0x{val:04X}" for val in params]
				elif cmd_id == -12:
					cmd_name = "DSTR"	# Data: string
					data_strs = [str2asm_sjis(params)]
				#elif cmd_id == -11:
				#	cmd_name = "DB"	# Data: ASCII string
				#	data_strs = str2asm_ascii(params)
				elif cmd_id == -10:
					cmd_name = "DB"	# Data: byte (decimal)
					data_strs = [f"{val}" for val in params]
				else:
					cmd_name = "DB"	# Data: byte (hex)
					data_strs = [f"0x{val:02X}" for val in params]
				
				if group_list is None:
					# output multiple lines with N items per line
					group_list = [i for i in range(group_size, len(data_strs), group_size)] + [len(data_strs)]
				start_idx = 0
				for end_idx in group_list:
					data_str = ", ".join(data_strs[start_idx : end_idx])
					f.write(f"\t{cmd_name}\t{data_str}")
					if show_idx:
						f.write(f"\t; {start_idx}")
					if comment is not None:
						f.write(f"\t; {comment}")
					f.write("\n")
					start_idx = end_idx
				last_mode = 1
			else:
				# output commands
				cmd_info = SCRIPT_CMD_LIST[cmd_id]
				cmd_name = cmd_info[0]
				data_strs = []
				comment = None
				# make list of all parameters, with resolved register and label names
				for (par_type, par_val) in params:
					data_str = None
					if (par_type & SCPT_MASK) == SCPTM_PTR:
						if par_val in label_list:
							data_str = label_list[par_val][2]	# replace pointer value with label string
						else:
							data_str = f"0x{par_val:04X}"
					elif par_type == SCPT_PTRS:
						dsvals = []
						for ptr in par_val:
							if ptr in label_list:
								dsvals.append(label_list[ptr][2])
							else:
								dsvals.append(f"0x{ptr:04X}")
						data_str = "[" + ", ".join(dsvals) + "]"
					elif par_type in [SCPT_FNAME, SCPT_STR]:
						data_str = str2asm_sjis(par_val)
					elif par_type == SCPT_DATA1:
						data_str = "[" + ", ".join([f"{val}" for val in par_val]) + "]"
					elif (par_type & SCPT_MASK) == SCPTM_REG:
						# output register names
						if par_type == SCPT_REG:
							data_str = f"r{par_val}"
					elif (par_type & SCPT_MASK) == SCPTM_VAL:
						if ((par_type & SCPT_HEX) == 0) and ((par_type & ~SCPT_HEX) == SCPT_INT):
							c2 = (par_val >> 8) & 0xFF
							c1 = (par_val >> 0) & 0xFF
							if ((c1 >= 0x81 and c1 <= 0x9F) or (c1 >= 0xE0 and c1 <= 0xEF)) and \
								(c2 >= 0x40 and c2 <= 0xFC and c2 != 0x7F):
								par_type |= SCPT_HEX	# assume Shift-JIS character code
						if (par_type & SCPT_HEX):
							if (par_type & ~SCPT_HEX) == SCPT_BYTE:
								digits = 2
								par_val &= 0xFF	# make unsigned
							elif (par_type & ~SCPT_HEX) == SCPT_INT:
								digits = 4
								par_val &= 0xFFFF	# make unsigned
							elif (par_type & ~SCPT_HEX) == SCPT_LONG:
								digits = 8
								par_val &= 0xFFFFFFFF	# make unsigned
							else:
								digits = 0
							data_str = f"0x{par_val:0{digits}X}"
						else:
							if par_val & 0x8000:
								par_val |= ~0xFFFF	# make signed
							data_str = f"{par_val}"
					if data_str is None:
						data_str = f"{par_val}"
					data_strs.append(data_str)
				data_str = ", ".join(data_strs)
				
				cols = ["", cmd_name]
				if len(data_str) > 0:
					cols += [data_str]
				if comment is not None:
					cols += ["; " + comment]
				f.write("\t".join(cols) + '\n')
				last_mode = 0
				
				if len(cmd_info) >= 3:
					if cmd_info[2] == SC_EXEC_END:
						f.write("\n")
						last_mode = None
	return

def decompile_scene(fn_in: str, fn_out: str) -> int:
	try:
		scn_data = load_scene_binary(fn_in)
	except IOError:
		print(f"Error loading {fn_in}")
		return 1
	(cmd_list, file_usage, label_list) = parse_scene_binary(scn_data)
	generate_label_names(label_list)
	try:
		write_asm(cmd_list, label_list, fn_out)
		print("Done.")
	except IOError:
		print(f"Error writing {fn_out}")
		return 1
	return 0

def auto_int(x):
	return int(x, 0)

def main(argv):
	global config
	global necjis
	
	print("four-nine D-Shell Scenario Decompiler")
	aparse = argparse.ArgumentParser()
	aparse.add_argument("-f", "--font-file", type=str, help="description file for custom font characters")
	aparse.add_argument("-e", "--use-emojis", action="store_true", help="decode custom font into emojis")
	aparse.add_argument("in_file", help="input scenario file (.BIN)")
	aparse.add_argument("out_file", help="output assembly file (.ASM)")
	
	config = aparse.parse_args(argv[1:])
	
	necjis.load_from_pickle(os.path.join(MODULE_PATH, "NEC-C-6226-lut.pkl"))
	if config.font_file:
		load_additional_font_table(config.font_file)
	return decompile_scene(config.in_file, config.out_file)

if __name__ == "__main__":
	sys.exit(main(sys.argv))
# vim: set tabstop=4 softtabstop=4 shiftwidth=4 noexpandtab:
