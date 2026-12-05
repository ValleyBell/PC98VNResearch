#!/usr/bin/env python3
import sys
import os
import dataclasses
import struct
import typing
import argparse
import yaml	# requires "PyYAML" pip package


@dataclasses.dataclass
class ParamToken:
	type: int	# token type
	data: typing.Union[int, str]	# token data
	pos: int	# start position on current line

@dataclasses.dataclass
class CommandItem:
	asmFile: str	# file name of the original ASM file
	lineID: int		# line ID in original ASM file
	cmdName: str	# command name (uppercase)
	params: list = dataclasses.field(default_factory=list)	# parameters
	commentPos: int = -1	# column where the comment starts or -1

@dataclasses.dataclass
class LabelItem:
	cmdID: int		# ID of the command (index into cmd_list) that the label points to
	asmFile: str	# file name of the original ASM file
	lineID: int		# line ID in original ASM file
	lblName: str	# original label name


TKTP_INT = 0x01		# integer number (byte/word/dword)
TKTP_STR = 0x02		# string
TKTP_NAME = 0x80	# register or label name
TKTP_REG = 0x81		# register
TKTP_LBL = 0x82		# label name
TKTP_CTRL = 0xF0	# control character

UNESCAPE_TBL = {
	'\\': '\\',	# backslash (5C)
	"'": "'",	# single quote (27)
	'"': '"',	# double quote (22)
	'a': '\a',	# bell (07)
	'b': '\b',	# backspace (08)
	't': '\t',	# horizontal tab (09)
	'n': '\n',	# new line/linefeed (0A)
	'v': '\v',	# vertical tab (0B)
	'f': '\f',	# formfeed (0C)
	'r': '\r',	# carriage return (0D)
}
TOKEN_ALPHABET = [chr(x) for x in \
	[x for x in range(0x30, 0x3A)] + \
	[x for x in range(0x41, 0x5B)] + \
	[x for x in range(0x61, 0x7B)]] + ["_"]

config = {}
textbox_data = {}
#textbox_info = {
#	"PRINT": (24*2, 4),	# print dialogue text
#	"CMD6C": ( 7*2, 5),	# menu choice
#}


def find_next_token(line: str, startpos: int) -> int:
	pos = startpos
	while pos < len(line) and line[pos].isspace():
		pos += 1
	return pos

def get_token_str(line: str, startpos: int) -> typing.Tuple[int, str, int]:
	# Note: Escape codes are parsed for syntax checking but kept in the final string,
	#       so that special codes (like "\j") can be handled during the string conversion.
	start_chr = line[startpos]
	did_close = False
	pos = startpos + 1
	result = ""
	while pos < len(line):
		if line[pos] == '\\':
			result += line[pos]
			pos += 1
			if pos >= len(line):
				return None
			esc_chr = line[pos]
			result += esc_chr
			pos += 1
			if esc_chr in UNESCAPE_TBL:
				pass
			elif esc_chr in ['x', 'u', 'U', 'j']:
				if esc_chr == 'x':      # 'x' + 2-digit hex number
					num_len = 2
				elif esc_chr == 'u':    # 'u' + 4-digit hex number
					num_len = 4
				elif esc_chr == 'U':    # 'U' + 8-digit hex number
					num_len = 8
				elif esc_chr == 'j':    # [special] JIS code: 'j' + 4-digit hex number
					num_len = 4
				else:
					return None
				if pos + num_len > len(line):
					return None
				_ = chr(int(line[pos : pos+num_len], 0x10))
				result += line[pos : pos+num_len]
				pos += num_len
			elif esc_chr.isdigit(): # character with octal code (makes \0 work)
				pos2 = pos
				while (pos2 < len(line)) and (pos2 < pos + 3):
					if not line[pos2].isdigit():
						break
				if pos2 == pos:
					return None
				_ = chr(int(line[pos : pos2], 0o10))
				result += line[pos : pos2]
				pos = pos2
			else:
				return None	# invalid escape sequence
		elif line[pos] == start_chr:
			did_close = True
			pos += 1
			break
		else:
			result += line[pos]
			pos += 1
	if not did_close:
		return None	# string was not terminated properly
	return (TKTP_STR, result, pos)	# return string without quotes

def get_token_int(line: str, startpos: int) -> typing.Tuple[int, int, int]:
	pos = startpos
	if line[pos] in ['+', '-']:
		pos += 1
	if line[pos : pos+2].lower() == "0x":	# prefix for hexadecimal numbers
		pos += 2
	while pos < len(line):
		if not line[pos].isalnum():
			break
		pos += 1
	result = line[startpos : pos]
	try:
		return (TKTP_INT, int(result, 0), pos)	# return value as integer
	except:
		return None	# handle parse error

