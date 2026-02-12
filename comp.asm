IDEAL
MODEL small
STACK 100h
DATASEG
; --------------------------
; Your variables here

fileLocation db 1
menuImg db 'compS.bmp',0
insImg db 'insImg.bmp',0
filehandle dw ?
Header db 54 dup (0)
Palette db 256*4 dup (0)
ScrLine db 320 dup (0)
ErrorMsg db 'LLiron', 13, 10 ,'$'
filename db "code.txt",0
nextLetter dw 14
letterRow dw 1
codeCounter dw 0
db "$"
code db 10000 dup (";")
variables db 10000 dup ("$")
variablesLocation dw 0
consoleLocation dw 0
commands db "int@print@if@while$"
	
CODESEG
proc OpenFile
; Open file
mov ah, 3Dh
xor al, al
xor dx,dx
mov dl, [fileLocation]
int 21h
jc openerror
mov [filehandle], ax
ret
openerror :
mov dx, offset ErrorMsg
mov ah, 9h
int 21h
ret
endp OpenFile
proc ReadHeader
; Read BMP file header, 54 bytes
mov ah,3fh
mov bx, [filehandle]
mov cx,54
mov dx,offset Header
int 21h
ret
endp ReadHeader
proc ReadPalette
; Read BMP file color palette, 256 colors * 4 bytes (400h)
mov ah,3fh
mov cx,400h
mov dx,offset Palette
int 21h
ret
endp ReadPalette
proc CopyPal
; Copy the colors palette to the video memory
; The number of the first color should be sent to port 3C8h
; The palette is sent to port 3C9h
mov si,offset Palette
mov cx,256
mov dx,3C8h
mov al,0
; Copy starting color to port 3C8h
out dx,al
; Copy palette itself to port 3C9h
inc dx
PalLoop:
; Note: Colors in a BMP file are saved as BGR values rather than RGB .
mov al,[si+2] ; Get red value .
shr al,2 ; Max. is 255, but video palette maximal
; value is 63. Therefore dividing by 4.
out dx,al ; Send it .
mov al,[si+1] ; Get green value .
shr al,2
out dx,al ; Send it .
mov al,[si] ; Get blue value .
shr al,2
out dx,al ; Send it .
add si,4 ; Point to next color .
; (There is a null chr. after every color.)
loop PalLoop
ret
endp CopyPal
proc CopyBitmap
; BMP graphics are saved upside-down .
; Read the graphic line by line (200 lines in VGA format),
; displaying the lines from bottom to top.
mov ax, 0A000h
mov es, ax
mov cx,200
PrintBMPLoop :
push cx
; di = cx*320, point to the correct screen line
mov di,cx
shl cx,6
shl di,8
add di,cx
; Read one line
mov ah,3fh
mov cx,320
mov dx,offset ScrLine
int 21h
; Copy one line into video memory
cld ; Clear direction flag, for movsb
mov cx,320
mov si,offset ScrLine
rep movsb ; Copy line to the screen
 ;rep movsb is same as the following code :
 ;mov es:di, ds:si
 ;inc si
 ;inc di
 ;dec cx
 ;loop until cx=0
pop cx
loop PrintBMPLoop
ret
endp CopyBitmap
proc setBackgroundImg
	push ax
	push bx
	push cx
	push dx
	push di
	push si
	; Graphic mode
	mov ax, 13h
	int 10h
	; Process BMP file
	
	mov ax,0A000h
	mov es,ax
	
	
	mov [ word ptr offset filehandle],?
	xor ax,ax
	resetHeader:
	mov bx, offset header
	add bx,ax
	mov [byte ptr bx],0
	inc ax
	cmp ax,55
	jnz resetHeader
	
	xor ax,ax
	resetPalette:
	mov bx, offset Palette
	add bx,ax
	mov [byte ptr bx],0
	inc ax
	cmp ax,1025
	jnz resetPalette
	
	xor ax,ax
	resetScrLine:
	mov bx, offset ScrLine
	add bx,ax
	mov [byte ptr bx],0
	inc ax
	cmp ax,321
	jnz resetScrLine
	

	call OpenFile
	call ReadHeader
	call ReadPalette
	call CopyPal
	call CopyBitmap

	pop si
	pop di
	pop dx
	pop cx
	pop bx
	pop ax
	ret
