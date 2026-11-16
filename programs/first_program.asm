
; =================================
; NOVA-8 FULL INSTRUCTION TEST
; Tests all 15 supported instructions
; =================================

; Load immediate values
LDI R1, 12
LDI R2, 5

; No operation
NOP

; Arithmetic operations
ADD R3, R1, R2
SUB R4, R3, R2

; Logical operations
AND R5, R1, R2
OR R6, R1, R2
XOR R7, R1, R2
NOT R0, R2

; Register movement
MOV R1, R3

; Memory operations
STORE R3, 40
LOAD R2, 40

; Comparison and conditional branching
CMP R3, R2, R1
JZ ZERO_OK

LDI R0, 99

ZERO_OK:

; Unconditional jump
JMP FINISH

LDI R0, 88

FINISH:
HALT