def get_token_name(line: str, startpos: int, space_split: bool = False) -> typing.Tuple[int, str, int]:
	pos = startpos
	while pos < len(line):
		if line[pos].isspace():
			break
		if (not space_split) and (line[pos] not in TOKEN_ALPHABET):
			break
		pos += 1
	return (TKTP_NAME, line[startpos : pos], pos)

# returns [int tokenType, int/str tokenData, int linePos]
def get_token(line: str, startpos: int, space_split: bool = False) -> typing.Tuple[int, typing.Any, int]:
	if startpos >= len(line):
		return None
	
	if line[startpos] in ['[', ']']:
		return (TKTP_CTRL, line[startpos : startpos+1], startpos+1)
	if line[startpos] == '"':
		return get_token_str(line, startpos)
	if line[startpos].isdecimal() or (line[startpos] in ['+', '-']):
		return get_token_int(line, startpos)
	if line[startpos].isalpha():
		return get_token_name(line, startpos, space_split)
	else:
		return None

def parse_asm(lines: typing.List[str], asm_filename: str) -> typing.Tuple[list, list]:
	cmd_list = []	# list[ CommandItem ]
	label_list = {}	# dict{ label name [casefold]: LabelItem }
	
	for (lid, line) in enumerate(lines):
		line = line.rstrip()
		lstr = line.lstrip()
		if len(lstr) == 0 or lstr.startswith(';'):
			continue	# empty line or comment
		
		startpos = len(line) - len(lstr)
		if startpos == 0:
			# label
			pos = line.find(':')
			if pos < 0:
				print(f"Parse error in {asm_filename}:{1+lid}: Label without colon")
				return None
			label_name = line[0:pos]
			lbl_nm_cf = label_name.casefold()
			if lbl_nm_cf in label_list:
				print(f"Parse error in {asm_filename}:{1+lid}: Label '{label_name}' is already defined")
				return None
			label_list[lbl_nm_cf] = LabelItem(cmdID=len(cmd_list), asmFile=asm_filename, lineID=lid, lblName=label_name)
			startpos = pos + 1
		startpos = find_next_token(line, startpos)
		if startpos >= len(line) or line[startpos] == ';':
			continue
		
		(_, keyword, pos) = get_token_name(line, startpos, True)
		pos = find_next_token(line, pos)
		
		arrays_open = 0
		citem = CommandItem(asmFile=asm_filename, lineID=lid, cmdName=keyword.upper(), params=[], commentPos=-1)
		while pos < len(line):
			res = get_token(line, pos)
			if res is None:
				print(f"Parse error in {asm_filename}:{1+lid}, column {1+pos}: Parsing error!")	# TODO: print details
				return None
			(ttype, tdata, endpos) = res
			if ttype == TKTP_CTRL:
				if tdata == "[":
					arrays_open += 1
				elif tdata == "]":
					arrays_open -= 1
					if arrays_open < 0:
						print(f"Parse error in {asm_filename}:{1+lid}: Invalid array end at position {1+pos}")
						return None
			citem.params += [ParamToken(ttype, tdata, pos)]
			pos = find_next_token(line, endpos)	# skip spaces
			if pos >= len(line):
				break
			if line[pos] == ';':	# comment
				citem.commentPos = pos
				break
			if ttype == TKTP_CTRL:
				if tdata == "[":
					continue	# we don't want a comma after this control character
			if line[pos] == ',':
				pos = find_next_token(line, pos+1)	# skip spaces
			elif line[pos] == ']':
				pass	# "array end" is a valid control character that can follow any token
			else:
				print(f"Parse error in {asm_filename}:{1+lid}: Expected comma at position {1+pos}")
				return None
		if arrays_open > 0:
			print(f"Parse error in {asm_filename}:{1+lid}: Not all arrays were closed!")
			return None
		#print((lid, keyword, citem.params))
		
		cmd_list.append(citem)
	
	return (cmd_list, label_list)

def get_cjk_char_width(c: str) -> int:
	ccode = ord(c)
	if (ccode < 0x80) or (ccode == 0x00A5):	# ASCII or Yen sign
		return 1
	elif ccode == 0xF87F:
		return 0	# meta-code for special character combinations
	elif (ccode >= 0xFF61) and (ccode <= 0xFF9F):	# halfwidth Katakana
		return 1
	else:
		return 2	# everything else should be considered 2 characters wide

def get_cjk_string_width(text: str) -> int:
	return sum([get_cjk_char_width(c) for c in text])