endp setBackgroundImg
proc toto
	push bp
	mov bp,sp
	push ax
	push bx
	push di
	push si
	push dx
	push cx
	
	mov bx,[bp+4]
	totoCheckLoop:
	cmp [byte ptr bx],"+"
	jz totoGotFirst
	cmp [byte ptr bx],"-"
	jz totoGotFirst
	cmp [byte ptr bx],"*"
	jz totoGotFirst
	cmp [byte ptr bx],"/"
	jz totoGotFirst
	cmp [byte ptr bx],"%"
	jz totoGotFirst
	cmp [byte ptr bx],";"
	jz totoGotFirst
	inc bx
	jmp totoCheckLoop

	totoGotFirst:

	push [bp+6] ;variables reference
	push bx
	push [bp+4]
	call getNum
	pop ax
	
	cmp [byte ptr bx],";"
	jnz totoNotOneNum
	
	mov [bp+6],ax
	
	pop cx
	pop dx
	pop si
	pop di
	pop bx
	pop ax
	pop bp
	
	ret 2
	
	totoNotOneNum:
	
	inc bx
	mov si,bx

	
	cmp [byte ptr bx-1],"+"
	jz totoMainCheckLoop
	cmp [byte ptr bx-1],"-"
	jz totoMainCheckLoop
	
	
	totoCheckLoop2:
	cmp [byte ptr bx],"+"
	jz totoGotFirstSpecial
	cmp [byte ptr bx],"-"
	jz totoGotFirstSpecial
	cmp [byte ptr bx],"*"
	jz totoGotFirstSpecial
	cmp [byte ptr bx],"/"
	jz totoGotFirstSpecial
	cmp [byte ptr bx],"%"
	jz totoGotFirstSpecial
	cmp [byte ptr bx],";"
	jz totoGotFirstSpecial
	inc bx
	jmp totoCheckLoop2
	
	totoGotFirstSpecial:
	push [bp+6] ;variables reference
	push bx
	push si
	call getNum
	pop di ;in ax there is the sum of all the culs
	
	
	push ax
	push di
	dec si
	push si
	inc si
	call cul
	pop ax
	
	inc bx
	mov si,bx
	totoMainCheckLoop:
		
		cmp [byte ptr bx],"+"
		jz totoGotSign
		cmp [byte ptr bx],"-"
		jz totoGotSign
		cmp [byte ptr bx],"*"
		jz totoLoop4
		cmp [byte ptr bx],"/"
		jz totoLoop4
		cmp [byte ptr bx],"%"
		jz totoLoop4
		cmp [byte ptr bx],";"
		jz totoGotSign
		cmp [byte ptr bx-1],";"
		jz totoEnd
		inc bx
		jmp totoMainCheckLoop
		
		totoGotSign:
		
		push [bp+6] ;variables reference
		push bx
		push si
		call getNum
		pop di
	
		
		push ax
		push di
		dec si
		push si
		inc si
		call cul
		pop ax
		
		inc bx
		mov si,bx
		
		cmp [byte ptr bx-1],";"
		jnz totoMainCheckLoop
		jmp totoEnd
		
		totoLoop4:
			mov dx,bx
			inc bx
			totoLoop5:
				cmp [byte ptr bx],"+"
				jz totoCo
				cmp [byte ptr bx],"-"
				jz totoCo
				cmp [byte ptr bx],"*"
				jz totoCo
				cmp [byte ptr bx],"/"
				jz totoCo
				cmp [byte ptr bx],"%"
				jz totoCo
				cmp [byte ptr bx],";"
				jz totoCo
				inc bx
				jmp totoLoop5
			totoCo:
			push [bp+6] ;variables reference
			push dx
			push si
			call getNum
			pop cx
			
			push [bp+6] ;variables reference
			push bx
			inc dx
			push dx
			dec dx
			call getNum
			pop di
			
			push cx
			push di
			push dx
			call cul
			pop di
			
			push ax
			push di
			dec si
			push si
			inc si
			call cul
			pop ax
			
			inc bx
			mov si,bx
			cmp [byte ptr bx-1],";"
			jz totoEnd
			jmp totoMainCheckLoop
	totoEnd:
	
	mov [bp+6],ax
	
	pop cx
	pop dx
	pop si
	pop di
	pop bx
	pop ax
	pop bp
	
	ret 2
