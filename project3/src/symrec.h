#ifndef PROJ3_SYMREC_H
#define PROJ3_SYMREC_H


// Data type for links in the chain of symbols.
struct symrec {
    char* name;
    int type; // type of symbol: currently only VAR
    int is_set;
    int is_declared;
    union {
        int var;
    } value;
    struct symrec* next;
};

typedef struct symrec symrec;

// The symbol table: a chain of ’struct symrec’
extern symrec* sym_table;

symrec* putsym(char const* name, int sym_type);
symrec* getsym(char const* name);


#endif //PROJ3_SYMREC_H
