# Required Software
If compiling on your system, you'll need the following software installed:
- [Bison](https://www.gnu.org/software/bison/)
- [Flex](https://westes.github.io/flex/)
- [Make](https://www.gnu.org/software/make/)
- [Clang](https://clang.llvm.org/)

If you want to use gcc over clang, updte the Makefile accordingly (set `CC := gcc`
instead of clang).
# Docker
If you don't have access to the required software packages, but you have Docker
setup on your system, run the following from the project3 directory to run the
interpreter across all the test files:
```bash
docker build -t project3 .
docker run --rm project3
```