endp toto
proc cul
	push bp
	mov bp,sp
	push ax
	push bx
	push dx
	
	mov bx,[bp+4]
	cmp [byte ptr bx],"+"
	jz plus
	cmp [byte ptr bx],"-"
	jz minus
	cmp [byte ptr bx],"*"
	jz multi
	cmp [byte ptr bx],"/"
	jz divation
	cmp [byte ptr bx],"%"
	jz modolo
	jmp culEnd
	
	plus:
		mov ax,[bp+6]
		mov bx,[bp+8]
		add bx,ax
		mov [bp+8],bx
		jmp culEnd
	
	minus:
		mov ax,[bp+6]
		mov bx,[bp+8]
		sub bx,ax
		mov [bp+8],bx
		jmp culEnd
	
	multi:
		mov ax,[bp+6]
		mov bx,[bp+8]
		xor dx,dx
		mul bx
		mov [bp+8],ax
		jmp culEnd
	
	divation:
		mov ax,[bp+8]
		mov bx,[bp+6]
		xor dx,dx
		div bx
		mov [bp+8],ax
		jmp culEnd
	
	modolo:
		mov ax,[bp+8]
		mov bx,[bp+6]
		xor dx,dx
		div bx
		mov [bp+8],dx
		jmp culEnd
	culEnd:
	
	pop dx
	pop bx
	pop ax
	pop bp
	
	ret 4
endp cul
proc getVariables
	push bp
	mov bp,sp
	push bx
	push si
	push ax
	push cx

	mov si,[bp+6]
	mov bx,[bp+8]
	mov cx,[bp+4]
	
	dec si
	dec bx
	getVariablesLoop:
		inc bx
		inc si
		mov al,[bx]
		cmp	al,"="
		jz getVariablesEnd
		cmp [byte ptr si],al
		jz getVariablesLoop
		
		getVariablesNotMatch:
			inc bx
			cmp [byte ptr bx],"="
			jnz getVariablesNotMatch
			mov si,[bp+6]
			inc bx
			inc bx
			dec si
			jmp getVariablesLoop
			
			
			getVariablesEnd:
			cmp si,cx
			jnz getVariablesNotMatch
			inc bx
			mov [bp+8],bx
			
	pop cx
	pop ax
	pop si
	pop bx
	pop bp
	ret 4
endp getVariables
proc getNum
	push bp
	mov bp,sp
	push ax
	push bx
	push di
	push si
	push dx
	push cx
	
	
	mov dx,[bp+6] ;sign point
	sub dx,[bp+4] ;starting point
	mov cl,48
	mov si,[bp+4]
	getNumCheck:
		cmp [byte ptr si],cl
		jz getNumStart
		inc cl
		cmp cl,58
		jnz getNumCheck
		
		
		push [bp+8] ;variables reference
		push [bp+4]
		push [bp+6]
		call getVariables
		pop bx
		
		mov cl,[bx]
		inc bx
		mov ch,[bx]
		mov [bp+8],cx
		jmp getNumEnd
	
	getNumStart:
	xor si,si
	mov [bp+8],si
	xor si,si
	mov di,1
	getNumsLoop:
		push dx
		inc si
		mov bx,dx
		sub bx,si
		add bx,[bp+4]
		xor cx,cx
		mov cl,[bx]
		sub cl,48
		mov ax,di
		xor dx,dx
		mul cx
		mov cx,[bp+8]
		add cx,ax
		mov [bp+8],cx
		mov ax,10
		xor dx,dx
		mul di
		mov di,ax
		pop dx
		cmp dx,si
		jnz getNumsLoop
		
		
		getNumEnd:
		
	pop cx
	pop dx
	pop si
	pop di
	pop bx
	pop ax
	pop bp
	
	ret 4
endp getNum
proc setVariables
	push bp
	mov bp,sp
	push ax
	push bx
	push di
	push si
	push cx
	push dx
	
	
	mov bx,[bp+4] ;offset code
	mov di,[bp+6] ;variables reference
	mov si,[bp+8] ;variablesLocation reference
	add di,[si]
	setVariablesCopyName:
		mov cl,[bx]
		mov [di],cl
		inc [word ptr si]
		
		inc bx
		inc di
		cmp [byte ptr bx],"="
		jnz setVariablesCopyName	
		
		add [word ptr si],3
		mov [byte ptr di],"="
		inc di
		inc bx
		push [bp+6] ;variables reference
		push bx
		call toto
		pop ax
		
		mov [di],al
		inc di
		mov [di],ah
		
	
	
	pop dx
	pop cx
	pop si
	pop di
	pop bx
	pop ax
	pop bp
	
	ret 6
