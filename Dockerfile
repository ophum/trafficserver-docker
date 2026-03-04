FROM ubuntu:24.04 AS builder

RUN apt-get update && apt-get install -y cmake ninja-build pkg-config g++ zlib1g-dev libssl-dev libpcre3-dev libcap-dev libhwloc-dev libncurses5-dev libcurl4-openssl-dev curl bzip2 libunwind-dev libluajit-5.1-dev libbrotli-dev liblzma-dev libpcre2-dev

WORKDIR /work/

RUN curl -sL https://dlcdn.apache.org/trafficserver/trafficserver-10.1.1.tar.bz2 | tar xjv -C /work/

RUN cd /work/trafficserver-10.1.1/ && cmake -B build && cmake --build build 

FROM ubuntu:24.04

RUN apt-get update && apt-get install -y cmake

WORKDIR /work/
COPY --from=builder /work/trafficserver-10.1.1/ /work/trafficserver-10.1.1/

RUN cd /work/trafficserver-10.1.1/ && cmake --install build

WORKDIR /
RUN rm -rf /work/
RUN chown nobody:nogroup -R /usr/local/trafficserver/
RUN apt-get update && apt-get install -y libpcre3 libhwloc15 libunwind8 libluajit-5.1-2
RUN apt-get purge -y cmake && apt-get autoremove -y && apt-get clean && rm -rf /var/lib/apt/lists/*

USER nobody
