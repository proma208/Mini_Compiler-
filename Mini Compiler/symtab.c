#include <stdio.h>
#include <string.h>
#include "symtab.h"

// Symbol table array and symbol count
Symbol symbolTable[100];
int symbolCount = 0;

// Insert symbol into the symbol table (Changed return type to void)
void insertSymbol(char *name, char *type, char *tokenType, int line) {
    // Check for redeclarations
    for (int i = 0; i < symbolCount; i++) {
        if (strcmp(symbolTable[i].name, name) == 0) {
            // Semantic error: redeclaration
            printf("⚠️ Semantic Error (Line %d): '%s' redeclared\n", line, name);
            return; // Return early on error, no need to insert
        }
    }

    // Insert new symbol if not redeclared
    strcpy(symbolTable[symbolCount].name, name);
    strcpy(symbolTable[symbolCount].type, type);
    strcpy(symbolTable[symbolCount].tokenType, tokenType);
    symbolTable[symbolCount].line = line;
    symbolTable[symbolCount].address = 1000 + symbolCount * 4;
    symbolCount++;
}

// Lookup symbol in the symbol table
char* lookupSymbol(char *name) {
    for (int i = 0; i < symbolCount; i++) {
        if (strcmp(symbolTable[i].name, name) == 0) {
            return symbolTable[i].type; // Return the type of the symbol if found
        }
    }
    return NULL; // Return NULL if symbol not found
}

// Function to print the symbol table (for debugging purposes)
void printSymbolTable() {
    printf("Symbol Table:\n");
    // Print headers with fixed column widths
    printf("%-10s %-15s %-15s %-6s %-10s %-10s\n", "Token", "DataType", "TokenType", "Line", "Dimension", "Address");

    // Print each symbol with the appropriate format
    for (int i = 0; i < symbolCount; i++) {
        printf("%-10s %-15s %-15s %-6d %-10d %-10d\n", 
               symbolTable[i].name, 
               symbolTable[i].type,
               symbolTable[i].tokenType,
               symbolTable[i].line, 
               symbolTable[i].dimension, 
               symbolTable[i].address);
    }
}