endp setVariables
proc setDefaultBackground
	push ax
	push bx
	push cx
	
	mov al,0Fh
	mov ah,0F7h
	xor bx,bx
	setDefaultBackgroundLoop1:
		mov [es:bx],ax
		add bx,2
		cmp bx,4000
		jnz setDefaultBackgroundLoop1
	
	mov al,0
	mov ah,3
	mov bx,10
	setDefaultBackgroundLoop2:
		mov [es:bx],ax
		add bx,160
		cmp bx,4010
		jnz setDefaultBackgroundLoop2
	
	mov al,48
	mov ah,70h
	mov cl,48
	mov ch,70h
	mov bx,6
	setDefaultBackgroundLoop3:
		inc al
		cmp al,58
		jnz setDefaultBackgroundNextDigit
			mov al,48
			inc cl
		setDefaultBackgroundNextDigit:
		mov [es:bx],cx
		add bx,2
		mov [es:bx],ax
		add bx,158
		cmp bx,4006
		jnz setDefaultBackgroundLoop3
		
	pop cx
	pop bx
	pop ax
	
	ret
endp setDefaultBackground
proc deleteSpaces
	push bp
	mov bp,sp
	push ax
	push bx
	push di
	push si
	push cx
	
	mov bx,[bp+4] ;code reference
	mov di,[bp+6] ;code counter reference
	mov si,[di]
	add si,bx
	deleteSpacesL:
		cmp [byte ptr bx]," "
		jz deleteSpacesIs
		cmp [byte ptr bx],"$"
		jz deleteSpacesIs
		cmp [byte ptr bx],09h
		jz deleteSpacesIs
		cmp [byte ptr bx],0Dh
		jz deleteSpacesIs
		cmp [byte ptr bx],0Ah
		jz deleteSpacesIs
		cmp [byte ptr bx],'"'
		jz deleteSpacesText
		inc bx
		cmp bx,si
		jz deleteSpacesEnd
		jmp deleteSpacesL
	
	
		
	deleteSpacesIs:
		mov di,bx
		inc di
		deleteSpacesIsLoop:
			mov al,[di]
			mov [byte ptr di-1],al
			inc di
			cmp di,si
			jnz deleteSpacesIsLoop
			
		mov di,[bp+6] ;code counter reference
		dec [word ptr di]
		dec si
		cmp bx,si
		jz deleteSpacesEnd
		jmp deleteSpacesL
		
	
	deleteSpacesText:
		inc bx
		cmp [byte ptr bx],'"'
		jnz deleteSpacesText
		inc bx
		cmp bx,si
		jz deleteSpacesEnd
		jmp deleteSpacesL
	
	
	deleteSpacesEnd:
	
	pop cx
	pop si
	pop di
	pop bx
	pop ax
	pop bp
	
	ret 4
endp deleteSpaces
proc runCommand
	push bp
	mov bp,sp
	push bx
	push di
	push si
	push ax
	
	mov di,[bp+12] ;code
	mov si,[bp+8] ;consoleLocation reference 
	push [bp+10] ;commands reference
	push di
	call detecter
	pop bx

	push di
	push si
	push [bp+10] ;commands reference
	push [bp+4] ;variablesLocation reference
	push [bp+6] ; variables reference
	push bx
	call numToAct
	pop di
	
	mov [bp+12],di
	
	pop ax
	pop si
	pop di
	pop bx
	pop bp
	
	ret 8
	
endp runCommand
proc run
	push bp
	mov bp,sp
	push ax
	push bx
	push di
	push dx
	push si
	
	
	mov al,0Fh
	mov ah,0F7h
	xor bx,bx
	runSetConsole:
		mov [es:bx],ax
		add bx,2
		cmp bx,4000
		jnz runSetConsole
	
	push [bp+8] ;codeCounter reference
	push [bp+4] ;code
	call deleteSpaces
	
	
	mov dx,[bp+4] ;code
	mov si,[bp+8] ;codeCounter reference
	add dx,[si]
	mov si,[bp+14] ;consoleLocation reference
	
	mov di,[bp+4] ;code
	lop:
	
	push di
	push [bp+10] ;commands reference
	push si
	push [bp+6] ;variables reference
	push [bp+12] ;variablesLocation reference
	call runCommand
	pop di
	
	
	cmp di,dx
	jnz lop
	
	runEnd:
	
	pop si
	pop dx
	pop di
	pop bx
	pop ax
	pop bp
	
	ret 12
endp run
proc detecter
	push bp
	mov bp,sp
	push ax
	push bx
	push di
	push si
	
	mov bx,[bp+4] ;code segment
	mov di,[bp+6] ;command reference
	xor si,si
	detecterFindCommand:
		mov al,[di]
		cmp al,"@"
		jz detecterEnd
		cmp al,"$"
		jz detecterEnd
		cmp [bx],al
		jnz detecterNotMatch
		
		inc di
		inc bx
		jmp detecterFindCommand
		detecterNotMatch:
			inc si
			mov bx,[bp+4] ;code segment
		detectorNext:
			inc di
			cmp [byte ptr di],"$"
			jz detecterBeforEnd
			cmp [byte ptr di],"@"
			jnz detectorNext
			inc di
			jmp detecterFindCommand
	
		detecterBeforEnd:
			mov si,0FFFFh
		detecterEnd:
			mov [bp+6],si ;result
		
	pop si
	pop di
	pop bx
	pop ax
	pop bp
	
	ret 2
