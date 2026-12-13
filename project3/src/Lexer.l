%{
#include <stdlib.h>
#include "parser.tab.h"
%}

%option bison-bridge
%option warn nodefault
%option noyywrap never-interactive
%option outfile="lexer.c" header-file="lexer.h"

DIGIT   [0-9]
ID      [a-zA-Z][a-zA-Z0-9]*

%%

[ \r\n\t]+      { continue; }
"//".*          { continue; }

"exit"          { return EXIT; }
INTEGER         { return INTEGER; }
{ID}            {
                    symrec *s = getsym(yytext);
                    if (!s)
                        s = putsym(yytext, VAR);
                    if (s->type == VAR)
                        yylval.VAR = s;
                    return s->type;
                }
{DIGIT}+        { yylval.NUM = strtod(yytext, NULL); return NUM; }

==              { return EQUAL; }
!=              { return NOTEQUAL; }
<               { return LESSTHAN; }
>               { return GREATERTHAN; }
<=              { return LESSTHANEQUAL; }
>=              { return GREATERTHANEQUAL; }
&               { return AND; }
"||"            { return OR; }
~               { return NOT; }
[-+*/^=();\n]   { return yytext[0]; }
.               { return yytext[0]; }

%%
