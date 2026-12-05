;
; Input	MD5   :	D955FD408318F7D82A12DDFD9AA0675E
; Input	CRC32 :	D83CC541

; File Name   :	D:\A_NIGHT\DSHELL.EXE
; Format      :	MS-DOS executable (EXE)
; Base Address:	1000h Range: FF00h-1FEFEh Loaded length: 3873h
; Entry	Point :	FF0:100

		.686p
		.mmx
		.model large

; ===========================================================================

; Segment type:	Pure code
seg000		segment	byte public 'CODE' use16
		assume cs:seg000
		assume es:nothing, ss:nothing, ds:nothing, fs:nothing, gs:nothing
		db 100h	dup(?)
		assume ss:seg000, ds:seg000

; =============== S U B	R O U T	I N E =======================================

; Attributes: noreturn

		public start
start		proc near
		mov	dx, offset aPc98DShellV0_9 ; "PC-98 D-SHELL v0.92 Copyright 1995,96 b"...
		mov	ah, 9
		int	21h		; DOS -	PRINT STRING
					; DS:DX	-> string terminated by	"$"
		push	ds
		mov	ax, cs
		dec	ax
		mov	ds, ax
		assume ds:nothing
		cmp	word ptr ds:3, 8400h
		jb	short loc_1008C
		pop	ds
		assume ds:seg000
		mov	sp, offset byte_1E98E
		mov	bx, offset byte_1E98E
		add	bx, 0Fh
		shr	bx, 4
		mov	ah, 4Ah
		int	21h		; DOS -	2+ - ADJUST MEMORY BLOCK SIZE (SETBLOCK)
					; ES = segment address of block	to change
					; BX = new size	in paragraphs
		jb	short loc_1008C
		mov	di, offset byte_13874
		xor	ax, ax

loc_1002D:				; CODE XREF: start+32j
		stosw
		cmp	di, offset byte_1E98E
		jb	short loc_1002D
		mov	bx, 1
		mov	ax, 5801h
		int	21h		; DOS -	3+ - GET/SET MEMORY ALLOCATION STRATEGY
					; AL = function	code: set allocation strategy
		mov	bx, 0D00h
		mov	ah, 48h
		int	21h		; DOS -	2+ - ALLOCATE MEMORY
					; BX = number of 16-byte paragraphs desired
		jb	short loc_1008C
		mov	scriptDataSeg, ax
		mov	scriptDataPtr, 0D000h
		mov	bx, 800h
		mov	ah, 48h
		int	21h		; DOS -	2+ - ALLOCATE MEMORY
					; BX = number of 16-byte paragraphs desired
		jb	short loc_1008C
		mov	script2DataSeg,	ax
		mov	script2DataPtr,	8000h
		call	SetupInts
		mov	si, offset startDSRData	; "\x01RUN.DSR"
		call	RunCommand

loc_10069:				; CODE XREF: swi06_WriteFileDirect+1Ej
					; swi08_malloc+11j ...
		mov	cs:curScrDataOfs, si
		call	UnloadSoundDriver
		call	RestoreInts
		mov	dl, 1Ah
		mov	ah, 2
		int	21h		; DOS -	DISPLAY	OUTPUT
					; DL = character to send to standard output
		cmp	cs:scriptExecErr, 0
		jnz	short loc_1009F
		mov	ax, 0C00h
		int	21h		; DOS -	CLEAR KEYBOARD BUFFER
					; AL must be 01h, 06h, 07h, 08h, or 0Ah.
		mov	ax, 4C00h
		int	21h		; DOS -	2+ - QUIT WITH EXIT CODE (EXIT)
					; AL = exit code
; ---------------------------------------------------------------------------

loc_1008C:				; CODE XREF: start+13j	start+26j ...
		mov	dx, offset aDShellGbgvgkvk ; "D-SHELL:ÉÅÉÇÉäÇ™ïsë´ÇµÇƒÇ¢Ç‹Ç∑\r\n$"
		push	cs
		pop	ds
		mov	ah, 9
		int	21h		; DOS -	PRINT STRING
					; DS:DX	-> string terminated by	"$"
		mov	ax, 0C00h
		int	21h		; DOS -	CLEAR KEYBOARD BUFFER
					; AL must be 01h, 06h, 07h, 08h, or 0Ah.
		mov	ax, 4CFFh
		int	21h		; DOS -	2+ - QUIT WITH EXIT CODE (EXIT)
					; AL = exit code
; ---------------------------------------------------------------------------

loc_1009F:				; CODE XREF: start+80j
		mov	dx, offset aDShellGggibVkf ; "D-SHELL:ÉGÉâÅ[Ç™î≠ê∂ÇµÇ‹ÇµÇΩ\r\n$"
		push	cs
		pop	ds
		mov	ah, 9
		int	21h		; DOS -	PRINT STRING
					; DS:DX	-> string terminated by	"$"
		mov	si, (offset script1Name+1)
		call	puts
		mov	dl, ','
		mov	ah, 2
		int	21h		; DOS -	DISPLAY	OUTPUT
					; DL = character to send to standard output
		mov	si, (offset script2Name+1)
		call	puts
		mov	dl, ','
		mov	ah, 2
		int	21h		; DOS -	DISPLAY	OUTPUT
					; DL = character to send to standard output
		mov	si, (offset script3Name+1)
		call	puts
		mov	dl, ','
		mov	ah, 2
		int	21h		; DOS -	DISPLAY	OUTPUT
					; DL = character to send to standard output
		mov	ax, curScrDataSeg
		call	put_hex16
		mov	dl, ','
		mov	ah, 2
		int	21h		; DOS -	DISPLAY	OUTPUT
					; DL = character to send to standard output
		mov	ax, curScrDataOfs
		call	put_hex16
		mov	dl, ','
		mov	ah, 2
		int	21h		; DOS -	DISPLAY	OUTPUT
					; DL = character to send to standard output
		mov	ax, word_19EC2
		call	put_hex16
		mov	dl, ','
		mov	ah, 2
		int	21h		; DOS -	DISPLAY	OUTPUT
					; DL = character to send to standard output
		mov	ax, scriptExecErr
		call	put_hex16
		mov	dl, 0Dh
		mov	ah, 2
		int	21h		; DOS -	DISPLAY	OUTPUT
					; DL = character to send to standard output
		mov	dl, 0Ah
		mov	ah, 2
		int	21h		; DOS -	DISPLAY	OUTPUT
					; DL = character to send to standard output
		mov	ax, 0C00h
		int	21h		; DOS -	CLEAR KEYBOARD BUFFER
					; AL must be 01h, 06h, 07h, 08h, or 0Ah.
		mov	ax, 4CFFh
		int	21h		; DOS -	2+ - QUIT WITH EXIT CODE (EXIT)
start		endp			; AL = exit code


; =============== S U B	R O U T	I N E =======================================


puts		proc near		; CODE XREF: start+ABp	start+B7p ...
		lodsb
		or	al, al
		jz	short locret_10119
		mov	dl, al
		mov	ah, 2
		int	21h		; DOS -	DISPLAY	OUTPUT
					; DL = character to send to standard output
		jmp	short puts
; ---------------------------------------------------------------------------

locret_10119:				; CODE XREF: puts+3j
		retn
puts		endp


; =============== S U B	R O U T	I N E =======================================


put_hex16	proc near		; CODE XREF: start+CFp	start+DBp ...
		mov	bx, ax
		xor	dh, dh
		mov	cx, 4

loc_10121:				; CODE XREF: put_hex16:loc_10145j
		rol	bx, 4
		mov	al, bl
		and	al, 0Fh
		jz	short loc_1012C
		inc	dh

loc_1012C:				; CODE XREF: put_hex16+Ej
		cmp	al, 9
		ja	short loc_10134
		add	al, '0'
		jmp	short loc_10136
; ---------------------------------------------------------------------------

loc_10134:				; CODE XREF: put_hex16+14j
		add	al, '7'

loc_10136:				; CODE XREF: put_hex16+18j
		or	dh, dh
		jnz	short loc_1013F
		cmp	cx, 1
		jnz	short loc_10145

loc_1013F:				; CODE XREF: put_hex16+1Ej
		mov	dl, al
		mov	ah, 2
		int	21h		; DOS -	DISPLAY	OUTPUT
					; DL = character to send to standard output

loc_10145:				; CODE XREF: put_hex16+23j
		loop	loc_10121
		retn
put_hex16	endp


; =============== S U B	R O U T	I N E =======================================


RunCommand	proc near		; CODE XREF: start+66p
		push	ax
		push	bx
		push	si
		push	ds
		push	es
		pushf

loc_1014E:				; CODE XREF: RunCommand+1Cj
		cld
		sti
		push	cs
		pop	es
		assume es:seg000
		lodsb			; load script command
		xor	ah, ah
		shl	ax, 1
		mov	bx, ax
		call	cs:scrJumpTable[bx]
		test	cs:scriptRunFlags, 1
		jnz	short loc_1014E
		or	cs:scriptRunFlags, 1
		popf
		pop	es
		assume es:nothing
		pop	ds
		assume ds:nothing
		pop	si
		pop	bx
		pop	ax
		retn
RunCommand	endp


; =============== S U B	R O U T	I N E =======================================


GetIntOrVar_AX	proc near		; CODE XREF: scr78_LoadDSV+1p scr23p ...
		push	bx
		lodsw
		or	ax, ax
		jns	short loc_1018A
		test	ah, 40h
		jnz	short loc_1018A
		and	ah, 3Fh
		shl	ax, 1
		mov	bx, ax
		mov	ax, word ptr cs:scriptRAM[bx]

loc_1018A:				; CODE XREF: GetIntOrVar_AX+4j
					; GetIntOrVar_AX+9j
		pop	bx
		retn
GetIntOrVar_AX	endp


; =============== S U B	R O U T	I N E =======================================


GetIntOrVar_BX	proc near		; CODE XREF: scr49+3p scr2A+15p ...
		push	ax
		lodsw
		or	ax, ax
		jns	short loc_101A3	; 0000..7FFF ->	return as is
		test	ah, 40h
		jnz	short loc_101A3	; C000..FFFF ->	return as is
		and	ah, 3Fh		; 8000..BFFF ->	read from variable memory
		shl	ax, 1
		mov	bx, ax
		mov	ax, word ptr cs:scriptRAM[bx]

loc_101A3:				; CODE XREF: GetIntOrVar_BX+4j
					; GetIntOrVar_BX+9j
		mov	bx, ax
		pop	ax
		retn
GetIntOrVar_BX	endp


; =============== S U B	R O U T	I N E =======================================


GetIntOrVar_CX	proc near		; CODE XREF: scr1D_BitClearVar+Bp
					; scr50_WaitFramesp ...
		push	ax
		push	bx
		lodsw
		or	ax, ax
		jns	short loc_101BF
		test	ah, 40h
		jnz	short loc_101BF
		and	ah, 3Fh
		shl	ax, 1
		mov	bx, ax
		mov	ax, word ptr cs:scriptRAM[bx]

loc_101BF:				; CODE XREF: GetIntOrVar_CX+5j
					; GetIntOrVar_CX+Aj
		mov	cx, ax
		pop	bx
		pop	ax
		retn
GetIntOrVar_CX	endp


; =============== S U B	R O U T	I N E =======================================


GetIntOrVar_DX	proc near		; CODE XREF: scr23+29p	scr49p	...
		push	ax
		push	bx
		lodsw
		or	ax, ax
		jns	short loc_101DC
		test	ah, 40h
		jnz	short loc_101DC
		and	ah, 3Fh
		shl	ax, 1
		mov	bx, ax
		mov	ax, word ptr cs:scriptRAM[bx]

loc_101DC:				; CODE XREF: GetIntOrVar_DX+5j
					; GetIntOrVar_DX+Aj
		mov	dx, ax
		pop	bx
		pop	ax
		retn
GetIntOrVar_DX	endp


; =============== S U B	R O U T	I N E =======================================


SetVarToInt_AX	proc near		; CODE XREF: scr16_DivVar+Ap
					; scr4E_GetSoundMode+6p ...
		push	bx
		mov	bx, ax
		lodsw
		and	ah, 3Fh
		shl	ax, 1
		xchg	ax, bx
		mov	word ptr cs:scriptRAM[bx], ax
		pop	bx
		retn
SetVarToInt_AX	endp


; =============== S U B	R O U T	I N E =======================================


SetVarToInt_BX	proc near		; CODE XREF: scr48+7p
		push	ax
		lodsw
		and	ah, 3Fh
		shl	ax, 1
		xchg	ax, bx
		mov	word ptr cs:scriptRAM[bx], ax
		mov	bx, ax
		pop	ax
		retn
SetVarToInt_BX	endp

; ---------------------------------------------------------------------------

SetVarToInt_CX:				; unused
		push	ax
		push	bx
		lodsw
		and	ah, 3Fh
		shl	ax, 1
		mov	bx, ax
		mov	word ptr cs:scriptRAM[bx], cx
		pop	bx
		pop	ax
		retn

; =============== S U B	R O U T	I N E =======================================


SetVarToInt_DX	proc near		; CODE XREF: scr48+4p scr17_ModVar+Ap	...
		push	ax
		push	bx
		lodsw
		and	ah, 3Fh
		shl	ax, 1
		mov	bx, ax
		mov	word ptr cs:scriptRAM[bx], dx
		pop	bx
		pop	ax
		retn
SetVarToInt_DX	endp


; =============== S U B	R O U T	I N E =======================================


scr_skip2	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		inc	si
		inc	si
		retn
scr_skip2	endp


; =============== S U B	R O U T	I N E =======================================


SetupInts	proc near		; CODE XREF: start+60p
		push	ax
		push	cx
		push	dx
		push	bx
		push	ds
		push	es
		pushf
		cli
		mov	ah, 1Bh
		int	21h		; DOS -	GET ALLOCATION TABLE INFORMATION FOR DEFAULT DRIVE
					; Return: DS:BX	-> FAT ID byte for default drive
		cmp	al, 1
		jnz	short loc_1024D
		cmp	cx, 400h
		jnz	short loc_1024D
		cmp	dx, 4C5h
		jnz	short loc_1024D
		inc	cs:byte_19EC6
		jmp	short loc_10262
; ---------------------------------------------------------------------------

loc_1024D:				; CODE XREF: SetupInts+Ej
					; SetupInts+14j ...
		cmp	al, 1
		jnz	short loc_10262
		cmp	cx, 200h
		jnz	short loc_10262
		cmp	dx, 0B1Fh
		jnz	short loc_10262
		inc	cs:byte_19EC6

loc_10262:				; CODE XREF: SetupInts+21j
					; SetupInts+25j ...
		mov	ah, 19h
		int	21h		; DOS -	GET DEFAULT DISK NUMBER
		mov	cs:byte_19EC8, al
		mov	ah, 3
		int	18h		; TRANSFER TO ROM BASIC
					; causes transfer to ROM-based BASIC (IBM-PC)
					; often	reboots	a compatible; often has	no effect at all
		xor	ax, ax
		mov	es, ax
		assume es:nothing
		or	byte ptr es:500h, 20h
		call	swi2B_ClearTRAM
		mov	ax, 0A00h
		int	18h		; TRANSFER TO ROM BASIC
					; causes transfer to ROM-based BASIC (IBM-PC)
					; often	reboots	a compatible; often has	no effect at all
		mov	ah, 0Ch
		int	18h		; TRANSFER TO ROM BASIC
					; causes transfer to ROM-based BASIC (IBM-PC)
					; often	reboots	a compatible; often has	no effect at all
		mov	al, 1
		out	0A6h, al	; Interrupt Controller #2, 8259A
		call	swi0F_ClearVRAM
		xor	al, al
		out	0A6h, al	; Interrupt Controller #2, 8259A
		call	swi0F_ClearVRAM
		mov	ch, 0C0h ; '¿'
		mov	ah, 42h	; 'B'
		int	18h		; TRANSFER TO ROM BASIC
					; causes transfer to ROM-based BASIC (IBM-PC)
					; often	reboots	a compatible; often has	no effect at all
		mov	al, 1
		out	6Ah, al
		mov	ah, 40h	; '@'
		int	18h		; TRANSFER TO ROM BASIC
					; causes transfer to ROM-based BASIC (IBM-PC)
					; often	reboots	a compatible; often has	no effect at all
		push	cs
		pop	ds
		assume ds:seg000
		mov	ax, 3505h
		int	21h		; DOS -	2+ - GET INTERRUPT VECTOR
					; AL = interrupt number
					; Return: ES:BX	= value	of interrupt vector
		mov	word ptr OldIntVec05, bx
		mov	word ptr OldIntVec05+2,	es
		mov	dx, offset Int05
		mov	ax, 2505h
		int	21h		; DOS -	SET INTERRUPT VECTOR
					; AL = interrupt number
					; DS:DX	= new vector to	be used	for specified interrupt
		mov	ax, 3506h
		int	21h		; DOS -	2+ - GET INTERRUPT VECTOR
					; AL = interrupt number
					; Return: ES:BX	= value	of interrupt vector
		mov	word ptr OldIntVec06, bx
		mov	word ptr OldIntVec06+2,	es
		mov	dx, offset Int06
		mov	ax, 2506h
		int	21h		; DOS -	SET INTERRUPT VECTOR
					; AL = interrupt number
					; DS:DX	= new vector to	be used	for specified interrupt
		mov	ax, 350Ah
		int	21h		; DOS -	2+ - GET INTERRUPT VECTOR
					; AL = interrupt number
					; Return: ES:BX	= value	of interrupt vector
		mov	word ptr OldIntVec0A, bx
		mov	word ptr OldIntVec0A+2,	es
		mov	dx, offset Int0A
		mov	ax, 250Ah
		int	21h		; DOS -	SET INTERRUPT VECTOR
					; AL = interrupt number
					; DS:DX	= new vector to	be used	for specified interrupt
		mov	ax, 3515h
		int	21h		; DOS -	2+ - GET INTERRUPT VECTOR
					; AL = interrupt number
					; Return: ES:BX	= value	of interrupt vector
		mov	word ptr OldIntVec15, bx
		mov	word ptr OldIntVec15+2,	es
		mov	dx, offset Int15
		mov	ax, 2515h
		int	21h		; DOS -	SET INTERRUPT VECTOR
					; AL = interrupt number
					; DS:DX	= new vector to	be used	for specified interrupt
		mov	ax, 3523h
		int	21h		; DOS -	2+ - GET INTERRUPT VECTOR
					; AL = interrupt number
					; Return: ES:BX	= value	of interrupt vector
		mov	word ptr OldIntVec23, bx
		mov	word ptr OldIntVec23+2,	es
		mov	dx, offset Int23
		mov	ax, 2523h
		int	21h		; DOS -	SET INTERRUPT VECTOR
					; AL = interrupt number
					; DS:DX	= new vector to	be used	for specified interrupt
		mov	ax, 3524h
		int	21h		; DOS -	2+ - GET INTERRUPT VECTOR
					; AL = interrupt number
					; Return: ES:BX	= value	of interrupt vector
		mov	word ptr OldIntVec24, bx
		mov	word ptr OldIntVec24+2,	es
		mov	dx, offset Int24
		mov	ax, 2524h
		int	21h		; DOS -	SET INTERRUPT VECTOR
					; AL = interrupt number
					; DS:DX	= new vector to	be used	for specified interrupt
		mov	ax, 3540h
		int	21h		; DOS -	2+ - GET INTERRUPT VECTOR
					; AL = interrupt number
					; Return: ES:BX	= value	of interrupt vector
		mov	word ptr OldIntVec40, bx
		mov	word ptr OldIntVec40+2,	es
		mov	dx, offset Int40
		mov	ax, 2540h
		int	21h		; DOS -	SET INTERRUPT VECTOR
					; AL = interrupt number
					; DS:DX	= new vector to	be used	for specified interrupt
		in	al, 2		; DMA controller, 8237A-5.
					; channel 1 current address
		mov	byte_17D18, al
		and	al, 79h
		or	al, 10h
		out	2, al		; DMA controller, 8237A-5.
					; channel 1 base address
					; (also	sets current address)
		in	al, 0Ah		; DMA controller, 8237A-5.
					; single mask bit register
					; 0-1: select channel (00=0; 01=1; 10=2; 11=3)
					; 2: 1=set mask	for channel; 0=clear mask (enable)
		mov	byte_17D19, al
		and	al, 0DFh
		or	al, 0D1h
		out	0Ah, al		; DMA controller, 8237A-5.
					; single mask bit register
					; 0-1: select channel (00=0; 01=1; 10=2; 11=3)
					; 2: 1=set mask	for channel; 0=clear mask (enable)
		out	64h, al		; 8042 keyboard	controller command register.
		mov	dx, 7FDDh
		xor	al, al
		out	dx, al
		mov	al, 80h
		out	dx, al
		mov	dx, 0BFDBh
		xor	al, al
		out	dx, al
		popf
		pop	es
		assume es:nothing
		pop	ds
		assume ds:nothing
		pop	bx
		pop	dx
		pop	cx
		pop	ax
		retn
SetupInts	endp


; =============== S U B	R O U T	I N E =======================================


RestoreInts	proc near		; CODE XREF: start+71p
		push	ax
		push	dx
		push	ds
		pushf
		cli
		mov	al, cs:byte_17D19
		out	0Ah, al		; DMA controller, 8237A-5.
					; single mask bit register
					; 0-1: select channel (00=0; 01=1; 10=2; 11=3)
					; 2: 1=set mask	for channel; 0=clear mask (enable)
		mov	al, cs:byte_17D18
		out	2, al		; DMA controller, 8237A-5.
					; channel 1 base address
					; (also	sets current address)
		lds	dx, cs:OldIntVec40
		mov	ax, 2540h
		int	21h		; DOS -	SET INTERRUPT VECTOR
					; AL = interrupt number
					; DS:DX	= new vector to	be used	for specified interrupt
		lds	dx, cs:OldIntVec24
		mov	ax, 2524h
		int	21h		; DOS -	SET INTERRUPT VECTOR
					; AL = interrupt number
					; DS:DX	= new vector to	be used	for specified interrupt
		lds	dx, cs:OldIntVec23
		mov	ax, 2523h
		int	21h		; DOS -	SET INTERRUPT VECTOR
					; AL = interrupt number
					; DS:DX	= new vector to	be used	for specified interrupt
		lds	dx, cs:OldIntVec15
		mov	ax, 2515h
		int	21h		; DOS -	SET INTERRUPT VECTOR
					; AL = interrupt number
					; DS:DX	= new vector to	be used	for specified interrupt
		lds	dx, cs:OldIntVec0A
		mov	ax, 250Ah
		int	21h		; DOS -	SET INTERRUPT VECTOR
					; AL = interrupt number
					; DS:DX	= new vector to	be used	for specified interrupt
		lds	dx, cs:OldIntVec06
		mov	ax, 2506h
		int	21h		; DOS -	SET INTERRUPT VECTOR
					; AL = interrupt number
					; DS:DX	= new vector to	be used	for specified interrupt
		lds	dx, cs:OldIntVec05
		mov	ax, 2505h
		int	21h		; DOS -	SET INTERRUPT VECTOR
					; AL = interrupt number
					; DS:DX	= new vector to	be used	for specified interrupt
		push	es
		xor	ax, ax
		mov	es, ax
		assume es:nothing
		and	byte ptr es:500h, 0DFh
		pop	es
		assume es:nothing
		mov	al, 0F1h
		mov	dx, 0
		call	swi19_SetPalFade
		call	UpdateGDCPal
		mov	al, 1
		out	0A6h, al	; Interrupt Controller #2, 8259A
		call	swi0F_ClearVRAM
		xor	al, al
		out	0A6h, al	; Interrupt Controller #2, 8259A
		call	swi0F_ClearVRAM
		call	swi2B_ClearTRAM
		mov	ah, 11h
		int	18h		; TRANSFER TO ROM BASIC
					; causes transfer to ROM-based BASIC (IBM-PC)
					; often	reboots	a compatible; often has	no effect at all
		popf
		pop	ds
		pop	dx
		pop	ax
		retn
RestoreInts	endp

; ---------------------------------------------------------------------------

Int05:					; DATA XREF: SetupInts+85o
		iret
; ---------------------------------------------------------------------------

Int06:					; DATA XREF: SetupInts+9Ao
		iret
; ---------------------------------------------------------------------------

Int0A:					; DATA XREF: SetupInts+AFo
		push	ax
		in	al, 2		; DMA controller, 8237A-5.
					; channel 1 current address
		or	al, 4
		out	2, al		; DMA controller, 8237A-5.
					; channel 1 base address
					; (also	sets current address)
		sti
		inc	cs:frameCounter
		call	UpdateGDCPal
		call	sub_11842
		call	sub_117E8
		inc	cs:byte_136BA
		out	64h, al		; 8042 keyboard	controller command register.
		in	al, 2		; DMA controller, 8237A-5.
					; channel 1 current address
		and	al, 0FBh
		out	2, al		; DMA controller, 8237A-5.
					; channel 1 base address
					; (also	sets current address)
		cmp	cs:byte_19EC7, 0
		jnz	short loc_1041D
		mov	al, 20h
		out	0, al

loc_1041D:				; CODE XREF: seg000:0517j
		pop	ax
		iret
; ---------------------------------------------------------------------------

Int15:					; DATA XREF: SetupInts+C4o
		push	ax
		push	dx
		push	ds
		in	al, 0Ah		; DMA controller, 8237A-5.
					; single mask bit register
					; 0-1: select channel (00=0; 01=1; 10=2; 11=3)
					; 2: 1=set mask	for channel; 0=clear mask (enable)
		or	al, 20h
		out	0Ah, al		; DMA controller, 8237A-5.
					; single mask bit register
					; 0-1: select channel (00=0; 01=1; 10=2; 11=3)
					; 2: 1=set mask	for channel; 0=clear mask (enable)
		sti
		mov	ax, cs
		mov	ds, ax
		assume ds:seg000
		mov	dx, 7FDDh
		mov	al, 80h
		out	dx, al
		mov	dx, 7FD9h
		in	al, dx
		and	al, 0Fh
		mov	ah, al
		mov	dx, 7FDDh
		mov	al, 0A0h
		out	dx, al
		mov	dx, 7FD9h
		in	al, dx
		shl	al, 4
		or	al, ah
		cbw
		add	word_136B4, ax
		add	word_136B4, ax
		add	word_136B4, ax
		mov	dx, 7FDDh
		mov	al, 0C0h
		out	dx, al
		mov	dx, 7FD9h
		in	al, dx
		and	al, 0Fh
		mov	ah, al
		mov	dx, 7FDDh
		mov	al, 0E0h
		out	dx, al
		mov	dx, 7FD9h
		in	al, dx
		mov	dl, al
		shl	al, 4
		or	al, ah
		cbw
		add	word_136B6, ax
		xor	ax, ax
		rol	dl, 3
		cmc
		rcl	ax, 1
		ror	dl, 3
		cmc
		rcl	ax, 1
		mov	byte_136B8, al
		call	sub_117AD
		mov	dx, 7FDDh
		xor	al, al
		out	dx, al
		jmp	short $+2
		in	al, 0Ah		; DMA controller, 8237A-5.
					; single mask bit register
					; 0-1: select channel (00=0; 01=1; 10=2; 11=3)
					; 2: 1=set mask	for channel; 0=clear mask (enable)
		and	al, 0DFh
		out	0Ah, al		; DMA controller, 8237A-5.
					; single mask bit register
					; 0-1: select channel (00=0; 01=1; 10=2; 11=3)
					; 2: 1=set mask	for channel; 0=clear mask (enable)
		mov	al, 20h
		out	8, al		; DMA 8237A-5. cmd reg bits:
					; 0: enable mem-to-mem DMA
					; 1: enable Ch0	address	hold
					; 2: disable controller
					; 3: compressed	timing mode
					; 4: enable rotating priority
					; 5: extended write mode; 0=late write
					; 6: DRQ sensing - active high
					; 7: DACK sensing - active high
		mov	al, 0Bh
		out	8, al		; DMA 8237A-5. cmd reg bits:
					; 0: enable mem-to-mem DMA
					; 1: enable Ch0	address	hold
					; 2: disable controller
					; 3: compressed	timing mode
					; 4: enable rotating priority
					; 5: extended write mode; 0=late write
					; 6: DRQ sensing - active high
					; 7: DACK sensing - active high
		jmp	short $+2
		in	al, 8		; DMA 8237A-5. status register bits:
					; 0-3: channel 0-3 has reached terminal	count
					; 4-7: channel 0-3 has a request pending
		or	al, al
		jnz	short loc_104B1
		mov	al, 20h
		out	0, al

loc_104B1:				; CODE XREF: seg000:05ABj
		pop	ds
		assume ds:nothing
		pop	dx
		pop	ax
		iret
; ---------------------------------------------------------------------------

Int23:					; DATA XREF: SetupInts+D9o
		iret
; ---------------------------------------------------------------------------

Int24:					; DATA XREF: SetupInts+EEo
		sti
		push	si
		push	di
		push	ds
		cmp	cs:byte_19EC6, 0
		jz	short loc_10518
		mov	cs:palDarkMode,	1
		call	swi00_WaitVInt
		mov	si, offset aCCCCCCCCCCCCCC ; "ÏñÏóÏóÏóÏóÏóÏóÏóÏóÏóÏóÏóÏóÏóÏóÏóÏóÏóÏóÏ"...
		push	cs
		pop	ds
		assume ds:seg000
		mov	di, 700h
		call	swi2C_DrawText_TRAM
		mov	di, 7A0h
		call	swi2C_DrawText_TRAM
		mov	di, 840h
		call	swi2C_DrawText_TRAM
		mov	byte ptr [si+9], 50h ; 'P'
		cmp	fileDiskID, 0
		jz	short loc_104F0
		inc	byte ptr [si+9]

loc_104F0:				; CODE XREF: seg000:05EBj
		mov	di, 7A4h
		call	swi2C_DrawText_TRAM
		test	ah, 1
		jz	short loc_10500
		mov	si, offset aVPsvlnuvGggibV ; "Ç≈èëÇ´çûÇ›ÉGÉâÅ[Ç™î≠ê∂ÇµÇ‹ÇµÇΩ"
		jmp	short loc_10503
; ---------------------------------------------------------------------------

loc_10500:				; CODE XREF: seg000:05F9j
		mov	si, offset aVUVNuvGggibVkf ; "Ç≈ì«Ç›çûÇ›ÉGÉâÅ[Ç™î≠ê∂ÇµÇ‹ÇµÇΩ"

loc_10503:				; CODE XREF: seg000:05FEj
		mov	di, 7B8h
		call	swi2C_DrawText_TRAM
		call	sub_11904
		call	swi00_WaitVInt
		mov	cs:palDarkMode,	0
		call	swi2B_ClearTRAM

loc_10518:				; CODE XREF: seg000:05C0j
		mov	al, 1
		pop	ds
		assume ds:nothing
		pop	di
		pop	si
		iret
; ---------------------------------------------------------------------------

Int40:					; DATA XREF: SetupInts+103o
		sti
		push	bp
		mov	bp, ax
		and	bp, 0FF00h
		shr	bp, 7
		call	cs:i40JumpTable[bp]
		pop	bp
		iret

; =============== S U B	R O U T	I N E =======================================


swi00_WaitVInt	proc near		; CODE XREF: seg000:05C8p seg000:060Cp ...
		push	ax
		mov	ax, cs:frameCounter

loc_10535:				; CODE XREF: swi00_WaitVInt+Aj
		cmp	ax, cs:frameCounter
		jz	short loc_10535
		pop	ax
		retn
swi00_WaitVInt	endp


; =============== S U B	R O U T	I N E =======================================


swi01_WaitFrames proc near		; CODE XREF: seg000:0629p
					; swi2A_DrawText_VRAM+178p
					; DATA XREF: ...
		push	ax
		push	cx
		mov	cx, dx
		jcxz	short loc_10551

loc_10544:				; CODE XREF: swi01_WaitFrames+11j
		mov	ax, cs:frameCounter

loc_10548:				; CODE XREF: swi01_WaitFrames+Fj
		cmp	ax, cs:frameCounter
		jz	short loc_10548
		loop	loc_10544

loc_10551:				; CODE XREF: swi01_WaitFrames+4j
		pop	cx
		pop	ax
		retn
swi01_WaitFrames endp


; =============== S U B	R O U T	I N E =======================================


swi02_SetFrmCntr proc near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		mov	cs:frameCounter, dx
		retn
swi02_SetFrmCntr endp


; =============== S U B	R O U T	I N E =======================================


swi03_GetFrmCntr proc near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		mov	dx, cs:frameCounter
		retn
swi03_GetFrmCntr endp


; =============== S U B	R O U T	I N E =======================================


sub_10560	proc near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		push	ax
		push	ds
		push	cs
		pop	ds
		assume ds:seg000
		mov	ax, word_1347C
		mov	dx, word_1347E
		add	dx, ax
		mov	word_1347C, ax
		add	dx, 3771h
		mov	word_1347E, dx
		xchg	dh, dl
		pop	ds
		assume ds:nothing
		pop	ax
		retn
sub_10560	endp


; =============== S U B	R O U T	I N E =======================================


swi05_ReadFileDLB proc near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		push	bx
		push	cx
		push	dx
		push	ds
		push	es
		push	cx
		push	dx
		push	bx
		call	FindFileInDLBs
		mov	bx, cs:word_137B9
		cmp	cs:fileDiskID, 0
		jz	short loc_1059A
		mov	bx, cs:word_137BB

loc_1059A:				; CODE XREF: swi05_ReadFileDLB+16j
		push	ax
		mov	ax, 4200h
		int	21h		; DOS -	2+ - MOVE FILE READ/WRITE POINTER (LSEEK)
					; AL = method: offset from beginning of	file
		pop	ax
		pop	bx
		pop	dx
		pop	cx
		mov	dx, bx
		push	es
		pop	ds
		cmp	cx, ax
		jbe	short loc_105AE
		mov	cx, ax

loc_105AE:				; CODE XREF: swi05_ReadFileDLB+2Dj
		mov	bx, cs:word_137B9
		cmp	cs:fileDiskID, 0
		jz	short loc_105C0
		mov	bx, cs:word_137BB

loc_105C0:				; CODE XREF: swi05_ReadFileDLB+3Cj
		mov	ah, 3Fh
		int	21h		; DOS -	2+ - READ FROM FILE WITH HANDLE
					; BX = file handle, CX = number	of bytes to read
					; DS:DX	-> buffer
		push	ax
		push	cx
		push	di
		push	es
		mov	di, dx
		push	ds
		pop	es
		mov	cx, ax

loc_105CE:				; CODE XREF: swi05_ReadFileDLB+56j
		mov	al, [di]
		not	al		; decrypt file contents
		stosb
		loop	loc_105CE
		pop	es
		pop	di
		pop	cx
		pop	ax
		pop	es
		pop	ds
		pop	dx
		pop	cx
		pop	bx
		retn