def apply_textbox_settings(tb_state: dict, tb_settings: list) -> None:
	if tb_settings is None:
		return
	for tb in tb_settings:
		if "box_id" in tb:
			tb_id = tb["box_id"]
			if tb_state["boxes"][tb_id] is None:
				tb_state["boxes"][tb_id] = {
					"pos": None,
					"size": None,
					"open": False,
				}
			tbs_box = tb_state["boxes"][tb_id]

			if ("width" in tb) and ("height" in tb):
				tbs_box["size"] = (
					int(tb["width"]),
					int(tb["height"]),
				)
				if ("x" in tb) or ("y" in tb):
					tbs_box["pos"] = (
						int(tb.get("x", 0)),
						int(tb.get("y", 0)),
					)
				else:
					tbs_box["pos"] = None
			if "open" in tb:
				tb_state["open"] = tb["open"]
			if ("active" in tb) and tb["active"]:
				tb_state["active"] = tb_id
		else:	# no box_id specified
			tbs_box = tb_state["boxes"][tb_state["active"]] if tb_state["active"] is not None else None
			if tbs_box is not None:
				if "open" in tb:
					tb_state["open"] = tb["open"]
	return

def check_textbox_condition(reg_memory: dict, cond: dict) -> bool:
	for (rname, check_val) in cond.items():
		if rname not in reg_memory:
			return False
		if reg_memory[rname] != check_val:
			return False
	return True

def asmparam2int(param: str, badval = None) -> int:
	try:
		return int(param)
	except:
		return badval

def generate_message_table(cmd_list: list, label_list: list) -> list:
	global textbox_data
	
	cmd_lbl_list = {}
	#label_list[lbl_nm_cf] = LabelItem(cmdID=len(cmd_list), asmFile=asm_filename, lineID=lid, lblName=label_name)
	for lname in label_list:
		lbl = label_list[lname]
		cmd_lbl_list[lbl.cmdID] = lname
	
	tb_state = {
		"boxes": [None] * 0x10,
		"active": 0,
	}
	if "initial" in textbox_data:
		apply_textbox_settings(tb_state, textbox_data["initial"])
	lastLbl = None
	lblText = None
	msg_table = []	# [(lineID, labelText, menuIdx/regID, textType, tbSize, tbPos, text)]
	reg_memory = {}
	active_tb = tb_state["boxes"][tb_state["active"]]
	for (cid, citem) in enumerate(cmd_list):
		if cid in cmd_lbl_list:
			lbl_key = cmd_lbl_list[cid]
			lastLbl = label_list[lbl_key]
		
		if lastLbl is not None:
			lineDiff = citem.lineID - lastLbl.lineID
			lblText = f"{lastLbl.lblName}+{lineDiff}"
		
		cmdName = citem.cmdName.upper()
		if cmdName == "PRINT":
			# format: PRINT "text"
			tb_size = active_tb["size"] if active_tb is not None else None
			#tb_pos = active_tb["pos"] if active_tb is not None else None
			tb_pos = None	# keep "None" for now to now clutter the file too much
			msg_table += [(citem.lineID, lblText, None, "txt", tb_size, tb_pos, citem.params[0].data)]
		elif cmdName == "CMD6C":
			# menu choice
			tb_size = active_tb["size"] if active_tb is not None else None
			tb_pos = None
			idx_entry = int(citem.params[0].data)
			msg_table += [(citem.lineID, lblText, idx_entry, "sel", tb_size, tb_pos, citem.params[1].data)]
		elif cmdName == "MOVS":
			# move string to memory
			tb_size = active_tb["size"] if active_tb is not None else None
			tb_pos = None
			idx_entry = citem.params[0].data
			msg_table += [(citem.lineID, lblText, idx_entry, "str", tb_size, tb_pos, citem.params[1].data)]
		elif cmdName == "DSTR":
			# data: string
			tb_size = active_tb["size"] if active_tb is not None else None
			tb_pos = None
			msg_table += [(citem.lineID, lblText, None, "prt", tb_size, tb_pos, citem.params[0].data)]
		elif cmdName == "TBACTV":
			tb_state["active"] = int(citem.params[0].data)
			if not ((tb_state["active"] >= 0) and (tb_state["active"] < 0x10)):
				tb_state["active"] = None
			if tb_state["active"] is not None:
				if tb_state["boxes"][tb_state["active"]] is None:
					tb_state["boxes"][tb_state["active"]] = {
						"pos": None,
						"size": None,
						"open": False,
					}
				active_tb = tb_state["boxes"][tb_state["active"]]
			else:
				active_tb = None
		elif cmdName == "TBOPN":
			if active_tb is not None:
				active_tb["open"] = True
		elif cmdName == "TBCOORD":
			tb_x = asmparam2int(citem.params[0].data, -1)		# param = X position, steps of 8 pixels
			tb_y = asmparam2int(citem.params[1].data, -1)		# param = Y position, steps of 1 pixel
			tb_width = asmparam2int(citem.params[2].data, 0)	# param = X size, steps of 16 pixels
			tb_height = asmparam2int(citem.params[3].data, 0)	# param = Y size, steps of 16 pixels
			
			tb_width -= 3	# remove border
			tb_height -= 3
			if tb_width <= 0:
				tb_width = 0
			if tb_height <= 0:
				tb_height = 1
			
			if active_tb is not None:
				if tb_x >= 0 and tb_y >= 0:
					active_tb["pos"] = (
						tb_x * 8,	# 8-pixel steps -> pixels
						tb_y * 1,	# in pixels
					)
				else:
					active_tb["pos"] = None
				active_tb["size"] = (
					tb_width * 2,	# in full-width CJK, *2 for ASCII width
					tb_height,		# in lines
				)
		elif cmdName == "MOV":
			regID = citem.params[0].data
			value = citem.params[1].data
			if (type(regID) is str) and regID.startswith("r"):
				if type(value) is int:
					reg_memory[regID] = value
				else:
					reg_memory.pop(regID, None)	# remove value, as it is unknown
		elif cmdName == "CALL":
			pitem = citem.params[0]
			if "calls" in textbox_data:
				callName = pitem.data.casefold()
				for (tb_key, tb) in textbox_data["calls"].items():
					if tb_key.casefold() == callName:
						if ("condition" not in tb) or check_textbox_condition(reg_memory, tb["condition"]):
							apply_textbox_settings(tb_state, tb)
			if not ((tb_state["active"] >= 0) and (tb_state["active"] < 0x10)):
				tb_state["active"] = None
			active_tb = tb_state["boxes"][tb_state["active"]] if tb_state["active"] is not None else None
			reg_memory.clear()
		elif cmdName == "CALLSCR":
			scr_id = citem.params[0].data
			if "scalls" in textbox_data:
				for tb in textbox_data["scalls"].values():
					if check_textbox_condition(reg_memory, tb["condition"]):
						apply_textbox_settings(tb_state, tb["boxes"])
			if not ((tb_state["active"] >= 0) and (tb_state["active"] < 0x10)):
				tb_state["active"] = None
			active_tb = tb_state["boxes"][tb_state["active"]] if tb_state["active"] is not None else None
			reg_memory.clear()
		elif cmdName in ["RET", "JP"]:
			reg_memory.clear()
			active_tb = None
	return msg_table

