#include "ast.h"

#include <stdio.h>
#include <stdlib.h>
#include "parser.tab.h"


static void die(const char* msg, const char* name) {
    fprintf(stderr, "Runtime error: %s %s\n", msg, name);
    exit(1);
}

Node* mk(NodeKind kind, Node* a, Node* b, Node* c) {
    Node* n = calloc(1, sizeof(*n));
    if (!n)
        die("out of memory", "");
    n->kind = kind;
    n->a = a;
    n->b = b;
    n->c = c;
    return n;
}

Node* mk_num(int value) {
    Node* n = mk(N_NUM, NULL, NULL, NULL);
    n->num = value;
    return n;
}

Node* mk_sym(NodeKind kind, symrec* sym, Node* a) {
    Node* n = mk(kind, a, NULL, NULL);
    n->sym = sym;
    return n;
}

Node* mk_binop(int op, Node* a, Node* b) {
    Node* n = mk(N_BINOP, a, b, NULL);
    n->num = op;
    return n;
}

static void require_declared(symrec* s) {
    if (!s->is_set) die("undeclared variable", s->name);
}

int eval(Node* n) {
    switch (n->kind) {
        case N_NUM: return n->num;
        case N_VAR: require_declared(n->sym); return n->sym->value.var;
        case N_NEG: return -(eval(n->a));
        case N_NOT: return !(eval(n->a));
        case N_BINOP: break;
        default: die("not an expression", ""); 
    }

    if (n->num == AND) return eval(n->a) && eval(n->b);
    if (n->num == OR)  return eval(n->a) || eval(n->b);

    int l = eval(n->a);
    int r = eval(n->b);
    switch (n->num) {
        case '+': return l + r;
        case '-': return l - r;
        case '*': return l * r;
        case '/': if (r == 0) die("division by zero", ""); return l / r;
        case EQUAL:            return l == r;
        case NOTEQUAL:         return l != r;
        case LESSTHAN:         return l < r;
        case GREATERTHAN:      return l > r;
        case LESSTHANEQUAL:    return l <= r;
        case GREATERTHANEQUAL: return l >= r;
    }
    die("unknown operator", "");
    return 0;
}

void exec(Node* n) {
    if (!n) return;

    switch (n->kind) {
        case N_SEQ:
            exec(n->a);
            exec(n->b);
            break;
        case N_DECL:
            n->sym->value.var = eval(n->a);
            n->sym->is_set = 1;
            break;
        case N_ASSIGN:
            require_declared(n->sym);
            n->sym->value.var = eval(n->a);
            break;
        case N_PRINT:
            printf("%d\n", eval(n->a));
            break;
        case N_GET:
            require_declared(n->sym);
            printf("enter value for %s: ", n->sym->name);
            if (scanf("%d", &n->sym->value.var) != 1)
                die("expected an integer for", n->sym->name);
            break;
        case N_IF:
            if (eval(n->a)) exec(n->b);
            else            exec(n->c);
            break;
        case N_WHILE:
            while (eval(n->a))
                exec(n->b);
            break;
        case N_EXIT:
            exit(0);
        default:
            die("not a statement", "");
    }
}

void free_node(Node* n) {
    if (!n) return;
    free_node(n->a);
    free_node(n->b);
    free_node(n->c);
    free(n);
}