swi05_ReadFileDLB endp


; =============== S U B	R O U T	I N E =======================================


FindFileInDLBs	proc near		; CODE XREF: swi05_ReadFileDLB+8p
					; swi07_FindFileInDLB+2p
		push	si
		push	di
		push	es
		mov	si, dx
		lodsb
		mov	cs:fileDiskID, al
		push	cs
		pop	es
		assume es:seg000

loc_105EB:				; CODE XREF: FindFileInDLBs+2Aj
		mov	di, offset dlb1TOC
		or	al, al
		jz	short loc_105F5
		mov	di, offset dlb2TOC

loc_105F5:				; CODE XREF: FindFileInDLBs+11j
		mov	dx, es:[di+0Ch]	; CX:DX	= offset of first file
		mov	cx, es:[di+0Eh]
		add	di, 10h		; skip DLB file	header

loc_10600:				; CODE XREF: FindFileInDLBs+48j
		cmp	byte ptr es:[di], 0
		jnz	short loc_1060B
		call	LoadDLBFile	; end of TOC - try to load DLB again
		jmp	short loc_105EB
; ---------------------------------------------------------------------------

loc_1060B:				; CODE XREF: FindFileInDLBs+25j
		push	si
		push	di
		push	cx
		mov	cx, 0Dh
		repe cmpsb		; compare file name
		pop	cx
		cmp	byte ptr [si-1], 0
		pop	di
		pop	si
		jz	short loc_10629
		add	dx, es:[di+0Ch]	; no match - skip file
		adc	cx, es:[di+0Eh]
		add	di, 10h		; skip TOC entry
		jmp	short loc_10600
; ---------------------------------------------------------------------------

loc_10629:				; CODE XREF: FindFileInDLBs+3Bj
		mov	ax, es:[di+0Ch]	; AX = file size
		pop	es
		assume es:nothing
		pop	di
		pop	si
		retn
FindFileInDLBs	endp


; =============== S U B	R O U T	I N E =======================================


LoadDLBFile	proc near		; CODE XREF: FindFileInDLBs+27p
		push	ax
		push	cx
		push	dx
		push	bx
		push	bp
		push	di
		push	ds
		push	es
		push	cs
		pop	ds
		assume ds:seg000
		mov	bp, offset unk_137B7
		cmp	fileDiskID, 0
		jz	short loc_10646
		inc	bp

loc_10646:				; CODE XREF: LoadDLBFile+12j
		mov	al, fileDiskID
		cmp	al, [bp+0]
		jnz	short loc_10651
		jmp	loc_1073D
; ---------------------------------------------------------------------------

loc_10651:				; CODE XREF: LoadDLBFile+1Bj
		mov	[bp+0],	al
		mov	bp, offset word_137B9
		cmp	fileDiskID, 0
		jz	short loc_10660
		inc	bp
		inc	bp

loc_10660:				; CODE XREF: LoadDLBFile+2Bj
		mov	bx, cs:[bp+0]
		cmp	bx, 0FFFFh
		jz	short loc_1066D
		mov	ah, 3Eh
		int	21h		; DOS -	2+ - CLOSE A FILE WITH HANDLE
					; BX = file handle

loc_1066D:				; CODE XREF: LoadDLBFile+36j
					; LoadDLBFile+D4j
		mov	al, cs:fileDiskID
		add	al, 'A'
		mov	byte ptr cs:aAAnight_a_dlb+0Ah,	al
		cmp	cs:byte_19EC6, 0
		jz	short loc_10698
		mov	al, cs:byte_19EC8
		add	al, 'A'
		cmp	cs:fileDiskID, 0
		jz	short loc_1068F
		inc	al

loc_1068F:				; CODE XREF: LoadDLBFile+5Aj
		mov	byte ptr cs:aAAnight_a_dlb, al ; "A:\\ANIGHT_A.DLB"
		mov	dx, offset aAAnight_a_dlb ; "A:\\ANIGHT_A.DLB"
		jmp	short loc_1069B
; ---------------------------------------------------------------------------

loc_10698:				; CODE XREF: LoadDLBFile+4Cj
		mov	dx, (offset aAAnight_a_dlb+3)

loc_1069B:				; CODE XREF: LoadDLBFile+65j
		mov	ax, 3D00h
		int	21h		; DOS -	2+ - OPEN DISK FILE WITH HANDLE
					; DS:DX	-> ASCIZ filename
					; AL = access mode
					; 0 - read
		jnb	short loc_10708
		pusha
		push	ds
		push	es
		cmp	cs:byte_19EC6, 0
		jz	short loc_10702
		mov	cs:palDarkMode,	1
		call	swi00_WaitVInt
		mov	si, offset aCCCCCCCCCCCCCC ; "ÏñÏóÏóÏóÏóÏóÏóÏóÏóÏóÏóÏóÏóÏóÏóÏóÏóÏóÏóÏ"...
		push	cs
		pop	ds
		mov	di, 700h
		call	swi2C_DrawText_TRAM
		mov	di, 7A0h
		call	swi2C_DrawText_TRAM
		mov	di, 840h
		call	swi2C_DrawText_TRAM
		mov	byte ptr [si+9], 50h ; 'P'
		cmp	fileDiskID, 0
		jz	short loc_106DB
		inc	byte ptr [si+9]

loc_106DB:				; CODE XREF: LoadDLBFile+A5j
		mov	di, 7A4h
		call	swi2C_DrawText_TRAM
		mov	si, offset aVGfgbgxgnvVUVV ; "Ç…ÉfÉBÉXÉNÇ`Çì¸ÇÍÇƒâ∫Ç≥Ç¢"
		mov	al, cs:fileDiskID
		add	al, 60h	; '`'
		mov	[si+0Bh], al
		mov	di, 7B8h
		call	swi2C_DrawText_TRAM
		call	sub_11904
		call	swi00_WaitVInt
		mov	cs:palDarkMode,	0
		call	swi2B_ClearTRAM

loc_10702:				; CODE XREF: LoadDLBFile+7Aj
		pop	es
		pop	ds
		assume ds:nothing
		popa
		jmp	loc_1066D
; ---------------------------------------------------------------------------

loc_10708:				; CODE XREF: LoadDLBFile+6Fj
		mov	cs:[bp+0], ax
		mov	dx, offset dlb1TOC
		cmp	cs:fileDiskID, 0
		jz	short loc_1071A
		mov	dx, offset dlb2TOC

loc_1071A:				; CODE XREF: LoadDLBFile+E4j
		mov	cx, 1000h
		mov	bx, ax
		mov	ah, 3Fh
		int	21h		; DOS -	2+ - READ FROM FILE WITH HANDLE
					; BX = file handle, CX = number	of bytes to read
					; DS:DX	-> buffer
		mov	di, offset dlb1TOC
		cmp	cs:fileDiskID, 0
		jz	short loc_10731
		mov	di, offset dlb2TOC

loc_10731:				; CODE XREF: LoadDLBFile+FBj
		push	cs
		pop	es
		assume es:seg000
		mov	cx, 800h	; 1000h	bytes

loc_10736:				; CODE XREF: LoadDLBFile+10Aj
		mov	ax, [di]
		not	ax		; decrypt file TOC
		stosw
		loop	loc_10736

loc_1073D:				; CODE XREF: LoadDLBFile+1Dj
		pop	es
		assume es:nothing
		pop	ds
		pop	di
		pop	bp
		pop	bx
		pop	dx
		pop	cx
		pop	ax
		retn
LoadDLBFile	endp


; =============== S U B	R O U T	I N E =======================================


swi35_ReadFileDirect proc near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		push	bx
		push	cx
		push	dx
		push	ds
		mov	cs:fileDiskID, 0
		mov	ax, 3D00h
		int	21h		; DOS -	2+ - OPEN DISK FILE WITH HANDLE
					; DS:DX	-> ASCIZ filename
					; AL = access mode
					; 0 - read
		jb	short loc_1076D
		mov	dx, bx
		push	es
		pop	ds
		mov	bx, ax
		mov	ah, 3Fh
		int	21h		; DOS -	2+ - READ FROM FILE WITH HANDLE
					; BX = file handle, CX = number	of bytes to read
					; DS:DX	-> buffer
		mov	dx, ax
		mov	ah, 3Eh
		int	21h		; DOS -	2+ - CLOSE A FILE WITH HANDLE
					; BX = file handle
		mov	ax, dx
		jmp	short loc_1076D
; ---------------------------------------------------------------------------
		xor	ax, ax

loc_1076D:				; CODE XREF: swi35_ReadFileDirect+Fj
					; swi35_ReadFileDirect+23j
		pop	ds
		pop	dx
		pop	cx
		pop	bx
		retn
swi35_ReadFileDirect endp


; =============== S U B	R O U T	I N E =======================================


swi06_WriteFileDirect proc near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		push	bx
		push	cx
		push	dx
		push	ds
		mov	cs:fileDiskID, 0
		push	cx
		xor	cx, cx
		mov	ah, 3Ch
		int	21h		; DOS -	2+ - CREATE A FILE WITH	HANDLE (CREAT)
					; CX = attributes for file
					; DS:DX	-> ASCIZ filename (may include drive and path)
		jnb	short loc_10793
		mov	cs:word_19EC2, 3C00h
		mov	cs:scriptExecErr, ax
		jmp	loc_10069
; ---------------------------------------------------------------------------

loc_10793:				; CODE XREF: swi06_WriteFileDirect+11j
		pop	cx
		mov	dx, bx
		push	es
		pop	ds
		mov	bx, ax
		mov	ah, 40h
		int	21h		; DOS -	2+ - WRITE TO FILE WITH	HANDLE
					; BX = file handle, CX = number	of bytes to write, DS:DX -> buffer
		mov	dx, ax
		mov	ah, 3Eh
		int	21h		; DOS -	2+ - CLOSE A FILE WITH HANDLE
					; BX = file handle
		mov	ax, dx
		pop	ds
		pop	dx
		pop	cx
		pop	bx
		retn
swi06_WriteFileDirect endp


; =============== S U B	R O U T	I N E =======================================


swi07_FindFileInDLB proc near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		push	ax
		push	cx
		call	FindFileInDLBs
		mov	dx, ax
		pop	cx
		pop	ax
		retn
swi07_FindFileInDLB endp


; =============== S U B	R O U T	I N E =======================================


swi08_malloc	proc near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		mov	ah, 48h
		int	21h		; DOS -	2+ - ALLOCATE MEMORY
					; BX = number of 16-byte paragraphs desired
		jnb	short locret_107C9
		mov	cs:word_19EC2, 4800h
		mov	cs:scriptExecErr, ax
		jmp	loc_10069
; ---------------------------------------------------------------------------

locret_107C9:				; CODE XREF: swi08_malloc+4j
		retn
swi08_malloc	endp


; =============== S U B	R O U T	I N E =======================================


swi09_free	proc near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		mov	ah, 49h
		int	21h		; DOS -	2+ - FREE MEMORY
					; ES = segment address of area to be freed
		jnb	short locret_107DE
		mov	cs:word_19EC2, 4900h
		mov	cs:scriptExecErr, ax
		jmp	loc_10069
; ---------------------------------------------------------------------------

locret_107DE:				; CODE XREF: swi09_free+4j
		retn
swi09_free	endp


; =============== S U B	R O U T	I N E =======================================


swi0B_SetGDCPlaneDisp proc near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		or	al, al
		js	short locret_107E9
		mov	cs:gdcPlaneDisp, al
		out	0A4h, al	; Interrupt Controller #2, 8259A

locret_107E9:				; CODE XREF: swi0B_SetGDCPlaneDisp+2j
		retn
swi0B_SetGDCPlaneDisp endp


; =============== S U B	R O U T	I N E =======================================


swi0C_GetGDCPlaneDisp proc near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		mov	al, cs:gdcPlaneDisp
		retn
swi0C_GetGDCPlaneDisp endp


; =============== S U B	R O U T	I N E =======================================


swi0D_SetGDCPlaneRW proc near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		or	al, al
		js	short locret_107F9
		mov	cs:gdcPlaneRW, al
		out	0A6h, al	; Interrupt Controller #2, 8259A

locret_107F9:				; CODE XREF: swi0D_SetGDCPlaneRW+2j
		retn
swi0D_SetGDCPlaneRW endp


; =============== S U B	R O U T	I N E =======================================


swi0E_GetGDCPlaneRW proc near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		mov	al, cs:gdcPlaneRW
		retn
swi0E_GetGDCPlaneRW endp


; =============== S U B	R O U T	I N E =======================================


swi0F_ClearVRAM	proc near		; CODE XREF: SetupInts+5Ep
					; SetupInts+65p ...
		push	ax
		push	cx
		push	di
		push	es
		mov	al, 80h
		out	7Ch, al
		xor	al, al
		out	7Eh, al
		out	7Eh, al
		out	7Eh, al
		out	7Eh, al
		xor	di, di
		push	0A800h
		pop	es
		assume es:nothing, ds:seg000
		mov	cx, 4000h
		rep stosw		; [BUG]	fills with 0F00h instead of 0000h (?)
					; or this this not matter due to the "out 7Eh, 0" above?
		xor	al, al
		out	7Ch, al
		pop	es
		assume es:nothing
		pop	di
		pop	cx
		pop	ax
		retn
swi0F_ClearVRAM	endp


; =============== S U B	R O U T	I N E =======================================


sub_10825	proc near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		push	ax
		push	cx
		push	bx
		push	di
		push	es
		mov	ah, al
		mov	al, 80h
		out	7Ch, al
		xor	al, al
		shr	ah, 1
		jnb	short loc_10838
		dec	al

loc_10838:				; CODE XREF: sub_10825+Fj
		out	7Eh, al
		xor	al, al
		shr	ah, 1
		jnb	short loc_10842
		dec	al

loc_10842:				; CODE XREF: sub_10825+19j
		out	7Eh, al
		xor	al, al
		shr	ah, 1
		jnb	short loc_1084C
		dec	al

loc_1084C:				; CODE XREF: sub_10825+23j
		out	7Eh, al
		xor	al, al
		shr	ah, 1
		jnb	short loc_10856
		dec	al

loc_10856:				; CODE XREF: sub_10825+2Dj
		out	7Eh, al
		push	0A800h
		pop	es
		assume es:nothing
		mov	ax, 50h
		sub	ax, dx

loc_10861:				; CODE XREF: sub_10825+43j
		mov	cx, dx
		rep stosb
		add	di, ax
		dec	bx
		jnz	short loc_10861
		xor	al, al
		out	7Ch, al
		pop	es
		assume es:nothing
		pop	di
		pop	bx
		pop	cx
		pop	ax
		retn
sub_10825	endp


; =============== S U B	R O U T	I N E =======================================


sub_10874	proc near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		push	ax
		push	cx
		push	di
		push	ds
		mov	ax, 50h
		sub	ax, dx
		push	bx
		push	si
		push	0A800h
		pop	ds
		assume ds:nothing

loc_10883:				; CODE XREF: sub_10874+16j
		mov	cx, dx
		rep movsb
		add	si, ax
		dec	bx
		jnz	short loc_10883
		pop	si
		pop	bx
		push	bx
		push	si
		push	0B000h
		pop	ds
		assume ds:nothing

loc_10894:				; CODE XREF: sub_10874+27j
		mov	cx, dx
		rep movsb
		add	si, ax
		dec	bx
		jnz	short loc_10894
		pop	si
		pop	bx
		push	bx
		push	si
		push	0B800h
		pop	ds
		assume ds:nothing

loc_108A5:				; CODE XREF: sub_10874+38j
		mov	cx, dx
		rep movsb
		add	si, ax
		dec	bx
		jnz	short loc_108A5
		pop	si
		pop	bx
		push	bx
		push	si
		push	0E000h
		pop	ds
		assume ds:nothing

loc_108B6:				; CODE XREF: sub_10874+49j
		mov	cx, dx
		rep movsb
		add	si, ax
		dec	bx
		jnz	short loc_108B6
		pop	si
		pop	bx
		pop	ds
		assume ds:nothing
		pop	di
		pop	cx
		pop	ax
		retn
sub_10874	endp


; =============== S U B	R O U T	I N E =======================================


sub_108C6	proc near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		push	ax
		push	cx
		push	si
		push	es
		mov	ax, 50h	; 'P'
		sub	ax, dx
		push	bx
		push	di
		push	0A800h
		pop	es
		assume es:nothing

loc_108D5:				; CODE XREF: sub_108C6+16j
		mov	cx, dx
		rep movsb
		add	di, ax
		dec	bx
		jnz	short loc_108D5
		pop	di
		pop	bx
		push	bx
		push	di
		push	0B000h
		pop	es
		assume es:nothing

loc_108E6:				; CODE XREF: sub_108C6+27j
		mov	cx, dx
		rep movsb
		add	di, ax
		dec	bx
		jnz	short loc_108E6
		pop	di
		pop	bx
		push	bx
		push	di
		push	0B800h
		pop	es
		assume es:nothing

loc_108F7:				; CODE XREF: sub_108C6+38j
		mov	cx, dx
		rep movsb
		add	di, ax
		dec	bx
		jnz	short loc_108F7
		pop	di
		pop	bx
		push	bx
		push	di
		push	0E000h
		pop	es
		assume es:nothing

loc_10908:				; CODE XREF: sub_108C6+49j
		mov	cx, dx
		rep movsb
		add	di, ax
		dec	bx
		jnz	short loc_10908
		pop	di
		pop	bx
		pop	es
		assume es:nothing
		pop	si
		pop	cx
		pop	ax
		retn
sub_108C6	endp


; =============== S U B	R O U T	I N E =======================================


sub_10918	proc near		; CODE XREF: seg000:0629p
					; sub_12576+3Dp ...
		push	ax
		push	cx
		push	bp
		push	si
		push	es
		mov	bp, 50h	; 'P'
		sub	bp, dx
		mov	al, 0C0h ; '¿'
		out	7Ch, al
		xor	al, al
		out	7Eh, al
		out	7Eh, al
		out	7Eh, al
		out	7Eh, al
		push	bx
		push	di
		push	0A800h
		pop	es
		assume es:nothing

loc_10936:				; CODE XREF: sub_10918+29j
		mov	cx, dx

loc_10938:				; CODE XREF: sub_10918+24j
		lodsb
		not	al
		stosb
		loop	loc_10938
		add	di, bp
		dec	bx
		jnz	short loc_10936
		pop	di
		pop	bx
		xor	al, al
		out	7Ch, al
		push	bx
		push	di
		push	0A800h
		pop	es

loc_1094F:				; CODE XREF: sub_10918+43j
		mov	cx, dx

loc_10951:				; CODE XREF: sub_10918+3Ej
		lodsb
		xor	es:[di], al
		inc	di
		loop	loc_10951
		add	di, bp
		dec	bx
		jnz	short loc_1094F
		pop	di
		pop	bx
		push	bx
		push	di
		push	0B000h
		pop	es
		assume es:nothing

loc_10965:				; CODE XREF: sub_10918+59j
		mov	cx, dx

loc_10967:				; CODE XREF: sub_10918+54j
		lodsb
		xor	es:[di], al
		inc	di
		loop	loc_10967
		add	di, bp
		dec	bx
		jnz	short loc_10965
		pop	di
		pop	bx
		push	bx
		push	di
		push	0B800h
		pop	es
		assume es:nothing

loc_1097B:				; CODE XREF: sub_10918+6Fj
		mov	cx, dx

loc_1097D:				; CODE XREF: sub_10918+6Aj
		lodsb
		xor	es:[di], al
		inc	di
		loop	loc_1097D
		add	di, bp
		dec	bx
		jnz	short loc_1097B
		pop	di
		pop	bx
		push	bx
		push	di
		push	0E000h
		pop	es
		assume es:nothing

loc_10991:				; CODE XREF: sub_10918+85j
		mov	cx, dx

loc_10993:				; CODE XREF: sub_10918+80j
		lodsb
		xor	es:[di], al
		inc	di
		loop	loc_10993
		add	di, bp
		dec	bx
		jnz	short loc_10991
		pop	di
		pop	bx
		pop	es
		assume es:nothing
		pop	si
		pop	bp
		pop	cx
		pop	ax
		retn
sub_10918	endp


; =============== S U B	R O U T	I N E =======================================


sub_109A7	proc near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		push	ax
		push	cx
		push	bx
		push	bp
		push	si
		push	di
		push	es
		push	dx
		mov	ax, dx
		mul	bx
		pop	dx
		sub	ax, dx
		mov	bp, ax

loc_109B8:				; CODE XREF: sub_109A7+C2j
		push	si
		push	di
		mov	di, 90C2h
		mov	ax, cs
		mov	es, ax
		assume es:seg000
		mov	cx, dx
		rep movsb
		add	si, bp
		mov	di, 90C2h
		mov	cx, dx

loc_109CC:				; CODE XREF: sub_109A7+2Aj
		lodsb
		or	cs:[di], al
		inc	di
		loop	loc_109CC
		add	si, bp
		mov	di, 90C2h
		mov	cx, dx

loc_109DA:				; CODE XREF: sub_109A7+38j
		lodsb
		or	cs:[di], al
		inc	di
		loop	loc_109DA
		add	si, bp
		mov	di, 90C2h
		mov	cx, dx

loc_109E8:				; CODE XREF: sub_109A7+46j
		lodsb
		or	cs:[di], al
		inc	di
		loop	loc_109E8
		pop	di
		push	di
		push	ds
		mov	al, 0C0h ; '¿'
		out	7Ch, al
		xor	al, al
		out	7Eh, al
		out	7Eh, al
		out	7Eh, al
		out	7Eh, al
		mov	si, 90C2h
		mov	ax, cs
		mov	ds, ax
		assume ds:seg000
		mov	ax, 0A800h
		mov	es, ax
		assume es:nothing
		mov	cx, dx
		rep movsb
		xor	al, al
		out	7Ch, al
		pop	ds
		assume ds:nothing
		pop	di
		pop	si
		push	si
		push	di
		mov	ax, 0A800h
		mov	es, ax
		mov	cx, dx

loc_10A20:				; CODE XREF: sub_109A7+7Ej
		lodsb
		or	es:[di], al
		inc	di
		loop	loc_10A20
		add	si, bp
		pop	di
		push	di
		mov	ax, 0B000h
		mov	es, ax
		assume es:nothing
		mov	cx, dx

loc_10A32:				; CODE XREF: sub_109A7+90j
		lodsb
		or	es:[di], al
		inc	di
		loop	loc_10A32
		add	si, bp
		pop	di
		push	di
		mov	ax, 0B800h
		mov	es, ax
		assume es:nothing
		mov	cx, dx

loc_10A44:				; CODE XREF: sub_109A7+A2j
		lodsb
		or	es:[di], al
		inc	di
		loop	loc_10A44
		add	si, bp
		pop	di
		push	di
		mov	ax, 0E000h
		mov	es, ax
		assume es:nothing
		mov	cx, dx

loc_10A56:				; CODE XREF: sub_109A7+B4j
		lodsb
		or	es:[di], al
		inc	di
		loop	loc_10A56
		add	si, bp
		pop	di
		pop	si
		add	si, dx
		add	di, 50h	; 'P'
		dec	bx
		jz	short loc_10A6C
		jmp	loc_109B8
; ---------------------------------------------------------------------------

loc_10A6C:				; CODE XREF: sub_109A7+C0j
		pop	es
		assume es:nothing
		pop	di
		pop	si
		pop	bp
		pop	bx
		pop	cx
		pop	ax
		retn
sub_109A7	endp


; =============== S U B	R O U T	I N E =======================================


swi15_SetImageData proc	near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		mov	word ptr cs:imgDataPtr,	dx
		mov	word ptr cs:imgDataPtr+2, ds
		retn
swi15_SetImageData endp


; =============== S U B	R O U T	I N E =======================================


swi16_GetImageData proc	near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		les	bx, cs:imgDataPtr
		retn
swi16_GetImageData endp


; =============== S U B	R O U T	I N E =======================================


swi17_DrawImgOpaque proc near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		mov	cs:drawImageMode, 0
		call	DrawImage
		retn
swi17_DrawImgOpaque endp


; =============== S U B	R O U T	I N E =======================================


swi18_DrawImgTransp proc near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		mov	cs:drawImageMode, 1
		call	DrawImage
		retn
swi18_DrawImgTransp endp


; =============== S U B	R O U T	I N E =======================================


swi19_SetPalFade proc near		; CODE XREF: RestoreInts+68p
					; seg000:0629p
					; DATA XREF: ...
		mov	cs:palFadeMode,	al
		mov	cs:palFadeTimeCur, dx
		mov	cs:palFadeTimeInit, dx
		retn
swi19_SetPalFade endp


; =============== S U B	R O U T	I N E =======================================


swi1A_SetPalette proc near		; CODE XREF: seg000:0629p
					; DrawImage:loc_10F67p
					; DATA XREF: ...
		push	ax
		push	cx
		push	di
		mov	di, offset curPalette
		mov	cx, 10h

loc_10AB1:				; CODE XREF: swi1A_SetPalette+14j
		lodsw
		test	ax, 1
		jnz	short loc_10ABA
		mov	cs:[di], ax

loc_10ABA:				; CODE XREF: swi1A_SetPalette+Dj
		inc	di
		inc	di
		loop	loc_10AB1
		pop	di
		pop	cx
		pop	ax
		retn
swi1A_SetPalette endp


; =============== S U B	R O U T	I N E =======================================


swi1B_GetPalette proc near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		push	cx
		push	si
		push	ds
		mov	si, offset curPalette
		push	cs
		pop	ds
		assume ds:seg000
		mov	cx, 10h
		rep movsw
		pop	ds
		assume ds:nothing
		pop	si
		pop	cx
		retn
swi1B_GetPalette endp


; =============== S U B	R O U T	I N E =======================================


swi1C_SetPalColor proc near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		push	bx
		test	dx, 1
		jb	short loc_10AE5
		mov	bl, al
		xor	bh, bh
		shl	bx, 1
		mov	cs:curPalette[bx], dx

loc_10AE5:				; CODE XREF: swi1C_SetPalColor+5j
		pop	bx
		retn
swi1C_SetPalColor endp


; =============== S U B	R O U T	I N E =======================================


swi1D_GetPalColor proc near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		push	bx
		mov	bl, al
		xor	bh, bh
		shl	bx, 1
		mov	dx, cs:curPalette[bx]
		pop	bx
		retn
swi1D_GetPalColor endp


; =============== S U B	R O U T	I N E =======================================


swi1E_SetTextPosPtr proc near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		push	ax
		push	cx
		push	di
		push	es
		mov	di, offset tBoxBasePosX
		push	cs
		pop	es
		assume es:seg000
		mov	cx, 4

loc_10B01:				; CODE XREF: swi1E_SetTextPosPtr+16j
		lodsw
		test	ax, ax
		js	short loc_10B09
		mov	es:[di], ax

loc_10B09:				; CODE XREF: swi1E_SetTextPosPtr+Fj
		inc	di
		inc	di
		loop	loc_10B01
		pop	es
		assume es:nothing
		pop	di
		pop	cx
		pop	ax
		retn
swi1E_SetTextPosPtr endp


; =============== S U B	R O U T	I N E =======================================


swi1F_GetTextPosPtr proc near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		push	cx
		push	si
		push	ds
		mov	si, offset tBoxBasePosX
		push	cs
		pop	ds
		assume ds:seg000
		mov	cx, 4
		rep movsw
		pop	ds
		assume ds:nothing
		pop	si
		pop	cx
		retn
swi1F_GetTextPosPtr endp


; =============== S U B	R O U T	I N E =======================================


swi20_SetTextPosReg proc near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		or	dx, dx
		js	short loc_10B2C	; negative value - don't set
		mov	cs:textPosX, dx

loc_10B2C:				; CODE XREF: swi20_SetTextPosReg+2j
		or	bx, bx
		js	short locret_10B35 ; negative value - don't set
		mov	cs:textPosY, bx

locret_10B35:				; CODE XREF: swi20_SetTextPosReg+Bj
		retn
swi20_SetTextPosReg endp


; =============== S U B	R O U T	I N E =======================================


swi21_GetTextPosReg proc near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		mov	dx, cs:textPosX
		mov	bx, cs:textPosY
		retn
swi21_GetTextPosReg endp


; =============== S U B	R O U T	I N E =======================================


swi22_SetTextSpacing proc near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		or	dx, dx
		js	short loc_10B4A
		mov	cs:tBoxSpcX, dx

loc_10B4A:				; CODE XREF: swi22_SetTextSpacing+2j
		or	bx, bx
		js	short locret_10B53
		mov	cs:tBoxSpcY, bx

locret_10B53:				; CODE XREF: swi22_SetTextSpacing+Bj
		retn
swi22_SetTextSpacing endp


; =============== S U B	R O U T	I N E =======================================


swi23_GetTextSpacing proc near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		mov	dx, cs:tBoxSpcX
		mov	bx, cs:tBoxSpcY
		retn
swi23_GetTextSpacing endp


; =============== S U B	R O U T	I N E =======================================


swi24_SetTextColor proc	near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		or	al, al
		js	short loc_10B67
		mov	cs:tColorMain, al

loc_10B67:				; CODE XREF: swi24_SetTextColor+2j
		or	dl, dl
		js	short loc_10B70
		mov	cs:tColorShadow1, dl

loc_10B70:				; CODE XREF: swi24_SetTextColor+Aj
		or	dh, dh
		js	short locret_10B79
		mov	cs:tColorShadow2, dh

locret_10B79:				; CODE XREF: swi24_SetTextColor+13j
		retn
swi24_SetTextColor endp


; =============== S U B	R O U T	I N E =======================================


swi25_GetTextColor proc	near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		mov	al, cs:tColorMain
		mov	dl, cs:tColorShadow1
		mov	dh, cs:tColorShadow2
		retn
swi25_GetTextColor endp


; =============== S U B	R O U T	I N E =======================================


swi26_SetTextBold proc near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		or	al, al
		js	short locret_10B91
		mov	cs:tBoldMode, al

locret_10B91:				; CODE XREF: swi26_SetTextBold+2j
		retn
swi26_SetTextBold endp


; =============== S U B	R O U T	I N E =======================================


swi27_GetTextBold proc near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		mov	al, cs:tBoldMode
		retn
swi27_GetTextBold endp


; =============== S U B	R O U T	I N E =======================================


swi28_SetTextDelay proc	near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		or	dx, dx
		js	short locret_10BA0
		mov	cs:textDelay, dx

locret_10BA0:				; CODE XREF: swi28_SetTextDelay+2j
		retn
swi28_SetTextDelay endp


; =============== S U B	R O U T	I N E =======================================


swi29_GetTextDelay proc	near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		mov	dx, cs:textDelay
		retn
swi29_GetTextDelay endp


; =============== S U B	R O U T	I N E =======================================


swi2A_DrawText_VRAM proc near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		push	ax
		push	cx
		push	dx
		push	bx

loc_10BAB:				; CODE XREF: swi2A_DrawText_VRAM+16j
					; swi2A_DrawText_VRAM+27j ...
		lodsb
		or	al, al
		jnz	short loc_10BB3
		jmp	loc_10D25
; ---------------------------------------------------------------------------

loc_10BB3:				; CODE XREF: swi2A_DrawText_VRAM+7j
		cmp	al, 0Ah
		jnz	short loc_10BBF
		add	cs:textPosY, 14h
		jmp	short loc_10BAB
; ---------------------------------------------------------------------------

loc_10BBF:				; CODE XREF: swi2A_DrawText_VRAM+Ej
		cmp	al, 0Dh
		jnz	short loc_10BD0
		mov	ax, cs:tBoxBasePosX
		mov	cs:textPosX, 0
		jmp	short loc_10BAB
; ---------------------------------------------------------------------------

loc_10BD0:				; CODE XREF: swi2A_DrawText_VRAM+1Aj
		cmp	al, 7Fh
		jbe	short dtxt_1byte ; 00..7F - single-byte	code
		cmp	al, 9Fh
		jbe	short dtxt_2byte ; 80..9F - double-byte	code
		cmp	al, 0DFh	; A0..DF - single-byte code
		ja	short dtxt_2byte ; E0..FF - double-byte	code

dtxt_1byte:				; CODE XREF: swi2A_DrawText_VRAM+2Bj
		pusha
		mov	dx, cs:textPosX
		mov	bx, cs:textPosY
		mov	ax, dx
		inc	ax
		inc	ax
		cmp	ax, cs:tBoxSizeX
		jb	short loc_10BFC
		xor	dx, dx
		add	bx, 10h
		add	bx, cs:tBoxSpcY

loc_10BFC:				; CODE XREF: swi2A_DrawText_VRAM+49j
		mov	ax, bx
		add	ax, 0Fh
		cmp	ax, cs:tBoxSizeY
		jb	short loc_10C0C
		xor	dx, dx
		xor	bx, bx

loc_10C0C:				; CODE XREF: swi2A_DrawText_VRAM+5Fj
		mov	cs:textPosX, dx
		mov	cs:textPosY, bx
		popa
		mov	bl, al
		mov	al, cs:tColorMain
		mov	cx, cs:tBoxBasePosX
		add	cx, cs:textPosX
		mov	dx, cs:tBoxBasePosY
		add	dx, cs:textPosY
		inc	dx
		inc	dx
		mov	al, cs:tColorShadow2
		call	j_DrawChar_ANK
		dec	dx
		mov	al, cs:tColorShadow1
		call	j_DrawChar_ANK
		dec	dx
		mov	al, cs:tColorMain
		call	j_DrawChar_ANK
		inc	cs:textPosX
		jmp	loc_10BAB
; ---------------------------------------------------------------------------

dtxt_2byte:				; CODE XREF: swi2A_DrawText_VRAM+2Fj
					; swi2A_DrawText_VRAM+33j
		mov	ah, al
		lodsb
		shl	ah, 1		; convert Shift-JIS to JIS code
		sub	al, 1Fh
		js	short loc_10C5F
		cmp	al, 60h
		adc	al, 0DEh

loc_10C5F:				; CODE XREF: swi2A_DrawText_VRAM+B2j
		add	ax, 1FA1h
		and	ax, 7F7Fh
		mov	bx, ax
		pusha
		mov	bp, 2
		cmp	ax, 2122h
		jb	short loc_10C9E	; Shift-JIS 8140 - bp=2
		cmp	ax, 212Ch
		jbe	short loc_10C9B	; Shift-JIS 8141..814B - bp=0
		cmp	ax, 2147h
		jb	short loc_10C9E	; Shift-JIS 814C..8165 - bp=2
		cmp	ax, 215Bh
		ja	short loc_10C85	; Shift-JIS >817A - jump
		test	al, 1		; Shift-JIS 8166..817A
		jnz	short loc_10C9B	; closing bracket - bp=0
		jmp	short loc_10C9E	; opening bracket - bp=2
