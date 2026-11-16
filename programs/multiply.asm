
; =================================
; NOVA-8 SAMPLE PROGRAM
; MULTIPLICATION USING ADDITION
; Calculate 4 x 3 = 12
; Store result at memory 61
; =================================

LDI R1, 4       ; Multiplicand
LDI R2, 3       ; Counter
LDI R3, 0       ; Running total
LDI R4, 1       ; Decrement value

LOOP:
ADD R3, R3, R1  ; Add 4 to total
SUB R2, R2, R4  ; Decrease counter
CMP R0, R2, R0  ; Check if counter is zero
JZ DONE         ; Exit loop
JMP LOOP        ; Repeat addition

DONE:
STORE R3, 61    ; Store result
HALT
