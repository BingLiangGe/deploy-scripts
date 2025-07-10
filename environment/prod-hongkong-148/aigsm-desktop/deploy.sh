#!/bin/bash
set -e

APP_NAME=aigsm-desktop
IMAGE_NAME=registry.cn-shenzhen.aliyuncs.com/yj_space/$APP_NAME
DEPLOY_PATH=$HOME/nginx/html/aismart/$APP_NAME

[ -d $DEPLOY_PATH ] || mkdir -p $DEPLOY_PATH
docker pull $IMAGE_NAME
docker create -t --name $APP_NAME $IMAGE_NAME
rm -rf $DEPLOY_PATH/*
docker cp $APP_NAME:/usr/share/nginx/html/dist/. $DEPLOY_PATH
docker rm $APP_NAME && docker rmi $IMAGE_NAME
