%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "symtab.h"
#include "tac.h"
#include "ast.h"

extern int yylex();
extern int yylineno;
void yyerror(const char *s);

// AST root
ASTNode* ast_root = NULL;

// Global variables for declarations
char current_dtype[20];
char *id_list_arr[100];
int id_count;
int temp_count = 0;

// Generate temporary variable names
char* new_temp() {
    static char temp_name[20];
    sprintf(temp_name, "t%d", temp_count++);
    return strdup(temp_name);
}
%}

%union {
    int ival;
    float fval;
    char cval;
    char *sval;
    ASTNode* node;
}

%token <ival> NUM
%token <fval> FLOAT_NUM
%token <cval> CHAR_LIT
%token <sval> ID
%token INT FLOAT CHAR PRINT ASSIGN
%token IF ELSE
%token EQ NE GT LT GE LE

%right UMINUS
%left '+' '-'
%left '*' '/'
%nonassoc IFX
%nonassoc ELSE

%type <node> program stmt_list statement expr condition
%type <sval> id_list

%%

program:
      stmt_list { ast_root = $1; }
    ;

stmt_list:
      stmt_list statement { $$ = append_stmt($1, $2); }
    | statement           { $$ = $1; }
    ;

statement:
      INT id_list ';' {
          strcpy(current_dtype, "int");
          for(int i=0; i<id_count; i++)
              insertSymbol(id_list_arr[i], current_dtype, "Identifier", yylineno);
          $$ = NULL;
      }
    | FLOAT id_list ';' {
          strcpy(current_dtype, "float");
          for(int i=0; i<id_count; i++)
              insertSymbol(id_list_arr[i], current_dtype, "Identifier", yylineno);
          $$ = NULL;
      }
    | CHAR id_list ';' {
          strcpy(current_dtype, "char");
          for(int i=0; i<id_count; i++)
              insertSymbol(id_list_arr[i], current_dtype, "Identifier", yylineno);
          $$ = NULL;
      }
    | ID ASSIGN expr ';' {
          char *var_type = lookupSymbol($1);
          if (!var_type)
              fprintf(stderr, "Semantic error at line %d: Variable '%s' undeclared\n", yylineno, $1);
          else
              tac_emit("assign", $1, $3->name ? $3->name : $3->op, NULL);

          $$ = new_node($1, "assign", $3, NULL);
      }
    | PRINT '(' ID ')' ';' {
          char *var_type = lookupSymbol($3);
          if (!var_type)
              fprintf(stderr, "Semantic error at line %d: Variable '%s' undeclared\n", yylineno, $3);
          else
              tac_emit("print", $3, NULL, NULL);

          $$ = new_node($3, "print", NULL, NULL);
      }
    | IF '(' condition ')' '{' stmt_list '}' %prec IFX {
          char *Ltrue  = new_temp();
          char *Lend   = new_temp();
          tac_emit("if", $3->name ? $3->name : $3->op, Ltrue, NULL);
          tac_emit("goto", Lend, NULL, NULL);
          tac_emit("label", Ltrue, NULL, NULL);
          tac_emit("label", Lend, NULL, NULL);

          $$ = new_node("if", NULL, $3, $6);
      }
    | IF '(' condition ')' '{' stmt_list '}' ELSE '{' stmt_list '}' {
          char *Ltrue  = new_temp();
          char *Lfalse = new_temp();
          char *Lend   = new_temp();

          tac_emit("if", $3->name ? $3->name : $3->op, Ltrue, NULL);
          tac_emit("goto", Lfalse, NULL, NULL);

          tac_emit("label", Ltrue, NULL, NULL);
          tac_emit("goto", Lend, NULL, NULL);

          tac_emit("label", Lfalse, NULL, NULL);
          tac_emit("label", Lend, NULL, NULL);

          $$ = new_node("if-else", NULL, $3, append_stmt($6, $10));
      }
    | error ';' {
          // Catch any invalid statement ending with ';'
          fprintf(stderr, "Skipping invalid statement at line %d\n", yylineno);
          yyerrok;  // Resume parsing after the error
          $$ = NULL;
      }