endp detecter
proc numToAct
	push bp
	mov bp,sp
	push ax
	push bx
	push si
	push di
	
	mov bx,[bp+4] ;act num
	
	
	cmp bx,0 ;int...
	jz numToActInt
	cmp bx,1 ;print
	jz numToActPrint
	cmp bx,2 ;if
	jz numToActIf
	cmp bx,3 ;while
	jz numToActWhile
	cmp bx,0FFFFh
	jz numToActChangeInt
	jmp numToActEnd

	numToActInt:
		mov bx,[bp+14]
		add bx,3
		mov [bp+14],bx
	
		push [bp+8] ;variablesLocation reference
		push [bp+6] ;variables reference
		push [bp+14] ;code reference
		call setVariables
		jmp numToActBefor
		
	numToActPrint:
		mov bx,[bp+14]
		add bx,6
		push bx
		push [bp+6] ;variables reference
		push [bp+12] ;consoleLocation reference
		call print
		pop bx
		jmp numToActEnd
		
	numToActChangeInt:
		
		push [bp+6] ;variables reference
		push [bp+14] ;code reference
		call changeInt
		
		jmp numToActBefor
	
	numToActIf:
		mov bx,[bp+14]
		add bx,3
		
		push bx ;code reference
		push [bp+12] ;consoleLocation reference
		push [bp+10] ;commands reference
		push [bp+8] ;variablesLocation reference
		push [bp+6] ;variables reference
		call iff
		pop bx
		jmp numToActEnd
		
	numToActWhile:
		mov bx,[bp+14]
		add bx,6
		
		push bx ;code reference
		push [bp+12] ;consoleLocation reference
		push [bp+10] ;commands reference
		push [bp+8] ;variablesLocation reference
		push [bp+6] ;variables reference
		call whilee
		pop bx
		jmp numToActEnd
		
		
		
	
	numToActBefor:
		mov bx,[bp+14] ;code reference
		numToActBEnd:
			inc bx
			cmp [byte ptr bx],";"
		jnz numToActBEnd
		inc bx
	numToActEnd:
		mov [bp+14],bx
		
	pop di
	pop si
	pop bx
	pop ax
	pop bp
	
	ret 10
endp numToAct
proc whilee
	push bp
	mov bp,sp
	push ax
	push bx
	push di
	push si
	
	whileeFirst:
	
	push [bp+12] ;code reference
	push [bp+4] ;variables reference
	call checkBoolean
	pop bx
	pop ax
	
	cmp ax,1
	jz whileeT
	cmp ax,0
	jz whileeF
	jmp whileeEnd
		
		
		
	whileeT:
		add bx,2
		whileeTLoop:
		
		push bx
		push [bp+8] ;commands reference
		push [bp+10] ;consoleLocation reference
		push [bp+4] ;variables reference
		push [bp+6] ;variablesLocation reference
		call runCommand
		pop bx
		cmp [byte ptr bx],"}"
		jz whileeFirst
		jmp whileeTLoop
	
	whileeF:
		mov si,1
		inc bx
		whileeFLoop:
			inc bx
			cmp [byte ptr bx],"{"
			jnz whileeF1
				inc si
			whileeF1:
			cmp [byte ptr bx],"}"
			jnz whileeF2
				dec si
			whileeF2:
			cmp si,0
			jnz whileeFLoop
		
	whileeEnd:
	inc bx
	mov [bp+12],bx
	
	pop si
	pop di
	pop bx
	pop ax
	pop bp
	ret 8
