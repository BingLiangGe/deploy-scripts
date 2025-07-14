# 第一阶段：构建前端静态资源
FROM node:18-slim as builder
ARG CONFIG_NAME
ENV NODE_OPTIONS="--max-old-space-size=4096"
ENV npm_config_registry=https://registry.npmmirror.com \
    npm_config_disturl=https://npmmirror.com/mirrors/node \
    npm_config_runtime=node \
    npm_config_build_from_source=true

RUN echo "deb http://mirrors.aliyun.com/debian bookworm main contrib non-free" > /etc/apt/sources.list && \
    echo "deb http://mirrors.aliyun.com/debian bookworm-updates main contrib non-free" >> /etc/apt/sources.list && \
    echo "deb http://mirrors.aliyun.com/debian-security bookworm-security main contrib non-free" >> /etc/apt/sources.list

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential python3 python3-pip libusb-1.0-0-dev libudev-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY . .
RUN npm install --loglevel verbose
RUN npm run build:$CONFIG_NAME

# 第二阶段：用 nginx 运行构建好的静态资源
FROM nginx:latest
MAINTAINER mike <mail.mikejoe@qq.com>
RUN rm -rf /usr/share/nginx/html/*

COPY --from=builder /app/dist  /usr/share/nginx/html
COPY --from=builder /app/deploy-scripts/app/aigsm-desktop/nginx.conf /etc/nginx/conf.d/default.conf

WORKDIR /usr/share/nginx/html
