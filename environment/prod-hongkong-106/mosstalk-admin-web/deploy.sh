#!/bin/bash
set -e

APP_NAME=mosstalk-admin-web
IMAGE_NAME=registry.cn-shenzhen.aliyuncs.com/yj_space/$APP_NAME

docker pull $IMAGE_NAME
docker create -t --name $APP_NAME $IMAGE_NAME
rm -rf $HOME/nginx/html/aismart/admin/*
docker cp $APP_NAME:/usr/share/nginx/html/dist/. $HOME/nginx/html/aismart/admin
docker rm $APP_NAME && docker rmi $IMAGE_NAME