endp whilee
proc checkBoolean
	push bp
	mov bp,sp
	push ax
	push bx
	push si
	push di
	
	
	mov bx,[bp+6] ;code reference


	checkBoolean1:
		cmp [byte ptr bx],"<"
		jz checkBooleanFound
		cmp [byte ptr bx],">"
		jz checkBooleanFound
		cmp [byte ptr bx],"="
		jz checkBooleanFound
		inc bx
		jmp checkBoolean1
		
	checkBooleanFound:
		mov al,[bx] ;save the sign
		mov [byte ptr bx],";"
		push [bp+4] ;variables reference
		push [bp+6]
		call toto
		pop si
		
		mov [bx],al
		mov ax,bx
		
		dec bx
	checkBoolean2:
		inc bx
		cmp [byte ptr bx],")"
		jnz  checkBoolean2


		mov [byte ptr bx],";"
		push [bp+4] ;variables reference
		inc ax
		push ax
		dec ax
		call toto
		pop di
		
		mov [byte ptr bx],")"
		xor ax,bx
		xor bx,ax
		xor ax,bx
		
		cmp [byte ptr bx],"="
		jz checkBooleanE
		cmp [byte ptr bx],">"
		jz checkBooleanB
		cmp [byte ptr bx],"<"
		jz 	checkBooleanS
		jmp checkBooleanEnd
		
	checkBooleanE:
		cmp di,si
		jz checkBooleanT
		jmp checkBooleanF
	
	checkBooleanB:
		cmp si,di
		ja checkBooleanT
		jmp checkBooleanF
	
	checkBooleanS:
		cmp si,di
		jl checkBooleanT
		jmp checkBooleanF
		
	
	checkBooleanT:
	
	mov bx,1
	mov [bp+6],bx
	jmp checkBooleanEnd
	
	checkBooleanF:
	
	mov bx,0
	mov [bp+6],bx
	
	checkBooleanEnd:
	
	mov [bp+4],ax
		
		pop di
		pop si
		pop bx
		pop ax
		pop bp
		
		ret
		
endp checkBoolean
proc iff
	push bp
	mov bp,sp
	push ax
	push bx
	push di
	push si
	
	push [bp+12] ;code reference
	push [bp+4] ;variables reference
	call checkBoolean
	pop bx
	pop ax
	
	cmp ax,1
	jz iffT
	cmp ax,0
	jz iffF
	jmp iffEnd
		
		
		
	iffT:
		add bx,2
		iffTLoop:
		
		push bx
		push [bp+8] ;commands reference
		push [bp+10] ;consoleLocation reference
		push [bp+4] ;variables reference
		push [bp+6] ;variablesLocation reference
		call runCommand
		pop bx
		cmp [byte ptr bx],"}"
		jz iffEnd
		jmp iffTLoop
	
	iffF:
		mov si,1
		inc bx
		iffFLoop:
			inc bx
			cmp [byte ptr bx],"{"
			jnz iffF1
				inc si
			iffF1:
			cmp [byte ptr bx],"}"
			jnz iffF2
				dec si
			iffF2:
			cmp si,0
			jnz iffFLoop
		
	iffEnd:
	inc bx
	mov [bp+12],bx
	
	pop si
	pop di
	pop bx
	pop ax
	pop bp
	ret 8
endp iff

proc changeInt
	push bp
	mov bp,sp
	push bx
	push si
	push dx
	
	mov bx,[bp+4] ;code reference
	
	
	push [bp+6] ;variables reference
	push bx
	changeIntE:
		inc bx
		cmp [byte ptr bx],"="
		jnz changeIntE
		
	push bx
	call getVariables
	pop si
	
	
	
		
	inc bx
	
	push [bp+6] ;variables reference
	push bx
	call toto
	pop dx
	
	mov [si],dl
	inc si
	mov [si],dh
	
	pop dx
	pop si
	pop bx
	pop bp
	
	ret 4
endp changeInt
proc print
	push bp
	mov bp,sp
	push ax
	push bx
	push di
	push si
	push dx
	
		mov bx,[bp+8]
		mov di,[bp+4]
		mov di,[di]
		
		dec bx
		printStart:
		inc bx
		inc bx
		cmp [byte ptr bx-1],'"'
		jz printText
		jmp printVariables
		
		
		printText:
			mov al,[bx]
			mov ah,70h
			mov [es:di],ax
			add di,2
			inc bx
			cmp [byte ptr bx],'"'
			jnz printText
			inc bx
			jmp printEnd
			
		printVariables:
			dec bx
			mov si,bx
			printVariablesL1:
				cmp [byte ptr si],")"
				jz printVariablesGot
				cmp [byte ptr si],"+"
				jz printVariablesGot
				inc si
				jmp printVariablesL1
	
			printVariablesGot:
			
			push [bp+6] ;variables reference
			push si ;sign reference
			push bx
			call getNum
			pop dx
	
			push di
			push dx
			call printNum
			pop di
			
			printVariablesLoop:
				inc bx
				cmp [byte ptr bx],"+"
				jz printVariablesEnd
				cmp [byte ptr bx],")"
				jz printVariablesEnd
				jmp printVariablesLoop
				
			printVariablesEnd:
			
			jmp printEnd
	
	
	printEnd:
		cmp [byte ptr bx],"+"
		jz printStart
		add bx,2
		mov [bp+8],bx
		mov bx,[bp+4]
		mov [bx],di
	
	pop dx
	pop si
	pop di
	pop bx
	pop ax
	pop bp
	ret 4
