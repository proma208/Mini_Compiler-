#include "ast.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

// Create a new AST node
ASTNode* new_node(const char *name, const char *op, ASTNode *left, ASTNode *right) {
    ASTNode *node = (ASTNode*)malloc(sizeof(ASTNode));
    node->name = name ? strdup(name) : NULL;
    node->op   = op ? strdup(op) : NULL;
    node->left = left;
    node->right = right;
    node->next = NULL;  // Initialize next pointer
    return node;
}

// Append a statement to a stmt_list
ASTNode* append_stmt(ASTNode *first, ASTNode *second) {
    if (!first) return second;
    ASTNode *temp = first;
    while (temp->next) temp = temp->next;
    temp->next = second;
    return first;
}

// Print the AST recursively
void printTree(ASTNode *root, int level) {
    if (!root) return;

    for (int i = 0; i < level; i++) printf("  "); // indentation

    if (root->op)
        printf("%s (%s)\n", root->name ? root->name : "", root->op);
    else
        printf("%s\n", root->name ? root->name : "");

    printTree(root->left, level + 1);
    printTree(root->right, level + 1);
    printTree(root->next, level); // print siblings at same level
}
