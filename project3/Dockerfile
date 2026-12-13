FROM ubuntu:latest AS build

RUN apt-get update \
    && apt-get install -y --no-install-recommends bison flex clang make libc6-dev \
    && rm -rf /var/lib/apt/lists/*
COPY src ./src
COPY Makefile ./Makefile
RUN make


FROM ubuntu:latest

RUN useradd -m -s /bin/bash appuser
USER appuser
WORKDIR /home/appuser
COPY --from=build /bin/main ./parser
COPY testfiles ./testfiles

CMD ["/bin/bash", "-c", "for i in testfiles/*.txt; do echo \"TEST $i\"; ./parser \"$i\"; echo \"\"; done"]
