
; =================================
; NOVA-8 SAMPLE PROGRAM
; SUM NUMBERS FROM 1 TO 5
; Expected result: 15
; Memory location: 60
; =================================

LDI R1, 5       ; Counter
LDI R2, 0       ; Running total
LDI R3, 1       ; Decrement value

LOOP:
ADD R2, R2, R1  ; Add counter to total
SUB R1, R1, R3  ; Decrease counter
CMP R0, R1, R0  ; Check whether counter is zero
JZ DONE         ; Exit when counter reaches zero
JMP LOOP        ; Repeat

DONE:
STORE R2, 60    ; Save result in memory
HALT
