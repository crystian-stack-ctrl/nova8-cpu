; =================================
; NOVA-8 SAMPLE PROGRAM
; CONDITIONAL BRANCHING
; Compare two numbers
; If equal, result = 1
; If not equal, result = 0
; Store result at memory 62
; =================================

LDI R1, 7
LDI R2, 7

CMP R0, R1, R2
JZ MATCH

LDI R3, 0
JMP DONE

MATCH:
LDI R3, 1

DONE:
STORE R3, 62
HALT