;

id_list:
      ID { id_list_arr[0] = strdup($1); id_count=1; }
    | id_list ',' ID { id_list_arr[id_count++] = strdup($3); }
;

condition:
      expr GT expr { char *tmp = new_temp(); tac_emit(">", tmp, $1->name ? $1->name : $1->op, $3->name ? $3->name : $3->op); $$ = new_node(tmp, ">", $1, $3); }
    | expr LT expr { char *tmp = new_temp(); tac_emit("<", tmp, $1->name ? $1->name : $1->op, $3->name ? $3->name : $3->op); $$ = new_node(tmp, "<", $1, $3); }
    | expr EQ expr { char *tmp = new_temp(); tac_emit("==", tmp, $1->name ? $1->name : $1->op, $3->name ? $3->name : $3->op); $$ = new_node(tmp, "==", $1, $3); }
    | expr NE expr { char *tmp = new_temp(); tac_emit("!=", tmp, $1->name ? $1->name : $1->op, $3->name ? $3->name : $3->op); $$ = new_node(tmp, "!=", $1, $3); }
    | expr GE expr { char *tmp = new_temp(); tac_emit(">=", tmp, $1->name ? $1->name : $1->op, $3->name ? $3->name : $3->op); $$ = new_node(tmp, ">=", $1, $3); }
    | expr LE expr { char *tmp = new_temp(); tac_emit("<=", tmp, $1->name ? $1->name : $1->op, $3->name ? $3->name : $3->op); $$ = new_node(tmp, "<=", $1, $3); }
;

expr:
      '-' expr %prec UMINUS { char *tmp = new_temp(); tac_emit("neg", tmp, $2->name ? $2->name : $2->op, NULL); $$ = new_node(tmp, "neg", $2, NULL); }
    | expr '+' expr { char *tmp=new_temp(); tac_emit("+", tmp, $1->name ? $1->name : $1->op, $3->name ? $3->name : $3->op); $$=new_node(tmp,"+",$1,$3); }
    | expr '-' expr { char *tmp=new_temp(); tac_emit("-", tmp, $1->name ? $1->name : $1->op, $3->name ? $3->name : $3->op); $$=new_node(tmp,"-",$1,$3); }
    | expr '*' expr { char *tmp=new_temp(); tac_emit("*", tmp, $1->name ? $1->name : $1->op, $3->name ? $3->name : $3->op); $$=new_node(tmp,"*",$1,$3); }
    | expr '/' expr { char *tmp=new_temp(); tac_emit("/", tmp, $1->name ? $1->name : $1->op, $3->name ? $3->name : $3->op); $$=new_node(tmp,"/",$1,$3); }
    | NUM { char buf[20]; sprintf(buf,"%d",$1); $$=new_node(buf,NULL,NULL,NULL); }
    | FLOAT_NUM { char buf[20]; sprintf(buf,"%g",$1); $$=new_node(buf,NULL,NULL,NULL); }
    | CHAR_LIT { char buf[4]; sprintf(buf,"'%c'",$1); $$=new_node(buf,NULL,NULL,NULL); }
    | ID { $$=new_node($1,NULL,NULL,NULL); }
;

%%


void yyerror(const char *s) {
    fprintf(stderr, "Parse error: %s at line %d\n", s, yylineno);
}

int main(int argc, char *argv[]) {
    extern FILE *yyin;
    tac_init("output.tac");

    if (argc > 1) {
        yyin = fopen(argv[1], "r");
        if (!yyin) { perror("Cannot open file"); return 1; }
    } else {
        printf("Enter your code (end with Ctrl+D):\n");
        yyin = stdin;
    }

    yyparse();

    // Print AST
    if (ast_root) {
        printf("\nAbstract Syntax Tree:\n");
        printTree(ast_root, 0);
    }

    tac_close();
    if (argc > 1) fclose(yyin);

    printSymbolTable();
    printf("\nTAC written to output.tac\n");

    return 0;
}