; ---------------------------------------------------------------------------

loc_10C85:				; CODE XREF: swi2A_DrawText_VRAM+D6j
		cmp	ax, 7621h
		jb	short loc_10C9E	; Shift-JIS 817B..EB9E - bp=2
		cmp	ax, 767Eh
		jbe	short loc_10C9B
		cmp	ax, 7721h
		jb	short loc_10C9E
		cmp	ax, 777Eh
		jbe	short loc_10C9B	; Shift-JIS EB9F..EC9E - bp=0 (custom glyphs)
		jmp	short loc_10C9E	; Shift-JIS EC9F..EFFC - bp=2
; ---------------------------------------------------------------------------

loc_10C9B:				; CODE XREF: swi2A_DrawText_VRAM+CCj
					; swi2A_DrawText_VRAM+DAj ...
		mov	bp, 0

loc_10C9E:				; CODE XREF: swi2A_DrawText_VRAM+C7j
					; swi2A_DrawText_VRAM+D1j ...
		mov	dx, cs:textPosX
		mov	bx, cs:textPosY
		mov	ax, dx
		add	ax, 1
		add	ax, bp		; closing brackets are allowed to exceed the line length (bp=0)
		cmp	ax, cs:tBoxSizeX ; check whether or not	we would write exceed the X size
		jb	short loc_10CC0
		xor	dx, dx
		add	bx, 10h		; next line (Ypos += 16	pixels)
		add	bx, cs:tBoxSpcY

loc_10CC0:				; CODE XREF: swi2A_DrawText_VRAM+10Dj
		mov	ax, bx
		add	ax, 0Fh
		cmp	ax, cs:tBoxSizeY ; check whether or not	we would write exceed the Y size
		jb	short loc_10CD0
		xor	dx, dx		; reset	X and Y	position
		xor	bx, bx

loc_10CD0:				; CODE XREF: swi2A_DrawText_VRAM+123j
		mov	cs:textPosX, dx
		mov	cs:textPosY, bx
		popa
		mov	cx, cs:tBoxBasePosX
		add	cx, cs:textPosX
		mov	dx, cs:tBoxBasePosY
		add	dx, cs:textPosY
		inc	dx
		inc	dx
		mov	al, cs:tColorShadow2
		test	al, 0F0h
		jnz	short loc_10CFC
		call	j_DrawChar_SJIS	; draw shadow 2	(X+0, Y+2)

loc_10CFC:				; CODE XREF: swi2A_DrawText_VRAM+150j
		dec	dx
		mov	al, cs:tColorShadow1
		test	al, 0F0h
		jnz	short loc_10D08
		call	j_DrawChar_SJIS	; draw shadow 1	(X+0, Y+1)

loc_10D08:				; CODE XREF: swi2A_DrawText_VRAM+15Cj
		dec	dx
		mov	al, cs:tColorMain
		test	al, 0F0h
		jnz	short loc_10D14
		call	j_DrawChar_SJIS	; draw main text (X+0, Y+0)

loc_10D14:				; CODE XREF: swi2A_DrawText_VRAM+168j
		add	cs:textPosX, 2
		mov	dx, cs:textDelay
		call	swi01_WaitFrames
		jmp	loc_10BAB
; ---------------------------------------------------------------------------

loc_10D25:				; CODE XREF: swi2A_DrawText_VRAM+9j
		pop	bx
		pop	dx
		pop	cx
		pop	ax
		retn
swi2A_DrawText_VRAM endp


; =============== S U B	R O U T	I N E =======================================


j_DrawChar_ANK	proc near		; CODE XREF: swi2A_DrawText_VRAM+90p
					; swi2A_DrawText_VRAM+98p ...
		push	dx
		push	di
		shl	dx, 4
		mov	di, dx
		shl	dx, 2
		add	di, dx
		add	di, cx
		call	DrawChar_ANK
		pop	di
		pop	dx
		retn
j_DrawChar_ANK	endp


; =============== S U B	R O U T	I N E =======================================


j_DrawChar_SJIS	proc near		; CODE XREF: swi2A_DrawText_VRAM+152p
					; swi2A_DrawText_VRAM+15Ep ...
		push	dx
		push	di
		shl	dx, 4
		mov	di, dx
		shl	dx, 2
		add	di, dx
		add	di, cx
		call	DrawChar_SJIS
		pop	di
		pop	dx
		retn
j_DrawChar_SJIS	endp


; =============== S U B	R O U T	I N E =======================================


DrawChar_ANK	proc near		; CODE XREF: j_DrawChar_ANK+Ep
		push	ax
		push	cx
		push	bx
		push	si
		push	di
		push	ds
		push	es
		cld
		cli
		push	cs
		pop	ds
		assume ds:seg000
		mov	ah, al
		mov	al, 0C0h ; '¿'
		out	7Ch, al
		shr	ah, 1
		jb	short loc_10D6B
		xor	al, al
		jmp	short loc_10D6D
; ---------------------------------------------------------------------------

loc_10D6B:				; CODE XREF: DrawChar_ANK+13j
		mov	al, 0FFh

loc_10D6D:				; CODE XREF: DrawChar_ANK+17j
		out	7Eh, al
		shr	ah, 1
		jb	short loc_10D77
		xor	al, al
		jmp	short loc_10D79
; ---------------------------------------------------------------------------

loc_10D77:				; CODE XREF: DrawChar_ANK+1Fj
		mov	al, 0FFh

loc_10D79:				; CODE XREF: DrawChar_ANK+23j
		out	7Eh, al
		shr	ah, 1
		jb	short loc_10D83
		xor	al, al
		jmp	short loc_10D85
; ---------------------------------------------------------------------------

loc_10D83:				; CODE XREF: DrawChar_ANK+2Bj
		mov	al, 0FFh

loc_10D85:				; CODE XREF: DrawChar_ANK+2Fj
		out	7Eh, al
		shr	ah, 1
		jb	short loc_10D8F
		xor	al, al
		jmp	short loc_10D91
; ---------------------------------------------------------------------------

loc_10D8F:				; CODE XREF: DrawChar_ANK+37j
		mov	al, 0FFh

loc_10D91:				; CODE XREF: DrawChar_ANK+3Bj
		out	7Eh, al
		xor	bh, bh
		shl	bx, 4		; 00..FF (character code) -> 000..FF0 (offset)
		cmp	bh, 8
		jnb	short loc_10DA3
		add	bx, (offset ankFontData-200h) ;	character 20..7F -> read from ankFontData+000h..5FFh
		jmp	short loc_10DA7
; ---------------------------------------------------------------------------

loc_10DA3:				; CODE XREF: DrawChar_ANK+49j
		add	bx, (offset ankFontData-400h) ;	character A0..DF -> read from ankFontData+600h..9FFh

loc_10DA7:				; CODE XREF: DrawChar_ANK+4Fj
		mov	si, bx
		mov	ax, 0A800h
		mov	es, ax
		assume es:nothing
		mov	cx, 10h

loc_10DB1:				; CODE XREF: DrawChar_ANK+7Fj
		lodsb
		test	tBoldMode, 1
		jz	short loc_10DCB
		mov	ah, al
		shl	al, 1
		or	ah, al
		mov	dl, al
		shl	dl, 1
		xor	al, dl
		and	al, dl
		not	al
		and	al, ah

loc_10DCB:				; CODE XREF: DrawChar_ANK+65j
		mov	es:[di], al
		add	di, 50h
		loop	loc_10DB1
		xor	al, al
		out	7Ch, al
		pop	es
		assume es:nothing
		pop	ds
		assume ds:nothing
		pop	di
		pop	si
		pop	bx
		pop	cx
		pop	ax
		retn
DrawChar_ANK	endp


; =============== S U B	R O U T	I N E =======================================


DrawChar_SJIS	proc near		; CODE XREF: j_DrawChar_SJIS+Ep
		push	ax
		push	cx
		push	dx
		push	bx
		push	si
		push	di
		push	es
		cld
		cli
		mov	ah, al
		mov	al, 0Bh
		out	68h, al
		mov	al, 0C0h ; '¿'
		out	7Ch, al
		shr	ah, 1
		jb	short loc_10DFA
		xor	al, al
		jmp	short loc_10DFC
; ---------------------------------------------------------------------------

loc_10DFA:				; CODE XREF: DrawChar_SJIS+15j
		mov	al, 0FFh

loc_10DFC:				; CODE XREF: DrawChar_SJIS+19j
		out	7Eh, al
		shr	ah, 1
		jb	short loc_10E06
		xor	al, al
		jmp	short loc_10E08
; ---------------------------------------------------------------------------

loc_10E06:				; CODE XREF: DrawChar_SJIS+21j
		mov	al, 0FFh

loc_10E08:				; CODE XREF: DrawChar_SJIS+25j
		out	7Eh, al
		shr	ah, 1
		jb	short loc_10E12
		xor	al, al
		jmp	short loc_10E14
; ---------------------------------------------------------------------------

loc_10E12:				; CODE XREF: DrawChar_SJIS+2Dj
		mov	al, 0FFh

loc_10E14:				; CODE XREF: DrawChar_SJIS+31j
		out	7Eh, al
		shr	ah, 1
		jb	short loc_10E1E
		xor	al, al
		jmp	short loc_10E20
; ---------------------------------------------------------------------------

loc_10E1E:				; CODE XREF: DrawChar_SJIS+39j
		mov	al, 0FFh

loc_10E20:				; CODE XREF: DrawChar_SJIS+3Dj
		out	7Eh, al
		mov	al, bl
		out	0A1h, al	; Interrupt Controller #2, 8259A
		mov	al, bh
		sub	al, 20h	; ' '
		out	0A3h, al	; Interrupt Controller #2, 8259A
		mov	ax, 0A800h
		mov	es, ax
		assume es:nothing
		xor	bl, bl
		mov	cx, 10h

loc_10E36:				; CODE XREF: DrawChar_SJIS+8Bj
		mov	al, bl
		or	al, 20h
		out	0A5h, al	; Interrupt Controller #2, 8259A
		in	al, 0A9h	; Interrupt Controller #2, 8259A
		mov	ah, al
		mov	al, bl
		out	0A5h, al	; Interrupt Controller #2, 8259A
		in	al, 0A9h	; Interrupt Controller #2, 8259A
		test	cs:tBoldMode, 1
		jz	short loc_10E60
		mov	si, ax
		shl	ax, 1
		or	si, ax
		mov	dx, ax
		shl	dx, 1
		xor	ax, dx
		and	ax, dx
		not	ax
		and	ax, si

loc_10E60:				; CODE XREF: DrawChar_SJIS+6Dj
		xchg	ah, al
		mov	es:[di], ax
		add	di, 50h	; 'P'
		inc	bl
		loop	loc_10E36
		xor	al, al
		out	7Ch, al
		mov	al, 0Ah
		out	68h, al
		pop	es
		assume es:nothing
		pop	di
		pop	si
		pop	bx
		pop	dx
		pop	cx
		pop	ax
		retn
DrawChar_SJIS	endp


; =============== S U B	R O U T	I N E =======================================


swi2B_ClearTRAM	proc near		; CODE XREF: SetupInts+4Ep
					; RestoreInts+7Cp ...
		push	ax		; only called directly and never via Int40
		push	cx
		push	di
		push	es
		xor	di, di
		push	0A000h
		pop	es
		assume es:nothing
		mov	ax, 20h
		mov	cx, 960h
		rep stosw		; fill text RAM	with spaces
		xor	di, di
		push	0A200h
		pop	es
		assume es:nothing
		mov	ax, 0E1h
		mov	cx, 960h
		rep stosw		; reset	to default attributes
		pop	es
		assume es:nothing
		pop	di
		pop	cx
		pop	ax
		retn
swi2B_ClearTRAM	endp


; =============== S U B	R O U T	I N E =======================================


swi2C_DrawText_TRAM proc near		; CODE XREF: seg000:05D3p seg000:05D9p ...
		push	ax		; only called directly and never via Int40
		push	di
		push	es
		push	0A000h
		pop	es
		assume es:nothing

loc_10EA8:				; CODE XREF: swi2C_DrawText_TRAM+1Bj
					; swi2C_DrawText_TRAM+38j
		lodsb
		or	al, al
		jz	short loc_10EDB
		cmp	al, 80h
		jb	short loc_10EB9
		cmp	al, 0A0h
		jb	short loc_10EBE
		cmp	al, 0E0h
		jnb	short loc_10EBE

loc_10EB9:				; CODE XREF: swi2C_DrawText_TRAM+Ej
		xor	ah, ah
		stosw
		jmp	short loc_10EA8
; ---------------------------------------------------------------------------

loc_10EBE:				; CODE XREF: swi2C_DrawText_TRAM+12j
					; swi2C_DrawText_TRAM+16j
		mov	ah, al
		lodsb
		shl	ah, 1
		sub	al, 1Fh
		js	short loc_10ECB
		cmp	al, 60h
		adc	al, -22h

loc_10ECB:				; CODE XREF: swi2C_DrawText_TRAM+24j
		add	ax, 1FA1h
		and	ax, 7F7Fh
		xchg	ah, al
		sub	al, 20h
		stosw
		add	al, 80h
		stosw
		jmp	short loc_10EA8
; ---------------------------------------------------------------------------

loc_10EDB:				; CODE XREF: swi2C_DrawText_TRAM+Aj
		pop	es
		assume es:nothing
		pop	di
		pop	ax
		retn
swi2C_DrawText_TRAM endp


; =============== S U B	R O U T	I N E =======================================


sub_10EDF	proc near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		cmp	cs:byte_136B9, 0
		jnz	short locret_10EF0
		call	sub_11509
		mov	cs:byte_136B9, 1

locret_10EF0:				; CODE XREF: sub_10EDF+6j
		retn
sub_10EDF	endp


; =============== S U B	R O U T	I N E =======================================


sub_10EF1	proc near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		cmp	cs:byte_136B9, 0
		jz	short locret_10F02
		mov	cs:byte_136B9, 0
		call	sub_11739

locret_10F02:				; CODE XREF: sub_10EF1+6j
		retn
sub_10EF1	endp


; =============== S U B	R O U T	I N E =======================================


sub_10F03	proc near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		mov	al, cs:byte_136B9
		retn
sub_10F03	endp


; =============== S U B	R O U T	I N E =======================================


sub_10F08	proc near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		mov	al, cs:byte_136B8
		retn
sub_10F08	endp


; =============== S U B	R O U T	I N E =======================================


sub_10F0D	proc near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		mov	dx, cs:word_136B4
		mov	bx, cs:word_136B6
		retn
sub_10F0D	endp


; =============== S U B	R O U T	I N E =======================================


sub_10F18	proc near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		or	dx, dx
		js	short loc_10F21
		mov	cs:word_136B4, dx

loc_10F21:				; CODE XREF: sub_10F18+2j
		or	bx, bx
		js	short loc_10F2A
		mov	cs:word_136B6, bx

loc_10F2A:				; CODE XREF: sub_10F18+Bj
		call	sub_117AD
		call	sub_117E8
		retn
sub_10F18	endp


; =============== S U B	R O U T	I N E =======================================


sub_10F31	proc near		; CODE XREF: seg000:0629p
					; DATA XREF: seg000:i40JumpTableo
		push	ax
		push	cx
		push	di
		push	es
		mov	di, offset word_136AC
		push	cs
		pop	es
		assume es:seg000
		mov	cx, 4

loc_10F3D:				; CODE XREF: sub_10F31+16j
		lodsw
		test	ax, ax
		js	short loc_10F45
		mov	es:[di], ax

loc_10F45:				; CODE XREF: sub_10F31+Fj
		inc	di
		inc	di
		loop	loc_10F3D
		call	sub_117AD
		call	sub_117E8
		pop	es
		assume es:nothing
		pop	di
		pop	cx
		pop	ax
		retn
sub_10F31	endp


; =============== S U B	R O U T	I N E =======================================


DrawImage	proc near		; CODE XREF: swi17_DrawImgOpaque+6p
					; swi18_DrawImgTransp+6p
		pusha
		push	ds
		push	es
		lds	si, cs:imgDataPtr
		push	cs
		pop	es
		assume es:seg000
		test	al, al
		jnz	short loc_10F67
		add	si, 20h		; skip image palette
		jmp	short loc_10F6A
; ---------------------------------------------------------------------------

loc_10F67:				; CODE XREF: DrawImage+Cj
		call	swi1A_SetPalette ; load	image palette

loc_10F6A:				; CODE XREF: DrawImage+11j
		or	dx, dx
		jns	short loc_10F70
		mov	dx, [si]	; img+20h - default X draw position

loc_10F70:				; CODE XREF: DrawImage+18j
		inc	si
		inc	si
		or	bx, bx
		jns	short loc_10F78
		mov	bx, [si]	; img+22h - default Y draw position

loc_10F78:				; CODE XREF: DrawImage+20j
		inc	si
		inc	si
		shl	bx, 4
		add	dx, bx
		shl	bx, 2
		add	dx, bx
		mov	cs:imgDrawOfs, dx
		lodsw			; img+24h - line size in bytes (X size / 8)
		mov	cs:imgSizeX, ax
		shl	ax, 3		; bytes	-> pixels
		mov	cx, ax
		neg	ax
		mov	cs:word_17D28, ax ; image width	(pixels) * -1
		inc	ax
		mov	cs:word_17D2A, ax ; image width	(pixels) * -1 +	1
		dec	ax
		dec	ax
		mov	cs:word_17D30, ax ; image width	(pixels) * -1 -	1
		inc	ax
		inc	ax
		dec	ax
		shl	ax, 1
		mov	cs:word_17D2C, ax ; image width	(pixels) / 2
		shl	cx, 1
		mov	ax, cx
		add	ax, offset word_18FC2
		mov	cs:word_17D32, ax
		shl	cx, 1
		mov	cs:word_17D2E, cx
		add	ax, cx
		mov	cs:word_17D34, ax
		lodsw			; img+26h - number of lines (Y size)
		mov	cs:imgSizeY, ax
		; initialize LZSS nametable
		mov	di, offset lzssNametable
		push	cs
		pop	es
		mov	ax, 1000h

loc_10FD2:				; CODE XREF: DrawImage+8Aj
		mov	cx, 10h

loc_10FD5:				; CODE XREF: DrawImage+84j
		stosb
		sub	al, 10h
		loop	loc_10FD5
		add	al, 10h
		dec	ah
		jnz	short loc_10FD2
		; do actual decompression
		push	cs
		pop	es
		mov	bx, si
		mov	dh, 1
		mov	di, offset word_18FC2
		xor	al, al
		call	LZSSDecompress
		mov	cx, cs:imgSizeX
		shl	cx, 3
		rep stosw
		xor	bp, bp

loc_10FFA:				; CODE XREF: DrawImage+133j
					; DrawImage+13Bj ...
		dec	dh
		jnz	short loc_11003
		mov	dl, [bx]
		inc	bx
		mov	dh, 8

loc_11003:				; CODE XREF: DrawImage+A8j
		shl	dl, 1
		jb	short loc_11039
		dec	dh
		jnz	short loc_11010
		mov	dl, [bx]
		inc	bx
		mov	dh, 8

loc_11010:				; CODE XREF: DrawImage+B5j
		shl	dl, 1
		jb	short loc_11032
		mov	si, cs:word_17D28
		mov	si, -4
		mov	ax, cs:[di-2]
		cmp	ah, al
		jnz	short loc_11066
		cmp	si, bp
		mov	bp, si
		jnz	short loc_1102D
		jmp	loc_110FA
; ---------------------------------------------------------------------------

loc_1102D:				; CODE XREF: DrawImage+D4j
		lea	si, [di-2]
		jmp	short loc_11071
; ---------------------------------------------------------------------------

loc_11032:				; CODE XREF: DrawImage+BEj
		mov	si, cs:word_17D28
		jmp	short loc_11066
; ---------------------------------------------------------------------------

loc_11039:				; CODE XREF: DrawImage+B1j
		dec	dh
		jnz	short loc_11042
		mov	dl, [bx]
		inc	bx
		mov	dh, 8

loc_11042:				; CODE XREF: DrawImage+E7j
		shl	dl, 1
		jb	short loc_1104D
		mov	si, cs:word_17D2C
		jmp	short loc_11066
; ---------------------------------------------------------------------------

loc_1104D:				; CODE XREF: DrawImage+F0j
		dec	dh
		jnz	short loc_11056
		mov	dl, [bx]
		inc	bx
		mov	dh, 8

loc_11056:				; CODE XREF: DrawImage+FBj
		shl	dl, 1
		jb	short loc_11061
		mov	si, cs:word_17D2A
		jmp	short loc_11066
; ---------------------------------------------------------------------------

loc_11061:				; CODE XREF: DrawImage+104j
		mov	si, cs:word_17D30

loc_11066:				; CODE XREF: DrawImage+CEj
					; DrawImage+E3j ...
		cmp	si, bp
		mov	bp, si
		jnz	short loc_1106F
		jmp	loc_110FA
; ---------------------------------------------------------------------------

loc_1106F:				; CODE XREF: DrawImage+116j
		add	si, di

loc_11071:				; CODE XREF: DrawImage+DCj
		dec	dh
		jnz	short loc_1107A
		mov	dl, [bx]
		inc	bx
		mov	dh, 8

loc_1107A:				; CODE XREF: DrawImage+11Fj
		shl	dl, 1
		jb	short loc_11095
		movs	word ptr es:[di], word ptr es:[si]
		cmp	di, cs:word_17D34
		jz	short loc_1108A
		jmp	loc_10FFA
; ---------------------------------------------------------------------------

loc_1108A:				; CODE XREF: DrawImage+131j
		call	LoadImageLine
		jb	short loc_11092
		jmp	loc_10FFA
; ---------------------------------------------------------------------------

loc_11092:				; CODE XREF: DrawImage+139j
		jmp	loc_11122
; ---------------------------------------------------------------------------

loc_11095:				; CODE XREF: DrawImage+128j
		mov	ax, 1
		xor	cx, cx

loc_1109A:				; CODE XREF: DrawImage+152j
		inc	cx
		dec	dh
		jnz	short loc_110A4
		mov	dl, [bx]
		inc	bx
		mov	dh, 8

loc_110A4:				; CODE XREF: DrawImage+149j
		shl	dl, 1
		jb	short loc_1109A

loc_110A8:				; CODE XREF: DrawImage+161j
		dec	dh
		jnz	short loc_110B1
		mov	dl, [bx]
		inc	bx
		mov	dh, 8

loc_110B1:				; CODE XREF: DrawImage+156j
		shl	dl, 1
		rcl	ax, 1
		loop	loc_110A8
		jnb	short loc_110D4
		xor	cx, cx

loc_110BB:				; CODE XREF: DrawImage+16Ej
					; DrawImage+17Ej
		movs	word ptr es:[di], word ptr es:[si]
		cmp	di, cs:word_17D34
		loopne	loc_110BB
		jnz	short loc_110D4
		call	LoadImageLine
		jb	short loc_11122
		sub	si, cs:word_17D2E
		jcxz	short loc_110D4
		jmp	short loc_110BB
; ---------------------------------------------------------------------------

loc_110D4:				; CODE XREF: DrawImage+163j
					; DrawImage+170j ...
		mov	cx, ax
		mov	ax, cs:word_17D34
		sub	ax, di
		shr	ax, 1
		cmp	cx, ax
		jnb	short loc_110E8
		rep movs word ptr es:[di], word	ptr es:[si]
		jmp	loc_10FFA
; ---------------------------------------------------------------------------

loc_110E8:				; CODE XREF: DrawImage+18Cj
		sub	cx, ax
		xchg	ax, cx
		rep movs word ptr es:[di], word	ptr es:[si]
		call	LoadImageLine
		jb	short loc_11122
		sub	si, cs:word_17D2E
		jmp	short loc_110D4
; ---------------------------------------------------------------------------

loc_110FA:				; CODE XREF: DrawImage+D6j
					; DrawImage+118j
		mov	al, cs:[di-1]

loc_110FE:				; CODE XREF: DrawImage+1C2j
		call	LZSSDecompress
		stosw
		mov	al, ah
		cmp	di, cs:word_17D34
		jz	short loc_1111D

loc_1110B:				; CODE XREF: DrawImage+1CCj
		dec	dh
		jnz	short loc_11114
		mov	dl, [bx]
		inc	bx
		mov	dh, 8

loc_11114:				; CODE XREF: DrawImage+1B9j
		shl	dl, 1
		jb	short loc_110FE
		xor	bp, bp
		jmp	loc_10FFA
; ---------------------------------------------------------------------------

loc_1111D:				; CODE XREF: DrawImage+1B5j
		call	LoadImageLine
		jnb	short loc_1110B

loc_11122:				; CODE XREF: DrawImage:loc_11092j
					; DrawImage+175j ...
		pop	es
		assume es:nothing
		pop	ds
		popa
		retn
DrawImage	endp

; Input:
;   AL - LZSS nametable	offset
; Input/Output:
;   BX - pointer to compressed source
;   DH - remaining bits	in control word
;   DL - control word data
; Output:
;   AL - number	of decompressed	bytes

; =============== S U B	R O U T	I N E =======================================


LZSSDecompress	proc near		; CODE XREF: DrawImage+97p
					; DrawImage:loc_110FEp
		push	di
		push	es
		pushf
		push	cs
		pop	es
		assume es:seg000
		xor	ah, ah
		mov	si, ax
		add	si, offset lzssNametable
		dec	dh
		jnz	short loc_1113C
		mov	dl, [bx]
		inc	bx
		mov	dh, 8

loc_1113C:				; CODE XREF: LZSSDecompress+Fj
		shl	dl, 1
		jnb	short loc_1115C
		dec	dh
		jnz	short loc_11149
		mov	dl, [bx]
		inc	bx
		mov	dh, 8

loc_11149:				; CODE XREF: LZSSDecompress+1Cj
		shl	dl, 1
		jb	short loc_11152
		mov	al, es:[si]
		jmp	short loc_111B0
; ---------------------------------------------------------------------------

loc_11152:				; CODE XREF: LZSSDecompress+25j
		mov	ax, es:[si]
		xchg	ah, al
		mov	es:[si], ax
		jmp	short loc_111B0
; ---------------------------------------------------------------------------

loc_1115C:				; CODE XREF: LZSSDecompress+18j
		mov	cx, 1
		dec	dh
		jnz	short loc_11168
		mov	dl, [bx]
		inc	bx
		mov	dh, 8

loc_11168:				; CODE XREF: LZSSDecompress+3Bj
		shl	dl, 1
		jb	short loc_11187

loc_1116C:				; CODE XREF: LZSSDecompress+88j
		dec	dh
		jnz	short loc_11175
		mov	dl, [bx]
		inc	bx
		mov	dh, 8

loc_11175:				; CODE XREF: LZSSDecompress+48j
		shl	dl, 1
		rcl	cx, 1
		add	si, cx
		std
		lods	byte ptr es:[si]
		lea	di, [si+1]
		rep movs byte ptr es:[di], byte	ptr es:[si]
		stosb
		jmp	short loc_111B0
; ---------------------------------------------------------------------------

loc_11187:				; CODE XREF: LZSSDecompress+44j
		dec	dh
		jnz	short loc_11190
		mov	dl, [bx]
		inc	bx
		mov	dh, 8

loc_11190:				; CODE XREF: LZSSDecompress+63j
		shl	dl, 1
		jnb	short loc_111A1
		dec	dh
		jnz	short loc_1119D
		mov	dl, [bx]
		inc	bx
		mov	dh, 8

loc_1119D:				; CODE XREF: LZSSDecompress+70j
		shl	dl, 1
		rcl	cx, 1

loc_111A1:				; CODE XREF: LZSSDecompress+6Cj
		dec	dh
		jnz	short loc_111AA
		mov	dl, [bx]
		inc	bx
		mov	dh, 8

loc_111AA:				; CODE XREF: LZSSDecompress+7Dj
		shl	dl, 1
		rcl	cx, 1
		jmp	short loc_1116C
; ---------------------------------------------------------------------------

loc_111B0:				; CODE XREF: LZSSDecompress+2Aj
					; LZSSDecompress+34j ...
		xor	ah, ah
		mov	si, ax
		add	si, offset lzssNametable
		dec	dh
		jnz	short loc_111C1
		mov	dl, [bx]
		inc	bx
		mov	dh, 8

loc_111C1:				; CODE XREF: LZSSDecompress+94j
		shl	dl, 1
		jnb	short loc_111E3
		dec	dh
		jnz	short loc_111CE
		mov	dl, [bx]
		inc	bx
		mov	dh, 8

loc_111CE:				; CODE XREF: LZSSDecompress+A1j
		shl	dl, 1
		jb	short loc_111D7
		mov	ah, es:[si]
		jmp	short loc_1123B
; ---------------------------------------------------------------------------

loc_111D7:				; CODE XREF: LZSSDecompress+AAj
		mov	cx, es:[si]
		xchg	ch, cl
		mov	es:[si], cx
		mov	ah, cl
		jmp	short loc_1123B
; ---------------------------------------------------------------------------

loc_111E3:				; CODE XREF: LZSSDecompress+9Dj
		mov	cx, 1
		dec	dh
		jnz	short loc_111EF
		mov	dl, [bx]
		inc	bx
		mov	dh, 8

loc_111EF:				; CODE XREF: LZSSDecompress+C2j
		shl	dl, 1
		jb	short loc_11212

loc_111F3:				; CODE XREF: LZSSDecompress+113j
		dec	dh
		jnz	short loc_111FC
		mov	dl, [bx]
		inc	bx
		mov	dh, 8

loc_111FC:				; CODE XREF: LZSSDecompress+CFj
		shl	dl, 1
		rcl	cx, 1
		add	si, cx
		mov	ah, al
		std
		lods	byte ptr es:[si]
		lea	di, [si+1]
		rep movs byte ptr es:[di], byte	ptr es:[si]
		stosb
		xchg	ah, al
		jmp	short loc_1123B
; ---------------------------------------------------------------------------

loc_11212:				; CODE XREF: LZSSDecompress+CBj
		dec	dh
		jnz	short loc_1121B
		mov	dl, [bx]
		inc	bx
		mov	dh, 8

loc_1121B:				; CODE XREF: LZSSDecompress+EEj
		shl	dl, 1
		jnb	short loc_1122C
		dec	dh
		jnz	short loc_11228
		mov	dl, [bx]
		inc	bx
		mov	dh, 8

loc_11228:				; CODE XREF: LZSSDecompress+FBj
		shl	dl, 1
		rcl	cx, 1

loc_1122C:				; CODE XREF: LZSSDecompress+F7j
		dec	dh
		jnz	short loc_11235
		mov	dl, [bx]
		inc	bx
		mov	dh, 8

loc_11235:				; CODE XREF: LZSSDecompress+108j
		shl	dl, 1
		rcl	cx, 1
		jmp	short loc_111F3
; ---------------------------------------------------------------------------

loc_1123B:				; CODE XREF: LZSSDecompress+AFj
					; LZSSDecompress+BBj ...
		popf
		pop	es
		assume es:nothing
		pop	di
		retn
LZSSDecompress	endp


; =============== S U B	R O U T	I N E =======================================


LoadImageLine	proc near		; CODE XREF: DrawImage:loc_1108Ap
					; DrawImage+172p ...
		pusha
		push	ds
		push	es
		mov	ax, cs
		mov	ds, ax
		assume ds:seg000
		mov	es, ax
		assume es:seg000
		mov	si, word_17D34
		mov	di, 90C2h
		mov	cx, imgSizeX
		shl	cx, 3
		sub	si, cx
		sub	si, cx
		rep movsw
		mov	si, di
		cmp	cs:drawImageMode, 0
		jz	short loc_11269	; 0 - opaque mode
		jmp	loc_1133F	; 1 - transparent mode
; ---------------------------------------------------------------------------

loc_11269:				; CODE XREF: LoadImageLine+25j
		mov	cx, 4

loc_1126C:				; CODE XREF: LoadImageLine:loc_1132Dj
		push	cx
		mov	di, imgDrawOfs
		mov	cx, imgSizeX

loc_11275:				; CODE XREF: LoadImageLine:loc_11319j
		lodsw
		shl	al, 1
		rcl	dh, 1
		shl	al, 1
		rcl	dl, 1
		shl	al, 1
		rcl	bh, 1
		shl	al, 1
		rcl	bl, 1
		shl	ah, 1
		rcl	dh, 1
		shl	ah, 1
		rcl	dl, 1
		shl	ah, 1
		rcl	bh, 1
		shl	ah, 1
		rcl	bl, 1
		lodsw
		shl	al, 1
		rcl	dh, 1
		shl	al, 1
		rcl	dl, 1
		shl	al, 1
		rcl	bh, 1
		shl	al, 1
		rcl	bl, 1
		shl	ah, 1
		rcl	dh, 1
		shl	ah, 1
		rcl	dl, 1
		shl	ah, 1
		rcl	bh, 1
		shl	ah, 1
		rcl	bl, 1
		lodsw
		shl	al, 1
		rcl	dh, 1
		shl	al, 1
		rcl	dl, 1
		shl	al, 1
		rcl	bh, 1
		shl	al, 1
		rcl	bl, 1
		shl	ah, 1
		rcl	dh, 1
		shl	ah, 1
		rcl	dl, 1
		shl	ah, 1
		rcl	bh, 1
		shl	ah, 1
		rcl	bl, 1
		lodsw
		shl	al, 1
		rcl	dh, 1
		shl	al, 1
		rcl	dl, 1
		shl	al, 1
		rcl	bh, 1
		shl	al, 1
		rcl	bl, 1
		shl	ah, 1
		rcl	dh, 1
		shl	ah, 1
		rcl	dl, 1
		shl	ah, 1
		rcl	bh, 1
		shl	ah, 1
		rcl	bl, 1
		mov	ax, 0A800h
		mov	es, ax
		assume es:nothing
		mov	es:[di], bl
		mov	es:[di+8000h], bh
		mov	ah, 0B8h
		mov	es, ax
		assume es:nothing
		mov	es:[di], dl
		mov	ah, 0E0h
		mov	es, ax
		assume es:nothing
		mov	es:[di], dh
		inc	di
		loop	loc_11319
		jmp	short loc_1131C
; ---------------------------------------------------------------------------

loc_11319:				; CODE XREF: LoadImageLine+D6j
		jmp	loc_11275
; ---------------------------------------------------------------------------

loc_1131C:				; CODE XREF: LoadImageLine+D8j
		add	imgDrawOfs, 50h
		pop	cx
		dec	cs:imgSizeY
		jz	short loc_1133A
		loop	loc_1132D
		jmp	short loc_11330
; ---------------------------------------------------------------------------

loc_1132D:				; CODE XREF: LoadImageLine+EAj
		jmp	loc_1126C