def load_asm(fn_in: str) -> typing.List[str]:
	with open(fn_in, "rt", encoding="utf-8") as f:
		return f.readlines()

def load_parse_asm(fn_in: str) -> tuple:
	try:
		asm_lines = load_asm(fn_in)
	except IOError:
		print(f"Error loading {fn_in}")
		return 1
	ret = parse_asm(asm_lines, fn_in)
	if ret is None:
		return 2
	return ret

def asm2tsv(in_fns: str, fn_out: str) -> int:
	result = 0
	try:
		with open(fn_out, "wt") as f:
			f.write("#file\tline,idx\tlabel\ttype\ttextbox\tstring\n")

			for fn_in in in_fns:
				print(f"{fn_in} ...")
				ret = load_parse_asm(fn_in)
				if type(ret) is not tuple:
					result = max([ret, result])
					continue
				(cmd_list, label_list) = ret
				msg_list = generate_message_table(cmd_list, label_list)

				#fname = os.path.basename(fn_in)
				fname = fn_in
				for msg in msg_list:
					line_str = f"{msg[0]}"
					if msg[2] is not None:
						line_str += f",{msg[2]}"
					tbox = msg[4]
					if tbox is None:
						tbstr = "-"
					else:
						tbstr = f"{tbox[0]}x{tbox[1]}"
					tloc = msg[5]
					if tloc is not None:
						tbstr += f"@{tloc[0]},{tloc[1]}"
					f.write(f"{fname}\t{line_str}\t{msg[1]}\t{msg[3]}\t{tbstr}\t{msg[6]}\n")
	except IOError:
		print(f"Error writing {fn_out}")
		return 1

	print("Done.")
	return result

def main(argv):
	global config
	global textbox_data
	
	print("D-SHELL Scenario TSV Dumper")
	aparse = argparse.ArgumentParser()
	aparse.add_argument("-t", "--text-boxes", help="YAML file that specifies common text boxes")
	aparse.add_argument("-o", "--out-file", required=True, help="output tab-separated text table (.TSV)")
	aparse.add_argument("in_files", nargs="+", help="input assembly files (.ASM)")
	
	config = aparse.parse_args(argv[1:])
	if config.text_boxes:
		with open(config.text_boxes, "rt") as f:
			textbox_data = yaml.safe_load(f)
	
	return asm2tsv(config.in_files, config.out_file)

if __name__ == "__main__":
	sys.exit(main(sys.argv))
# vim: set tabstop=4 softtabstop=4 shiftwidth=4 noexpandtab:
