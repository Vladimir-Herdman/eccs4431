Initial bison and flex file setup from [Wikipedia](https://en.wikipedia.org/wiki/GNU_Bison).
Makefile's my personal setup from a previous project.

Their Setup:
- Copy `Expression.c`, `Expression.h`, `Lexer.l`, `Parser.y`, `main.c`.
- Run `flex Lexer.l` to generate lexical analyzer.
- Run `bison Parser.y` to generate parser.

Potential ideas:
- [lexer](http://alumni.cs.ucr.edu/~lgao/teaching/calc/calc.lex) - line number where error occurred, look for newline counting.

Docker
1) `docker build -t project3 .`
2) `docker run --rm project3`
