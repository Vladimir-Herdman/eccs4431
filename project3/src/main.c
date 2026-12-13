#include <stdio.h>
#include "parser.tab.h"
#include "lexer.h"
#include "ast.h"


extern FILE* yyin;


int main(int argc, char *argv[])
{
    if (argc != 2) {
        fprintf(stderr, "usage: %s filename\n", argv[0]);
        return 1;
    }

    yyin = fopen(argv[1], "r");
    if (!yyin) {
        perror(argv[1]);
        return 1;
    }

    int result = yyparse();
    fclose(yyin);
    if (result == 0)
        exec(program);

    free_node(program);
    return result;
}
