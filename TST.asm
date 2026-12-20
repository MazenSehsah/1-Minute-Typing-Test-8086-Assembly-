.MODEL SMALL
.STACK 64

NUMS  EQU 8
SROW  EQU 3                     ; row of the sentence
TROW  EQU 5                     ; row where you type

.DATA
MSG1  DB '1 MINUTE TYPING TEST   (Backspace = fix, Esc = quit)$'
MSGT  DB 'Time left: $'
MSGS  DB ' s  $'
MSG2  DB 'Time is up!', 0DH, 0AH, 0AH, 'Speed (WPM)   : $'
MSG3  DB 0DH, 0AH, 'Accuracy (%)  : $'
MSG4  DB 0DH, 0AH, 0AH, 'Press any key to exit...$'

S0    DB 'The quick brown fox jumps over the lazy dog.$'
S1    DB 'Practice every day and your fingers will learn the keyboard.$'
S2    DB 'Assembly language gives you direct control of the processor.$'
S3    DB 'A journey of a thousand miles begins with a single step.$'
S4    DB 'Pack my box with five dozen liquor jugs.$'
S5    DB 'Good programmers write code that other people can understand.$'
S6    DB 'The register holds a value and the stack remembers the rest.$'
S7    DB 'Every great program starts with a small and simple idea.$'
TAB   DW S0, S1, S2, S3, S4, S5, S6, S7

SENTNO  DW 0
SENTP   DW 0
POS     DW 0                    ; characters typed in this sentence
OKS     DB 80 DUP(0)            ; 1 = this position is correct
KEYS    DW 0                    ; all keys typed
HITS    DW 0                    ; correct characters on the screen
T0      DW 0                    ; second of the first key
SECL    DW 60                   ; seconds left
STARTED DB 0

.CODE
MAIN PROC FAR
        .STARTUP

        MOV AX, 0003H
        INT 10H
        LEA DX, MSG1
        CALL PRINTSTR

        MOV AH, 2CH             ; first sentence = seconds mod 8
        INT 21H
        MOV AL, DH
        MOV AH, 0
        MOV BL, NUMS
        DIV BL
        MOV AL, AH
        MOV AH, 0
        MOV SENTNO, AX
        CALL SHOWSENT
        CALL SHOWTIME

A:                              ; main loop
        CALL TICK               ; CF = 1 when time is up
        JC TIMEUP
        MOV AH, 01H
        INT 16H
        JZ A
        MOV AH, 00H
        INT 16H
        CMP AL, 27              ; Esc
        JE EXIT
        CMP AL, 8               ; Backspace
        JNE B
        CALL BACKSPACE
        JMP A
B:
        CMP AL, 32              ; ignore Enter, Tab, ...
        JB A
        CALL TYPECHAR
        JMP A

TIMEUP:
        MOV SECL, 0
        CALL SHOWTIME
        MOV DH, 9
        MOV DL, 0
        CALL SETCUR
        LEA DX, MSG2
        CALL PRINTSTR
        MOV AX, HITS            ; WPM = correct characters / 5
        MOV DX, 0
        MOV BX, 5
        DIV BX
        CALL PRINTNUM
        LEA DX, MSG3
        CALL PRINTSTR
        MOV AX, HITS            ; accuracy = correct * 100 / keys
        MOV BX, 100
        MUL BX
        DIV KEYS
        CALL PRINTNUM
        LEA DX, MSG4
        CALL PRINTSTR
        MOV AX, 0C07H           ; clear the buffer, wait for a key
        INT 21H
EXIT:
        .EXIT
MAIN ENDP

; AX = minutes*60 + seconds
NOW PROC NEAR
        MOV AH, 2CH
        INT 21H
        MOV AL, CL
        MOV AH, 0
        MOV BL, 60
        MUL BL
        MOV DL, DH
        MOV DH, 0
        ADD AX, DX
        RET
NOW ENDP

; update the timer on the screen, CF = 1 when 60 s passed
TICK PROC NEAR
        CMP STARTED, 0
        JE T9
        CALL NOW
        SUB AX, T0
        JNB T1
        ADD AX, 3600            ; the hour changed
T1:
        CMP AX, 60
        JAE T8
        MOV BX, 60
        SUB BX, AX
        CMP BX, SECL
        JE T9
        MOV SECL, BX
        CALL SHOWTIME
