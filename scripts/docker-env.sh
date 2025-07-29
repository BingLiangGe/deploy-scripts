#!/bin/bash

# 阿里云 docker 仓库配置参数
export DOCKER_USERNAME='dxcyou@163.com'
export DOCKER_PASSWORD='yj#13715296187$2021'
export DOCKER_REGISTRY=registry.cn-shenzhen.aliyuncs.com
export DOCKER_NAMESPACE=yj_space
export REGISTRY_PATH=$DOCKER_REGISTRY/$DOCKER_NAMESPACE/
# 阿里云 docker 仓库登录
echo $DOCKER_PASSWORD | docker login --username=$DOCKER_USERNAME $DOCKER_REGISTRY --password-stdin