; ---------------------------------------------------------------------------

loc_11330:				; CODE XREF: LoadImageLine+ECj
		pop	es
		assume es:nothing
		pop	ds
		assume ds:nothing
		popa
		mov	di, cs:word_17D32
		clc
		retn
; ---------------------------------------------------------------------------

loc_1133A:				; CODE XREF: LoadImageLine+E8j
		pop	es
		pop	ds
		popa
		stc
		retn
; ---------------------------------------------------------------------------

loc_1133F:				; CODE XREF: LoadImageLine+27j
		mov	cx, 4

loc_11342:				; CODE XREF: LoadImageLine:loc_1142Dj
		push	cx
		mov	di, cs:imgDrawOfs
		mov	cx, cs:imgSizeX

loc_1134D:				; CODE XREF: LoadImageLine:loc_11418j
		lodsw
		shl	al, 1
		rcl	dh, 1
		shl	al, 1
		rcl	dl, 1
		shl	al, 1
		rcl	bh, 1
		shl	al, 1
		rcl	bl, 1
		shl	ah, 1
		rcl	dh, 1
		shl	ah, 1
		rcl	dl, 1
		shl	ah, 1
		rcl	bh, 1
		shl	ah, 1
		rcl	bl, 1
		lodsw
		shl	al, 1
		rcl	dh, 1
		shl	al, 1
		rcl	dl, 1
		shl	al, 1
		rcl	bh, 1
		shl	al, 1
		rcl	bl, 1
		shl	ah, 1
		rcl	dh, 1
		shl	ah, 1
		rcl	dl, 1
		shl	ah, 1
		rcl	bh, 1
		shl	ah, 1
		rcl	bl, 1
		lodsw
		shl	al, 1
		rcl	dh, 1
		shl	al, 1
		rcl	dl, 1
		shl	al, 1
		rcl	bh, 1
		shl	al, 1
		rcl	bl, 1
		shl	ah, 1
		rcl	dh, 1
		shl	ah, 1
		rcl	dl, 1
		shl	ah, 1
		rcl	bh, 1
		shl	ah, 1
		rcl	bl, 1
		lodsw
		shl	al, 1
		rcl	dh, 1
		shl	al, 1
		rcl	dl, 1
		shl	al, 1
		rcl	bh, 1
		shl	al, 1
		rcl	bl, 1
		shl	ah, 1
		rcl	dh, 1
		shl	ah, 1
		rcl	dl, 1
		shl	ah, 1
		rcl	bh, 1
		shl	ah, 1
		rcl	bl, 1
		mov	ah, bl
		or	ah, bh
		or	ah, dl
		or	ah, dh
		not	ah
		push	0A800h
		pop	es
		assume es:nothing
		mov	al, es:[di]
		and	al, ah
		or	al, bl
		mov	es:[di], al
		push	0B000h
		pop	es
		assume es:nothing
		mov	al, es:[di]
		and	al, ah
		or	al, bh
		mov	es:[di], al
		push	0B800h
		pop	es
		assume es:nothing
		mov	al, es:[di]
		and	al, ah
		or	al, dl
		mov	es:[di], al
		push	0E000h
		pop	es
		assume es:nothing
		mov	al, es:[di]
		and	al, ah
		or	al, dh
		mov	es:[di], al
		inc	di
		loop	loc_11418
		jmp	short loc_1141B
; ---------------------------------------------------------------------------

loc_11418:				; CODE XREF: LoadImageLine+1D5j
		jmp	loc_1134D
; ---------------------------------------------------------------------------

loc_1141B:				; CODE XREF: LoadImageLine+1D7j
		add	cs:imgDrawOfs, 50h
		pop	cx
		dec	cs:imgSizeY
		jz	short loc_1143A
		loop	loc_1142D
		jmp	short loc_11430
; ---------------------------------------------------------------------------

loc_1142D:				; CODE XREF: LoadImageLine+1EAj
		jmp	loc_11342
; ---------------------------------------------------------------------------

loc_11430:				; CODE XREF: LoadImageLine+1ECj
		pop	es
		assume es:nothing
		pop	ds
		popa
		mov	di, cs:word_17D32
		clc
		retn
; ---------------------------------------------------------------------------

loc_1143A:				; CODE XREF: LoadImageLine+1E8j
		pop	es
		pop	ds
		popa
		stc
		retn
LoadImageLine	endp


; =============== S U B	R O U T	I N E =======================================


UpdateGDCPal	proc near		; CODE XREF: RestoreInts+6Bp
					; seg000:04FBp
		pusha
		mov	al, cs:palFadeStep
		mov	dx, cs:palFadeTimeCur
		or	dx, dx
		jnz	short loc_11453
		mov	al, cs:palFadeMode
		jmp	short loc_11474
; ---------------------------------------------------------------------------

loc_11453:				; CODE XREF: UpdateGDCPal+Cj
		mov	dx, cs:palFadeTimeCur
		dec	dx
		jnz	short loc_1146F
		cmp	al, cs:palFadeMode
		jz	short loc_1146A
		jl	short loc_11468
		dec	al
		jmp	short loc_1146A
; ---------------------------------------------------------------------------

loc_11468:				; CODE XREF: UpdateGDCPal+23j
		inc	al

loc_1146A:				; CODE XREF: UpdateGDCPal+21j
					; UpdateGDCPal+27j
		mov	dx, cs:palFadeTimeInit

loc_1146F:				; CODE XREF: UpdateGDCPal+1Aj
		mov	cs:palFadeTimeCur, dx

loc_11474:				; CODE XREF: UpdateGDCPal+12j
		mov	cs:palFadeStep,	al
		mov	dx, cs:palFadeTimeCur
		or	dx, dx
		xor	ah, ah		; palette colour index = 0
		mov	cx, 10h		; loop over 16 colours

loc_11484:				; CODE XREF: UpdateGDCPal+ADj
		push	ax
		mov	al, ah
		out	0A8h, al	; GDC: set colour index
		mov	bl, ah
		xor	bh, bh
		shl	bx, 1
		mov	dx, cs:curPalette[bx]
		mov	al, cs:palFadeStep
		add	al, 0Fh
		xor	ah, ah
		shl	ax, 4
		add	ax, offset palFadeLUT
		mov	si, ax
		mov	bx, dx
		rol	bx, 4
		and	bx, 0Fh
		mov	al, cs:[bx+si]
		cmp	cs:palDarkMode,	0
		jz	short loc_114B9
		shr	al, 1		; dark mode: halve intensity

loc_114B9:				; CODE XREF: UpdateGDCPal+76j
		out	0AAh, al	; GDC: set colour Green
		mov	bx, dx
		shr	bx, 7
		and	bx, 0Fh
		mov	al, cs:[bx+si]
		cmp	cs:palDarkMode,	0
		jz	short loc_114D0
		shr	al, 1		; dark mode: halve intensity

loc_114D0:				; CODE XREF: UpdateGDCPal+8Dj
		out	0ACh, al	; GDC: set colour Red
		mov	bx, dx
		shr	bx, 2
		and	bx, 0Fh
		mov	al, cs:[bx+si]
		cmp	cs:palDarkMode,	0
		jz	short loc_114E7
		shr	al, 1		; dark mode: halve intensity

loc_114E7:				; CODE XREF: UpdateGDCPal+A4j
		out	0AEh, al	; GDC: set colour Blue
		pop	ax
		inc	ah
		loop	loc_11484
		mov	al, cs:palFadeStep
		cmp	al, cs:palFadeMode
		jnz	short loc_11507
		mov	cs:palFadeTimeCur, 0FFFFh
		mov	cs:palFadeTimeInit, 0FFFFh

loc_11507:				; CODE XREF: UpdateGDCPal+B8j
		popa
		retn
UpdateGDCPal	endp


; =============== S U B	R O U T	I N E =======================================


sub_11509	proc near		; CODE XREF: sub_10EDF+8p
					; sub_117E8+52p
		push	ax
		push	bx
		push	cx
		push	dx
		push	si
		push	di
		push	ds
		push	es
		pushf
		cld
		cli
		mov	al, cs:gdcPlaneDisp
		out	0A6h, al
		mov	cs:byte_18837, al
		mov	ax, cs:word_136BE
		shl	ax, 4
		mov	dx, ax
		shl	ax, 2
		add	dx, ax
		mov	ax, cs:word_136BC
		shr	ax, 3
		add	ax, dx
		mov	cs:word_18839, ax
		mov	di, offset byte_18D3F
		push	cs
		pop	es
		assume es:seg000
		mov	si, cs:word_18839
		mov	cx, 0A800h
		mov	ds, cx
		assume ds:nothing
		mov	cx, 20h	; ' '

loc_1154B:				; CODE XREF: sub_11509+48j
		movsw
		movsw
		movsb
		add	si, 4Bh	; 'K'
		loop	loc_1154B
		mov	si, cs:word_18839
		mov	cx, 0B000h
		mov	ds, cx
		assume ds:nothing
		mov	cx, 20h	; ' '

loc_11560:				; CODE XREF: sub_11509+5Dj
		movsw
		movsw
		movsb
		add	si, 4Bh	; 'K'
		loop	loc_11560
		mov	si, cs:word_18839
		mov	cx, 0B800h
		mov	ds, cx
		assume ds:nothing
		mov	cx, 20h	; ' '

loc_11575:				; CODE XREF: sub_11509+72j
		movsw
		movsw
		movsb
		add	si, 4Bh	; 'K'
		loop	loc_11575
		mov	si, cs:word_18839
		mov	cx, 0E000h
		mov	ds, cx
		assume ds:nothing
		mov	cx, 20h	; ' '

loc_1158A:				; CODE XREF: sub_11509+87j
		movsw
		movsw
		movsb
		add	si, 4Bh	; 'K'
		loop	loc_1158A
		push	cs
		pop	ds
		assume ds:seg000
		mov	si, offset byte_1883F
		cmp	cs:byte_136BB, 0
		jz	short loc_115A3
		add	si, 280h

loc_115A3:				; CODE XREF: sub_11509+94j
		mov	di, ax
		mov	cx, 20h	; ' '

loc_115A8:				; CODE XREF: sub_11509:loc_11726j
		push	cx
		mov	dx, [si]
		xchg	dh, dl
		mov	bx, [si+2]
		xchg	bh, bl
		mov	al, 0FFh
		push	cx
		mov	cx, word_136B4
		and	cx, 7
		jcxz	short loc_115C7

loc_115BE:				; CODE XREF: sub_11509+BCj
		stc
		rcr	dx, 1
		rcr	bx, 1
		rcr	al, 1
		loop	loc_115BE

loc_115C7:				; CODE XREF: sub_11509+B3j
		pop	cx
		push	si
		push	0A800h
		pop	es
		assume es:nothing
		and	es:[di], dh
		and	es:[di+1], dl
		and	es:[di+2], bh
		and	es:[di+3], bl
		and	es:[di+4], al
		push	0B000h
		pop	es
		assume es:nothing
		and	es:[di], dh
		and	es:[di+1], dl
		and	es:[di+2], bh
		and	es:[di+3], bl
		and	es:[di+4], al
		push	0B800h
		pop	es
		assume es:nothing
		and	es:[di], dh
		and	es:[di+1], dl
		and	es:[di+2], bh
		and	es:[di+3], bl
		and	es:[di+4], al
		push	0E000h
		pop	es
		assume es:nothing
		and	es:[di], dh
		and	es:[di+1], dl
		and	es:[di+2], bh
		and	es:[di+3], bl
		and	es:[di+4], al
		mov	dx, [si+80h]
		xchg	dh, dl
		mov	bx, [si+82h]
		xchg	bh, bl
		mov	al, 0
		push	cx
		mov	cx, word_136B4
		and	cx, 7
		jcxz	short loc_11646

loc_1163D:				; CODE XREF: sub_11509+13Bj
		clc
		rcr	dx, 1
		rcr	bx, 1
		rcr	al, 1
		loop	loc_1163D

loc_11646:				; CODE XREF: sub_11509+132j
		pop	cx
		push	0A800h
		pop	es
		assume es:nothing
		xor	es:[di], dh
		xor	es:[di+1], dl
		xor	es:[di+2], bh
		xor	es:[di+3], bl
		xor	es:[di+4], al
		add	si, 80h	; 'Ä'
		mov	dx, [si+80h]
		xchg	dh, dl
		mov	bx, [si+82h]
		xchg	bh, bl
		mov	al, 0
		push	cx
		mov	cx, word_136B4
		and	cx, 7
		jcxz	short loc_11683

loc_1167A:				; CODE XREF: sub_11509+178j
		clc
		rcr	dx, 1
		rcr	bx, 1
		rcr	al, 1
		loop	loc_1167A

loc_11683:				; CODE XREF: sub_11509+16Fj
		pop	cx
		push	0B000h
		pop	es
		assume es:nothing
		xor	es:[di], dh
		xor	es:[di+1], dl
		xor	es:[di+2], bh
		xor	es:[di+3], bl
		xor	es:[di+4], al
		add	si, 80h	; 'Ä'
		mov	dx, [si+80h]
		xchg	dh, dl
		mov	bx, [si+82h]
		xchg	bh, bl
		mov	al, 0
		push	cx
		mov	cx, word_136B4
		and	cx, 7
		jcxz	short loc_116C0

loc_116B7:				; CODE XREF: sub_11509+1B5j
		clc
		rcr	dx, 1
		rcr	bx, 1
		rcr	al, 1
		loop	loc_116B7

loc_116C0:				; CODE XREF: sub_11509+1ACj
		pop	cx
		push	0B800h
		pop	es
		assume es:nothing
		xor	es:[di], dh
		xor	es:[di+1], dl
		xor	es:[di+2], bh
		xor	es:[di+3], bl
		xor	es:[di+4], al
		add	si, 80h	; 'Ä'
		mov	dx, [si+80h]
		xchg	dh, dl
		mov	bx, [si+82h]
		xchg	bh, bl
		mov	al, 0
		push	cx
		mov	cx, word_136B4
		and	cx, 7
		jcxz	short loc_116FD

loc_116F4:				; CODE XREF: sub_11509+1F2j
		clc
		rcr	dx, 1
		rcr	bx, 1
		rcr	al, 1
		loop	loc_116F4

loc_116FD:				; CODE XREF: sub_11509+1E9j
		pop	cx
		push	0E000h
		pop	es
		assume es:nothing
		xor	es:[di], dh
		xor	es:[di+1], dl
		xor	es:[di+2], bh
		xor	es:[di+3], bl
		xor	es:[di+4], al
		add	si, 80h	; 'Ä'
		pop	si
		inc	si
		inc	si
		inc	si
		inc	si
		add	di, 50h	; 'P'
		pop	cx
		loop	loc_11726
		jmp	short loc_11729
; ---------------------------------------------------------------------------

loc_11726:				; CODE XREF: sub_11509+219j
		jmp	loc_115A8
; ---------------------------------------------------------------------------

loc_11729:				; CODE XREF: sub_11509+21Bj
		mov	al, cs:gdcPlaneRW
		out	0A6h, al	; Interrupt Controller #2, 8259A
		popf
		pop	es
		assume es:nothing
		pop	ds
		assume ds:nothing
		pop	di
		pop	si
		pop	dx
		pop	cx
		pop	bx
		pop	ax
		retn
sub_11509	endp


; =============== S U B	R O U T	I N E =======================================


sub_11739	proc near		; CODE XREF: sub_10EF1+Ep
					; sub_117E8+4Fp
		push	ax
		push	cx
		push	si
		push	di
		push	ds
		push	es
		pushf
		cld
		cli
		mov	al, cs:byte_18837
		out	0A6h, al	; Interrupt Controller #2, 8259A
		mov	si, offset byte_18D3F
		mov	cx, cs
		mov	ds, cx
		assume ds:seg000
		mov	di, word_18839
		mov	cx, 0A800h
		mov	es, cx
		assume es:nothing
		mov	cx, 20h	; ' '

loc_1175B:				; CODE XREF: sub_11739+28j
		movsw
		movsw
		movsb
		add	di, 4Bh	; 'K'
		loop	loc_1175B
		mov	di, word_18839
		mov	cx, 0B000h
		mov	es, cx
		assume es:nothing
		mov	cx, 20h	; ' '

loc_1176F:				; CODE XREF: sub_11739+3Cj
		movsw
		movsw
		movsb
		add	di, 4Bh	; 'K'
		loop	loc_1176F
		mov	di, word_18839
		mov	cx, 0B800h
		mov	es, cx
		assume es:nothing
		mov	cx, 20h	; ' '

loc_11783:				; CODE XREF: sub_11739+50j
		movsw
		movsw
		movsb
		add	di, 4Bh	; 'K'
		loop	loc_11783
		mov	di, word_18839
		mov	cx, 0E000h
		mov	es, cx
		assume es:nothing
		mov	cx, 20h	; ' '

loc_11797:				; CODE XREF: sub_11739+64j
		movsw
		movsw
		movsb
		add	di, 4Bh	; 'K'
		loop	loc_11797
		mov	al, cs:gdcPlaneRW
		out	0A6h, al	; Interrupt Controller #2, 8259A
		popf
		pop	es
		assume es:nothing
		pop	ds
		assume ds:nothing
		pop	di
		pop	si
		pop	cx
		pop	ax
		retn
sub_11739	endp


; =============== S U B	R O U T	I N E =======================================


sub_117AD	proc near		; CODE XREF: seg000:058Cp
					; sub_10F18:loc_10F2Ap	...
		push	ax
		push	ds
		push	cs
		pop	ds
		assume ds:seg000
		mov	ax, word_136B4
		cmp	ax, word_136AC
		jge	short loc_117BF
		mov	ax, word_136AC
		jmp	short loc_117C8
; ---------------------------------------------------------------------------

loc_117BF:				; CODE XREF: sub_117AD+Bj
		cmp	ax, word_136B0
		jle	short loc_117CB
		mov	ax, word_136B0

loc_117C8:				; CODE XREF: sub_117AD+10j
		mov	word_136B4, ax

loc_117CB:				; CODE XREF: sub_117AD+16j
		mov	ax, word_136B6
		cmp	ax, word_136AE
		jge	short loc_117D9
		mov	ax, word_136AE
		jmp	short loc_117E2
; ---------------------------------------------------------------------------

loc_117D9:				; CODE XREF: sub_117AD+25j
		cmp	ax, word_136B2
		jle	short loc_117E5
		mov	ax, word_136B2

loc_117E2:				; CODE XREF: sub_117AD+2Aj
		mov	word_136B6, ax

loc_117E5:				; CODE XREF: sub_117AD+30j
		pop	ds
		assume ds:nothing
		pop	ax
		retn
sub_117AD	endp


; =============== S U B	R O U T	I N E =======================================


sub_117E8	proc near		; CODE XREF: seg000:0501p
					; sub_10F18+15p ...
		push	ax
		push	dx
		push	ds
		pushf
		cli
		cld
		push	cs
		pop	ds
		assume ds:seg000
		xor	dx, dx
		mov	ax, word_136B4
		cmp	ax, word_136BC
		jz	short loc_117FF
		mov	word_136BC, ax
		inc	dx

loc_117FF:				; CODE XREF: sub_117E8+11j
		mov	ax, word_136B6
		cmp	ax, word_136BE
		jz	short loc_1180C
		mov	word_136BE, ax
		inc	dx

loc_1180C:				; CODE XREF: sub_117E8+1Ej
		cmp	byte_136BA, 10h
		jb	short loc_11822
		mov	byte_136BA, 0
		inc	byte_136BB
		and	byte_136BB, 1
		inc	dx

loc_11822:				; CODE XREF: sub_117E8+29j
		mov	al, byte_18837
		cmp	al, gdcPlaneDisp
		jz	short loc_1182C
		inc	dx

loc_1182C:				; CODE XREF: sub_117E8+41j
		or	dx, dx
		jz	short loc_1183D
		cmp	byte_136B9, 0
		jz	short loc_1183D
		call	sub_11739
		call	sub_11509

loc_1183D:				; CODE XREF: sub_117E8+46j
					; sub_117E8+4Dj
		popf
		pop	ds
		assume ds:nothing
		pop	dx
		pop	ax
		retn
sub_117E8	endp


; =============== S U B	R O U T	I N E =======================================


sub_11842	proc near		; CODE XREF: seg000:04FEp
		pusha
		push	es
		mov	al, cs:byte_136B8
		shl	al, 4
		push	0
		pop	es
		assume es:nothing
		mov	ah, es:52Ah
		test	ah, 1
		jz	short loc_1185A
		or	al, 20h

loc_1185A:				; CODE XREF: sub_11842+14j
		mov	ah, es:52Dh
		test	ah, 10h
		jz	short loc_11866
		or	al, 10h

loc_11866:				; CODE XREF: sub_11842+20j
		mov	ah, es:52Fh
		test	ah, 2
		jz	short loc_11872
		or	al, 20h

loc_11872:				; CODE XREF: sub_11842+2Cj
		test	ah, 4
		jz	short loc_11879
		or	al, 10h

loc_11879:				; CODE XREF: sub_11842+33j
		mov	ah, es:530h
		test	ah, 10h
		jz	short loc_11885
		or	al, 10h

loc_11885:				; CODE XREF: sub_11842+3Fj
		mov	ah, es:531h
		test	ah, 4
		jz	short loc_11891
		or	al, 1

loc_11891:				; CODE XREF: sub_11842+4Bj
		test	ah, 8
		jz	short loc_11898
		or	al, 4

loc_11898:				; CODE XREF: sub_11842+52j
		test	ah, 10h
		jz	short loc_1189F
		or	al, 8

loc_1189F:				; CODE XREF: sub_11842+59j
		test	ah, 20h
		jz	short loc_118A6
		or	al, 2

loc_118A6:				; CODE XREF: sub_11842+60j
		mov	ah, es:532h
		test	ah, 8
		jz	short loc_118B2
		or	al, 1

loc_118B2:				; CODE XREF: sub_11842+6Cj
		test	ah, 40h
		jz	short loc_118B9
		or	al, 4

loc_118B9:				; CODE XREF: sub_11842+73j
		test	ah, 80h
		jz	short loc_118C0
		or	al, 10h

loc_118C0:				; CODE XREF: sub_11842+7Aj
		mov	ah, es:533h
		test	ah, 1
		jz	short loc_118CC
		or	al, 8

loc_118CC:				; CODE XREF: sub_11842+86j
		test	ah, 8
		jz	short loc_118D3
		or	al, 2

loc_118D3:				; CODE XREF: sub_11842+8Dj
		test	ah, 40h
		jz	short loc_118DA
		or	al, 20h

loc_118DA:				; CODE XREF: sub_11842+94j
		mov	ah, es:53Ah
		test	ah, 2
		jz	short loc_118E6
		or	al, 40h

loc_118E6:				; CODE XREF: sub_11842+A0j
		test	ah, 10h
		jz	short loc_118ED
		or	al, 80h

loc_118ED:				; CODE XREF: sub_11842+A7j
		mov	ah, cs:byte_18FC0
		mov	cs:byte_18FC0, al
		or	al, ah
		mov	cs:byte_18FBF, al
		pop	es
		assume es:nothing
		popa
		retn
sub_11842	endp


; =============== S U B	R O U T	I N E =======================================


sub_118FF	proc near		; CODE XREF: seg000:0629p
					; sub_11904:loc_11912p	...
		mov	al, cs:byte_18FBF
		retn
sub_118FF	endp


; =============== S U B	R O U T	I N E =======================================


sub_11904	proc near		; CODE XREF: seg000:0609p seg000:0629p ...
		push	ax
		push	es
		push	0
		pop	es
		assume es:nothing
		test	byte ptr es:53Ah, 10h
		pop	es
		assume es:nothing
		jnz	short loc_1192D

loc_11912:				; CODE XREF: sub_11904+13j
		call	sub_118FF
		test	al, 30h
		jnz	short loc_11912

loc_11919:				; CODE XREF: sub_11904+27j
		push	es
		push	0
		pop	es
		assume es:nothing
		test	byte ptr es:53Ah, 10h
		pop	es
		assume es:nothing
		jnz	short loc_1192D
		call	sub_118FF
		test	al, 30h
		jz	short loc_11919

loc_1192D:				; CODE XREF: sub_11904+Cj
					; sub_11904+20j
		pop	ax
		retn
sub_11904	endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr78_LoadDSV	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		push	ds
		call	GetIntOrVar_AX
		mov	bx, 0Ah
		push	cs
		pop	ds
		assume ds:seg000
		xor	dx, dx
		div	bx
		add	dl, '0'
		mov	byte ptr aAnight00_dsv+7, dl
		xor	dx, dx
		div	bx
		add	dl, '0'
		mov	byte ptr aAnight00_dsv+6, dl
		mov	dx, offset aAnight00_dsv ; "ANIGHT00.DSV"
		mov	bx, offset saveGameRAM
		push	cs
		pop	es
		assume es:seg000
		mov	cx, 800h
		mov	ah, 35h
		int	40h		; Int40	/ swi35_ReadFileDirect
		pop	ds
		assume ds:nothing
		retn
scr78_LoadDSV	endp


; =============== S U B	R O U T	I N E =======================================


scr80_LoadDSS	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		push	ds
		mov	dx, offset aAnight_dss ; "ANIGHT.DSS"
		push	cs
		pop	ds
		assume ds:seg000
		mov	bx, offset settingRAM
		mov	cx, 800h
		mov	ah, 35h
		int	40h		; Int40	/ swi35_ReadFileDirect
		pop	ds
		assume ds:nothing
		retn
scr80_LoadDSS	endp


; =============== S U B	R O U T	I N E =======================================


scr23		proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		call	GetIntOrVar_AX
		mov	dx, 0Ah
		mul	dx
		add	ax, offset byte_15FF6
		mov	bp, ax
		mov	ax, cs:[bp+0]
		or	ax, ax
		jz	short loc_1198D
		mov	es, ax
		assume es:nothing
		mov	ah, 9
		int	40h		; Int40	/ swi09_free

loc_1198D:				; CODE XREF: scr23+13j
		call	GetIntOrVar_AX
		mov	cs:[bp+2], ax
		call	GetIntOrVar_AX
		mov	cs:[bp+4], ax
		call	GetIntOrVar_DX
		mov	cs:[bp+6], dx
		call	GetIntOrVar_AX
		mov	cs:[bp+8], ax
		mul	dx
		add	ax, 3
		shr	ax, 2
		mov	bx, ax
		mov	ah, 8
		int	40h		; Int40	/ swi08_malloc
		mov	cs:[bp+0], ax
		push	si
		mov	ax, cs:[bp+4]
		shl	ax, 4
		mov	dx, ax
		shl	ax, 2
		add	ax, dx
		add	ax, cs:[bp+2]
		mov	si, ax		; SI = [bp+4] *	50h + [bp+2]
		xor	di, di
		mov	es, word ptr cs:[bp+0]
		mov	dx, cs:[bp+6]
		mov	bx, cs:[bp+8]
		mov	ah, 11h
		int	40h		; Int40	/ swi11
		pop	si
		retn
scr23		endp


; =============== S U B	R O U T	I N E =======================================


scr49		proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		call	GetIntOrVar_DX
		call	GetIntOrVar_BX
		mov	ah, 32h
		int	40h		; Int40	/ swi32
		retn
scr49		endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr79_LoadANKFont proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		mov	dx, si
		mov	bx, offset ankFontData
		mov	cx, 0A00h
		mov	ah, 5
		int	40h		; Int40	/ swi05_ReadFileDLB
		inc	si

loc_119FD:				; CODE XREF: scr79_LoadANKFont+10j
		lodsb
		or	al, al
		jnz	short loc_119FD
		retn
scr79_LoadANKFont endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr29_ClearVRAM	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		mov	ah, 0Fh
		int	40h		; Int40	/ swi0F_ClearVRAM
		retn
scr29_ClearVRAM	endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr21_SetPlaneRW proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		mov	ah, 0Ch
		int	40h		; Int40	/ swi0C_GetGDCPlaneDisp
		call	GetIntOrVar_DX
		xor	al, dl		; RW plane = <display plane> XOR <value>
		mov	ah, 0Dh
		int	40h		; Int40	/ swi0D_SetGDCPlaneRW
		retn
scr21_SetPlaneRW endp


; =============== S U B	R O U T	I N E =======================================


scr2A		proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		call	GetIntOrVar_DX
		call	GetIntOrVar_AX
		shl	ax, 4
		add	dx, ax
		shl	ax, 2
		add	ax, dx
		mov	di, ax		; DI = AX [textYpos] * 50h + DX	[textXpos] * 10h
		call	GetIntOrVar_DX
		call	GetIntOrVar_BX
		call	GetIntOrVar_AX
		mov	ah, 10h
		int	40h		; Int40	/ swi10
		retn
scr2A		endp


; =============== S U B	R O U T	I N E =======================================


scr7D		proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		cmp	cs:byte_19EC6, 0
		jnz	short loc_11A48
		and	cs:scriptRunFlags, not 2
		jmp	short locret_11A4E
; ---------------------------------------------------------------------------

loc_11A48:				; CODE XREF: scr7D+6j
		or	cs:scriptRunFlags, 2

locret_11A4E:				; CODE XREF: scr7D+Ej
		retn
scr7D		endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


src2D_ImgLoad_Slot0 proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		mov	bp, offset imgSlots
		cmp	word ptr cs:[bp+0], 0
		jz	short loc_11A62
		mov	es, word ptr cs:[bp+0]
		mov	ah, 9
		int	40h		; Int40	/ swi09_free

loc_11A62:				; CODE XREF: src2D_ImgLoad_Slot0+8j
		mov	dx, si
		mov	cx, 1
		mov	ah, 7
		int	40h		; Int40	/ swi07_FindFileInDLB
		mov	bx, dx
		add	bx, 0Fh
		shr	bx, 4
		mov	ah, 8
		int	40h		; Int40	/ swi08_malloc
		mov	cs:[bp+0], ax
		mov	cx, dx
		mov	dx, si
		xor	bx, bx
		mov	es, ax
		mov	ah, 5
		int	40h		; Int40	/ swi05_ReadFileDLB
		inc	si		; skip disk ID

loc_11A88:				; CODE XREF: src2D_ImgLoad_Slot0+3Bj
		lodsb
		or	al, al
		jnz	short loc_11A88	; skip file name
		retn
src2D_ImgLoad_Slot0 endp


; =============== S U B	R O U T	I N E =======================================


scr45		proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		mov	dx, si
		mov	bx, offset byte_1883F
		mov	cx, 500h
		mov	ah, 5
		int	40h		; Int40	/ swi05_ReadFileDLB
		inc	si

loc_11A9B:				; CODE XREF: scr45+10j
		lodsb
		or	al, al
		jnz	short loc_11A9B
		retn
scr45		endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr4A		proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		push	ds
		mov	di, offset word_18FC2
		call	GetIntOrVar_AX
		stosw
		call	GetIntOrVar_AX
		stosw
		call	GetIntOrVar_AX
		stosw
		call	GetIntOrVar_AX
		stosw
		push	si
		mov	si, offset word_18FC2
		push	cs
		pop	ds
		assume ds:seg000
		mov	ah, 33h
		int	40h		; Hard disk - Relocated	Floppy Handler (original INT 13h)
		pop	si
		pop	ds
		assume ds:nothing
		retn
scr4A		endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr47		proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		mov	ah, 2Eh
		int	40h		; Hard disk - Relocated	Floppy Handler (original INT 13h)
		retn
scr47		endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr46		proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		mov	ah, 2Dh
		int	40h		; Hard disk - Relocated	Floppy Handler (original INT 13h)
		retn
scr46		endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr32_ImgFree	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		call	GetIntOrVar_AX
		mov	dx, 0Ah
		mul	dx
		add	ax, offset imgSlots
		mov	bp, ax
		cmp	word ptr cs:[bp+0], 0
		jz	short locret_11AF2
		mov	es, word ptr cs:[bp+0]
		mov	ah, 9
		int	40h		; Int40	/ swi09_free
		mov	word ptr cs:[bp+0], 0

locret_11AF2:				; CODE XREF: scr32_ImgFree+12j
		retn
scr32_ImgFree	endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr48		proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		mov	ah, 31h
		int	40h		; Hard disk - Relocated	Floppy Handler (original INT 13h)
		call	SetVarToInt_DX
		call	SetVarToInt_BX
		retn
scr48		endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr22_ImgDrawMode proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		call	GetIntOrVar_AX
		mov	cs:imgDrawMode,	al
		retn
scr22_ImgDrawMode endp


; =============== S U B	R O U T	I N E =======================================


scr77_SaveDSV	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		push	ds
		call	GetIntOrVar_AX
		mov	bx, 10
		push	cs
		pop	ds
		assume ds:seg000
		xor	dx, dx
		div	bx
		add	dl, '0'
		mov	byte ptr aAnight00_dsv+7, dl
		xor	dx, dx
		div	bx
		add	dl, '0'
		mov	byte ptr aAnight00_dsv+6, dl
		mov	dx, offset aAnight00_dsv ; "ANIGHT00.DSV"
		mov	bx, offset saveGameRAM
		push	cs
		pop	es
		assume es:seg000
		mov	cx, 800h
		mov	ah, 6
		int	40h		; Int40	/ swi06_WriteFileDirect
		pop	ds
		assume ds:nothing
		retn
scr77_SaveDSV	endp


; =============== S U B	R O U T	I N E =======================================


scr7F_SaveDSS	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		push	ds
		mov	dx, offset aAnight_dss ; "ANIGHT.DSS"
		push	cs
		pop	ds
		assume ds:seg000
		mov	bx, offset settingRAM
		mov	cx, 800h
		mov	ah, 6
		int	40h		; Int40	/ swi06_WriteFileDirect
		pop	ds
		assume ds:nothing
		retn
scr7F_SaveDSS	endp


; =============== S U B	R O U T	I N E =======================================


scr13_AddVar	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		lodsw
		and	ah, 3Fh
		shl	ax, 1
		mov	bx, ax
		call	GetIntOrVar_AX
		add	word ptr cs:scriptRAM[bx], ax
		retn
scr13_AddVar	endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr1D_BitClearVar proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		lodsw
		and	ah, 3Fh
		shl	ax, 1
		mov	bx, ax
		mov	ax, not	1	; mask out bit 0
		call	GetIntOrVar_CX
		rol	ax, cl		; then shift into the correct bit position
		and	word ptr cs:scriptRAM[bx], ax ;	clear bit N
		retn
scr1D_BitClearVar endp


; =============== S U B	R O U T	I N E =======================================


scr36_TBoxBorder proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		call	GetIntOrVar_AX
		mov	dx, 5ACh
		mul	dx
		add	ax, offset byte_14946
		mov	bx, ax
		call	GetIntOrVar_AX
		pusha
		popa
		call	GetIntOrVar_AX
		pusha
		popa
		call	GetIntOrVar_AX
		pusha
		popa
		call	GetIntOrVar_AX
		pusha
		popa
		call	GetIntOrVar_AX
		pusha
		popa
		call	GetIntOrVar_AX
		pusha
		popa
		retn
