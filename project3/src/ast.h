#ifndef PROJ3_AST_H
#define PROJ3_AST_H

#include "symrec.h"


typedef enum {
    N_NUM, N_VAR, N_BINOP, N_NEG, N_NOT, N_DECL, N_ASSIGN, N_PRINT,
    N_GET, N_EXIT, N_IF, N_WHILE, N_SEQ,
} NodeKind;

typedef struct Node {
    NodeKind kind;
    int num;                //N_NUM: value.  N_BINOP: operator token.
    symrec* sym;            //N_VAR, N_DECL, N_ASSIGN, N_GET.
    struct Node *a, *b, *c;
} Node;

Node *mk(NodeKind kind, Node* a, Node* b, Node* c);
Node* mk_num(int value);
Node* mk_sym(NodeKind kind, symrec* sym, Node* a);
Node* mk_binop(int op, Node* a, Node* b);

int eval(Node* n);  //expressions.
void exec(Node* n); //statements.
void free_node(Node* n);


#endif //PROJ3_AST_H