endp print
proc printNum
	push bp
	mov bp,sp
	push ax
	push bx
	push di
	push si
	push dx
	push cx
	
	
	mov di,[bp+6]
	mov bx,[bp+4]
	
	cmp bx,9999
	ja printNum4
	
	cmp bx,999
	ja printNum3
	
	cmp bx,99
	ja printNum2
	
	cmp bx,9
	ja printNum1
	
	jmp printNum0
	
	
	
	printNum4:
		mov ax,bx
		mov si,100
		xor dx,dx
		div si
		mov cx,dx
		xor dx,dx
		div si
		add ax,48
		mov ah,70h
		mov [es:di],ax
		add di,2
		mov ax,dx
		mov si,100
		xor dx,dx
		mul si
		mov dx,ax
		add dx,cx
		mov bx,dx
		
		
	printNum3:
		mov ax,bx
		mov si,1000
		xor dx,dx
		div si
		add ax,48
		mov ah,70h
		mov [es:di],ax
		add di,2
		mov bx,dx
	printNum2:
		mov ax,bx
		mov si,100
		xor dx,dx
		div si
		add ax,48
		mov ah,70h
		mov [es:di],ax
		add di,2
		mov bx,dx
	printNum1:
		mov ax,bx
		mov si,10
		xor dx,dx
		div si
		add ax,48
		mov ah,70h
		mov [es:di],ax
		add di,2
		mov bx,dx
	printNum0:
		mov ax,bx
		add ax,48
		mov ah,70h
		mov [es:di],ax
		add di,2
		
		
		mov [bp+6],di
	pop cx
	pop di
	pop si
	pop dx
	pop bx
	pop ax
	pop bp

	ret 2
endp printNum
proc getCode

	push ax
	push cx
	push dx
	push si
	push di
	
    ; פתיחת הקובץ
    mov ah, 3Dh
    mov al, 0
    lea dx, [filename]
    int 21h
    mov bx, ax         ; שמירת ה־handle

    ; קריאה לקוד
    mov ah, 3Fh
    mov cx, 512
    lea dx, [code]       ; פה שמים את התוכן
    int 21h
    mov [codeCounter], ax  ; שמירת מספר הבייטים שנקראו

    ; סגירת הקובץ
    mov ah, 3Eh
    int 21h

	pop di
	pop si
	pop dx
	pop cx
	pop ax
	ret

endp getCode
proc restart
	push bp
	mov bp,sp
	push ax
	push bx
	push di
	push si
	
	mov di,[bp+4] ;consoleLocation reference
	mov [word ptr di],0
	mov di,[bp+6] ;codeCounter reference
	mov [word ptr di],0
	mov di,[bp+8] ;letterRow reference
	mov [word ptr di],1
	mov di,[bp+10] ;nextLetter reference
	mov [word ptr di],14
	mov bx,[bp+12] ;variables reference
	xor ax,ax
	mov di,[bp+14] ;variablesLocation reference
	cmp ax,[di]
	jz restartEnd
	restartLoop:
		mov [byte ptr bx],"$"
		inc bx
		inc ax
		cmp ax,[di]
		jnz restartLoop
	
	mov [word ptr di],0
	restartEnd:
	pop si
	pop di
	pop bx
	pop ax
	pop bp
	
	ret 12
endp restart
proc writeLetter
	push bp
	mov bp,sp
	push ax
	push bx
	push di
	push si
	push cx
	
	
	mov ax,[bp+4] ;keyboard output
	cmp ah,1ch
	jnz writeLetterNot1
	writeLetterEnter:
	push [bp+12] ;letterRow reference
	push [bp+10] ;codeCounter reference
	push [bp+8] ;code reference
	push [bp+6] ;nextLetter reference
	call writeEndter
	jmp writeLetterEnd
	writeLetterNot1:
	
	cmp al,8h
	jnz writeLetterNot2
	push [bp+12] ;letterRow reference
	push [bp+10] ;codeCounter reference
	push [bp+8] ;code reference
	push [bp+6] ;nextLetter reference
	call writeDelete
	jmp writeLetterEnd
	writeLetterNot2:
	
	mov cx,[bp+4]
	mov si,[bp+6] ;nextLetter reference
	mov bx,[si]
	mov si,ax
	mov ax,bx
	mov di,160
	xor dx,dx
	div di
	cmp dx,0
	jz writeLetterEnter
	mov ax,si
	mov ah,70h
	mov al,cl
	mov [es:bx],ax
	add [word ptr si],2
	

	mov bx,[bp+8] ;code reference
	mov si,[bp+10] ; codeCounter reference
	add bx,[si]
	mov [bx],cl
	inc [word ptr si]
	
	writeLetterEnd:
	
	pop cx
	pop si
	pop di
	pop bx
	pop ax
	pop bp
	
	ret 10