scr36_TBoxBorder endp


; =============== S U B	R O U T	I N E =======================================


scr10_SetManyVars proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		lodsw			; start	variable
		and	ah, 3Fh
		mov	di, ax
		lodsw			; end variable
		and	ah, 3Fh
		sub	ax, di
		inc	ax
		mov	cx, ax		; count	= end +	1 - start (interval [start..end] including)
		call	GetIntOrVar_AX	; get set value
		shl	di, 1
		add	di, offset scriptRAM
		rep stosw
		retn
scr10_SetManyVars endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr16_DivVar	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		call	GetIntOrVar_AX
		xor	dx, dx
		call	GetIntOrVar_BX
		idiv	bx
		call	SetVarToInt_AX
		retn
scr16_DivVar	endp


; =============== S U B	R O U T	I N E =======================================


scr53_LoadSoundDriver proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		push	ds
		mov	ah, 0
		int	40h		; Int40	/ swi00_WaitVInt
		mov	al, 0Ch
		out	62h, al
		mov	ah, 0
		int	40h		; Int40	/ swi00_WaitVInt
		call	GetIntOrVar_AX
		mov	cl, al
		push	cs
		pop	ds
		assume ds:seg000
		or	al, al
		jnz	short loc_11BE3
		jmp	loc_11C98
; ---------------------------------------------------------------------------

loc_11BE3:				; CODE XREF: scr53_LoadSoundDriver+16j
		cmp	al, 1
		jnz	short loc_11C02
		mov	dx, offset aPmd_com ; "PMD.COM"
		mov	bx, offset env_load_pmd
		mov	word ptr [bx+4], cs
		mov	word ptr [bx+8], cs
		mov	word ptr [bx+0Ch], cs
		mov	ax, 4B00h
		int	21h		; DOS -	2+ - LOAD OR EXECUTE (EXEC)
					; DS:DX	-> ASCIZ filename
					; ES:BX	-> parameter block
					; AL = subfunc:	load & execute program
		jnb	short loc_11C00
		jmp	loc_11C85
; ---------------------------------------------------------------------------

loc_11C00:				; CODE XREF: scr53_LoadSoundDriver+33j
		jmp	short loc_11C7D
; ---------------------------------------------------------------------------

loc_11C02:				; CODE XREF: scr53_LoadSoundDriver+1Dj
		cmp	al, 2
		jnz	short loc_11C1E
		mov	dx, offset aPmdb2_com ;	"PMDB2.COM"
		mov	bx, offset env_load_pmdb2
		mov	word ptr [bx+4], cs
		mov	word ptr [bx+8], cs
		mov	word ptr [bx+0Ch], cs
		mov	ax, 4B00h
		int	21h		; DOS -	2+ - LOAD OR EXECUTE (EXEC)
					; DS:DX	-> ASCIZ filename
					; ES:BX	-> parameter block
					; AL = subfunc:	load & execute program
		jb	short loc_11C85
		jmp	short loc_11C7D
; ---------------------------------------------------------------------------

loc_11C1E:				; CODE XREF: scr53_LoadSoundDriver+3Cj
		cmp	al, 3
		jnz	short loc_11C7D
		mov	dx, offset aMmd_com ; "MMD.COM"
		mov	bx, offset env_load_mmd
		mov	word ptr [bx+4], cs
		mov	word ptr [bx+8], cs
		mov	word ptr [bx+0Ch], cs
		mov	ax, 4B00h
		int	21h		; DOS -	2+ - LOAD OR EXECUTE (EXEC)
					; DS:DX	-> ASCIZ filename
					; ES:BX	-> parameter block
					; AL = subfunc:	load & execute program
		jb	short loc_11C85
		mov	ax, 350Ah
		int	21h		; DOS -	2+ - GET INTERRUPT VECTOR
					; AL = interrupt number
					; Return: ES:BX	= value	of interrupt vector
		mov	word ptr dword_11D5E, bx
		mov	word ptr dword_11D5E+2,	es
		push	cs
		pop	es
		mov	dx, offset aMmde_com ; "MMDE.COM"
		mov	bx, offset env_load_mmde
		mov	word ptr [bx+4], cs
		mov	word ptr [bx+8], cs
		mov	word ptr [bx+0Ch], cs
		mov	ax, 4B00h
		int	21h		; DOS -	2+ - LOAD OR EXECUTE (EXEC)
					; DS:DX	-> ASCIZ filename
					; ES:BX	-> parameter block
					; AL = subfunc:	load & execute program
		jb	short loc_11C85
		mov	ax, 350Ah
		int	21h		; DOS -	2+ - GET INTERRUPT VECTOR
					; AL = interrupt number
					; Return: ES:BX	= value	of interrupt vector
		mov	word ptr dword_11D62, bx
		mov	word ptr dword_11D62+2,	es
		push	cs
		pop	es
		pushf
		cli
		mov	dx, offset Int0Ab
		mov	ax, 250Ah
		int	21h		; DOS -	SET INTERRUPT VECTOR
					; AL = interrupt number
					; DS:DX	= new vector to	be used	for specified interrupt
		mov	cs:byte_19EC7, 1
		popf

loc_11C7D:				; CODE XREF: scr53_LoadSoundDriver:loc_11C00j
					; scr53_LoadSoundDriver+54j ...
		mov	ah, 4Dh
		int	21h		; DOS -	2+ - GET EXIT CODE OF SUBPROGRAM (WAIT)
		or	al, al
		jz	short loc_11C8D

loc_11C85:				; CODE XREF: scr53_LoadSoundDriver+35j
					; scr53_LoadSoundDriver+52j ...
		and	cs:scriptRunFlags, not 2
		jmp	short loc_11C98
; ---------------------------------------------------------------------------

loc_11C8D:				; CODE XREF: scr53_LoadSoundDriver+BBj
		mov	cs:soundMode, cl
		or	cs:scriptRunFlags, 2

loc_11C98:				; CODE XREF: scr53_LoadSoundDriver+18j
					; scr53_LoadSoundDriver+C3j
		mov	dx, 0E120h
		mov	ah, 16h
		int	18h		; TRANSFER TO ROM BASIC
					; causes transfer to ROM-based BASIC (IBM-PC)
					; often	reboots	a compatible; often has	no effect at all
		mov	ah, 0
		int	40h		; Int40	/ swi00_WaitVInt
		mov	al, 0Dh
		out	62h, al
		pop	ds
		assume ds:nothing
		retn
scr53_LoadSoundDriver endp


; =============== S U B	R O U T	I N E =======================================


UnloadSoundDriver proc near		; CODE XREF: start+6Ep
		push	ds
		mov	ah, 0
		int	40h		; Int40	/ swi00_WaitVInt
		mov	al, 0Ch
		out	62h, al
		mov	ah, 0
		int	40h		; Int40	/ swi00_WaitVInt
		mov	ax, cs
		mov	ds, ax
		assume ds:seg000
		mov	es, ax
		mov	al, soundMode
		cmp	al, 1
		jnz	short loc_11CD9
		mov	dx, offset aPmd_com ; "PMD.COM"
		mov	bx, offset env_unload_pmmd
		mov	word ptr [bx+4], cs
		mov	word ptr [bx+8], cs
		mov	word ptr [bx+0Ch], cs
		mov	ax, 4B00h
		int	21h		; DOS -	2+ - LOAD OR EXECUTE (EXEC)
					; DS:DX	-> ASCIZ filename
					; ES:BX	-> parameter block
					; AL = subfunc:	load & execute program
		jmp	short loc_11D41
; ---------------------------------------------------------------------------

loc_11CD9:				; CODE XREF: UnloadSoundDriver+18j
		cmp	al, 2
		jnz	short loc_11CF3
		mov	dx, offset aPmdb2_com ;	"PMDB2.COM"
		mov	bx, offset env_unload_pmmd
		mov	word ptr [bx+4], cs
		mov	word ptr [bx+8], cs
		mov	word ptr [bx+0Ch], cs
		mov	ax, 4B00h
		int	21h		; DOS -	2+ - LOAD OR EXECUTE (EXEC)
					; DS:DX	-> ASCIZ filename
					; ES:BX	-> parameter block
					; AL = subfunc:	load & execute program
		jmp	short loc_11D41
; ---------------------------------------------------------------------------

loc_11CF3:				; CODE XREF: UnloadSoundDriver+32j
		cmp	al, 3
		jnz	short loc_11D41
		pushf
		cli
		lds	dx, cs:dword_11D62
		assume ds:nothing
		mov	ax, 250Ah
		int	21h		; DOS -	SET INTERRUPT VECTOR
					; AL = interrupt number
					; DS:DX	= new vector to	be used	for specified interrupt
		push	cs
		pop	ds
		assume ds:seg000
		mov	dx, offset aMmde_com ; "MMDE.COM"
		mov	bx, offset env_unload_pmmd
		mov	word ptr [bx+4], cs
		mov	word ptr [bx+8], cs
		mov	word ptr [bx+0Ch], cs
		mov	ax, 4B00h
		int	21h		; DOS -	2+ - LOAD OR EXECUTE (EXEC)
					; DS:DX	-> ASCIZ filename
					; ES:BX	-> parameter block
					; AL = subfunc:	load & execute program
		mov	cs:byte_19EC7, 0
		cli
		lds	dx, cs:dword_11D5E
		assume ds:nothing
		mov	ax, 250Ah
		int	21h		; DOS -	SET INTERRUPT VECTOR
					; AL = interrupt number
					; DS:DX	= new vector to	be used	for specified interrupt
		push	cs
		pop	ds
		assume ds:seg000
		popf
		mov	dx, offset aMmd_com ; "MMD.COM"
		mov	bx, offset env_unload_pmmd
		mov	word ptr [bx+4], cs
		mov	word ptr [bx+8], cs
		mov	word ptr [bx+0Ch], cs
		mov	ax, 4B00h
		int	21h		; DOS -	2+ - LOAD OR EXECUTE (EXEC)
					; DS:DX	-> ASCIZ filename
					; ES:BX	-> parameter block
					; AL = subfunc:	load & execute program

loc_11D41:				; CODE XREF: UnloadSoundDriver+2Ej
					; UnloadSoundDriver+48j ...
		in	al, 0A0h	; PIC 2	 same as 0020 for PIC 1
		test	al, 20h
		jnz	short loc_11D41

loc_11D47:				; CODE XREF: UnloadSoundDriver+A2j
		in	al, 0A0h	; PIC 2	 same as 0020 for PIC 1
		test	al, 20h
		jz	short loc_11D47
		mov	al, 0Dh
		out	62h, al
		pop	ds
		assume ds:nothing
		retn
UnloadSoundDriver endp

; ---------------------------------------------------------------------------

Int0Ab:					; DATA XREF: scr53_LoadSoundDriver+A6o
		pushf
		call	cs:dword_11D5E
		jmp	cs:dword_11D62
; ---------------------------------------------------------------------------
dword_11D5E	dd 0			; DATA XREF: scr53_LoadSoundDriver+75w
					; UnloadSoundDriver+77r ...
dword_11D62	dd 0			; DATA XREF: scr53_LoadSoundDriver+9Aw
					; UnloadSoundDriver+50r ...

; =============== S U B	R O U T	I N E =======================================


scr4E_GetSoundMode proc	near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		mov	al, cs:soundMode
		xor	ah, ah
		call	SetVarToInt_AX
		retn
scr4E_GetSoundMode endp


; =============== S U B	R O U T	I N E =======================================


scr54_LoadBGM	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		push	ds
		mov	di, offset sfxFilePath
		lodsb

loc_11D75:				; CODE XREF: scr54_LoadBGM+9j
		stosb
		lodsb
		or	al, al
		jnz	short loc_11D75
		mov	al, cs:soundMode
		cmp	al, 1
		jnz	short loc_11D91
		mov	ax, 'M.'
		stosw
		mov	ah, 1
		int	60h		; PMD call 01 -	stop music
		mov	ah, 6
		int	60h		; PMD call 06 -	get song data address
		jmp	short loc_11DBA
; ---------------------------------------------------------------------------

loc_11D91:				; CODE XREF: scr54_LoadBGM+11j
		cmp	al, 2
		jnz	short loc_11DA6
		mov	ax, 'M.'
		stosw
		mov	al, '2'
		stosb
		mov	ah, 1
		int	60h		; PMD call 01 -	stop music
		mov	ah, 6
		int	60h		; PMD call 06 -	get song data address
		jmp	short loc_11DBA
; ---------------------------------------------------------------------------

loc_11DA6:				; CODE XREF: scr54_LoadBGM+23j
		cmp	al, 3
		jnz	short loc_11DCE
		mov	ax, 'M.'
		stosw
		mov	ax, 'DM'
		stosw
		mov	ah, 1
		int	61h		; MMD call 01 -	stop music
		mov	ah, 6
		int	61h		; MMD call 06 -	get song data address

loc_11DBA:				; CODE XREF: scr54_LoadBGM+1Fj
					; scr54_LoadBGM+34j
		mov	byte ptr es:[di], 0
		mov	bx, dx
		push	ds
		pop	es
		assume es:nothing
		mov	dx, offset sfxFilePath
		push	cs
		pop	ds
		assume ds:seg000
		mov	cx, 0FFFFh
		mov	ah, 5
		int	40h		; Int40	/ swi05_ReadFileDLB

loc_11DCE:				; CODE XREF: scr54_LoadBGM+38j
		pop	ds
		assume ds:nothing
		retn
scr54_LoadBGM	endp


; =============== S U B	R O U T	I N E =======================================


scr55_PlayBGM	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		mov	al, cs:soundMode
		cmp	al, 1
		jnz	short loc_11DDE
		xor	ah, ah
		int	60h		; PMD call 00 -	start music
		jmp	short locret_11DF0
; ---------------------------------------------------------------------------

loc_11DDE:				; CODE XREF: scr55_PlayBGM+6j
		cmp	al, 2
		jnz	short loc_11DE8
		xor	ah, ah
		int	60h		; PMD call 00 -	start music
		jmp	short locret_11DF0
; ---------------------------------------------------------------------------

loc_11DE8:				; CODE XREF: scr55_PlayBGM+10j
		cmp	al, 3
		jnz	short locret_11DF0
		xor	ah, ah
		int	61h		; MMD call 00 -	start music

locret_11DF0:				; CODE XREF: scr55_PlayBGM+Cj
					; scr55_PlayBGM+16j ...
		retn
scr55_PlayBGM	endp


; =============== S U B	R O U T	I N E =======================================


scr56_StopBGM	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		mov	al, cs:soundMode
		cmp	al, 1
		jnz	short loc_11DFF
		mov	ah, 1
		int	60h		; PMD call 01 -	stop music
		jmp	short locret_11E11
; ---------------------------------------------------------------------------

loc_11DFF:				; CODE XREF: scr56_StopBGM+6j
		cmp	al, 2
		jnz	short loc_11E09
		mov	ah, 1
		int	60h		; PMD call 01 -	stop music
		jmp	short locret_11E11
; ---------------------------------------------------------------------------

loc_11E09:				; CODE XREF: scr56_StopBGM+10j
		cmp	al, 3
		jnz	short locret_11E11
		mov	ah, 1
		int	61h		; MMD call 01 -	stop music

locret_11E11:				; CODE XREF: scr56_StopBGM+Cj
					; scr56_StopBGM+16j ...
		retn
scr56_StopBGM	endp


; =============== S U B	R O U T	I N E =======================================


scr57_FadeBGM	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		call	GetIntOrVar_AX	; AL = fade speed
		mov	ah, cs:soundMode
		cmp	ah, 1
		jnz	short loc_11E25
		mov	ah, 2
		int	60h		; PMD call 02 -	fade out
		jmp	short locret_11E39
; ---------------------------------------------------------------------------

loc_11E25:				; CODE XREF: scr57_FadeBGM+Bj
		cmp	ah, 2
		jnz	short loc_11E30
		mov	ah, 2
		int	60h		; PMD call 02 -	fade out
		jmp	short locret_11E39
; ---------------------------------------------------------------------------

loc_11E30:				; CODE XREF: scr57_FadeBGM+16j
		cmp	ah, 3
		jnz	short locret_11E39
		mov	ah, 2
		int	61h		; MMD call 02 -	fade out

locret_11E39:				; CODE XREF: scr57_FadeBGM+11j
					; scr57_FadeBGM+1Cj ...
		retn
scr57_FadeBGM	endp


; =============== S U B	R O U T	I N E =======================================


scr58_LoadSFXFile proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		push	ds
		mov	di, offset sfxFilePath
		lodsb

loc_11E3F:				; CODE XREF: scr58_LoadSFXFile+9j
		stosb
		lodsb
		or	al, al
		jnz	short loc_11E3F
		mov	al, cs:soundMode
		cmp	al, 1
		jnz	short loc_11E5F
		mov	ax, 'E.'
		stosw
		mov	ax, 'CF'
		stosw
		mov	ah, 0Dh
		int	60h		; PMD call 0D -	stop FM	SFX
		mov	ah, 0Bh
		int	60h		; PMD call 0B -	stop SSG SFX
		jmp	short loc_11E86
; ---------------------------------------------------------------------------

loc_11E5F:				; CODE XREF: scr58_LoadSFXFile+11j
		cmp	al, 2
		jnz	short loc_11E75
		mov	ax, 'E.'
		stosw
		mov	ax, 'CF'
		stosw
		mov	ah, 0Dh
		int	60h		; PMD call 0D -	stop FM	SFX
		mov	ah, 0Bh
		int	60h		; PMD call 0B -	stop SSG SFX
		jmp	short loc_11E86
; ---------------------------------------------------------------------------

loc_11E75:				; CODE XREF: scr58_LoadSFXFile+27j
		cmp	al, 3
		jnz	short loc_11E9A
		mov	ax, 'M.'
		stosw
		mov	ax, 'EM'
		stosw
		mov	dx, offset sfxFilePath
		push	cs
		pop	ds
		assume ds:seg000

loc_11E86:				; CODE XREF: scr58_LoadSFXFile+23j
					; scr58_LoadSFXFile+39j
		mov	byte ptr es:[di], 0
		mov	bx, dx
		push	ds
		pop	es
		assume es:seg000
		mov	dx, offset sfxFilePath
		push	cs
		pop	ds
		mov	cx, 0FFFFh
		mov	ah, 5
		int	40h		; Int40	/ swi05_ReadFileDLB

loc_11E9A:				; CODE XREF: scr58_LoadSFXFile+3Dj
		pop	ds
		assume ds:nothing
		retn
scr58_LoadSFXFile endp


; =============== S U B	R O U T	I N E =======================================


scr59_PlaySFX	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		mov	dl, cs:soundMode
		cmp	dl, 1
		jnz	short loc_11EAF
		call	GetIntOrVar_AX	; get sound effect ID
		mov	ah, 0Ch
		int	60h		; PMD call 0C -	play FM	sound effect
		jmp	short locret_11EEF
; ---------------------------------------------------------------------------

loc_11EAF:				; CODE XREF: scr59_PlaySFX+8j
		cmp	dl, 2
		jnz	short loc_11EBD
		call	GetIntOrVar_AX	; get sound effect ID
		mov	ah, 0Ch
		int	60h		; PMD call 0C -	play FM	sound effect
		jmp	short locret_11EEF
; ---------------------------------------------------------------------------

loc_11EBD:				; CODE XREF: scr59_PlaySFX+16j
		cmp	dl, 3
		jnz	short loc_11EED
		mov	ah, 1
		int	62h		; MMDE call 00 - stop MIDI sound effect
		call	GetIntOrVar_BX	; get sound effect ID
		push	si
		push	ds
		shl	bx, 1
		mov	si, word ptr cs:sfxFilePath[bx]
		add	si, offset sfxFilePath
		mov	ah, 6
		int	62h		; MMDE call 06 - get SFX data address
		mov	di, dx
		push	ds
		pop	es
		assume es:nothing
		push	cs
		pop	ds
		assume ds:seg000
		mov	cx, 200h
		rep movsw		; copy data (400h bytes) into sound driver buffer
		xor	ah, ah
		int	62h		; MMDE call 00 - play MIDI sound effect
		pop	ds
		assume ds:nothing
		pop	si
		jmp	short locret_11EEF
; ---------------------------------------------------------------------------

loc_11EED:				; CODE XREF: scr59_PlaySFX+24j
		inc	si
		inc	si

locret_11EEF:				; CODE XREF: scr59_PlaySFX+11j
					; scr59_PlaySFX+1Fj ...
		retn
scr59_PlaySFX	endp


; =============== S U B	R O U T	I N E =======================================


scr5A_StopSFX	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		mov	al, cs:soundMode
		cmp	al, 1
		jnz	short loc_11EFE
		mov	ah, 0Dh
		int	60h		; PMD call 0D -	stop FM	SFX
		jmp	short locret_11F10
; ---------------------------------------------------------------------------

loc_11EFE:				; CODE XREF: scr5A_StopSFX+6j
		cmp	al, 2
		jnz	short loc_11F08
		mov	ah, 0Dh
		int	60h		; PMD call 0D -	stop FM	SFX
		jmp	short locret_11F10
; ---------------------------------------------------------------------------

loc_11F08:				; CODE XREF: scr5A_StopSFX+10j
		cmp	al, 3
		jnz	short locret_11F10
		mov	ah, 1
		int	62h		; MMDE call 01 - stop MIDI SFX

locret_11F10:				; CODE XREF: scr5A_StopSFX+Cj
					; scr5A_StopSFX+16j ...
		retn
scr5A_StopSFX	endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr71_PortRead_Byte proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		lodsw
		and	ah, 3Fh
		shl	ax, 1
		mov	bx, ax
		call	GetIntOrVar_DX
		in	al, dx
		xor	ah, ah
		mov	word ptr cs:scriptRAM[bx], ax
		retn
scr71_PortRead_Byte endp


; =============== S U B	R O U T	I N E =======================================


scr72_PortRead_Int proc	near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		lodsw
		and	ah, 3Fh
		shl	ax, 1
		mov	bx, ax
		call	GetIntOrVar_DX
		in	ax, dx
		mov	word ptr cs:scriptRAM[bx], ax
		retn
scr72_PortRead_Int endp


; =============== S U B	R O U T	I N E =======================================


scr6F_PortWrite_Byte proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		call	GetIntOrVar_DX
		call	GetIntOrVar_AX
		out	dx, al
		retn
scr6F_PortWrite_Byte endp


; =============== S U B	R O U T	I N E =======================================


scr70_PortWrite_Int proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		call	GetIntOrVar_DX
		call	GetIntOrVar_AX
		out	dx, ax
		retn
scr70_PortWrite_Int endp


; =============== S U B	R O U T	I N E =======================================


scr11_IncVar	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		lodsw
		and	ah, 3Fh
		shl	ax, 1
		mov	bx, ax
		inc	word ptr cs:scriptRAM[bx]
		retn
scr11_IncVar	endp


; =============== S U B	R O U T	I N E =======================================


scr69		proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		mov	dx, si
		mov	bx, offset byte_1E4B9
		mov	cx, 3C0h
		mov	ah, 5
		int	40h		; Int40	/ swi05_ReadFileDLB
		inc	si

loc_11F63:				; CODE XREF: scr69+10j
		lodsb
		or	al, al
		jnz	short loc_11F63
		retn
scr69		endp


; =============== S U B	R O U T	I N E =======================================


scr6B		proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		call	GetIntOrVar_AX
		mov	cs:word_1E0F2, ax
		call	GetIntOrVar_AX
		mov	cs:word_1E0F4, ax
		retn
scr6B		endp


; =============== S U B	R O U T	I N E =======================================


scr6A		proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		mov	cs:byte_1E0F6, 0
		xor	dx, dx
		xor	bx, bx
		mov	ah, 20h
		int	40h		; Int40	/ swi20_SetTextPosReg
		mov	cs:word_1DA66, 0
		mov	cs:word_1DA6A, 0
		mov	di, offset word_18FC2
		mov	ah, 1Fh
		int	40h		; Int40	/ swi1F_GetTextPosPtr
		mov	ah, 21h
		int	40h		; Int40	/ swi21_GetTextPosReg
		mov	di, offset word_18FC2
		add	dx, es:[di]
		add	bx, es:[di+2]
		mov	cs:word_1DA6C, dx
		mov	cs:word_1DA6E, bx
		mov	cs:word_1DCF0, offset textBuffer
		retn
scr6A		endp


; =============== S U B	R O U T	I N E =======================================


scr6C		proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		mov	ax, cs:word_1DA6A
		mov	dx, 0Ah
		mul	dx
		add	ax, offset byte_1DA70
		mov	bp, ax
		call	GetIntOrVar_AX
		mov	cs:[bp+0], ax
		mov	dx, cs:word_1DA6C
		mov	bx, cs:word_1DA6E
		mov	cs:[bp+2], dx
		mov	cs:[bp+4], bx
		add	bx, 14h
		mov	cs:word_1DA6C, dx
		mov	cs:word_1DA6E, bx
		mov	di, cs:word_1DCF0
		mov	cs:[bp+6], di
		mov	dx, -1

loc_11FFB:				; CODE XREF: scr6C+45j
		lodsb
		stosb
		inc	dx
		or	al, al
		jnz	short loc_11FFB
		mov	cs:[bp+8], dx
		mov	cs:word_1DCF0, di
		inc	cs:word_1DA6A
		retn
scr6C		endp


; =============== S U B	R O U T	I N E =======================================


scr6D		proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		push	bx
		lodsw
		or	ax, ax
		jns	short loc_1202F
		test	ah, 40h
		jnz	short loc_1202F
		and	ah, 3Fh
		shl	ax, 1
		mov	bx, ax
		add	bx, offset scriptRAM
		mov	cs:word_1E0F7, bx
		mov	ax, cs:[bx]

loc_1202F:				; CODE XREF: scr6D+4j scr6D+9j
		pop	bx
		cmp	ax, cs:word_1DA6A
		jb	short loc_1203E
		mov	ax, cs:word_1DA6A
		dec	ax
		jb	short $+2

loc_1203E:				; CODE XREF: scr6D+24j
		mov	cs:word_1DA68, ax
		mov	cs:word_1DA60, ax
		mov	ax, cs:word_1DA68
		call	sub_1227F
		call	sub_122DD
		call	sub_12317
		mov	ah, 2Dh
		int	40h		; Hard disk - Relocated	Floppy Handler (original INT 13h)
		mov	di, offset word_18FC2
		mov	ah, 1Fh
		int	40h		; Int40	/ swi1F_GetTextPosPtr
		mov	di, offset word_18FC2

loc_12061:				; CODE XREF: scr6D+107j
		call	GetCurTBoxPtr
		call	sub_12343
		or	al, al
		js	short loc_1208D
		cmp	ax, cs:word_1DA68
		jz	short loc_1208D
		push	ax
		mov	ah, 0
		int	40h		; Int40	/ swi00_WaitVInt
		mov	ah, 2Eh
		int	40h		; Hard disk - Relocated	Floppy Handler (original INT 13h)
		call	sub_12430
		pop	ax
		mov	cs:word_1DA68, ax
		call	sub_1227F
		call	sub_12317
		mov	ah, 2Dh
		int	40h		; Hard disk - Relocated	Floppy Handler (original INT 13h)

loc_1208D:				; CODE XREF: scr6D+58j	scr6D+5Fj
		mov	ah, 0Ah
		int	40h		; Hard disk - Relocated	Floppy Handler (original INT 13h)
		test	al, 3
		jnz	short loc_1209D
		mov	cs:byte_1E0F6, 0
		jmp	short loc_12114
; ---------------------------------------------------------------------------

loc_1209D:				; CODE XREF: scr6D+82j
		cmp	cs:byte_1E0F6, 0
		jz	short loc_120BD
		push	ax
		push	dx
		mov	ah, 3
		int	40h		; Int40	/ swi03_GetFrmCntr
		cmp	dx, 14h
		pop	dx
		pop	ax
		jbe	short loc_12114
		push	ax
		push	dx
		mov	dx, 12h
		mov	ah, 2
		int	40h		; Int40	/ swi02_SetFrmCntr
		pop	dx
		pop	ax

loc_120BD:				; CODE XREF: scr6D+92j
		mov	dx, cs:word_1DA68
		test	al, 1
		jz	short loc_120E7
		cmp	cs:byte_1E0F6, 0
		jnz	short loc_120DE
		mov	cs:byte_1E0F6, 1
		push	ax
		push	dx
		xor	dx, dx
		mov	ah, 2
		int	40h		; Int40	/ swi02_SetFrmCntr
		pop	dx
		pop	ax

loc_120DE:				; CODE XREF: scr6D+BBj
		dec	dx
		jns	short loc_120E7
		mov	dx, cs:word_1DA6A
		dec	dx

loc_120E7:				; CODE XREF: scr6D+B3j	scr6D+CEj
		test	al, 2
		jz	short loc_1210D
		cmp	cs:byte_1E0F6, 0
		jnz	short loc_12103
		mov	cs:byte_1E0F6, 1
		push	ax
		push	dx
		xor	dx, dx
		mov	ah, 2
		int	40h		; Int40	/ swi02_SetFrmCntr
		pop	dx
		pop	ax

loc_12103:				; CODE XREF: scr6D+E0j
		inc	dx
		cmp	dx, cs:word_1DA6A
		jb	short loc_1210D
		xor	dx, dx

loc_1210D:				; CODE XREF: scr6D+D8j	scr6D+F8j
		push	ax
		mov	ax, dx
		call	sub_122DD
		pop	ax

loc_12114:				; CODE XREF: scr6D+8Aj	scr6D+9Fj
		test	al, 30h
		jnz	short loc_1211B
		jmp	loc_12061
; ---------------------------------------------------------------------------

loc_1211B:				; CODE XREF: scr6D+105j
		mov	cx, ax
		mov	ah, 2Eh
		int	40h		; Hard disk - Relocated	Floppy Handler (original INT 13h)
		lodsw
		and	ah, 3Fh
		shl	ax, 1
		mov	bx, ax
		mov	ax, cs:word_1DA68
		mov	dx, 0Ah
		mul	dx
		mov	bp, ax
		add	bp, offset byte_1DA70
		mov	ax, cs:[bp+0]
		test	cx, 10h
		jnz	short loc_12146
		mov	ax, cs:word_1E0F4

loc_12146:				; CODE XREF: scr6D+12Fj
		mov	word ptr cs:scriptRAM[bx], ax
		mov	ax, cs:word_1DA68
		mov	bx, cs:word_1E0F7
		mov	cs:[bx], ax
		retn
scr6D		endp


; =============== S U B	R O U T	I N E =======================================


scr6E		proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		cmp	cs:word_1DA66, 0
		jz	short loc_12164
		inc	si
		inc	si
		jmp	short loc_12191
; ---------------------------------------------------------------------------

loc_12164:				; CODE XREF: scr6E+6j
		inc	cs:word_1DA66
		call	GetIntOrVar_AX
		cmp	ax, cs:word_1DA6A
		jb	short loc_12178
		mov	ax, cs:word_1DA6A
		dec	ax

loc_12178:				; CODE XREF: scr6E+19j
		mov	cs:word_1DA68, ax
		mov	cs:word_1DA60, ax
		mov	ax, cs:word_1DA68
		call	sub_1227F
		call	sub_122DD
		call	sub_12317
		mov	ah, 2Dh
		int	40h		; Hard disk - Relocated	Floppy Handler (original INT 13h)

loc_12191:				; CODE XREF: scr6E+Aj
		mov	di, offset word_18FC2
		mov	ah, 1Fh
		int	40h		; Int40	/ swi1F_GetTextPosPtr
		mov	di, offset word_18FC2
		call	GetCurTBoxPtr
		call	sub_12343
		or	al, al
		js	short loc_121CB
		cmp	ax, cs:word_1DA68
		jz	short loc_121CB
		push	ax
		mov	ah, 0
		int	40h		; Int40	/ swi00_WaitVInt
		mov	ah, 2Eh
		int	40h		; Hard disk - Relocated	Floppy Handler (original INT 13h)
		call	sub_12430
		pop	ax
		mov	cs:word_1DA68, ax
		mov	ax, cs:word_1DA68
		call	sub_1227F
		call	sub_12317
		mov	ah, 2Dh
		int	40h		; Hard disk - Relocated	Floppy Handler (original INT 13h)

loc_121CB:				; CODE XREF: scr6E+4Bj	scr6E+52j
		mov	ah, 0Ah
		int	40h		; Hard disk - Relocated	Floppy Handler (original INT 13h)
		test	al, 3
		jnz	short loc_121DB
		mov	cs:byte_1E0F6, 0
		jmp	short loc_12252
; ---------------------------------------------------------------------------

loc_121DB:				; CODE XREF: scr6E+79j
		cmp	cs:byte_1E0F6, 0
		jz	short loc_121FB
		push	ax
		push	dx
		mov	ah, 3
		int	40h		; Int40	/ swi03_GetFrmCntr
		cmp	dx, 14h
		pop	dx
		pop	ax
		jbe	short loc_12252
		push	ax
		push	dx
		mov	dx, 12h
		mov	ah, 2
		int	40h		; Int40	/ swi02_SetFrmCntr
		pop	dx
		pop	ax

loc_121FB:				; CODE XREF: scr6E+89j
		mov	dx, cs:word_1DA68
		test	al, 1
		jz	short loc_12225
		cmp	cs:byte_1E0F6, 0
		jnz	short loc_1221C
		mov	cs:byte_1E0F6, 1
		push	ax
		push	dx
		xor	dx, dx
		mov	ah, 2
		int	40h		; Int40	/ swi02_SetFrmCntr
		pop	dx
		pop	ax

loc_1221C:				; CODE XREF: scr6E+B2j
		dec	dx
		jns	short loc_12225
		mov	dx, cs:word_1DA6A
		dec	dx

loc_12225:				; CODE XREF: scr6E+AAj	scr6E+C5j
		test	al, 2
		jz	short loc_1224B
		cmp	cs:byte_1E0F6, 0
		jnz	short loc_12241
		mov	cs:byte_1E0F6, 1
		push	ax
		push	dx
		xor	dx, dx
		mov	ah, 2
		int	40h		; Int40	/ swi02_SetFrmCntr
		pop	dx
		pop	ax

loc_12241:				; CODE XREF: scr6E+D7j
		inc	dx
		cmp	dx, cs:word_1DA6A
		jb	short loc_1224B
		xor	dx, dx

loc_1224B:				; CODE XREF: scr6E+CFj	scr6E+EFj
		push	ax
		mov	ax, dx
		call	sub_122DD
		pop	ax

