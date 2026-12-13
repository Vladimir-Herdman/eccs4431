%{
    #include <stdio.h>
    int yylex (void);
    void yyerror (char const *);
%}

%code requires {
    #include "symrec.h"
}

%define api.value.type union /* Generate YYSTYPE from these types: */
%token EXIT
%token INTEGER
%token EQUAL NOTEQUAL LESSTHAN GREATERTHAN LESSTHANEQUAL GREATERTHANEQUAL
%token AND OR
%token NOT
%token <int> NUM /* Language Project 3 specification says use only integers. */
%token <symrec*> VAR
%nterm <int> exp

%precedence '='
%left '-' '+'
%left '*' '/'
%precedence NEG /* negation: unary minus */

%% /* Grammar rules and actions follow. */

input:
    %empty
|   input line
;

line:
    eol
|   exp eol
|   error eol      { yyerrok; }
|   EXIT ';' eol   { YYACCEPT; }
;

eol:
    '\n'
;

exp:
    NUM
|   TYPE VAR '=' exp    { $$ = $3; $1->value.var = $3; $1->is_set = 1; }
|   exp '+' exp         { $$ = $1 + $3; }
|   exp '-' exp         { $$ = $1 - $3; }
|   exp '*' exp         { $$ = $1 * $3; }
|   exp '/' exp         { $$ = $1 / $3; }
|   '-' exp %prec NEG   { $$ = -$2; }
|   exp AND exp         { $$ = $1 && $3 }
|   exp OR exp          { $$ = $1 || $3 }
|   NOT exp             { $$ = !$1; }
|   '(' exp ')'         { $$ = $2; }
;

%%

        // {
        //     if (!$1->is_set) {
        //         fprintf(stderr, "'%s' is uninitialized.\n", $1->name);
        //         YYERROR;
        //     }
        //     $$ = $1->value.var;
        // }

void yyerror(char const *s) {
    fprintf(stderr, "Error: %s\n", s);
}

// int yylex(void)
// {
//     int c = getchar ();
//
//     /* Ignore white space, get first nonwhite character. */
//     while (c == ' ' || c == '\t')
//         c = getchar();
//
//     if (c == EOF)
//         return YYEOF;
//
//     /* Char starts a number => parse the number. */
//     if (c == '.' || isdigit (c))
//     {
//         ungetc(c, stdin);
//         if (scanf("%lf", &yylval.NUM) != 1)
//             abort();
//         return NUM;
//     }
//
//     /* Char starts an identifier => read the name. */
//     if (isalpha(c))
//     {
//         static ptrdiff_t bufsize = 0;
//         static char *symbuf = 0;
//         ptrdiff_t i = 0;
//         do {
//             /* If buffer is full, make it bigger. */
//             if (bufsize <= i) {
//                 bufsize = 2 * bufsize + 40;
//                 symbuf = realloc(symbuf, (size_t)bufsize);
//             }
//             /* Add this character to the buffer. */
//             symbuf[i++] = (char)c;
//             /* Get another character. */
//             c = getchar ();
//         }
//         while (isalnum(c));
//
//         ungetc (c, stdin);
//         symbuf[i] = '\0';
//         symrec *s = getsym(symbuf);
//
//         if (strcmp(symbuf, "exit") == 0)
//             return EXIT;
//
//         if (!s)
//             s = putsym(symbuf, VAR);
//         if (s->type == VAR)
//             yylval.VAR = s; /* or yylval.FUN = s. */
//         else
//             yylval.FUN = s; /* or yylval.FUN = s. */
//         return s->type;
//     }
//
//     /* Any other character is a token by itself. */
//     return c;
// }

// int main(int argc, char const* argv[]) {
//     init_table();
//
//     int result = yyparse();
//     free_table();
//
//     return result;
// }
