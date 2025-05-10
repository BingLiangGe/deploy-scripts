#!/bin/bash
# shellcheck disable=SC2215,SC2016

# 阿里云 docker 仓库配置参数
export DOCKER_USERNAME='dxcyou@163.com'
export DOCKER_PASSWORD='yj#13715296187$2021'
export DOCKER_REGISTRY="registry.cn-shenzhen.aliyuncs.com"
export DOCKER_NAMESPACE="yj_space"
export REGISTRY_PATH=$DOCKER_REGISTRY/$DOCKER_NAMESPACE
# 阿里云 docker 仓库登录
echo "$DOCKER_PASSWORD" | docker login --username="$DOCKER_USERNAME" "$DOCKER_REGISTRY" --password-stdin


PLATFORM=linux/amd64,linux/arm64
IMAGE_NAME=$REGISTRY_PATH/java_runtime

docker buildx rm multi-platform-builder || true
docker buildx create --name multi-platform-builder --driver docker-container --use

PROXY_ADDRESS=http://127.0.0.1:1087
export HTTP_PROXY=$PROXY_ADDRESS HTTPS_PROXY=$PROXY_ADDRESS
# 构建多架构镜像
docker buildx build --platform=${PLATFORM} \
  -t ${IMAGE_NAME}:latest --push .

# 构建多架构镜像 - 代理
#export PROXY_ADDRESS=http://192.168.1.12:10809
#export HTTP_PROXY=$PROXY_ADDRESS HTTPS_PROXY=$PROXY_ADDRESS
#docker buildx build --platform=${PLATFORM} \
# --driver-opt env.http_proxy=$PROXY_ADDRESS \
# --driver-opt env.https_proxy=$PROXY_ADDRESS \
#  -t ${IMAGE_NAME}:latest --push .