loc_12252:				; CODE XREF: scr6E+81j	scr6E+96j
		mov	cx, ax
		lodsw
		and	ah, 3Fh
		shl	ax, 1
		mov	bx, ax
		mov	ax, cs:word_1DA68
		mov	dx, 0Ah
		mul	dx
		mov	bp, ax
		add	bp, offset byte_1DA70
		mov	ax, cs:[bp+0]
		test	cx, 20h
		jz	short loc_12279
		mov	ax, cs:word_1E0F4

loc_12279:				; CODE XREF: scr6E+11Bj
		mov	word ptr cs:scriptRAM[bx], ax
		retn
scr6E		endp


; =============== S U B	R O U T	I N E =======================================


sub_1227F	proc near		; CODE XREF: scr6D+39p	scr6D+72p ...
		push	ax
		push	cx
		push	dx
		push	bx
		push	bp
		push	si
		push	di
		push	ds
		mov	dx, 0Ah
		mul	dx
		add	ax, offset byte_1DA70
		mov	bp, ax
		mov	si, offset byte_1E4B9
		push	cs
		pop	ds
		assume ds:seg000
		mov	ax, cs:[bp+4]
		shl	ax, 4
		mov	dx, ax
		shl	ax, 2
		add	ax, dx
		add	ax, cs:[bp+2]
		sub	ax, 282h
		mov	di, ax
		mov	dx, 2
		mov	bx, 20h	; ' '
		mov	ah, 13h
		int	40h		; Hard disk - Relocated	Floppy Handler (original INT 13h)
		inc	di
		inc	di
		add	si, 140h
		mov	cx, cs:[bp+8]
		inc	cx
		shr	cx, 1

loc_122C4:				; CODE XREF: sub_1227F+4Bj
		mov	ah, 13h
		int	40h		; Hard disk - Relocated	Floppy Handler (original INT 13h)
		inc	di
		inc	di
		loop	loc_122C4
		add	si, 140h
		mov	ah, 13h
		int	40h		; Hard disk - Relocated	Floppy Handler (original INT 13h)
		pop	ds
		assume ds:nothing
		pop	di
		pop	si
		pop	bp
		pop	bx
		pop	dx
		pop	cx
		pop	ax
		retn
sub_1227F	endp


; =============== S U B	R O U T	I N E =======================================


sub_122DD	proc near		; CODE XREF: scr6D+3Cp	scr6D+FFp ...
		push	ax
		push	cx
		push	dx
		push	bx
		push	bp
		push	si
		push	di
		push	ds
		mov	dx, 0Ah
		mul	dx
		add	ax, offset byte_1DA70
		mov	bp, ax
		mov	dx, cs:[bp+2]
		shl	dx, 3
		mov	ax, cs:[bp+8]
		shl	ax, 3
		add	dx, ax
		dec	dx
		sub	dx, 0Ah
		mov	bx, cs:[bp+4]
		add	bx, 0Bh
		mov	ah, 32h
		int	40h		; Hard disk - Relocated	Floppy Handler (original INT 13h)
		pop	ds
		pop	di
		pop	si
		pop	bp
		pop	bx
		pop	dx
		pop	cx
		pop	ax
		retn
sub_122DD	endp


; =============== S U B	R O U T	I N E =======================================


sub_12317	proc near		; CODE XREF: scr6D+3Fp	scr6D+75p ...
		pusha
		push	ds
		push	es
		xor	dx, dx
		xor	bx, bx
		mov	ah, 20h
		int	40h		; Int40	/ swi20_SetTextPosReg
		mov	si, offset textBuffer
		push	cs
		pop	ds
		assume ds:seg000
		mov	cx, cs:word_1DA6A

loc_1232C:				; CODE XREF: sub_12317+26j
		mov	ah, 2Ah
		int	40h		; Int40	/ swi2A_DrawText_VRAM
		mov	ah, 21h
		int	40h		; Int40	/ swi21_GetTextPosReg
		xor	dx, dx
		add	bx, 20
		mov	ah, 20h
		int	40h		; Int40	/ swi20_SetTextPosReg
		loop	loc_1232C
		pop	es
		pop	ds
		assume ds:nothing
		popa
		retn
sub_12317	endp


; =============== S U B	R O U T	I N E =======================================


sub_12343	proc near		; CODE XREF: scr6D+53p	scr6E+46p
		push	cx
		push	dx
		push	bx
		push	bp
		mov	bp, offset byte_1DA70
		mov	ah, 31h
		int	40h		; Hard disk - Relocated	Floppy Handler (original INT 13h)
		shr	dx, 3
		sub	dx, cs:word_18FC2
		sub	bx, cs:word_18FC4
		inc	bx
		inc	bx
		xor	ax, ax
		mov	cx, cs:word_1DA6A

loc_12364:				; CODE XREF: sub_12343+33j
		cmp	dx, cs:[bp+8]
		jnb	short loc_1236F
		cmp	bx, 14h
		jb	short loc_1237B

loc_1236F:				; CODE XREF: sub_12343+25j
		inc	ax
		sub	bx, 20
		add	bp, 0Ah
		loop	loc_12364
		mov	ax, 0FFFFh

loc_1237B:				; CODE XREF: sub_12343+2Aj
		pop	bp
		pop	bx
		pop	dx
		pop	cx
		retn
sub_12343	endp

; ---------------------------------------------------------------------------
		push	si		; unused?
		push	ds
		mov	si, offset textBuffer
		push	cs
		pop	ds
		assume ds:seg000
		mov	cs:[bp+6], di
		mov	cx, cs:word_1DA6A

loc_12390:				; CODE XREF: seg000:24A1j
		mov	ah, 2Ah
		int	40h		; Int40	/ swi2A_DrawText_VRAM
		mov	ah, 21h
		int	40h		; Int40	/ swi21_GetTextPosReg
		xor	dx, dx
		add	bx, 20
		mov	ah, 20h
		int	40h		; Int40	/ swi20_SetTextPosReg
		loop	loc_12390
		pop	ds
		assume ds:nothing
		pop	si
		retn

; =============== S U B	R O U T	I N E =======================================


sub_123A6	proc near		; CODE XREF: sub_12430+70p
		push	ax
		push	cx
		push	si
		push	es
		mov	ax, 50h
		sub	ax, dx
		push	bx
		push	si
		push	di
		push	0A800h
		pop	es
		assume es:nothing

loc_123B6:				; CODE XREF: sub_123A6+1Ej
		push	si
		mov	cx, dx
		rep movsb
		pop	si
		add	si, cs:word_1DA62
		add	di, ax
		dec	bx
		jnz	short loc_123B6
		pop	di
		pop	si
		pop	bx
		add	si, cs:word_1DA64
		push	bx
		push	si
		push	di
		push	0B000h
		pop	es
		assume es:nothing

loc_123D5:				; CODE XREF: sub_123A6+3Dj
		push	si
		mov	cx, dx
		rep movsb
		pop	si
		add	si, cs:word_1DA62
		add	di, ax
		dec	bx
		jnz	short loc_123D5
		pop	di
		pop	si
		pop	bx
		add	si, cs:word_1DA64
		push	bx
		push	si
		push	di
		push	0B800h
		pop	es
		assume es:nothing

loc_123F4:				; CODE XREF: sub_123A6+5Cj
		push	si
		mov	cx, dx
		rep movsb
		pop	si
		add	si, cs:word_1DA62
		add	di, ax
		dec	bx
		jnz	short loc_123F4
		pop	di
		pop	si
		pop	bx
		add	si, cs:word_1DA64
		push	bx
		push	si
		push	di
		push	0E000h
		pop	es
		assume es:nothing

loc_12413:				; CODE XREF: sub_123A6+7Bj
		push	si
		mov	cx, dx
		rep movsb
		pop	si
		add	si, cs:word_1DA62
		add	di, ax
		dec	bx
		jnz	short loc_12413
		pop	di
		pop	si
		pop	bx
		add	si, cs:word_1DA64
		pop	es
		assume es:nothing
		pop	si
		pop	cx
		pop	ax
		retn
sub_123A6	endp


; =============== S U B	R O U T	I N E =======================================


sub_12430	proc near		; CODE XREF: scr6D+6Ap	scr6E+5Dp
		pusha
		push	ds
		push	es
		call	GetCurTBoxPtr
		mov	ax, cs:[bp+4]
		shl	ax, 1
		mov	cs:word_1DA62, ax
		mov	ax, cs:[bp+4]
		mov	dx, cs:[bp+6]
		mul	dx
		shl	ax, 5
		mov	cs:word_1DA64, ax
		cmp	word ptr cs:[bp+1Ah], 0
		jz	short loc_124A3
		mov	ax, cs:word_1DA68
		mov	dx, 0Ah
		mul	dx
		add	ax, 0DB70h
		mov	bx, ax
		mov	ax, cs:word_1DA68
		mov	dx, 14h
		mul	dx
		add	ax, 8
		mov	dx, cs:word_1DA62
		mul	dx
		mov	si, ax
		mov	ax, cs:[bx+4]
		shl	ax, 4
		mov	dx, ax
		shl	ax, 2
		add	ax, dx
		add	ax, cs:[bx+2]
		sub	ax, 282h
		mov	di, ax
		mov	dx, cs:[bx+8]
		add	dx, 4
		mov	bx, 20h
		mov	ds, word ptr cs:[bp+1Ah]
		call	sub_123A6

loc_124A3:				; CODE XREF: sub_12430+26j
		pop	es
		pop	ds
		popa
		retn
sub_12430	endp


; =============== S U B	R O U T	I N E =======================================


scr74		proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		push	si
		mov	si, [si]

loc_124AA:				; CODE XREF: scr74+5Dj
		mov	ax, cs:word_1DA6A
		mov	dx, 0Ah
		mul	dx
		add	ax, offset byte_1DA70
		mov	bp, ax
		mov	ax, cs:word_1DA6A
		inc	ax
		mov	cs:[bp+0], ax
		mov	dx, cs:word_1DA6C
		mov	bx, cs:word_1DA6E
		mov	cs:[bp+2], dx
		mov	cs:[bp+4], bx
		add	bx, 14h
		mov	cs:word_1DA6C, dx
		mov	cs:word_1DA6E, bx
		mov	di, cs:word_1DCF0
		mov	cs:[bp+6], di
		mov	dx, 0FFFFh

loc_124EC:				; CODE XREF: scr74+4Aj
		lodsb
		stosb
		inc	dx
		or	al, al
		jnz	short loc_124EC
		mov	cs:[bp+8], dx
		mov	cs:word_1DCF0, di
		inc	cs:word_1DA6A
		cmp	byte ptr [si], 0
		jnz	short loc_124AA
		pop	si
		inc	si
		inc	si
		retn
scr74		endp


; =============== S U B	R O U T	I N E =======================================


GetCurTBoxPtr	proc near		; CODE XREF: scr6D:loc_12061p
					; scr6E+43p ...
		push	ax
		push	dx
		mov	al, cs:curTBoxID
		xor	ah, ah
		mov	dx, 1Ch
		mul	dx
		add	ax, offset tBoxSlots
		mov	bp, ax
		pop	dx
		pop	ax
		retn
GetCurTBoxPtr	endp


; =============== S U B	R O U T	I N E =======================================


sub_1251F	proc near		; CODE XREF: scr39_OpenTextBox+8p
		push	ax
		push	dx
		push	bx
		push	si
		push	di
		push	es
		mov	ax, cs:[bp+16h]
		or	ax, ax
		js	short loc_1256F
		mov	ax, cs:[bp+4]
		mov	dx, cs:[bp+6]
		mul	dx
		shl	ax, 3
		mov	bx, ax
		mov	ah, 8
		int	40h		; Int40	/ swi08_malloc
		mov	cs:[bp+18h], ax
		mov	ax, cs:[bp+2]
		shl	ax, 4
		mov	dx, ax
		shl	ax, 2
		add	ax, dx
		add	ax, cs:[bp+0]
		mov	si, ax
		xor	di, di
		mov	es, word ptr cs:[bp+18h]
		mov	dx, cs:[bp+4]
		shl	dx, 1
		mov	bx, cs:[bp+6]
		shl	bx, 4
		mov	ah, 11h
		int	40h		; Hard disk - Relocated	Floppy Handler (original INT 13h)

loc_1256F:				; CODE XREF: sub_1251F+Cj
		pop	es
		pop	di
		pop	si
		pop	bx
		pop	dx
		pop	ax
		retn
sub_1251F	endp


; =============== S U B	R O U T	I N E =======================================


sub_12576	proc near		; CODE XREF: scr39_OpenTextBox+Bp
					; scr42+3p
		push	ax
		push	cx
		push	dx
		push	bx
		push	si
		push	di
		push	ds
		mov	ax, cs:[bp+16h]
		or	ax, ax
		jns	short loc_12588
		jmp	loc_1262A
; ---------------------------------------------------------------------------

loc_12588:				; CODE XREF: sub_12576+Dj
		mov	dx, 5ACh
		mul	dx
		add	ax, offset tBoxStyleData
		mov	si, ax
		push	cs
		pop	ds
		assume ds:seg000
		mov	ax, cs:[bp+2]
		shl	ax, 4
		mov	dx, ax
		shl	ax, 2
		add	ax, dx
		add	ax, cs:[bp+0]
		mov	di, ax
		mov	dx, 2
		mov	bx, 10h
		mov	ah, 0
		int	40h		; Int40	/ swi00_WaitVInt
		push	di
		call	sub_10918
		inc	di
		inc	di
		add	si, 0A0h
		mov	cx, cs:[bp+4]
		dec	cx
		dec	cx

loc_125C2:				; CODE XREF: sub_12576+51j
		call	sub_10918
		inc	di
		inc	di
		loop	loc_125C2
		add	si, 0A0h
		call	sub_10918
		pop	di
		add	si, 0A0h
		add	di, 500h
		mov	ax, cs:[bp+6]
		dec	ax
		dec	ax

loc_125DF:				; CODE XREF: sub_12576+91j
		push	di
		call	sub_10918
		inc	di
		inc	di
		add	si, 0A0h
		mov	cx, cs:[bp+4]
		dec	cx
		dec	cx

loc_125EF:				; CODE XREF: sub_12576+7Ej
		call	sub_10918
		inc	di
		inc	di
		loop	loc_125EF
		add	si, 0A0h
		call	sub_10918
		pop	di
		sub	si, 140h
		add	di, 500h
		dec	ax
		jnz	short loc_125DF
		add	si, 1E0h
		call	sub_10918
		inc	di
		inc	di
		add	si, 0A0h
		mov	cx, cs:[bp+4]
		dec	cx
		dec	cx

loc_1261C:				; CODE XREF: sub_12576+ABj
		call	sub_10918
		inc	di
		inc	di
		loop	loc_1261C
		add	si, 0A0h
		call	sub_10918

loc_1262A:				; CODE XREF: sub_12576+Fj
		pop	ds
		assume ds:nothing
		pop	di
		pop	si
		pop	bx
		pop	dx
		pop	cx
		pop	ax
		retn
sub_12576	endp


; =============== S U B	R O U T	I N E =======================================


sub_12632	proc near		; CODE XREF: scr39_OpenTextBox+Ep
					; scr41+6p
		push	ax
		push	dx
		push	bx
		push	si
		push	di
		push	es
		mov	ax, cs:[bp+4]
		mov	dx, cs:[bp+6]
		mul	dx
		shl	ax, 3
		mov	bx, ax
		mov	ah, 8
		int	40h		; Int40	/ swi08_malloc
		mov	cs:[bp+1Ah], ax
		mov	ax, cs:[bp+2]
		shl	ax, 4
		mov	dx, ax
		shl	ax, 2
		add	ax, dx
		add	ax, cs:[bp+0]
		mov	si, ax
		xor	di, di
		mov	es, word ptr cs:[bp+1Ah]
		mov	dx, cs:[bp+4]
		shl	dx, 1
		mov	bx, cs:[bp+6]
		shl	bx, 4
		mov	ah, 11h
		int	40h		; Int40	/ swi11
		pop	es
		pop	di
		pop	si
		pop	bx
		pop	dx
		pop	ax
		retn
sub_12632	endp


; =============== S U B	R O U T	I N E =======================================


sub_12681	proc near		; CODE XREF: scr3B_ResetTextPos+3p
					; scr3A_CloseTextBox+3p
		push	ax
		push	dx
		push	bx
		push	si
		push	di
		push	ds
		cmp	word ptr cs:[bp+1Ah], 0
		jz	short loc_126BD
		mov	ax, cs:[bp+2]
		shl	ax, 4
		mov	dx, ax
		shl	ax, 2
		add	ax, dx
		add	ax, cs:[bp+0]
		mov	di, ax
		mov	ah, 0
		int	40h		; Int40	/ swi00_WaitVInt
		xor	si, si
		mov	ds, word ptr cs:[bp+1Ah]
		mov	dx, cs:[bp+4]
		shl	dx, 1
		mov	bx, cs:[bp+6]
		shl	bx, 4
		mov	ah, 12h
		int	40h		; Hard disk - Relocated	Floppy Handler (original INT 13h)

loc_126BD:				; CODE XREF: sub_12681+Bj
		pop	ds
		pop	di
		pop	si
		pop	bx
		pop	dx
		pop	ax
		retn
sub_12681	endp


; =============== S U B	R O U T	I N E =======================================


sub_126C4	proc near		; CODE XREF: scr3A_CloseTextBox+6p
		push	ax
		push	dx
		push	bx
		push	si
		push	di
		push	ds
		cmp	word ptr cs:[bp+18h], 0
		jz	short loc_12700
		mov	ax, cs:[bp+2]
		shl	ax, 4
		mov	dx, ax
		shl	ax, 2
		add	ax, dx
		add	ax, cs:[bp+0]
		mov	di, ax
		mov	ah, 0
		int	40h		; Int40	/ swi00_WaitVInt
		xor	si, si
		mov	ds, word ptr cs:[bp+18h]
		mov	dx, cs:[bp+4]
		shl	dx, 1
		mov	bx, cs:[bp+6]
		shl	bx, 4
		mov	ah, 12h
		int	40h		; Hard disk - Relocated	Floppy Handler (original INT 13h)

loc_12700:				; CODE XREF: sub_126C4+Bj
		pop	ds
		pop	di
		pop	si
		pop	bx
		pop	dx
		pop	ax
		retn
sub_126C4	endp


; =============== S U B	R O U T	I N E =======================================


sub_12707	proc near		; CODE XREF: scr44+3p
					; scr3A_CloseTextBox+9p ...
		push	ax
		mov	ax, cs:[bp+18h]
		or	ax, ax
		jz	short loc_1271C
		mov	es, ax
		mov	ah, 9
		int	40h		; Int40	/ swi09_free
		mov	word ptr cs:[bp+18h], 0

loc_1271C:				; CODE XREF: sub_12707+7j
		mov	ax, cs:[bp+1Ah]
		or	ax, ax
		jz	short loc_12730
		mov	es, ax
		mov	ah, 9
		int	40h		; Int40	/ swi09_free
		mov	word ptr cs:[bp+1Ah], 0

loc_12730:				; CODE XREF: sub_12707+1Bj
		pop	ax
		retn
sub_12707	endp


; =============== S U B	R O U T	I N E =======================================


scr0D_Return	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		mov	bx, cs:scriptCallStack
		add	bx, offset scriptCallStack
		mov	si, cs:[bx]
		inc	bx
		inc	bx
		mov	ax, cs:[bx]
		mov	cs:curScrDataSeg, ax
		mov	dx, 4
		mul	dx
		mov	bp, ax
		mov	ds, cs:scriptDataSeg[bp]
		inc	bx
		inc	bx
		sub	bx, offset scriptCallStack
		mov	cs:scriptCallStack, bx
		retn
scr0D_Return	endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr44		proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		call	GetCurTBoxPtr
		call	sub_12707
		retn
scr44		endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr73_ImgBlit	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		call	sub_12772
		call	ImgBlit_Dither
		call	sub_128F4
		retn
scr73_ImgBlit	endp


; =============== S U B	R O U T	I N E =======================================


sub_12772	proc near		; CODE XREF: scr73_ImgBlitp
		push	ax
		push	cx
		push	dx
		push	di
		mov	di, offset word_1E87A
		mov	cx, 4
		rep movsw
		mov	ax, cs:word_1E87C
		shl	ax, 4
		mov	dx, ax
		shl	ax, 2
		add	ax, dx
		add	ax, cs:word_1E87A
		mov	cs:word_1E882, ax
		shr	cs:word_1E87E, 1
		shr	cs:word_1E880, 3
		mov	ah, 0Eh
		int	40h		; Int40	/ swi0E_GetGDCPlaneRW
		mov	cs:byte_1E884, al
		mov	ah, 0Ch
		int	40h		; Int40	/ swi0C_GetGDCPlaneDisp
		mov	cs:byte_1E885, al
		pop	di
		pop	dx
		pop	cx
		pop	ax
		retn
sub_12772	endp


; =============== S U B	R O U T	I N E =======================================


ImgBlit_Dither	proc near		; CODE XREF: scr73_ImgBlit+3p
		push	ax
		push	bx
		push	bp
		xor	bx, bx
		mov	bp, 191h
		mov	ah, 0
		int	40h		; Int40	/ swi00_WaitVInt
		call	sub_12823
		mov	bx, 0A0h ; '†'
		mov	bp, 231h
		mov	ah, 0
		int	40h		; Int40	/ swi00_WaitVInt
		call	sub_12823
		mov	bx, 140h
		mov	bp, 51h	; 'Q'
		mov	ah, 0
		int	40h		; Int40	/ swi00_WaitVInt
		call	sub_12823
		mov	bx, 1E0h
		mov	bp, 0F1h ; 'Ò'
		mov	ah, 0
		int	40h		; Int40	/ swi00_WaitVInt
		call	sub_12823
		mov	bx, 1
		mov	bp, 190h
		mov	ah, 0
		int	40h		; Int40	/ swi00_WaitVInt
		call	sub_12823
		mov	bx, 0A1h ; '°'
		mov	bp, 230h
		mov	ah, 0
		int	40h		; Int40	/ swi00_WaitVInt
		call	sub_12823
		mov	bx, 141h
		mov	bp, 50h	; 'P'
		mov	ah, 0
		int	40h		; Int40	/ swi00_WaitVInt
		call	sub_12823
		mov	bx, 1E1h
		mov	bp, 0F0h ; ''
		mov	ah, 0
		int	40h		; Int40	/ swi00_WaitVInt
		call	sub_12823
		pop	bp
		pop	bx
		pop	ax
		retn
ImgBlit_Dither	endp


; =============== S U B	R O U T	I N E =======================================


sub_12823	proc near		; CODE XREF: ImgBlit_Dither+Cp
					; ImgBlit_Dither+19p ...
		push	ax
		push	cx
		push	dx
		push	si
		push	di
		push	es
		mov	si, cs:word_1E882
		mov	dx, cs:word_1E880

loc_12833:				; CODE XREF: sub_12823+C7j
		push	si
		mov	cx, cs:word_1E87E

loc_12839:				; CODE XREF: sub_12823:loc_128DFj
		mov	al, cs:byte_1E885
		xor	al, 1
		mov	ah, 0Dh
		int	40h		; Int40	/ swi0D_SetGDCPlaneRW
		mov	di, 0E986h
		mov	ax, 0A800h
		mov	es, ax
		assume es:nothing
		mov	al, es:[bx+si]
		mov	ah, es:[bp+si]
		mov	cs:[di], ax
		add	di, 2
		mov	ax, 0B000h
		mov	es, ax
		assume es:nothing
		mov	al, es:[bx+si]
		mov	ah, es:[bp+si]
		mov	cs:[di], ax
		add	di, 2
		mov	ax, 0B800h
		mov	es, ax
		assume es:nothing
		mov	al, es:[bx+si]
		mov	ah, es:[bp+si]
		mov	cs:[di], ax
		add	di, 2
		mov	ax, 0E000h
		mov	es, ax
		assume es:nothing
		mov	al, es:[bx+si]
		mov	ah, es:[bp+si]
		mov	cs:[di], ax
		add	di, 2
		mov	al, cs:byte_1E885
		mov	ah, 0Dh
		int	40h		; Int40	/ swi0D_SetGDCPlaneRW
		mov	di, 0E986h
		mov	ax, 0A800h
		mov	es, ax
		assume es:nothing
		mov	ax, cs:[di]
		add	di, 2
		mov	es:[bx+si], al
		mov	es:[bp+si], ah
		mov	ax, 0B000h
		mov	es, ax
		assume es:nothing
		mov	ax, cs:[di]
		add	di, 2
		mov	es:[bx+si], al
		mov	es:[bp+si], ah
		mov	ax, 0B800h
		mov	es, ax
		assume es:nothing
		mov	ax, cs:[di]
		add	di, 2
		mov	es:[bx+si], al
		mov	es:[bp+si], ah
		mov	ax, 0E000h
		mov	es, ax
		assume es:nothing
		mov	ax, cs:[di]
		add	di, 2
		mov	es:[bx+si], al
		mov	es:[bp+si], ah
		inc	si
		inc	si
		loop	loc_128DF
		jmp	short loc_128E2
; ---------------------------------------------------------------------------

loc_128DF:				; CODE XREF: sub_12823+B8j
		jmp	loc_12839
; ---------------------------------------------------------------------------

loc_128E2:				; CODE XREF: sub_12823+BAj
		pop	si
		add	si, 280h
		dec	dx
		jz	short loc_128ED
		jmp	loc_12833
; ---------------------------------------------------------------------------

loc_128ED:				; CODE XREF: sub_12823+C5j
		pop	es
		assume es:nothing
		pop	di
		pop	si
		pop	dx
		pop	cx
		pop	ax
		retn
sub_12823	endp

		assume ds:seg000

; =============== S U B	R O U T	I N E =======================================


sub_128F4	proc near		; CODE XREF: scr73_ImgBlit+6p
		push	ax
		mov	al, cs:byte_1E884
		mov	ah, 0Dh
		int	40h		; Int40	/ swi0D_SetGDCPlaneRW
		pop	ax
		retn
sub_128F4	endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr0E_SetVar	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		lodsw			; set variable ID
		and	ah, 3Fh
		shl	ax, 1
		mov	bx, ax
		call	GetIntOrVar_AX	; get value
		mov	word ptr cs:scriptRAM[bx], ax ;	variable = value
		retn
scr0E_SetVar	endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr3B_ResetTextPos proc	near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		call	GetCurTBoxPtr
		call	sub_12681
		xor	dx, dx
		xor	bx, bx
		mov	ah, 20h
		int	40h		; Int40	/ swi20_SetTextPosReg
		retn
scr3B_ResetTextPos endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr17_ModVar	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		call	GetIntOrVar_AX
		xor	dx, dx
		call	GetIntOrVar_BX
		idiv	bx
		call	SetVarToInt_DX
		retn
scr17_ModVar	endp


; =============== S U B	R O U T	I N E =======================================


scr3A_CloseTextBox proc	near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		call	GetCurTBoxPtr
		call	sub_12681
		call	sub_126C4
		call	sub_12707
		retn
scr3A_CloseTextBox endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr76_PrintVar	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		push	ds
		lodsw
		and	ah, 3Fh
		shl	ax, 1
		add	ax, offset scriptRAM
		push	si
		mov	si, ax
		push	cs
		pop	ds
		mov	ah, 2Ah
		int	40h		; Int40	/ swi2A_DrawText_VRAM
		pop	si
		pop	ds
		retn
scr76_PrintVar	endp


; =============== S U B	R O U T	I N E =======================================


scr34_LoadTBoxStyle proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		call	GetIntOrVar_AX
		mov	dx, 5ACh
		mul	dx
		add	ax, offset tBoxStyleData
		mov	bx, ax
		mov	dx, si
		mov	cx, 5A0h
		mov	ah, 5
		int	40h		; Int40	/ swi05_ReadFileDLB
		inc	si

loc_1296B:				; CODE XREF: scr34_LoadTBoxStyle+1Aj
		lodsb
		or	al, al
		jnz	short loc_1296B
		retn
scr34_LoadTBoxStyle endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr1A_XorVar	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		lodsw
		and	ah, 3Fh
		shl	ax, 1
		mov	bx, ax
		call	GetIntOrVar_AX
		xor	word ptr cs:scriptRAM[bx], ax
		retn
scr1A_XorVar	endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr50_WaitFrames proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		call	GetIntOrVar_CX
		jcxz	short locret_1298F

loc_12989:				; CODE XREF: scr50_WaitFrames+9j
		mov	ah, 0
		int	40h		; Int40	/ swi00_WaitVInt
		loop	loc_12989

locret_1298F:				; CODE XREF: scr50_WaitFrames+3j
		retn
scr50_WaitFrames endp


; =============== S U B	R O U T	I N E =======================================


scr1B_ShlVar	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		lodsw
		and	ah, 3Fh
		shl	ax, 1
		mov	bx, ax
		call	GetIntOrVar_CX
		shl	word ptr cs:scriptRAM[bx], cl
		retn
scr1B_ShlVar	endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr1C_ShrVar	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		lodsw
		and	ah, 3Fh
		shl	ax, 1
		mov	bx, ax
		call	GetIntOrVar_CX
		shr	word ptr cs:scriptRAM[bx], cl
		retn
scr1C_ShrVar	endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr3C_SetTextPos proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		call	GetIntOrVar_DX
		call	GetIntOrVar_BX
		mov	ah, 20h
		int	40h		; Int40	/ swi20_SetTextPosReg
		retn
scr3C_SetTextPos endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr15_MulVar	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		call	GetIntOrVar_AX
		call	GetIntOrVar_DX
		imul	dx
		call	SetVarToInt_AX
		retn
scr15_MulVar	endp


; =============== S U B	R O U T	I N E =======================================


scr39_OpenTextBox proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		push	si
		push	ds
		call	GetCurTBoxPtr
		call	sub_12707
		call	sub_1251F
		call	sub_12576
		call	sub_12632
		mov	si, offset word_18FC2
		push	cs
		pop	ds
		mov	ax, cs:[bp+0]
		add	ax, 2
		mov	[si], ax
		mov	ax, cs:[bp+2]
		add	ax, 10h
		mov	[si+2],	ax
		mov	ax, cs:[bp+4]
		shl	ax, 1
		sub	ax, 4
		mov	[si+4],	ax
		mov	ax, cs:[bp+6]
		shl	ax, 4
		sub	ax, 20h
		mov	[si+6],	ax
		mov	ah, 1Eh
		int	40h		; Int40	/ swi1E_SetTextPosPtr
		xor	dx, dx
		xor	bx, bx
		mov	ah, 20h
		int	40h		; Int40	/ swi20_SetTextPosReg
		pop	ds
		pop	si
		retn
scr39_OpenTextBox endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr04_CallScript proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		call	GetIntOrVar_AX	; get slot of script to	call
		mov	bx, cs:scriptCallStack
		add	bx, offset scriptCallStack
		dec	bx
		dec	bx
		mov	dx, cs:curScrDataSeg
		mov	cs:[bx], dx	; save return segment
		dec	bx
		dec	bx
		mov	cs:[bx], si	; save return offset
		sub	bx, offset scriptCallStack
		mov	cs:scriptCallStack, bx
		mov	cs:curScrDataSeg, ax ; set offset
		mov	dx, 4
		mul	dx
		mov	bx, ax
		xor	si, si		; continue execution from address 0
		mov	ds, cs:scriptDataSeg[bx]
		assume ds:nothing
		retn
scr04_CallScript endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr02_LoadScriptByIdx proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		push	ds
		call	GetIntOrVar_BX
		mov	ax, 4
		mul	bx
		add	ax, offset scriptDataSeg
		mov	bp, ax
		mov	ax, bx
		shl	ax, 4
		add	ax, offset script1Name
		mov	bx, ax
		mov	di, bx
		xor	ax, ax
		mov	cx, 8
		rep stosw		; clear	buffer (10h bytes)
		mov	di, bx
		lodsb			; load disk ID

loc_12A7A:				; CODE XREF: scr02_LoadScriptByIdx+28j
		stosb
		lodsb			; load file name character
		or	al, al
		jnz	short loc_12A7A
		mov	dx, bx
		push	cs
		pop	ds
		assume ds:seg000
		xor	bx, bx
		mov	es, word ptr cs:[bp+0]
		mov	cx, cs:[bp+2]
		mov	ah, 5
		int	40h		; call Int40 / swi05_ReadFileDLB
		pop	ds
		retn
scr02_LoadScriptByIdx endp


; =============== S U B	R O U T	I N E =======================================


scr4F_Wait1Frame proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		mov	ah, 0
		int	40h		; Int40	/ swi00_WaitVInt
		retn
scr4F_Wait1Frame endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr51_SetFrmCntr proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		call	GetIntOrVar_DX
		mov	ah, 2
		int	40h		; Int40	/ swi02_SetFrmCntr
		retn
scr51_SetFrmCntr endp


; =============== S U B	R O U T	I N E =======================================


scr00_Quit	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		and	cs:scriptRunFlags, not 1
		retn
scr00_Quit	endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr66_TestVarBit proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		lodsw			; get variable ID
		and	ah, 3Fh
		shl	ax, 1
		mov	bx, ax
		mov	ax, 1
		call	GetIntOrVar_CX	; get bit to test
		rol	ax, cl
		test	word ptr cs:scriptRAM[bx], ax
		jnz	short locret_12AC7
		and	cs:scriptRunFlags, not 2

locret_12AC7:				; CODE XREF: scr66_TestVarBit+15j
		retn
scr66_TestVarBit endp


; =============== S U B	R O U T	I N E =======================================


scr0B_CallEQ	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		lodsw
		test	cs:scriptRunFlags, 2
		jnz	short loc_12AF6
		mov	bx, cs:scriptCallStack
		add	bx, offset scriptCallStack
		dec	bx
		dec	bx
		mov	dx, cs:curScrDataSeg
		mov	cs:[bx], dx
		dec	bx
		dec	bx
		mov	cs:[bx], si
		sub	bx, offset scriptCallStack
		mov	cs:scriptCallStack, bx
		dec	si
		dec	si
		add	si, ax

loc_12AF6:				; CODE XREF: scr0B_CallEQ+7j
		or	cs:scriptRunFlags, 2
		retn
scr0B_CallEQ	endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr0C_CallTbl	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		call	GetIntOrVar_BX
		lodsw
		cmp	bx, ax
		jnb	short loc_12B2F
		mov	bp, cs:scriptCallStack
		add	bp, offset scriptCallStack
		dec	bp
		dec	bp
		mov	dx, cs:curScrDataSeg
		mov	cs:[bp+0], dx
		dec	bp
		dec	bp
		mov	cs:[bp+0], si
		sub	bp, offset scriptCallStack
		mov	cs:scriptCallStack, bp
		shl	bx, 1
		add	si, [bx+si]
		jmp	short locret_12B33
