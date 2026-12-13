%{
    #include <stdio.h>
    #include <stdlib.h>
    #include <parser.tab.h>

    int yylex(void);
    void yyerror(char const *);
    extern FILE* yyin;
    extern int yylineno;
%}

%code requires {
    #include "symrec.h"
    #include "ast.h"
}

%code provides {
    extern Node* program;
}

%define api.value.type union /* Generate YYSTYPE from these types: */
%token EXIT INTEGER PRINT GET IF ELSE WHILE
%token EQUAL NOTEQUAL LESSTHAN GREATERTHAN LESSTHANEQUAL GREATERTHANEQUAL
%token AND OR NOT
%token <int> NUM /* Language Project 3 specification says use only integers. */
%token <symrec*> VAR
%nterm <Node*> statements statement block exp

%left OR
%left AND
%left EQUAL NOTEQUAL
%left LESSTHAN GREATERTHAN LESSTHANEQUAL GREATERTHANEQUAL
%precedence '='
%left '-' '+'
%left '*' '/'
%precedence NOT NEG
%precedence IFX
%precedence ELSE

%% /* Grammar rules and actions follow. */

input:
     statements     { program = $1; }
;

statements:
    %empty                  { $$ = NULL; }
|   statements statement    { $$ = mk(N_SEQ, $1, $2, NULL); }
;

block:
    '{' statements '}'      { $$ = $2; }
|   statement               { $$ = $1; }
;

statement:
    INTEGER VAR '=' exp ';'             { 
                                            if ($2->is_declared) {
                                                yyerror("variable redeclared");
                                                YYABORT;
                                            }
                                            $2->is_declared = 1;
                                            $$ = mk_sym(N_DECL, $2, $4);        
                                        }
|   VAR '=' exp ';'                     { $$ = mk_sym(N_ASSIGN, $1, $3); }
|   PRINT exp ';'                       { $$ = mk(N_PRINT, $2, NULL, NULL); }
|   GET VAR ';'                         { $$ = mk_sym(N_GET, $2, NULL); }
|   EXIT ';'                            { $$ = mk(N_EXIT, NULL, NULL, NULL); }
|   IF '(' exp ')' block %prec IFX      { $$ = mk(N_IF, $3, $5, NULL); }
|   IF '(' exp ')' block ELSE block     { $$ = mk(N_IF, $3, $5, $7); }
|   WHILE '(' exp ')' block             { $$ = mk(N_WHILE, $3, $5, NULL); }
;

exp:
    NUM                         { $$ = mk_num($1); }
|   VAR                         { $$ = mk_sym(N_VAR, $1, NULL); }
|   exp '+' exp                 { $$ = mk_binop('+', $1, $3); }
|   exp '-' exp                 { $$ = mk_binop('-', $1, $3); }
|   exp '*' exp                 { $$ = mk_binop('*', $1, $3); }
|   exp '/' exp                 { $$ = mk_binop('/', $1, $3); }
|   exp EQUAL exp               { $$ = mk_binop(EQUAL, $1, $3); }
|   exp NOTEQUAL exp            { $$ = mk_binop(NOTEQUAL, $1, $3); }
|   exp LESSTHAN exp            { $$ = mk_binop(LESSTHAN, $1, $3); }
|   exp GREATERTHAN exp         { $$ = mk_binop(GREATERTHAN, $1, $3); }
|   exp LESSTHANEQUAL exp       { $$ = mk_binop(LESSTHANEQUAL, $1, $3); }
|   exp GREATERTHANEQUAL exp    { $$ = mk_binop(GREATERTHANEQUAL, $1, $3); }
|   exp AND exp                 { $$ = mk_binop(AND, $1, $3); }
|   exp OR exp                  { $$ = mk_binop(OR, $1, $3); }
|   '-' exp %prec NEG           { $$ = mk(N_NEG, $2, NULL, NULL); }
|   NOT exp                     { $$ = mk(N_NOT, $2, NULL, NULL); }
|   '(' exp ')'                 { $$ = $2; }
;

%%

Node* program = NULL;

void yyerror(char const *s) {
    fprintf(stderr, "Line %d: %s\n", yylineno, s);
}
