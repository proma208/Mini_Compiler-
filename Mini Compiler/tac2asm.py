import os

tac_file = "output.tac"
asm_file = "output.s"

if not os.path.exists(tac_file):
    print(f"Error: {tac_file} not found!")
    exit(1)

def tac_to_asm(line):
    parts = line.strip().split()
    if not parts:
        return ""

    # Skip line number if present
    op = parts[1] if parts[0].endswith(":") else parts[0]

    if op == "assign" and len(parts) == 4:
        return "{:<6} {:<8} {:<8} ; {}".format("MOV", parts[2], parts[3], line.strip())
    elif op in ["+", "-", "*", "/"] and len(parts) == 5:
        asm_map = {"+":"ADD","-":"SUB","*":"MUL","/":"DIV"}
        return "{:<6} {:<8} {:<8} {:<8} ; {}".format(asm_map[op], parts[2], parts[3], parts[4], line.strip())
    elif op == "neg" and len(parts) == 4:
        return "{:<6} {:<8} {:<8} ; {}".format("NEG", parts[2], parts[3], line.strip())
    elif op == "print" and len(parts) == 3:
        return "{:<6} {:<8} ; {}".format("OUT", parts[2], line.strip())
    elif op in [">","<","==","!=" ,">=","<="] and len(parts) == 5:
        cmp_map = {">":"CMP_GT","<":"CMP_LT","==":"CMP_EQ","!=":"CMP_NE",">=":"CMP_GE","<=":"CMP_LE"}
        return "{:<8} {:<8} {:<8} {:<8} ; {}".format(cmp_map[op], parts[2], parts[3], parts[4], line.strip())
    elif op == "if" and len(parts) == 4:
        return "{:<6} {:<8} ; {}".format("JNZ", parts[3], line.strip())
    elif op == "goto" and len(parts) == 3:
        return "{:<6} {:<8} ; {}".format("JMP", parts[2], line.strip())
    elif op == "label" and len(parts) == 3:
        return "{:<8}: ; {}".format(parts[2], line.strip())
    else:
        return "; Unrecognized instruction: {}".format(line.strip())

with open(tac_file) as fin, open(asm_file,"w") as fout:
    for line in fin:
        asm_line = tac_to_asm(line)
        if asm_line:
            fout.write(asm_line + "\n")

print(f"✅ Clean and fully aligned assembly written to {asm_file}")