; ---------------------------------------------------------------------------

loc_12B2F:				; CODE XREF: scr0C_CallTbl+6j
		shl	ax, 1
		add	si, ax

locret_12B33:				; CODE XREF: scr0C_CallTbl+2Fj
		retn
scr0C_CallTbl	endp


; =============== S U B	R O U T	I N E =======================================


scr01_LoadScript proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		mov	di, offset script1Name
		xor	ax, ax
		mov	cx, 8
		rep stosw		; clear	buffer (10h bytes)
		mov	di, offset script1Name
		lodsb			; load disk ID

loc_12B42:				; CODE XREF: scr01_LoadScript+12j
		stosb
		lodsb			; load file name character
		or	al, al
		jnz	short loc_12B42	; loop until 00h terminator byte
		mov	di, offset scriptCallStack
		xor	ax, ax
		mov	cx, 80h
		rep stosw
		mov	cs:scriptCallStack, 100h
		mov	dx, offset script1Name
		push	cs
		pop	ds
		xor	bx, bx
		mov	es, cs:scriptDataSeg
		mov	cx, cs:scriptDataPtr
		mov	ah, 5
		int	40h		; call Int40 / swi05_ReadFileDLB
		mov	cs:curScrDataSeg, 0
		xor	si, si		; reset	script execution pointer
		mov	ds, cs:scriptDataSeg
		retn
scr01_LoadScript endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr0A_CallNE	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		lodsw
		test	cs:scriptRunFlags, 2
		jz	short loc_12BAC
		mov	bx, cs:scriptCallStack
		add	bx, offset scriptCallStack
		dec	bx
		dec	bx
		mov	dx, cs:curScrDataSeg
		mov	cs:[bx], dx
		dec	bx
		dec	bx
		mov	cs:[bx], si
		sub	bx, offset scriptCallStack
		mov	cs:scriptCallStack, bx
		dec	si
		dec	si
		add	si, ax

loc_12BAC:				; CODE XREF: scr0A_CallNE+7j
		or	cs:scriptRunFlags, 2
		retn
scr0A_CallNE	endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr3E_SetTextBold proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		call	GetIntOrVar_AX
		mov	ah, 26h
		int	40h		; Int40	/ swi26_SetTextBold
		retn
scr3E_SetTextBold endp


; =============== S U B	R O U T	I N E =======================================


scr12_DecVar	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		lodsw
		and	ah, 3Fh
		shl	ax, 1
		mov	bx, ax
		dec	word ptr cs:scriptRAM[bx]
		retn
scr12_DecVar	endp


; =============== S U B	R O U T	I N E =======================================


scr33_PalFade	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		call	GetIntOrVar_AX
		call	GetIntOrVar_DX
		mov	ah, 19h
		int	40h		; Int40	/ swi19_SetPalFade
		retn
scr33_PalFade	endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr41		proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		call	GetCurTBoxPtr
		call	sub_12707
		call	sub_12632
		retn
scr41		endp


; =============== S U B	R O U T	I N E =======================================


scr30_ImgLoad	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		call	GetIntOrVar_AX
		mov	dx, 0Ah
		mul	dx
		add	ax, offset imgSlots
		mov	bp, ax
		cmp	word ptr cs:[bp+0], 0
		jz	short loc_12BFC
		mov	es, word ptr cs:[bp+0]
		mov	ah, 9
		int	40h		; Int40	/ swi09_free

loc_12BFC:				; CODE XREF: scr30_ImgLoad+12j
		mov	dx, si
		mov	cx, 1
		mov	ah, 7
		int	40h		; Int40	/ swi07_FindFileInDLB
		mov	bx, dx
		add	bx, 0Fh
		shr	bx, 4
		mov	ah, 8
		int	40h		; Int40	/ swi08_malloc
		mov	cs:[bp+0], ax
		mov	cx, dx
		mov	dx, si
		xor	bx, bx
		mov	es, ax
		mov	ah, 5
		int	40h		; Int40	/ swi05_ReadFileDLB
		inc	si

loc_12C22:				; CODE XREF: scr30_ImgLoad+45j
		lodsb
		or	al, al
		jnz	short loc_12C22
		retn
scr30_ImgLoad	endp


; =============== S U B	R O U T	I N E =======================================


nullsub_1	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		retn
nullsub_1	endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr06_JumpNE	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		test	cs:scriptRunFlags, 2
		jz	short loc_12C36
		add	si, [si]
		jmp	short loc_12C38
; ---------------------------------------------------------------------------

loc_12C36:				; CODE XREF: scr06_JumpNE+6j
		inc	si
		inc	si

loc_12C38:				; CODE XREF: scr06_JumpNE+Aj
		or	cs:scriptRunFlags, 2
		retn
scr06_JumpNE	endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr08_JumpTbl	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		call	GetIntOrVar_BX
		lodsw
		cmp	bx, ax
		jnb	short loc_12C4E
		shl	bx, 1
		add	si, [bx+si]
		jmp	short locret_12C52
; ---------------------------------------------------------------------------

loc_12C4E:				; CODE XREF: scr08_JumpTbl+6j
		shl	ax, 1
		add	si, ax

locret_12C52:				; CODE XREF: scr08_JumpTbl+Cj
		retn
scr08_JumpTbl	endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr64_KeyState	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		mov	ah, 0Ah
		int	40h		; Int40	/ swi0A_GetKeyState
		xor	ah, ah
		call	SetVarToInt_AX
		retn
scr64_KeyState	endp


; =============== S U B	R O U T	I N E =======================================


scr03_dummy	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		retn
scr03_dummy	endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr35_SetTBoxStyle proc	near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		call	GetCurTBoxPtr
		call	GetIntOrVar_AX
		mov	cs:[bp+16h], ax
		retn
scr35_SetTBoxStyle endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr4D		proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		call	GetIntOrVar_AX
		or	ax, ax
		jnz	short loc_12C7B
		and	cs:scriptRunFlags, not 4
		jmp	short locret_12C81
; ---------------------------------------------------------------------------

loc_12C7B:				; CODE XREF: scr4D+5j
		or	cs:scriptRunFlags, 4

locret_12C81:				; CODE XREF: scr4D+Dj
		retn
scr4D		endp


; =============== S U B	R O U T	I N E =======================================


scr1E_BitSetVar	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		lodsw
		and	ah, 3Fh
		shl	ax, 1
		mov	bx, ax
		mov	ax, 1		; set bit 0
		call	GetIntOrVar_CX
		rol	ax, cl		; then shift into the correct bit position
		or	word ptr cs:scriptRAM[bx], ax ;	set bit	N
		retn
scr1E_BitSetVar	endp


; =============== S U B	R O U T	I N E =======================================


scr19_AndVar	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		lodsw
		and	ah, 3Fh
		shl	ax, 1
		mov	bx, ax
		call	GetIntOrVar_AX
		and	word ptr cs:scriptRAM[bx], ax
		retn
scr19_AndVar	endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr7C_CheckDSV	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		push	ds
		call	GetIntOrVar_AX
		push	ax
		lodsw
		and	ah, 3Fh
		shl	ax, 1
		add	ax, offset scriptRAM
		mov	di, ax
		pop	ax
		mov	bx, 0Ah
		push	cs
		pop	ds
		xor	dx, dx
		div	bx
		add	dl, '0'
		mov	byte ptr aAnight00_dsv+7, dl
		xor	dx, dx
		div	bx
		add	dl, '0'
		mov	byte ptr aAnight00_dsv+6, dl
		mov	dx, offset aAnight00_dsv ; "ANIGHT00.DSV"
		mov	ax, 3D00h
		int	21h		; DOS -	2+ - OPEN DISK FILE WITH HANDLE
					; DS:DX	-> ASCIZ filename
					; AL = access mode
					; 0 - read
		jb	short loc_12D4E
		mov	bx, ax
		mov	ax, 5700h
		int	21h		; DOS -	2+ - GET FILE'S DATE/TIME
					; BX = file handle
		mov	ax, dx
		and	ax, 0FE00h
		shr	ax, 9
		add	ax, 80
		cmp	ax, 100
		jb	short loc_12CFA
		sub	ax, 100

loc_12CFA:				; CODE XREF: scr7C_CheckDSV+4Bj
		call	Int2Str_Dec
		mov	al, '/'
		stosb
		mov	ax, dx
		and	ax, 1E0h
		shr	ax, 5
		call	Int2Str_Dec
		mov	al, '/'
		stosb
		mov	ax, dx
		and	ax, 1Fh
		call	Int2Str_Dec
		mov	al, ' '
		stosb
		mov	ax, cx
		and	ax, 0F800h
		shr	ax, 11
		call	Int2Str_Dec
		mov	al, ':'
		stosb
		mov	ax, cx
		and	ax, 7E0h
		shr	ax, 5
		call	Int2Str_Dec
		mov	al, ':'
		stosb
		mov	ax, cx
		and	ax, 1Fh
		shl	ax, 1
		call	Int2Str_Dec
		xor	al, al
		stosb
		mov	ah, 3Eh
		int	21h		; DOS -	2+ - CLOSE A FILE WITH HANDLE
					; BX = file handle
		or	cs:scriptRunFlags, 2 ; indicate	success
		jmp	short loc_12D54
; ---------------------------------------------------------------------------

loc_12D4E:				; CODE XREF: scr7C_CheckDSV+34j
		and	cs:scriptRunFlags, not 2

loc_12D54:				; CODE XREF: scr7C_CheckDSV+A2j
		pop	ds
		assume ds:nothing
		retn
scr7C_CheckDSV	endp


; =============== S U B	R O U T	I N E =======================================


Int2Str_Dec	proc near		; CODE XREF: scr7C_CheckDSV:loc_12CFAp
					; scr7C_CheckDSV+5Ep ...
		push	dx
		xor	dx, dx
		mov	bx, 10
		div	bx
		add	al, '0'
		stosb
		mov	al, dl
		add	al, '0'
		stosb
		pop	dx
		retn
Int2Str_Dec	endp


; =============== S U B	R O U T	I N E =======================================


scr63		proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		mov	ah, 30h
		int	40h		; Int40
		xor	ah, ah
		call	SetVarToInt_AX
		retn
scr63		endp


; =============== S U B	R O U T	I N E =======================================


scr20_SwitchPlanes proc	near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		mov	ah, 0
		int	40h		; Int40	/ swi00_WaitVInt
		mov	ah, 0Ch
		int	40h		; Int40	/ swi0C_GetGDCPlaneDisp
		xor	al, 1
		mov	ah, 0Bh
		int	40h		; Int40	/ swi0B_SetGDCPlaneDisp
		mov	ah, 0Eh
		int	40h		; Int40	/ swi0E_GetGDCPlaneRW
		xor	al, 1
		mov	ah, 0Dh
		int	40h		; Int40	/ swi0D_SetGDCPlaneRW
		retn
scr20_SwitchPlanes endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr09_Call	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		lodsw
		mov	bx, cs:scriptCallStack
		add	bx, offset scriptCallStack ; BX	= current stack	pointer
		dec	bx
		dec	bx
		mov	dx, cs:curScrDataSeg
		mov	cs:[bx], dx	; save script segment
		dec	bx
		dec	bx
		mov	cs:[bx], si	; save script return offset
		sub	bx, offset scriptCallStack
		mov	cs:scriptCallStack, bx
		dec	si
		dec	si
		add	si, ax
		retn
scr09_Call	endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr3D_SetTextColor proc	near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		call	GetIntOrVar_AX
		call	GetIntOrVar_DX
		call	GetIntOrVar_BX
		mov	dh, bl
		mov	ah, 24h
		int	40h		; Int40	/ swi24_SetTextColor
		retn
scr3D_SetTextColor endp


; =============== S U B	R O U T	I N E =======================================


scr28		proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		push	si
		push	ds
		mov	ah, 0Eh
		int	40h		; Int40	/ swi0E_GetGDCPlaneRW
		push	ax
		mov	ah, 0Ch
		int	40h		; Int40	/ swi0C_GetGDCPlaneDisp
		xor	bx, bx
		mov	dx, 32h

loc_12DD4:				; CODE XREF: scr28+DFj
		mov	ah, 0Dh
		int	40h		; Int40	/ swi0D_SetGDCPlaneRW
		mov	si, bx
		mov	bp, 0A800h
		mov	ds, bp
		assume ds:nothing
		mov	di, offset word_18FC2
		mov	bp, cs
		mov	es, bp
		assume es:seg000
		mov	cx, 140h
		rep movsw
		xor	al, 1
		mov	ah, 0Dh
		int	40h		; Int40	/ swi0D_SetGDCPlaneRW
		mov	si, offset word_18FC2
		mov	bp, cs
		mov	ds, bp
		assume ds:seg000
		mov	di, bx
		mov	bp, 0A800h
		mov	es, bp
		assume es:nothing
		mov	cx, 140h
		rep movsw
		xor	al, 1
		mov	ah, 0Dh
		int	40h		; Int40	/ swi0D_SetGDCPlaneRW
		mov	si, bx
		mov	bp, 0B000h
		mov	ds, bp
		assume ds:nothing
		mov	di, offset word_18FC2
		mov	bp, cs
		mov	es, bp
		assume es:seg000
		mov	cx, 140h
		rep movsw
		xor	al, 1
		mov	ah, 0Dh
		int	40h		; Int40	/ swi0D_SetGDCPlaneRW
		mov	si, offset word_18FC2
		mov	bp, cs
		mov	ds, bp
		assume ds:seg000
		mov	di, bx
		mov	bp, 0B000h
		mov	es, bp
		assume es:nothing
		mov	cx, 140h
		rep movsw
		xor	al, 1
		mov	ah, 0Dh
		int	40h		; Int40	/ swi0D_SetGDCPlaneRW
		mov	si, bx
		mov	bp, 0B800h
		mov	ds, bp
		assume ds:nothing
		mov	di, offset word_18FC2
		mov	bp, cs
		mov	es, bp
		assume es:seg000
		mov	cx, 140h
		rep movsw
		xor	al, 1
		mov	ah, 0Dh
		int	40h		; Int40	/ swi0D_SetGDCPlaneRW
		mov	si, offset word_18FC2
		mov	bp, cs
		mov	ds, bp
		assume ds:seg000
		mov	di, bx
		mov	bp, 0B800h
		mov	es, bp
		assume es:nothing
		mov	cx, 140h
		rep movsw
		xor	al, 1
		mov	ah, 0Dh
		int	40h		; Int40	/ swi0D_SetGDCPlaneRW
		mov	si, bx
		mov	bp, 0E000h
		mov	ds, bp
		assume ds:nothing
		mov	di, offset word_18FC2
		mov	bp, cs
		mov	es, bp
		assume es:seg000
		mov	cx, 140h
		rep movsw
		xor	al, 1
		mov	ah, 0Dh
		int	40h		; Int40	/ swi0D_SetGDCPlaneRW
		mov	si, offset word_18FC2
		mov	bp, cs
		mov	ds, bp
		assume ds:seg000
		mov	di, bx
		mov	bp, 0E000h
		mov	es, bp
		assume es:nothing
		mov	cx, 140h
		rep movsw
		xor	al, 1
		add	bx, 280h
		dec	dx
		jz	short loc_12EA6
		jmp	loc_12DD4
; ---------------------------------------------------------------------------

loc_12EA6:				; CODE XREF: scr28+DDj
		pop	ax
		mov	ah, 0Dh
		int	40h		; Int40	/ swi0D_SetGDCPlaneRW
		pop	ds
		assume ds:nothing
		pop	si
		retn
scr28		endp


; =============== S U B	R O U T	I N E =======================================


scr4C_KeyPressTimeout proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		lodsw
		and	ah, 3Fh
		shl	ax, 1
		mov	bx, ax
		call	GetIntOrVar_CX

loc_12EB9:				; CODE XREF: scr4C_KeyPressTimeout+17j
		mov	ah, 0Ah
		int	40h		; Int40	/ swi0A_GetKeyState
		test	al, 30h
		jz	short loc_12EC9
		mov	ah, 0
		int	40h		; Int40	/ swi00_WaitVInt
		loop	loc_12EB9
		jmp	short loc_12EE0
; ---------------------------------------------------------------------------

loc_12EC9:				; CODE XREF: scr4C_KeyPressTimeout+11j
					; scr4C_KeyPressTimeout+27j
		mov	ah, 0Ah
		int	40h		; Int40	/ swi0A_GetKeyState
		test	al, 0B0h
		jnz	short loc_12ED9
		mov	ah, 0
		int	40h		; Int40	/ swi00_WaitVInt
		loop	loc_12EC9
		jmp	short loc_12EE0
; ---------------------------------------------------------------------------

loc_12ED9:				; CODE XREF: scr4C_KeyPressTimeout+21j
		shr	al, 4
		xor	ah, ah
		jmp	short loc_12EE2
; ---------------------------------------------------------------------------

loc_12EE0:				; CODE XREF: scr4C_KeyPressTimeout+19j
					; scr4C_KeyPressTimeout+29j
		xor	ax, ax

loc_12EE2:				; CODE XREF: scr4C_KeyPressTimeout+30j
		mov	word ptr cs:scriptRAM[bx], ax
		retn
scr4C_KeyPressTimeout endp


; =============== S U B	R O U T	I N E =======================================


scr7E_KeyHoldTimeout proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		lodsw
		and	ah, 3Fh
		shl	ax, 1
		mov	bx, ax
		call	GetIntOrVar_CX

loc_12EF3:				; CODE XREF: scr7E_KeyHoldTimeout+17j
		mov	ah, 0Ah
		int	40h		; Int40	/ swi0A_GetKeyState
		test	al, 0B0h
		jnz	short loc_12F03
		mov	ah, 0
		int	40h		; Int40	/ swi00_WaitVInt
		loop	loc_12EF3
		jmp	short loc_12F0A
; ---------------------------------------------------------------------------

loc_12F03:				; CODE XREF: scr7E_KeyHoldTimeout+11j
		shr	al, 4
		xor	ah, ah
		jmp	short loc_12F0C
; ---------------------------------------------------------------------------

loc_12F0A:				; CODE XREF: scr7E_KeyHoldTimeout+19j
		xor	ax, ax

loc_12F0C:				; CODE XREF: scr7E_KeyHoldTimeout+20j
		mov	word ptr cs:scriptRAM[bx], ax
		retn
scr7E_KeyHoldTimeout endp


; =============== S U B	R O U T	I N E =======================================


scr05_Jump	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		add	si, [si]	; relative jump
		retn
scr05_Jump	endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr7B_SaveRam2ScrRam proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		mov	si, offset saveGameRAM
		push	cs
		pop	ds
		assume ds:seg000
		mov	di, offset scriptRAM
		mov	cx, 400h	; copy 800h bytes from saveGameRAM to scriptRAM
		rep movsw
		; now reload all scripts
		mov	dx, offset script1Name
		xor	bx, bx
		mov	es, scriptDataSeg
		assume es:nothing
		mov	cx, scriptDataPtr
		mov	ah, 5
		int	40h		; run Int40 / swi05_ReadFileDLB
		cmp	script2Name+1, 0
		jz	short loc_12F4C
		mov	dx, offset script2Name
		xor	bx, bx
		mov	es, script2DataSeg
		mov	cx, script2DataPtr
		mov	ah, 5
		int	40h		; run Int40 / swi05_ReadFileDLB

loc_12F4C:				; CODE XREF: scr7B_SaveRam2ScrRam+23j
		cmp	script3Name+1, 0
		jz	short loc_12F64
		mov	dx, offset script3Name
		xor	bx, bx
		mov	es, script3DataSeg
		mov	cx, script3DataPtr
		mov	ah, 5
		int	40h		; run Int40 / swi05_ReadFileDLB

loc_12F64:				; CODE XREF: scr7B_SaveRam2ScrRam+3Bj
		mov	si, cs:curScrDataOfs
		mov	ax, cs:curScrDataSeg
		mov	dx, 4
		mul	dx
		mov	bx, ax
		mov	ds, cs:scriptDataSeg[bx]
		assume ds:nothing
		retn
scr7B_SaveRam2ScrRam endp


; =============== S U B	R O U T	I N E =======================================


scr07_JumpEQ	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		test	cs:scriptRunFlags, 2
		jnz	short loc_12F86
		add	si, [si]
		jmp	short loc_12F88
; ---------------------------------------------------------------------------

loc_12F86:				; CODE XREF: scr07_JumpEQ+6j
		inc	si
		inc	si

loc_12F88:				; CODE XREF: scr07_JumpEQ+Aj
		or	cs:scriptRunFlags, 2
		retn
scr07_JumpEQ	endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr24		proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		push	ds
		call	GetIntOrVar_AX
		mov	dx, 0Ah
		mul	dx
		add	ax, offset byte_15FF6
		mov	bp, ax
		call	GetIntOrVar_DX
		or	dx, dx
		jns	short loc_12FA9
		mov	dx, cs:[bp+2]

loc_12FA9:				; CODE XREF: scr24+13j
		call	GetIntOrVar_AX
		or	ax, ax
		jns	short loc_12FB4
		mov	ax, cs:[bp+4]

loc_12FB4:				; CODE XREF: scr24+1Ej
		shl	ax, 4
		add	dx, ax
		shl	ax, 2
		add	ax, dx
		mov	di, ax
		cmp	word ptr cs:[bp+0], 0
		jz	short loc_12FE7
		push	si
		xor	si, si
		mov	ds, word ptr cs:[bp+0]
		mov	dx, cs:[bp+6]
		mov	bx, cs:[bp+8]
		cmp	cs:imgDrawMode,	0
		jnz	short loc_12FE2
		mov	ah, 12h
		jmp	short loc_12FE4
; ---------------------------------------------------------------------------

loc_12FE2:				; CODE XREF: scr24+4Cj
		mov	ah, 14h

loc_12FE4:				; CODE XREF: scr24+50j
		int	40h		; Hard disk - Relocated	Floppy Handler (original INT 13h)
		pop	si

loc_12FE7:				; CODE XREF: scr24+35j
		pop	ds
		retn
scr24		endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr40_PrintText	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		mov	ah, 2Ah
		int	40h		; Int40	/ swi2A_DrawText_VRAM
		retn
scr40_PrintText	endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr31_ImgDraw	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		call	GetIntOrVar_AX
		mov	dx, 0Ah
		mul	dx
		add	ax, offset imgSlots
		mov	bp, ax
		cmp	word ptr cs:[bp+0], 0
		jz	short loc_1302B
		push	ds
		xor	dx, dx
		mov	ds, word ptr cs:[bp+0]
		mov	ah, 15h
		int	40h		; Int40	/ swi15_SetImageData
		pop	ds
		call	GetIntOrVar_DX
		call	GetIntOrVar_BX
		call	GetIntOrVar_AX
		cmp	cs:imgDrawMode,	0
		jnz	short loc_13025
		mov	ah, 17h
		jmp	short loc_13027
; ---------------------------------------------------------------------------

loc_13025:				; CODE XREF: scr31_ImgDraw+2Fj
		mov	ah, 18h

loc_13027:				; CODE XREF: scr31_ImgDraw+33j
		int	40h		; Int40	/ swi17_DrawImgOpaque or swi18_DrawImgTransp
		jmp	short locret_1302E
; ---------------------------------------------------------------------------

loc_1302B:				; CODE XREF: scr31_ImgDraw+12j
		add	si, 6

locret_1302E:				; CODE XREF: scr31_ImgDraw+39j
		retn
scr31_ImgDraw	endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr26_free_thing proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		call	GetIntOrVar_AX
		mov	dx, 0Ah
		mul	dx
		add	ax, offset byte_15FF6
		mov	bp, ax
		cmp	word ptr cs:[bp+0], 0
		jz	short locret_13052
		mov	es, word ptr cs:[bp+0]
		mov	ah, 9
		int	40h		; Int40	/ swi09_free
		mov	word ptr cs:[bp+0], 0

locret_13052:				; CODE XREF: scr26_free_thing+12j
		retn
scr26_free_thing endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr65		proc near		; CODE XREF: RunCommand+11p scr65+6j
					; DATA XREF: ...
		mov	ah, 0Ah
		int	40h		; Int40	/ swi0A
		test	al, 30h
		jnz	short scr65
		retn
scr65		endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr68_PopStack	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		add	cs:scriptCallStack, 4
		retn
scr68_PopStack	endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr37_SetActiveTBox proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		push	si
		push	ds
		call	GetCurTBoxPtr
		mov	ah, 21h
		int	40h		; Int40	/ swi21_GetTextPosReg
		mov	cs:[bp+8], dx
		mov	cs:[bp+0Ah], bx
		mov	ah, 25h
		int	40h		; Int40	/ swi25_GetTextColor
		mov	cs:[bp+0Ch], al
		mov	cs:[bp+0Eh], dl
		mov	cs:[bp+10h], dh
		mov	ah, 27h
		int	40h		; Int40	/ swi27_GetTextBold
		mov	cs:[bp+12h], al
		mov	ah, 29h
		int	40h		; Int40	/ swi29
		mov	cs:[bp+14h], dx
		pop	ds
		pop	si
		call	GetIntOrVar_AX
		push	si
		push	ds
		mov	cs:curTBoxID, al
		call	GetCurTBoxPtr
		mov	si, offset word_18FC2
		push	cs
		pop	ds
		assume ds:seg000
		mov	ax, cs:[bp+0]
		add	ax, 2
		mov	[si], ax
		mov	ax, cs:[bp+2]
		add	ax, 10h
		mov	[si+2],	ax
		mov	ax, cs:[bp+4]
		sub	ax, 4
		mov	[si+4],	ax
		mov	ax, cs:[bp+6]
		sub	ax, 20h
		mov	[si+6],	ax
		mov	ah, 1Eh
		int	40h		; Int40	/ swi1E_SetTextPosPtr
		mov	dx, cs:[bp+8]
		mov	bx, cs:[bp+0Ah]
		mov	ah, 20h
		int	40h		; Int40	/ swi20_SetTextPosReg
		mov	al, cs:[bp+0Ch]
		mov	dl, cs:[bp+0Eh]
		mov	dh, cs:[bp+10h]
		mov	ah, 24h
		int	40h		; Int40	/ swi24_SetTextColor
		mov	al, cs:[bp+12h]
		mov	ah, 26h
		int	40h		; Int40	/ swi26_SetTextBold
		mov	dx, cs:[bp+14h]
		mov	ah, 28h
		int	40h		; Int40	/ swi28
		pop	ds
		assume ds:nothing
		pop	si
		retn
scr37_SetActiveTBox endp


; =============== S U B	R O U T	I N E =======================================


scr7A_ScrRam2SaveRam proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		push	si
		push	ds
		mov	cs:curScrDataOfs, si ; save current script execution offset
		mov	si, offset scriptRAM
		push	cs
		pop	ds
		assume ds:seg000
		mov	di, offset saveGameRAM
		mov	cx, 400h
		rep movsw		; copy 800h bytes from scriptRAM to saveGameRAM
		pop	ds
		assume ds:nothing
		pop	si
		retn
scr7A_ScrRam2SaveRam endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr4B_KeyState2	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		mov	ah, 34h
		int	40h		; Int40	/ swi34
		mov	ah, 0Ah
		int	40h		; Int40	/ swi0A_GetKeyState
		call	SetVarToInt_AX
		retn
scr4B_KeyState2	endp


; =============== S U B	R O U T	I N E =======================================


scr2E_ImgDrawFree_Slot0	proc near	; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		mov	bp, offset imgSlots
		cmp	word ptr cs:[bp+0], 0
		jz	short loc_13167
		push	ds
		xor	dx, dx
		mov	ds, word ptr cs:[bp+0]
		mov	ah, 15h
		int	40h		; Int40	/ swi15_SetImageData
		pop	ds
		call	GetIntOrVar_DX
		call	GetIntOrVar_BX
		call	GetIntOrVar_AX
		cmp	cs:imgDrawMode,	0
		jnz	short loc_13153
		mov	ah, 17h
		jmp	short loc_13155
; ---------------------------------------------------------------------------

loc_13153:				; CODE XREF: scr2E_ImgDrawFree_Slot0+25j
		mov	ah, 18h

loc_13155:				; CODE XREF: scr2E_ImgDrawFree_Slot0+29j
		int	40h		; Int40	/ swi17_DrawImgOpaque or swi18_DrawImgTransp
		mov	es, word ptr cs:[bp+0]
		mov	ah, 9
		int	40h		; Int40	/ swi09_free
		mov	word ptr cs:[bp+0], 0
		jmp	short locret_1316A
; ---------------------------------------------------------------------------

loc_13167:				; CODE XREF: scr2E_ImgDrawFree_Slot0+8j
		add	si, 6

locret_1316A:				; CODE XREF: scr2E_ImgDrawFree_Slot0+3Dj
		retn
scr2E_ImgDrawFree_Slot0	endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr2F_ImgFree_Slot0 proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		mov	bp, offset imgSlots
		cmp	word ptr cs:[bp+0], 0
		jz	short locret_13184
		mov	es, word ptr cs:[bp+0]
		mov	ah, 9
		int	40h		; Int40	/ swi09_free
		mov	word ptr cs:[bp+0], 0

locret_13184:				; CODE XREF: scr2F_ImgFree_Slot0+8j
		retn
scr2F_ImgFree_Slot0 endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr1F_CompareVars proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		call	GetIntOrVar_DX	; variable A
		lodsb
		call	GetIntOrVar_BX	; variable B
		or	al, al
		jnz	short loc_13197
		cmp	dx, bx		; compare method 0: equal
		jnz	short loc_131C9
		jmp	short locret_131CF
; ---------------------------------------------------------------------------

loc_13197:				; CODE XREF: scr1F_CompareVars+9j
		dec	al
		jnz	short loc_131A1
		cmp	dx, bx		; compare method 1: not	equal
		jz	short loc_131C9
		jmp	short locret_131CF
; ---------------------------------------------------------------------------

loc_131A1:				; CODE XREF: scr1F_CompareVars+13j
		dec	al
		jnz	short loc_131AB
		cmp	dx, bx		; compare method 2: less than
		jge	short loc_131C9
		jmp	short locret_131CF
; ---------------------------------------------------------------------------

loc_131AB:				; CODE XREF: scr1F_CompareVars+1Dj
		dec	al
		jnz	short loc_131B5
		cmp	dx, bx		; compare method 3: less or equal
		jg	short loc_131C9
		jmp	short locret_131CF
; ---------------------------------------------------------------------------

loc_131B5:				; CODE XREF: scr1F_CompareVars+27j
		dec	al
		jnz	short loc_131BF
		cmp	dx, bx		; compare method 4: greater or equal
		jl	short loc_131C9
		jmp	short locret_131CF
; ---------------------------------------------------------------------------

loc_131BF:				; CODE XREF: scr1F_CompareVars+31j
		dec	al
		jnz	short locret_131CF
		cmp	dx, bx		; compare method 5: greater
		jle	short loc_131C9
		jmp	short locret_131CF ; comparision true -> keep "condition result" flag (do not explicitly set!)
; ---------------------------------------------------------------------------

loc_131C9:				; CODE XREF: scr1F_CompareVars+Dj
					; scr1F_CompareVars+17j ...
		and	cs:scriptRunFlags, not 2 ; comparision false ->	reset "condition result" flag

locret_131CF:				; CODE XREF: scr1F_CompareVars+Fj
					; scr1F_CompareVars+19j ...
		retn
scr1F_CompareVars endp


; =============== S U B	R O U T	I N E =======================================


scr67_TestVarMask proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		lodsw
		and	ah, 3Fh
		shl	ax, 1
		mov	bx, ax
		call	GetIntOrVar_AX
		test	word ptr cs:scriptRAM[bx], ax
		jnz	short locret_131E8
		and	cs:scriptRunFlags, not 2

locret_131E8:				; CODE XREF: scr67_TestVarMask+10j
		retn
scr67_TestVarMask endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr42		proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		call	GetCurTBoxPtr
		call	sub_12576
		retn
scr42		endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr52_GetFrameCntr proc	near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		mov	ah, 3
		int	40h		; Int40	/ swi03_GetFrmCntr
		call	SetVarToInt_DX
		retn
scr52_GetFrameCntr endp


; =============== S U B	R O U T	I N E =======================================


scr0F_SetVarI	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		lodsw
		and	ah, 3Fh
		shl	ax, 1
		mov	bx, ax
		lodsw
		mov	word ptr cs:scriptRAM[bx], ax
		retn
scr0F_SetVarI	endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr14_SubVar	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		lodsw
		and	ah, 3Fh
		shl	ax, 1
		mov	bx, ax
		call	GetIntOrVar_AX
		sub	word ptr cs:scriptRAM[bx], ax
		retn
scr14_SubVar	endp

; ---------------------------------------------------------------------------
		align 2

; =============== S U B	R O U T	I N E =======================================


scr3F_SetTextDelay proc	near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		call	GetIntOrVar_DX
		mov	ah, 28h
		int	40h		; Int40	/ swi28_SetTextDelay
		retn
scr3F_SetTextDelay endp


; =============== S U B	R O U T	I N E =======================================


scr38_SetTBoxCoords proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		call	GetCurTBoxPtr
		call	GetIntOrVar_AX
		mov	cs:[bp+0], ax	; set X	start (steps of	8 pixels)
		call	GetIntOrVar_AX
		mov	cs:[bp+2], ax	; set Y	start (steps of	1 pixels)
		call	GetIntOrVar_AX
		mov	cs:[bp+4], ax	; set X	size (steps of 16 pixels)
		call	GetIntOrVar_AX
		mov	cs:[bp+6], ax	; set Y	size (steps of 16 pixels)
		retn
scr38_SetTBoxCoords endp


; =============== S U B	R O U T	I N E =======================================


scr75_CopyToVar	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		lodsw
		and	ah, 3Fh
		shl	ax, 1
		add	ax, offset scriptRAM
		mov	di, ax

loc_1324F:				; CODE XREF: scr75_CopyToVar+Fj
		lodsb
		stosb
		or	al, al
		jnz	short loc_1324F
		retn
scr75_CopyToVar	endp


; =============== S U B	R O U T	I N E =======================================


scr18_OrVar	proc near		; CODE XREF: RunCommand+11p
					; DATA XREF: seg000:scrJumpTableo
		lodsw
		and	ah, 3Fh
		shl	ax, 1
		mov	bx, ax
		call	GetIntOrVar_AX
		or	word ptr cs:scriptRAM[bx], ax
		retn
scr18_OrVar	endp

; ---------------------------------------------------------------------------
		align 2
