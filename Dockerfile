FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

# Update and install dependencies
RUN apt update && apt upgrade -y && \
    apt install -y \
    git build-essential cmake automake libtool autoconf \
    libhwloc-dev libuv1-dev libssl-dev msr-tools \
    curl wget vim net-tools && \
    rm -rf /var/lib/apt/lists/*

# Clone and build XMRig
RUN git clone https://github.com/xmrig/xmrig.git && \
    cd xmrig && \
    mkdir build && cd build && \
    cmake .. -DWITH_HWLOC=ON && \
    make -j$(nproc) && \
    mv xmrig /usr/local/bin/ && \
    cd / && rm -rf xmrig

# Create config directory
RUN mkdir -p /root/.config/xmrig

# Create a low-resource config (1 thread)
RUN cat > /root/.config/xmrig/config.json << EOF
{
    "autosave": true,
    "cpu": {
        "enabled": true,
        "huge-pages": true,
        "huge-pages-jit": true,
        "hw-aes": true,
        "max-threads-hint": 25,
        "memory-pool": false,
        "yield": true,
        "threads": [
            [1, 0]
        ]
    },
    "opencl": false,
    "cuda": false,
    "pools": [
        {
            "url": "pool.supportxmr.com:3333",
            "user": "8BzjxL221yThZbpUJnf2zjRH7HWpZPvtAjKaH2kZWKkLfB4Ec3E3L3u3BFsXSaBpv1Azse61sxaDg9TofforcXBz5t3BDtJ",
            "pass": "worker",
            "keepalive": true,
            "tls": false
        }
    ]
}
EOF

EXPOSE 3333

# Start XMRig with low resource limits
CMD ["sh", "-c", "xmrig --config=/root/.config/xmrig/config.json --cpu-max-threads-hint=25 --threads=1"]
