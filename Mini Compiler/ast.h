#ifndef AST_H
#define AST_H

typedef struct ASTNode {
    char *name;             // variable name, literal, or temporary
    char *op;               // operator for expressions
    struct ASTNode *left;   // left child
    struct ASTNode *right;  // right child
    struct ASTNode *next;   // pointer to next statement in stmt_list
} ASTNode;

// Create a new AST node
ASTNode* new_node(const char *name, const char *op, ASTNode *left, ASTNode *right);

// Append a statement to a stmt_list
ASTNode* append_stmt(ASTNode *first, ASTNode *second);

// Print AST recursively
void printTree(ASTNode *root, int level);

#endif
