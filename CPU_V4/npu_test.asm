; Store Input Vector [32, -48, 64, 16] into RAM[0..3]
    LDI R1, 32
    LDI R2, 0
    STORE [R2], R1      ; RAM[0] = 32

    ; Create -48 (0 - 48)
    LDI R1, 48
    SUB R1, R0, R1      ; R1 = -48
    LDI R2, 1
    STORE [R2], R1      ; RAM[1] = -48

    LDI R1, 64
    LDI R2, 2
    STORE [R2], R1      ; RAM[2] = 64

    LDI R1, 16
    LDI R2, 3
    STORE [R2], R1      ; RAM[3] = 16

; Configure & Start the Hardware NPU!
    LDI R1, 0
    LDI R2, 248
    STORE [R2], R1      ; NPU_IN_ADDR = 0
    LDI R2, 249
    STORE [R2], R1      ; NPU_W_ADDR  = 0

    LDI R1, 4
    LDI R2, 250
    STORE [R2], R1      ; NPU_LEN     = 4

    LDI R1, 4
    LDI R2, 251
    STORE [R2], R1      ; NPU_SHIFT   = 4 (divide by 16)

    LDI R2, 252
    STORE [R2], R0      ; NPU_START!

WAIT_NPU:
    LDI R2, 251
    LOAD R3, [R2]       ; Poll NPU_BUSY
    LDI R4, 1
    SUB R0, R3, R4
    JZ WAIT_NPU         ; Keep polling while NPU_BUSY == 1

    LDI R2, 252
    LOAD R5, [R2]       ; Load scaled result from NPU_RESULT
    LDI R6, 255
    STORE [R6], R5      ; Print to terminal! (Expect 65504 / 0xffe0 = -32 signed!)

HALT:
    JMP HALT
