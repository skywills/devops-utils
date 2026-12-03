https://docs.docker.com/build/building/multi-platform/

docker build --build-arg BUN_VERSION=1.1.7 \
             --build-arg NODE_VERSION=18.20.2 \
             -t nathapp/node-bun:18.20.2-1.1.7-alpine .

docker build --build-arg BUN_VERSION=1.1.7 \
             --build-arg NODE_VERSION=20.13.1 \
             -t nathapp/node-bun:20.13.1-1.1.7-alpine .


docker buildx build --platform linux/amd64,linux/arm64 \
             --build-arg BUN_VERSION=1.1.12 \
             --build-arg NODE_VERSION=18.20.2 \
             --build-arg ALPINE_VERSION=3.18 \
             -t nathapp/node-bun:18.20.2-1.1.12-alpine .             

docker buildx build --platform linux/amd64,linux/arm64 \
             --build-arg BUN_VERSION=1.1.12 \
             --build-arg NODE_VERSION=20.13.1 \
             -t nathapp/node-bun:20.13.1-1.1.12-alpine .


docker buildx build --platform linux/amd64,linux/arm64 \
             --build-arg BUN_VERSION=1.1.37 \
             --build-arg NODE_VERSION=18.20.5 \
             --build-arg ALPINE_VERSION=3.21 \
             -t nathapp/node-bun:18.20.5-1.1.37-alpine .          

docker buildx build --platform linux/amd64,linux/arm64 \
             --build-arg BUN_VERSION=1.2.5 \
             --build-arg NODE_VERSION=22.14.0 \
             --build-arg ALPINE_VERSION=3.21 \
             -t nathapp/node-bun:22.14.0-1.2.5-alpine .   

docker buildx build --platform linux/amd64,linux/arm64 \
             --build-arg BUN_VERSION=1.2.5 \
             --build-arg NODE_VERSION=22.21.0 \
             --build-arg ALPINE_VERSION=3.22 \
             -t nathapp/node-bun:22.21.0-1.2.5-alpine .                               


docker buildx build --platform linux/amd64,linux/arm64 \
             --build-arg BUN_VERSION=1.2.23 \
             --build-arg NODE_VERSION=22.21.0 \
             --build-arg ALPINE_VERSION=3.22 \
             -t nathapp/node-bun:22.21.0-1.2.23-alpine .           

docker buildx build --platform linux/amd64,linux/arm64 \
             --build-arg BUN_VERSION=1.3.1 \
             --build-arg NODE_VERSION=22.21.0 \
             --build-arg ALPINE_VERSION=3.22 \
             -t nathapp/node-bun:22.21.0-1.3.1-alpine .

docker buildx build --platform linux/amd64,linux/arm64 \
             --build-arg BUN_VERSION=1.3.9 \
             --build-arg NODE_VERSION=22.21.0 \
             --build-arg ALPINE_VERSION=3.22 \
             -t nathapp/node-bun:22.21.0-1.3.9-alpine .             


docker buildx build --platform linux/amd64,linux/arm64 \
             --build-arg BUN_VERSION=1.3.13 \
             --build-arg NODE_VERSION=24.16.0 \
             --build-arg ALPINE_VERSION=3.22 \
             -t nathapp/node-bun:24.16.0-1.3.13-alpine .                 

docker buildx build --platform linux/amd64,linux/arm64 \
             --build-arg BUN_VERSION=1.4.3 \
             --build-arg NODE_VERSION=24.22.0 \
             --build-arg ALPINE_VERSION=3.24 \
             -t nathapp/node-bun:24.22.0-1.4.3-alpine --push .


## bun 1.4.4 on the 2026-10-20/21 Node.js security releases (26.12.1 / 24.22.1 / 22.23.4)
docker buildx build --platform linux/amd64,linux/arm64 \
             --build-arg BUN_VERSION=1.4.4 \
             --build-arg NODE_VERSION=26.12.1 \
             --build-arg ALPINE_VERSION=3.24 \
             -t nathapp/node-bun:26.12.1-1.4.4-alpine --push .

docker buildx build --platform linux/amd64,linux/arm64 \
             --build-arg BUN_VERSION=1.4.4 \
             --build-arg NODE_VERSION=24.22.1 \
             --build-arg ALPINE_VERSION=3.24 \
             -t nathapp/node-bun:24.22.1-1.4.4-alpine --push .

docker buildx build --platform linux/amd64,linux/arm64 \
             --build-arg BUN_VERSION=1.4.4 \
             --build-arg NODE_VERSION=22.23.4 \
             --build-arg ALPINE_VERSION=3.24 \
             -t nathapp/node-bun:22.23.4-1.4.4-alpine --push .

## bun 1.4.5 (2026-12-02, pushed 2026-12-03)
docker buildx build --platform linux/amd64,linux/arm64 \
             --build-arg BUN_VERSION=1.4.5 \
             --build-arg NODE_VERSION=22.21.0 \
             --build-arg ALPINE_VERSION=3.22 \
             -t nathapp/node-bun:22.21.0-1.4.5-alpine --push .

docker buildx build --platform linux/amd64,linux/arm64 \
             --build-arg BUN_VERSION=1.4.5 \
             --build-arg NODE_VERSION=26.12.1 \
             --build-arg ALPINE_VERSION=3.24 \
             -t nathapp/node-bun:26.12.1-1.4.5-alpine --push .
