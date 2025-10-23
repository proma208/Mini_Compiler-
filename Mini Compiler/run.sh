#!/bin/bash
set -e

echo "Cleaning..."
rm -f parser.tab.* lex.yy.* mini_compiler output.tac output.s

echo "Bison..."
bison -d parser.y

echo "Flex..."
flex lexer.l

echo "Compiling..."
gcc -w parser.tab.c lex.yy.c ast.c symtab.c tac.c -o mini_compiler -lfl

echo "Running compiler (produces output.tac)..."
./mini_compiler

echo "=== TAC ==="
cat output.tac || echo "No TAC generated."

echo "Converting TAC -> ASM..."
python3 tac2asm.py || echo "No ASM file generated."

echo "=== ASM ==="
cat output.s || echo "No ASM file."