T9:
        CLC
        RET
T8:
        STC
        RET
TICK ENDP

; AL = key typed
TYPECHAR PROC NEAR
        CMP STARTED, 0
        JNE T2
        PUSH AX                 ; first key starts the timer
        CALL NOW
        MOV T0, AX
        MOV STARTED, 1
        POP AX
T2:
        INC KEYS
        MOV SI, SENTP           ; SI -> expected character
        ADD SI, POS
        MOV DI, POS
        MOV BL, 0CH             ; wrong = red
        MOV OKS[DI], 0
        CMP AL, [SI]
        JNE T3
        MOV BL, 0AH             ; right = green
        MOV OKS[DI], 1
        INC HITS
T3:
        MOV DH, TROW
        MOV DL, BYTE PTR POS
        CALL SETCUR
        MOV AH, 09H
        MOV BH, 0
        MOV CX, 1
        INT 10H
        INC POS
        INC SI
        MOV DL, BYTE PTR POS
        CALL SETCUR
        CMP BYTE PTR [SI], '$'
        JNE T4
        INC SENTNO              ; sentence finished, show the next one
        CMP SENTNO, NUMS
        JB T5
        MOV SENTNO, 0
T5:
        CALL SHOWSENT
T4:
        RET
TYPECHAR ENDP

; erase the last typed character
BACKSPACE PROC NEAR
        CMP POS, 0
        JE B9
        DEC POS
        MOV DI, POS
        MOV AL, OKS[DI]
        MOV AH, 0
        SUB HITS, AX            ; remove it from the score if it was right
        MOV DH, TROW
        MOV DL, BYTE PTR POS
        CALL SETCUR
        MOV AX, 0920H
        MOV BX, 0007H
        MOV CX, 1
        INT 10H
B9:
        RET
BACKSPACE ENDP

; show sentence SENTNO and clear the typing line
SHOWSENT PROC NEAR
        MOV DH, SROW
        CALL CLEARROW
        MOV DH, TROW
        CALL CLEARROW
        MOV BX, SENTNO
        SHL BX, 1
        MOV AX, TAB[BX]
        MOV SENTP, AX
        MOV DH, SROW
        MOV DL, 0
        CALL SETCUR
        MOV DX, SENTP
        CALL PRINTSTR
        MOV POS, 0
        MOV DH, TROW
        MOV DL, 0
        CALL SETCUR
        RET
SHOWSENT ENDP

; write "Time left: NN s", then put the cursor back
SHOWTIME PROC NEAR
        MOV DH, 1
        MOV DL, 0
        CALL SETCUR
        LEA DX, MSGT
        CALL PRINTSTR
        MOV AX, SECL
        CALL PRINTNUM
        LEA DX, MSGS
        CALL PRINTSTR
        MOV DH, TROW
        MOV DL, BYTE PTR POS
        CALL SETCUR
        RET
SHOWTIME ENDP

; DH = row to clear
CLEARROW PROC NEAR
        PUSH AX
        PUSH BX
        PUSH CX
        PUSH DX
        MOV AX, 0600H
        MOV BH, 07H
        MOV CH, DH
        MOV CL, 0
        MOV DL, 79
        INT 10H
        POP DX
        POP CX
        POP BX
        POP AX
        RET
CLEARROW ENDP

; DH = row, DL = column
SETCUR PROC NEAR
        PUSH AX
        PUSH BX
        MOV AH, 02H
        MOV BH, 0
        INT 10H
        POP BX
        POP AX
        RET
SETCUR ENDP

; print AX as a decimal number
PRINTNUM PROC NEAR
        MOV BX, 10
        MOV CX, 0
DIG:
        MOV DX, 0
        DIV BX
        PUSH DX
        INC CX
        CMP AX, 0
        JNE DIG
OUT1:
        POP DX
        ADD DL, '0'
        CALL PRINTCHAR
        LOOP OUT1
        RET
PRINTNUM ENDP

PRINTCHAR PROC NEAR
        MOV AH, 02H
        INT 21H
        RET
PRINTCHAR ENDP

PRINTSTR PROC NEAR
        MOV AH, 09H
        INT 21H
        RET
PRINTSTR ENDP

END MAIN