scrJumpTable	dw offset scr00_Quit	; 0 ; DATA XREF: RunCommand+11r
		dw offset scr01_LoadScript; 1
		dw offset scr02_LoadScriptByIdx; 2
		dw offset scr03_dummy	; 3
		dw offset scr04_CallScript; 4
		dw offset scr05_Jump	; 5
		dw offset scr06_JumpNE	; 6
		dw offset scr07_JumpEQ	; 7
		dw offset scr08_JumpTbl	; 8
		dw offset scr09_Call	; 9
		dw offset scr0A_CallNE	; 0Ah
		dw offset scr0B_CallEQ	; 0Bh
		dw offset scr0C_CallTbl	; 0Ch
		dw offset scr0D_Return	; 0Dh
		dw offset scr0E_SetVar	; 0Eh
		dw offset scr0F_SetVarI	; 0Fh
		dw offset scr10_SetManyVars; 10h
		dw offset scr11_IncVar	; 11h
		dw offset scr12_DecVar	; 12h
		dw offset scr13_AddVar	; 13h
		dw offset scr14_SubVar	; 14h
		dw offset scr15_MulVar	; 15h
		dw offset scr16_DivVar	; 16h
		dw offset scr17_ModVar	; 17h
		dw offset scr18_OrVar	; 18h
		dw offset scr19_AndVar	; 19h
		dw offset scr1A_XorVar	; 1Ah
		dw offset scr1B_ShlVar	; 1Bh
		dw offset scr1C_ShrVar	; 1Ch
		dw offset scr1D_BitClearVar; 1Dh
		dw offset scr1E_BitSetVar; 1Eh
		dw offset scr1F_CompareVars; 1Fh
		dw offset scr20_SwitchPlanes; 20h
		dw offset scr21_SetPlaneRW; 21h
		dw offset scr22_ImgDrawMode; 22h
		dw offset scr23		; 23h
		dw offset scr24		; 24h
		dw offset nullsub_1	; 25h
		dw offset scr26_free_thing; 26h
		dw offset nullsub_1	; 27h
		dw offset scr28		; 28h
		dw offset scr29_ClearVRAM; 29h
		dw offset scr2A		; 2Ah
		dw offset nullsub_1	; 2Bh
		dw offset nullsub_1	; 2Ch
		dw offset src2D_ImgLoad_Slot0; 2Dh
		dw offset scr2E_ImgDrawFree_Slot0; 2Eh
		dw offset scr2F_ImgFree_Slot0; 2Fh
		dw offset scr30_ImgLoad	; 30h
		dw offset scr31_ImgDraw	; 31h
		dw offset scr32_ImgFree	; 32h
		dw offset scr33_PalFade	; 33h
		dw offset scr34_LoadTBoxStyle; 34h
		dw offset scr35_SetTBoxStyle; 35h
		dw offset scr36_TBoxBorder; 36h
		dw offset scr37_SetActiveTBox; 37h
		dw offset scr38_SetTBoxCoords; 38h
		dw offset scr39_OpenTextBox; 39h
		dw offset scr3A_CloseTextBox; 3Ah
		dw offset scr3B_ResetTextPos; 3Bh
		dw offset scr3C_SetTextPos; 3Ch
		dw offset scr3D_SetTextColor; 3Dh
		dw offset scr3E_SetTextBold; 3Eh
		dw offset scr3F_SetTextDelay; 3Fh
		dw offset scr40_PrintText; 40h
		dw offset scr41		; 41h
		dw offset scr42		; 42h
		dw offset nullsub_1	; 43h
		dw offset scr44		; 44h
		dw offset scr45		; 45h
		dw offset scr46		; 46h
		dw offset scr47		; 47h
		dw offset scr48		; 48h
		dw offset scr49		; 49h
		dw offset scr4A		; 4Ah
		dw offset scr4B_KeyState2; 4Bh
		dw offset scr4C_KeyPressTimeout; 4Ch
		dw offset scr4D		; 4Dh
		dw offset scr4E_GetSoundMode; 4Eh
		dw offset scr4F_Wait1Frame; 4Fh
		dw offset scr50_WaitFrames; 50h
		dw offset scr51_SetFrmCntr; 51h
		dw offset scr52_GetFrameCntr; 52h
		dw offset scr53_LoadSoundDriver; 53h
		dw offset scr54_LoadBGM	; 54h
		dw offset scr55_PlayBGM	; 55h
		dw offset scr56_StopBGM	; 56h
		dw offset scr57_FadeBGM	; 57h
		dw offset scr58_LoadSFXFile; 58h
		dw offset scr59_PlaySFX	; 59h
		dw offset scr5A_StopSFX	; 5Ah
		dw offset nullsub_1	; 5Bh
		dw offset nullsub_1	; 5Ch
		dw offset nullsub_1	; 5Dh
		dw offset nullsub_1	; 5Eh
		dw offset nullsub_1	; 5Fh
		dw offset scr_skip2	; 60h
		dw offset nullsub_1	; 61h
		dw offset nullsub_1	; 62h
		dw offset scr63		; 63h
		dw offset scr64_KeyState; 64h
		dw offset scr65		; 65h
		dw offset scr66_TestVarBit; 66h
		dw offset scr67_TestVarMask; 67h
		dw offset scr68_PopStack; 68h
		dw offset scr69		; 69h
		dw offset scr6A		; 6Ah
		dw offset scr6B		; 6Bh
		dw offset scr6C		; 6Ch
		dw offset scr6D		; 6Dh
		dw offset scr6E		; 6Eh
		dw offset scr6F_PortWrite_Byte;	6Fh
		dw offset scr70_PortWrite_Int; 70h
		dw offset scr71_PortRead_Byte; 71h
		dw offset scr72_PortRead_Int; 72h
		dw offset scr73_ImgBlit	; 73h
		dw offset scr74		; 74h
		dw offset scr75_CopyToVar; 75h
		dw offset scr76_PrintVar; 76h
		dw offset scr77_SaveDSV	; 77h
		dw offset scr78_LoadDSV	; 78h
		dw offset scr79_LoadANKFont; 79h
		dw offset scr7A_ScrRam2SaveRam;	7Ah
		dw offset scr7B_SaveRam2ScrRam;	7Bh
		dw offset scr7C_CheckDSV; 7Ch
		dw offset scr7D		; 7Dh
		dw offset scr7E_KeyHoldTimeout;	7Eh
		dw offset scr7F_SaveDSS	; 7Fh
		dw offset scr80_LoadDSS	; 80h
scriptRunFlags	db 0Fh			; DATA XREF: RunCommand+16r
					; RunCommand+1Ew ...
aPc98DShellV0_9	db 'PC-98 D-SHELL v0.92 Copyright 1995,96 by Yuki Narita/four•nine',0Dh,0Ah
					; DATA XREF: starto
		db '$'
aDShellGbgvgkvk	db 'D-SHELL:ÉÅÉÇÉäÇ™ïsë´ÇµÇƒÇ¢Ç‹Ç∑',0Dh,0Ah,'$'
					; DATA XREF: start:loc_1008Co
aDShellGggibVkf	db 'D-SHELL:ÉGÉâÅ[Ç™î≠ê∂ÇµÇ‹ÇµÇΩ',0Dh,0Ah,'$' ; DATA XREF: start:loc_1009Fo
startDSRData	db 1,0,'RUN.DSR',0      ; DATA XREF: start+63o
					; DSR file containing a	single command:
					; "load	RUN.DSR"
aAnight00_dsv	db 'ANIGHT00.DSV',0     ; DATA XREF: scr78_LoadDSV+1Fo
					; scr77_SaveDSV+1Fo ...
aAnight_dss	db 'ANIGHT.DSS',0       ; DATA XREF: scr80_LoadDSS+1o
					; scr7F_SaveDSS+1o
i40JumpTable	dw offset swi00_WaitVInt; 0 ; DATA XREF: seg000:0629r
		dw offset swi01_WaitFrames; 1
		dw offset swi02_SetFrmCntr; 2
		dw offset swi03_GetFrmCntr; 3
		dw offset sub_10560	; 4
		dw offset swi05_ReadFileDLB; 5
		dw offset swi06_WriteFileDirect; 6
		dw offset swi07_FindFileInDLB; 7
		dw offset swi08_malloc	; 8
		dw offset swi09_free	; 9
		dw offset sub_118FF	; 0Ah
		dw offset swi0B_SetGDCPlaneDisp; 0Bh
		dw offset swi0C_GetGDCPlaneDisp; 0Ch
		dw offset swi0D_SetGDCPlaneRW; 0Dh
		dw offset swi0E_GetGDCPlaneRW; 0Eh
		dw offset swi0F_ClearVRAM; 0Fh
		dw offset sub_10825	; 10h
		dw offset sub_10874	; 11h
		dw offset sub_108C6	; 12h
		dw offset sub_10918	; 13h
		dw offset sub_109A7	; 14h
		dw offset swi15_SetImageData; 15h
		dw offset swi16_GetImageData; 16h
		dw offset swi17_DrawImgOpaque; 17h
		dw offset swi18_DrawImgTransp; 18h
		dw offset swi19_SetPalFade; 19h
		dw offset swi1A_SetPalette; 1Ah
		dw offset swi1B_GetPalette; 1Bh
		dw offset swi1C_SetPalColor; 1Ch
		dw offset swi1D_GetPalColor; 1Dh
		dw offset swi1E_SetTextPosPtr; 1Eh
		dw offset swi1F_GetTextPosPtr; 1Fh
		dw offset swi20_SetTextPosReg; 20h
		dw offset swi21_GetTextPosReg; 21h
		dw offset swi22_SetTextSpacing;	22h
		dw offset swi23_GetTextSpacing;	23h
		dw offset swi24_SetTextColor; 24h
		dw offset swi25_GetTextColor; 25h
		dw offset swi26_SetTextBold; 26h
		dw offset swi27_GetTextBold; 27h
		dw offset swi28_SetTextDelay; 28h
		dw offset swi29_GetTextDelay; 29h
		dw offset swi2A_DrawText_VRAM; 2Ah
		dw offset swi2B_ClearTRAM; 2Bh
		dw offset swi2C_DrawText_TRAM; 2Ch
		dw offset sub_10EDF	; 2Dh
		dw offset sub_10EF1	; 2Eh
		dw offset sub_10F03	; 2Fh
		dw offset sub_10F08	; 30h
		dw offset sub_10F0D	; 31h
		dw offset sub_10F18	; 32h
		dw offset sub_10F31	; 33h
		dw offset sub_11904	; 34h
		dw offset swi35_ReadFileDirect;	35h
		dw 88E2h
word_1347C	dw 9371h		; DATA XREF: sub_10560+4r sub_10560+Dw
word_1347E	dw 5713h		; DATA XREF: sub_10560+7r
					; sub_10560+14w
tBoxBasePosX	dw 0			; DATA XREF: swi1E_SetTextPosPtr+4o
					; swi1F_GetTextPosPtr+3o ...
tBoxBasePosY	dw 0			; DATA XREF: swi2A_DrawText_VRAM+80r
					; swi2A_DrawText_VRAM+13Er
tBoxSizeX	dw 79			; DATA XREF: swi2A_DrawText_VRAM+44r
					; swi2A_DrawText_VRAM+108r
tBoxSizeY	dw 399			; DATA XREF: swi2A_DrawText_VRAM+5Ar
					; swi2A_DrawText_VRAM+11Er
textPosX	dw 0			; DATA XREF: swi20_SetTextPosReg+4w
					; swi21_GetTextPosRegr	...
textPosY	dw 0			; DATA XREF: swi20_SetTextPosReg+Dw
					; swi21_GetTextPosReg+5r ...
tBoxSpcX	dw 0			; DATA XREF: swi22_SetTextSpacing+4w
					; swi23_GetTextSpacingr
					; character spacing (unused)
tBoxSpcY	dw 4			; DATA XREF: swi22_SetTextSpacing+Dw
					; swi23_GetTextSpacing+5r ...
					; line spacing (pixels of space	between	each text line)
tColorMain	db 0Fh			; DATA XREF: swi24_SetTextColor+4w
					; swi25_GetTextColorr ...
tColorShadow1	db 10h			; DATA XREF: swi24_SetTextColor+Cw
					; swi25_GetTextColor+4r ...
tColorShadow2	db 10h			; DATA XREF: swi24_SetTextColor+15w
					; swi25_GetTextColor+9r ...
tBoldMode	db 1			; DATA XREF: swi26_SetTextBold+4w
					; swi27_GetTextBoldr ...
textDelay	dw 0			; DATA XREF: swi28_SetTextDelay+4w
					; swi29_GetTextDelayr ...
					; number of frames to wait between drawing text	characters
palFadeStep	db 0			; DATA XREF: UpdateGDCPal+1r
					; UpdateGDCPal:loc_11474w ...
palFadeMode	db 0			; DATA XREF: swi19_SetPalFadew
					; UpdateGDCPal+Er ...
palFadeTimeCur	dw 0FFFFh		; DATA XREF: swi19_SetPalFade+4w
					; UpdateGDCPal+5r ...
palFadeTimeInit	dw 0FFFFh		; DATA XREF: swi19_SetPalFade+9w
					; UpdateGDCPal:loc_1146Ar ...
curPalette	dw 0, 30h, 600h, 630h, 0C000h, 0C030h, 0C600h, 739Ch, 0C630h
					; DATA XREF: swi1A_SetPalette+3o
					; swi1B_GetPalette+3o ...
		dw 3Ch,	780h, 7BCh, 0F000h, 0F03Ch, 0F780h, 0F7BCh
palFadeLUT	db   0,	 0,  0,	 0,  0,	 0,  0,	 0,  0,	 0,  0,	 0,  0,	 0,  0,	 0
					; DATA XREF: UpdateGDCPal+60o
		db   0,	 0,  0,	 0,  0,	 0,  0,	 0,  0,	 0,  0,	 0,  1,	 1,  1,	 1
		db   0,	 0,  0,	 0,  0,	 0,  0,	 0,  1,	 1,  1,	 1,  1,	 2,  2,	 2
		db   0,	 0,  0,	 0,  0,	 0,  1,	 1,  1,	 2,  2,	 2,  2,	 2,  3,	 3
		db   0,	 0,  0,	 0,  1,	 1,  1,	 2,  2,	 2,  2,	 3,  3,	 3,  4,	 4
		db   0,	 0,  0,	 0,  1,	 1,  2,	 2,  2,	 3,  3,	 4,  4,	 4,  5,	 5
		db   0,	 0,  0,	 1,  1,	 2,  2,	 2,  3,	 3,  4,	 4,  5,	 5,  6,	 6
		db   0,	 0,  0,	 1,  2,	 2,  2,	 3,  4,	 4,  4,	 5,  6,	 6,  6,	 7
		db   0,	 0,  1,	 1,  2,	 2,  3,	 4,  4,	 5,  5,	 6,  6,	 7,  7,	 8
		db   0,	 0,  1,	 2,  2,	 3,  3,	 4,  5,	 5,  6,	 6,  7,	 8,  8,	 9
		db   0,	 0,  1,	 2,  2,	 3,  4,	 4,  5,	 6,  7,	 7,  8,	 9,  9,0Ah
		db   0,	 0,  1,	 2,  3,	 4,  4,	 5,  6,	 6,  7,	 8,  9,0Ah,0Ah,0Bh
		db   0,	 1,  1,	 2,  3,	 4,  5,	 6,  6,	 7,  8,	 9,0Ah,0Ah,0Bh,0Ch
		db   0,	 1,  2,	 2,  3,	 4,  5,	 6,  7,	 8,  9,0Ah,0Ah,0Bh,0Ch,0Dh
		db   0,	 1,  2,	 3,  4,	 5,  6,	 6,  7,	 8,  9,0Ah,0Bh,0Ch,0Dh,0Eh
		db   0,	 1,  2,	 3,  4,	 5,  6,	 7,  8,	 9,0Ah,0Bh,0Ch,0Dh,0Eh,0Fh
		db   1,	 2,  3,	 4,  5,	 6,  7,	 8,  9,	 9,0Ah,0Bh,0Ch,0Dh,0Eh,0Fh
		db   2,	 3,  4,	 5,  5,	 6,  7,	 8,  9,0Ah,0Bh,0Ch,0Dh,0Dh,0Eh,0Fh
		db   3,	 4,  5,	 5,  6,	 7,  8,	 9,  9,0Ah,0Bh,0Ch,0Dh,0Eh,0Eh,0Fh
		db   4,	 5,  5,	 6,  7,	 8,  9,	 9,0Ah,0Bh,0Bh,0Ch,0Dh,0Eh,0Fh,0Fh
		db   5,	 6,  6,	 7,  8,	 8,  9,0Ah,0Bh,0Bh,0Ch,0Dh,0Dh,0Eh,0Fh,0Fh
		db   6,	 7,  7,	 8,  9,	 9,0Ah,0Ah,0Bh,0Ch,0Ch,0Dh,0Dh,0Eh,0Fh,0Fh
		db   7,	 8,  8,	 9,  9,0Ah,0Ah,0Bh,0Bh,0Ch,0Dh,0Dh,0Eh,0Eh,0Fh,0Fh
		db   8,	 9,  9,	 9,0Ah,0Bh,0Bh,0Bh,0Ch,0Dh,0Dh,0Dh,0Eh,0Fh,0Fh,0Fh
		db   9,	 9,0Ah,0Ah,0Bh,0Bh,0Ch,0Ch,0Dh,0Dh,0Dh,0Eh,0Eh,0Fh,0Fh,0Fh
		db 0Ah,0Ah,0Bh,0Bh,0Bh,0Ch,0Ch,0Dh,0Dh,0Dh,0Eh,0Eh,0Fh,0Fh,0Fh,0Fh
		db 0Bh,0Bh,0Ch,0Ch,0Ch,0Dh,0Dh,0Dh,0Dh,0Eh,0Eh,0Eh,0Fh,0Fh,0Fh,0Fh
		db 0Ch,0Ch,0Dh,0Dh,0Dh,0Dh,0Dh,0Eh,0Eh,0Eh,0Fh,0Fh,0Fh,0Fh,0Fh,0Fh
		db 0Dh,0Dh,0Dh,0Eh,0Eh,0Eh,0Eh,0Eh,0Fh,0Fh,0Fh,0Fh,0Fh,0Fh,0Fh,0Fh
		db 0Eh,0Eh,0Eh,0Eh,0Fh,0Fh,0Fh,0Fh,0Fh,0Fh,0Fh,0Fh,0Fh,0Fh,0Fh,0Fh
		db 0Fh,0Fh,0Fh,0Fh,0Fh,0Fh,0Fh,0Fh,0Fh,0Fh,0Fh,0Fh,0Fh,0Fh,0Fh,0Fh
word_136AC	dw 0			; DATA XREF: sub_10F31+4o sub_117AD+7r ...
word_136AE	dw 0			; DATA XREF: sub_117AD+21r
					; sub_117AD+27r
word_136B0	dw 275h			; DATA XREF: sub_117AD:loc_117BFr
					; sub_117AD+18r
word_136B2	dw 17Fh			; DATA XREF: sub_117AD:loc_117D9r
					; sub_117AD+32r
word_136B4	dw 13Fh			; DATA XREF: seg000:054Bw seg000:054Fw ...
word_136B6	dw 0C7h			; DATA XREF: seg000:0577w sub_10F0D+5r ...
byte_136B8	db 0			; DATA XREF: seg000:0589w sub_10F08r ...
byte_136B9	db 0			; DATA XREF: sub_10EDFr sub_10EDF+Bw ...
byte_136BA	db 0			; DATA XREF: seg000:0504w
					; sub_117E8:loc_1180Cr	...
byte_136BB	db 0			; DATA XREF: sub_11509+8Er
					; sub_117E8+30w ...
word_136BC	dw 13Fh			; DATA XREF: sub_11509+23r
					; sub_117E8+Dr	...
word_136BE	dw 0C7h			; DATA XREF: sub_11509+15r
					; sub_117E8+1Ar ...
aCCCCCCCCCCCCCC	db 'ÏñÏóÏóÏóÏóÏóÏóÏóÏóÏóÏóÏóÏóÏóÏóÏóÏóÏóÏóÏóÏóÏóÏóÏò',0
					; DATA XREF: seg000:05CBo
					; LoadDLBFile+85o
aSU		db 'Ïô                                          ÏûÏö',0
aIA		db 'ÏõÏúÏúÏúÏúÏúÏúÏúÏúÏúÏúÏúÏúÏúÏúÏúÏúÏúÏúÏúÏúÏúÏúÏù',0
aGhgigcguvp	db 'ÉhÉâÉCÉuÇP',0
aVGfgbgxgnvVUVV	db 'Ç…ÉfÉBÉXÉNÇ`Çì¸ÇÍÇƒâ∫Ç≥Ç¢',0 ; DATA XREF: LoadDLBFile+B0o
aVPsvlnuvGggibV	db 'Ç≈èëÇ´çûÇ›ÉGÉâÅ[Ç™î≠ê∂ÇµÇ‹ÇµÇΩ',0 ; DATA XREF: seg000:05FBo
aVUVNuvGggibVkf	db 'Ç≈ì«Ç›çûÇ›ÉGÉâÅ[Ç™î≠ê∂ÇµÇ‹ÇµÇΩ',0 ; DATA XREF: seg000:loc_10500o
unk_137B7	db 0FFh			; DATA XREF: LoadDLBFile+Ao
		db 0FFh
word_137B9	dw 0FFFFh		; DATA XREF: swi05_ReadFileDLB+Br
					; swi05_ReadFileDLB:loc_105AEr	...
word_137BB	dw 0FFFFh		; DATA XREF: swi05_ReadFileDLB+18r
					; swi05_ReadFileDLB+3Er
aAAnight_a_dlb	db 'A:\ANIGHT_A.DLB',0  ; DATA XREF: LoadDLBFile:loc_1068Fw
					; LoadDLBFile+62o ...
		align 2
soundMode	db 0			; DATA XREF: scr53_LoadSoundDriver:loc_11C8Dw
					; UnloadSoundDriver+13r ...
					; 0 = no sound
					; 1 = PMD (OPN)
					; 2 = PMDB2 (OPNA)
					; 3 = MMD (MIDI)
aPmd_com	db 'PMD.COM',0          ; DATA XREF: scr53_LoadSoundDriver+1Fo
					; UnloadSoundDriver+1Ao
env_load_pmd	dw 0			; DATA XREF: scr53_LoadSoundDriver+22o
		dw offset unk_137E5
		dw 0, 5Ch, 0, 6Ch, 0
unk_137E5	db  0Eh			; DATA XREF: seg000:38D9o
aM8V0E2K	db '/M8 /V0 /E2 /K',0Dh
aPmdb2_com	db 'PMDB2.COM',0        ; DATA XREF: scr53_LoadSoundDriver+3Eo
					; UnloadSoundDriver+34o
env_load_pmdb2	dw 0			; DATA XREF: scr53_LoadSoundDriver+41o
		dw offset unk_1380D
		dw 0, 5Ch, 0, 6Ch, 0
unk_1380D	db  1Ah			; DATA XREF: seg000:3901o
		db '/M8 /V0 /E2 /DF16 /DR48 /K',0Dh
aMmd_com	db 'MMD.COM',0          ; DATA XREF: scr53_LoadSoundDriver+5Ao
					; UnloadSoundDriver+84o
env_load_mmd	dw 0			; DATA XREF: scr53_LoadSoundDriver+5Do
		dw offset unk_1383F
		dw 0, 5Ch, 0, 6Ch, 0
unk_1383F	db    7			; DATA XREF: seg000:3933o
		db '/M14 /K',0Dh
aMmde_com	db 'MMDE.COM',0         ; DATA XREF: scr53_LoadSoundDriver+7Fo
					; UnloadSoundDriver+5Co
env_load_mmde	dw 0			; DATA XREF: scr53_LoadSoundDriver+82o
		dw offset unk_1385F
		dw 0, 5Ch, 0, 6Ch, 0
unk_1385F	db    0			; DATA XREF: seg000:3953o
		db 0Dh
env_unload_pmmd	dw 0			; DATA XREF: UnloadSoundDriver+1Do
					; UnloadSoundDriver+37o ...
		dw offset unk_1386F
		dw 0, 5Ch, 0, 6Ch, 0
unk_1386F	db    2			; DATA XREF: seg000:3963o
		db '/R',0Dh
		db    ?	;
byte_13874	db 0F00h dup(?)		; DATA XREF: start+28o
		db    ?	;
curTBoxID	db ?			; DATA XREF: GetCurTBoxPtr+2r
					; scr37_SetActiveTBox+38w
scriptDataSeg	dw ?			; DATA XREF: start+45w
					; scr0D_Return+1Cr ...
scriptDataPtr	dw ?			; DATA XREF: start+48w
					; scr01_LoadScript+31r	...
script2DataSeg	dw ?			; DATA XREF: start+57w
					; scr7B_SaveRam2ScrRam+2Ar
script2DataPtr	dw ?			; DATA XREF: start+5Aw
					; scr7B_SaveRam2ScrRam+2Er
script3DataSeg	dw ?			; DATA XREF: scr7B_SaveRam2ScrRam+42r
script3DataPtr	dw ?			; DATA XREF: scr7B_SaveRam2ScrRam+46r
		dw ?
		dw ?
tBoxSlots	db 1C0h	dup(?)		; DATA XREF: GetCurTBoxPtr+Do
					; data for 10h text boxes, 1Ch bytes per slot
byte_14946	db 0Ch dup(?)		; DATA XREF: scr36_TBoxBorder+8o
tBoxStyleData	db 5ACh	dup(?)		; DATA XREF: sub_12576+17o
					; scr34_LoadTBoxStyle+8o
		db 0Ch dup(?)
		db 5A0h	dup(?)
		db 0Ch dup(?)
		db 5A0h	dup(?)
		db 5A0h	dup(?)
byte_15FF6	db 280h	dup(?)		; DATA XREF: scr23+8o scr24+9o ...
					; space	for 40h	?? files, 0Ah bytes per	slot
imgSlots	db 280h	dup(?)		; DATA XREF: src2D_ImgLoad_Slot0o
					; scr32_ImgFree+8o ...
					; space	for 40h	image files, 0Ah bytes per slot
imgDrawMode	db ?			; DATA XREF: scr22_ImgDrawMode+3w
					; scr24+46r ...
scriptRAM	db 6D0h	dup(?)		; DATA XREF: GetIntOrVar_AX+12r
					; GetIntOrVar_BX+12r ...
script1Name	db 10h dup(?)		; DATA XREF: scr02_LoadScriptByIdx+13o
					; scr01_LoadScripto ...
script2Name	db 10h dup(?)		; DATA XREF: scr7B_SaveRam2ScrRam+25o
					; start+B4o ...
script3Name	db 10h dup(?)		; DATA XREF: scr7B_SaveRam2ScrRam+3Do
					; start+C0o ...
scriptCallStack	dw ?			; DATA XREF: scr0D_Returnr
					; scr0D_Return+5o ...
curScrDataSeg	dw ?			; DATA XREF: start+CCr
					; scr0D_Return+11w ...
curScrDataOfs	dw ?			; DATA XREF: start:loc_10069w
					; start+D8r ...
		db 0FAh	dup(?)
saveGameRAM	db 800h	dup(?)		; DATA XREF: scr78_LoadDSV+22o
					; scr77_SaveDSV+22o ...
settingRAM	db 800h	dup(?)		; DATA XREF: scr80_LoadDSS+6o
					; scr7F_SaveDSS+6o
		db    ?	;
OldIntVec05	dd ?			; DATA XREF: SetupInts+7Dw
					; RestoreInts+4Dr ...
OldIntVec06	dd ?			; DATA XREF: SetupInts+92w
					; RestoreInts+43r ...
OldIntVec0A	dd ?			; DATA XREF: SetupInts+A7w
					; RestoreInts+39r ...
OldIntVec15	dd ?			; DATA XREF: SetupInts+BCw
					; RestoreInts+2Fr ...
		db 4 dup(?)
OldIntVec23	dd ?			; DATA XREF: SetupInts+D1w
					; RestoreInts+25r ...
OldIntVec24	dd ?			; DATA XREF: SetupInts+E6w
					; RestoreInts+1Br ...
OldIntVec40	dd ?			; DATA XREF: SetupInts+FBw
					; RestoreInts+11r ...
byte_17D18	db ?			; DATA XREF: SetupInts+10Dw
					; RestoreInts+Br
byte_17D19	db ?			; DATA XREF: SetupInts+118w
					; RestoreInts+5r
frameCounter	dw ?			; DATA XREF: seg000:04F6w
					; swi00_WaitVInt+1r ...
gdcPlaneRW	db ?			; DATA XREF: swi0D_SetGDCPlaneRW+4w
					; swi0E_GetGDCPlaneRWr	...
gdcPlaneDisp	db ?			; DATA XREF: swi0B_SetGDCPlaneDisp+4w
					; swi0C_GetGDCPlaneDispr ...
imgDataPtr	dd ?			; DATA XREF: swi15_SetImageDataw
					; swi16_GetImageDatar ...
imgDrawOfs	dw ?			; DATA XREF: DrawImage+30w
					; LoadImageLine+2Er ...
imgSizeX	dw ?			; DATA XREF: DrawImage+36w
					; DrawImage+9Ar ...
imgSizeY	dw ?			; DATA XREF: DrawImage+72w
					; LoadImageLine+E3w ...
word_17D28	dw ?			; DATA XREF: DrawImage+41w
					; DrawImage+C0r ...
word_17D2A	dw ?			; DATA XREF: DrawImage+46w
					; DrawImage+106r
word_17D2C	dw ?			; DATA XREF: DrawImage+55w
					; DrawImage+F2r
word_17D2E	dw ?			; DATA XREF: DrawImage+66w
					; DrawImage+177r ...
word_17D30	dw ?			; DATA XREF: DrawImage+4Cw
					; DrawImage:loc_11061r
word_17D32	dw ?			; DATA XREF: DrawImage+60w
					; LoadImageLine+F4r ...
word_17D34	dw ?			; DATA XREF: DrawImage+6Dw
					; DrawImage+12Cr ...
lzssNametable	db 100h	dup(?)		; DATA XREF: DrawImage+76o
					; LZSSDecompress+9o ...
palDarkMode	db ?			; DATA XREF: seg000:05C2w seg000:060Fw ...
ankFontData	db 0A00h dup(?)		; DATA XREF: DrawChar_ANK+4Bt
					; DrawChar_ANK:loc_10DA3t ...
byte_18837	db ?			; DATA XREF: sub_11509+11w
					; sub_11739+9r	...
		db ?
word_18839	dw ?			; DATA XREF: sub_11509+2Cw
					; sub_11509+35r ...
		db    ?	;
		db    ?	;
		db    ?	;
		db    ?	;
byte_1883F	db 500h	dup(?)		; DATA XREF: sub_11509+8Bo scr45+2o
byte_18D3F	db 280h	dup(?)		; DATA XREF: sub_11509+30o
					; sub_11739+Fo
byte_18FBF	db ?			; DATA XREF: sub_11842+B6w sub_118FFr
byte_18FC0	db ?			; DATA XREF: sub_11842:loc_118EDr
					; sub_11842+B0w
drawImageMode	db ?			; DATA XREF: swi17_DrawImgOpaquew
					; swi18_DrawImgTranspw	...
word_18FC2	dw ?			; DATA XREF: DrawImage+5Do
					; DrawImage+92o ...
word_18FC4	dw ?			; DATA XREF: sub_12343+13r
		db 0EFCh dup(?)
word_19EC2	dw ?			; DATA XREF: start+E4r
					; swi06_WriteFileDirect+13w ...
scriptExecErr	dw ?			; DATA XREF: start+7Ar	start+F0r ...
byte_19EC6	db ?			; DATA XREF: SetupInts+1Cw
					; SetupInts+33w ...
byte_19EC7	db ?			; DATA XREF: seg000:0511r
					; scr53_LoadSoundDriver+AEw ...
byte_19EC8	db ?			; DATA XREF: SetupInts+3Cw
					; LoadDLBFile+4Er
fileDiskID	db ?			; DATA XREF: seg000:05E6r
					; swi05_ReadFileDLB+10r ...
dlb1TOC		db 1000h dup(?)		; DATA XREF: FindFileInDLBs:loc_105EBo
					; LoadDLBFile+DBo ...
dlb2TOC		db 1000h dup(?)		; DATA XREF: FindFileInDLBs+13o
					; LoadDLBFile+E6o ...
sfxFilePath	db 1B96h dup(?)		; DATA XREF: scr54_LoadBGM+1o
					; scr54_LoadBGM+52o ...
word_1DA60	dw ?			; DATA XREF: scr6D+31w	scr6E+24w
word_1DA62	dw ?			; DATA XREF: sub_123A6+16r
					; sub_123A6+35r ...
word_1DA64	dw ?			; DATA XREF: sub_123A6+23r
					; sub_123A6+42r ...
word_1DA66	dw ?			; DATA XREF: scr6A+Ew scr6Er ...
word_1DA68	dw ?			; DATA XREF: scr6D:loc_1203Ew
					; scr6D+35r ...
word_1DA6A	dw ?			; DATA XREF: scr6A+15w	scr6Cr	...
word_1DA6C	dw ?			; DATA XREF: scr6A+31w	scr6C+15r ...
word_1DA6E	dw ?			; DATA XREF: scr6A+36w	scr6C+1Ar ...
byte_1DA70	db 280h	dup(?)		; DATA XREF: scr6C+9o scr6D+123o ...
word_1DCF0	dw ?			; DATA XREF: scr6A+3Bw	scr6C+34r ...
textBuffer	db 400h	dup(?)		; DATA XREF: scr6A+3Bo	sub_12317+Bo ...
word_1E0F2	dw ?			; DATA XREF: scr6B+3w
word_1E0F4	dw ?			; DATA XREF: scr6B+Aw scr6D+131r ...
byte_1E0F6	db ?			; DATA XREF: scr6Aw scr6D+84w	...
word_1E0F7	dw ?			; DATA XREF: scr6D+16w	scr6D+13Er
		db 3C0h	dup(?)
byte_1E4B9	db 3C0h	dup(?)		; DATA XREF: scr69+2o sub_1227F+12o
		db    ?	;
word_1E87A	dw ?			; DATA XREF: sub_12772+4o
					; sub_12772+1Ar
word_1E87C	dw ?			; DATA XREF: sub_12772+Cr
word_1E87E	dw ?			; DATA XREF: sub_12772+23w
					; sub_12823+11r
word_1E880	dw ?			; DATA XREF: sub_12772+28w
					; sub_12823+Br
word_1E882	dw ?			; DATA XREF: sub_12772+1Fw
					; sub_12823+6r
byte_1E884	db ?			; DATA XREF: sub_12772+32w
					; sub_128F4+1r
byte_1E885	db ?			; DATA XREF: sub_12772+3Aw
					; sub_12823:loc_12839r	...
		db 108h	dup(?)
byte_1E98E	db 1570h dup(?)		; DATA XREF: start+16o	start+19o ...
seg000		ends


		end start