endp writeLetter
proc writeEndter
	push bp
	mov bp,sp
	push ax
	push bx
	push di
	push si
	
	
	mov si,[bp+10] ;letterRow reference
	mov bx,[si]
	mov ax,160
	mul bx
	mov di,[bp+4] ;nextLetter reference
	mov bx,[si]
	mov [di],ax
	add [word ptr di],14
	inc [word ptr si]
	mov bx, [bp+6]
	mov si,[bp+8] ;codeCounter reference
	add bx,[si]
	mov [byte ptr bx],"$"
	inc [word ptr si]
	
	
	pop si
	pop di
	pop bx
	pop ax
	pop bp
	
	ret 8
endp writeEndter
proc writeDelete
	push bp
	mov bp,sp
	push ax
	push bx
	push di
	push si
	push dx
	
	
	mov si,[bp+4] ;nextLetter reference
	cmp [word ptr si],14
	jz writeDeleteEnd
	
	mov di,[bp+6] ;code reference
	mov si,[bp+8] ;codeCounter reference
	add di,[si]
	mov bx,di
	cmp [byte ptr bx-1],"$"
	jnz writeDeleteC1
	
	dec bx
	writeDeleteL1:
		dec bx
		cmp [byte ptr bx],"$"
		jnz writeDeleteL1

	sub di,bx
	
	mov si,[bp+4] ;nextLetter reference
	sub [word ptr si],160
	add [word ptr si],di
	add [word ptr si],di
	sub [word ptr si],4
	mov si,[bp+10] ;letterRow reference
	dec [word ptr si]
	mov si,[bp+8] ;codeCounter reference
	dec [word ptr si]
	
	jmp writeDeleteEnd
	writeDeleteC1:
	
	mov si,[bp+4] ;nextLetter reference
	sub [word ptr si],2
	mov bx,[si]
	mov al,0Fh
	mov ah,0F7h
	mov [es:bx],ax
	mov si,[bp+8] ;codeCounter reference
	dec [word ptr si]
	
	writeDeleteEnd:
	
	pop dx
	pop si
	pop di
	pop bx
	pop ax
	pop bp
	
	ret 8
endp writeDelete


start:
	mov ax, @data
	mov ds, ax
	mov ax, 0b800h
	mov es, ax
; --------------------------
; Your code here

setBack:
	push offset variablesLocation
	push offset variables
	push offset nextLetter
	push offset letterRow
	push offset codeCounter
	push offset consoleLocation
	call restart
	mov [fileLocation],offset menuImg
	call setBackgroundImg

startLop:
mov ah,1h
int 21h
cmp al," "
jz startOwn
cmp al,"r"
jz startEx
cmp al,"i"
jz instactions
cmp al,"q"
jz quit
jmp startLop

;exit
instactions:
	mov [fileLocation],offset insImg
	call setBackgroundImg
	mov ah,1h
	int 21h
	
	jmp setBack
	
quit:
	mov ah, 0
	mov al, 2
	int 10h
	mov ax, 4c00h
	int 21h
	
startOwn:
	mov ah, 0
	mov al, 2
	int 10h
	mov ax,0b800h
	mov es,ax
	call setDefaultBackground
	jmp mainLoop

startEx:
	mov ah, 0
	mov al, 2
	int 10h
	mov ax,0b800h
	mov es,ax
	
	call getCode
	
	push offset consoleLocation
	push offset variablesLocation
	push offset commands
	push offset codeCounter
	push offset variables
	push offset code
	call run
	
	mov ah,1h
	int 21h
	
	jmp setBack
	
mainLoop:
	mov ah,01h
	int 16h
	jz mainLoop
	mov ah,00h
	int 16h
	cmp ah,1
	jz quit
	cmp al,"q"
	jnz notRun
	
	push offset consoleLocation
	push offset variablesLocation
	push offset commands
	push offset codeCounter
	push offset variables
	push offset code
	call run
	
	mov ah,1h
	int 21h
	
	jmp setBack

	notRun:
	
	push offset letterRow
	push offset codeCounter
	push offset code
	push offset nextLetter
	push ax
	call writeLetter
	jmp mainLoop


exit:
	mov ax, 4c00h
	int 21h
END start