# 第一阶段：构建前端静态资源
FROM node:18-alpine as builder
ARG CONFIG_NAME
ENV NODE_OPTIONS="--max-old-space-size=4096"
RUN sed -i 's/dl-cdn.alpinelinux.org/mirrors.aliyun.com/g' /etc/apk/repositories && \
  apk add --no-cache python3 py3-pip py3-setuptools make g++ bash && \
  ln -sf python3 /usr/bin/python && \
  pip3 install --upgrade pip setuptools wheel

WORKDIR /app
COPY . .
RUN npm install --registry=https://registry.npmmirror.com
RUN npm run build:${CONFIG_NAME}

# 第二阶段：用 nginx 运行构建好的静态资源
FROM nginx:latest
MAINTAINER mike <mail.mikejoe@qq.com>
RUN rm -rf /usr/share/nginx/html/*

COPY --from=builder /app/dist/  /usr/share/nginx/html
COPY --from=builder /app/deploy-scripts/app/aigsm-desktop/nginx.conf /etc/nginx/conf.d/default.conf

WORKDIR /usr/share/nginx/html
