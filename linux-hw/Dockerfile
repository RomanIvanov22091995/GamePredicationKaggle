FROM ubuntu:24.04
RUN apt-get update \
    && apt-get install -y --no-install-recommends acl \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /root
CMD ["/bin/bash"]
