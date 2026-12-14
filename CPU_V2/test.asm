    LDI R1, 1
    LDI R2, 1
    LDI R4, 255
    LDI R5, 20
    LDI R6, 1
LOOP:
    STORE [R4], R1
    ADD R3, R1, R2
    ADD R1, R2, R0
    ADD R2, R3, R0
    SUB R5, R5, R6
    JNZ LOOP
HALT:
    JMP HALT
