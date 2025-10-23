#ifndef SYMTAB_H
#define SYMTAB_H

typedef struct Symbol {
    char name[50];
    char type[20];
    char tokenType[20];  // Added tokenType
    char value[50];
    int line;
    int dimension;
    int address;
    struct Symbol *next;
} Symbol;

void insertSymbol(char* name, char* type, char* tokenType, int line);
char* lookupSymbol(char* name);
char* lookupValue(char* name);
void updateSymbolValue(char* name, char* val);
void printSymbolTable(void);

#endif
