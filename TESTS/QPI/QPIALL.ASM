; QPIALL.ASM - QEMM Programming Interface:  the functions of the QEMM
; manual that 386MAX does not implement (docs/qpi.md, "Not implemented")
; must fail cleanly:  CF=1, no crash, the interface still works after
; each of them (version call 03h).  386MAX-only list:  QEMM 97 implements
; some of them.
; Errorlevel 0 = all OK, 1 = a check failed, 2 = no QPI.
; Build: jwasm -mz QPIALL.ASM

	.model	small
	.386
	.stack	1024

	.data
qpi	dd	0
; the not implemented functions (AX), 0 ends the list
funcs	dw	0200h
	dw	1B00h,1B01h,1B02h,1B03h,1B04h
	dw	1300h,1302h,1303h,1304h,1305h,1307h,130Bh,130Dh,130Eh,130Fh,1310h
	dw	1900h,1D00h,2100h,2400h,2500h,2600h,2700h,2900h,2B00h,2C00h
	dw	0
cur	dw	0
	.code
	include	TESTLIB.INC

qcall	proc			; call the QPI entry
	call	[qpi]
	ret
qcall	endp

start:
	mov	ax,@data
	mov	ds,ax
	mov	es,ax
	push	es
	mov	ah,3Fh
	mov	cx,5145h
	mov	dx,4D4Dh
	int	67h
	mov	word ptr qpi,di
	mov	word ptr qpi+2,es
	pop	es
	cmp	ah,0
	jne	@F
	mov	eax,qpi
	or	eax,eax
	jnz	haveqpi
@@:	INFO	'no QPI'
	mov	ax,4C02h
	int	21h
haveqpi:

	TITLE_	'not implemented functions fail with CF=1'
	mov	si,offset funcs
nextf:	mov	ax,[si]
	or	ax,ax
	jz	donef
	mov	cur,ax
	add	si,2
	push	si
	xor	bx,bx
	xor	cx,cx
	xor	dx,dx
	xor	di,di
	call	qcall
	pushf
	push	ds
	pop	es
	NOTE_	'  '
	mov	ax,cur
	call	phex16
	popf
	CHECK	' CF=1', c
	; the interface still answers after the call
	mov	ax,0300h
	call	qcall
	CHECK	'  03h still works', nc
	pop	si
	jmp	nextf
donef:
	call	finish

	end	start
