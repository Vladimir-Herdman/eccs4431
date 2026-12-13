%{
#include <stdlib.h>
#include "parser.tab.h"
%}

%option warn nodefault
%option noyywrap never-interactive yylineno
%option outfile="lexer.c" header-file="lexer.h"

DIGIT   [0-9]
ID      [a-zA-Z][a-zA-Z0-9]*

%%

[ \r\n\t]+      { }
"//".*          { }

"exit"          { return EXIT; }
"INTEGER"       { return INTEGER; }
"PRINT"         { return PRINT; }
"GET"           { return GET; }
"IF"            { return IF; }
"ELSE"          { return ELSE; }
"WHILE"         { return WHILE; }
"true"          { yylval.NUM = 1; return NUM; }
"false"         { yylval.NUM = 0; return NUM; }

{ID}            {
                    symrec *s = getsym(yytext);
                    if (!s)
                        s = putsym(yytext, VAR);
                    yylval.VAR = s;
                    return VAR;
                }
{DIGIT}+        { yylval.NUM = (int)strtol(yytext, NULL, 10); return NUM; }

"=="            { return EQUAL; }
"!="            { return NOTEQUAL; }
"<"             { return LESSTHAN; }
">"             { return GREATERTHAN; }
"<="            { return LESSTHANEQUAL; }
">="            { return GREATERTHANEQUAL; }
"&"             { return AND; }
"||"            { return OR; }
"!"             { return NOT; }

.               { return yytext[0]; }

%%
