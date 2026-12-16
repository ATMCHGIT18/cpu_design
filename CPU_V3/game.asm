; ==========================================================
; SPACE DODGER - 8x8 ASCII Game for Your Custom Verilog CPU
; ==========================================================
; RAM Memory Map:
;   RAM[0]       = Player X position (0..7)
;   RAM[1]       = Meteor X position (0..7)
;   RAM[2]       = Meteor Y row (0..7)
;   RAM[3]       = Score (number of meteors dodged)
;   RAM[128..191]= 8x8 Screen Buffer (row*8 + col + 128)
;   RAM[253]     = Keyboard Input ('A'=65 left, 'D'=68 right)
;   RAM[254]     = Trigger Screen Render
;   RAM[255]     = Print Score to Console
; ==========================================================

INIT:
    LDI R1, 3           ; Start Player X = 3
    LDI R2, 0
    STORE [R2], R1      ; RAM[0] = 3

    LDI R1, 4           ; Start Meteor X = 4
    LDI R2, 1
    STORE [R2], R1      ; RAM[1] = 4

    LDI R1, 0           ; Start Meteor Y = 0
    LDI R2, 2
    STORE [R2], R1      ; RAM[2] = 0

    LDI R2, 3
    STORE [R2], R0      ; RAM[3] (Score) = 0

GAME_LOOP:
    ; 1. Read Keyboard Input from RAM[253]
    LDI R1, 253
    LOAD R2, [R1]       ; R2 = key_in

    ; Check if 'A' (65) -> Move Left
    LDI R3, 65
    SUB R0, R2, R3
    JNZ CHECK_RIGHT
    LDI R1, 0
    LOAD R4, [R1]       ; R4 = Player X
    SUB R0, R4, R0      ; If Player X == 0, don't wrap
    JZ INPUT_DONE
    LDI R5, 1
    SUB R4, R4, R5      ; Player X -= 1
    STORE [R1], R4
    JMP INPUT_DONE

CHECK_RIGHT:
    ; Check if 'D' (68) -> Move Right
    LDI R3, 68
    SUB R0, R2, R3
    JNZ INPUT_DONE
    LDI R1, 0
    LOAD R4, [R1]       ; R4 = Player X
    LDI R5, 7
    SUB R0, R4, R5      ; If Player X == 7, don't wrap
    JZ INPUT_DONE
    LDI R5, 1
    ADD R4, R4, R5      ; Player X += 1
    STORE [R1], R4

INPUT_DONE:
    ; 2. Call our Subroutine to Clear & Render the 8x8 Screen!
    CALL DRAW_FRAME

    ; 3. Move Meteor Down (Meteor Y += 1)
    LDI R1, 2
    LOAD R2, [R1]       ; R2 = Meteor Y
    LDI R3, 1
    ADD R2, R2, R3      ; Meteor Y += 1
    STORE [R1], R2

    ; Check if Meteor reached bottom row (Y == 7)
    LDI R3, 7
    SUB R0, R2, R3
    JNZ GAME_LOOP       ; If Y != 7, keep falling!

    ; 4. Collision Check at Bottom Row (Y == 7)
    LDI R1, 0
    LOAD R4, [R1]       ; R4 = Player X
    LDI R1, 1
    LOAD R5, [R1]       ; R5 = Meteor X
    SUB R0, R4, R5
    JZ GAME_OVER        ; Hit! Player X == Meteor X

    ; Dodged! Increment Score (RAM[3]) and Print It
    LDI R1, 3
    LOAD R4, [R1]
    LDI R6, 1
    ADD R4, R4, R6
    STORE [R1], R4
    LDI R7, 255
    STORE [R7], R4      ; Print current score to terminal!

    ; Respawn Meteor at Y = 0 and shift Meteor X = (Meteor X + 3) & 7
    LDI R1, 2
    STORE [R1], R0      ; Meteor Y = 0
    LDI R1, 1
    LOAD R5, [R1]
    LDI R6, 3
    ADD R5, R5, R6
    LDI R6, 7
    AND R5, R5, R6      ; Wrap X between 0..7
    STORE [R1], R5
    JMP GAME_LOOP

GAME_OVER:
    CALL DRAW_FRAME     ; Show final crash frame
    LDI R1, 3
    LOAD R4, [R1]       ; Load Final Score
    LDI R7, 255
    STORE [R7], R4      ; Print Final Score
HALT:
    JMP HALT

; ==========================================================
; SUBROUTINE: DRAW_FRAME (Clears 8x8 buffer, draws '*' & '^')
; ==========================================================
DRAW_FRAME:
    LDI R1, 128         ; Start of screen buffer
    LDI R2, 192         ; End of screen buffer (128 + 64)
    LDI R3, 46          ; ASCII '.' (empty space)
    LDI R4, 1
CLEAR_LOOP:
    STORE [R1], R3
    ADD R1, R1, R4
    SUB R0, R1, R2
    JNZ CLEAR_LOOP

    ; Draw Meteor '*' (ASCII 42) at 128 + (Meteor_Y << 3) + Meteor_X
    LDI R1, 2
    LOAD R2, [R1]       ; Meteor Y
    LDI R3, 3
    SHL R2, R2, R3      ; R2 = Meteor_Y * 8
    LDI R1, 1
    LOAD R4, [R1]       ; Meteor X
    ADD R2, R2, R4
    LDI R5, 128
    ADD R2, R2, R5      ; R2 = Screen buffer address of Meteor
    LDI R6, 42          ; ASCII '*'
    STORE [R2], R6

    ; Draw Player '^' (ASCII 94) on Row 7 (128 + 56 = 184) + Player_X
    LDI R1, 0
    LOAD R2, [R1]       ; Player X
    LDI R3, 184
    ADD R2, R2, R3
    LDI R6, 94          ; ASCII '^'
    STORE [R2], R6

    ; Trigger MMIO Render (Write to RAM[254])
    LDI R7, 254
    STORE [R7], R0
    RET
