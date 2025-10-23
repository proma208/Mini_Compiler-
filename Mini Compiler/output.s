MOV    a        5        ; 1: assign a 5
MOV    b        3        ; 2: assign b 3
MOV    c        2.5      ; 3: assign c 2.5
MOV    d        'x'      ; 4: assign d 'x'
OUT    a        ; 5: print a
OUT    b        ; 6: print b
OUT    c        ; 7: print c
OUT    d        ; 8: print d
CMP_GT   t0       a        b        ; 9: > t0 a b
ADD    t1       a        b        ; 10: + t1 a b
MOV    a        t1       ; 11: assign a t1
SUB    t2       b        a        ; 12: - t2 b a
MOV    b        t2       ; 13: assign b t2
JNZ    t3       ; 14: if t0 t3
JMP    t4       ; 15: goto t4
t3      : ; 16: label t3
JMP    t5       ; 17: goto t5
t4      : ; 18: label t4
t5      : ; 19: label t5
