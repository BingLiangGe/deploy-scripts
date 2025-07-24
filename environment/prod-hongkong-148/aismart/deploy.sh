#!/bin/bash
set -e

DEPLOY_NODE=$1
APP_DIR_NAME=aismart
APP_DIR_PATH=app/$APP_DIR_NAME
APP_SERVER=192.168.0.43

chmod 600 ../ssh_secret_key.pem

ssh -i ../ssh_secret_key.pem root@$APP_SERVER "
    [ ! -d $APP_DIR_PATH ] || mkdir -p $APP_DIR_PATH
    rm -rf $APP_DIR_PATH/* || true
  "

scp -i ../ssh_secret_key.pem -r \
  env \
  docker-compose.yml \
  root@$APP_SERVER:$APP_DIR_PATH

ssh -i ../ssh_secret_key.pem root@$APP_SERVER "
    cd $APP_DIR_PATH
    docker-compose up --pull always -d
    docker image prune -f
  "
