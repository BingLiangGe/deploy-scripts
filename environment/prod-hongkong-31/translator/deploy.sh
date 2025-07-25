#!/bin/bash
set -e

SERVER=192.168.0.30
IDENTITY_FILE=../ssh_secret_key.pem
DEPLOY_NODE=$1
APP_NAME=$2
APP_DIR_NAME=translator
APP_DIR_PATH=$HOME/app/$APP_DIR_NAME

chmod 600 $IDENTITY_FILE

# 部署主服务器 192.168.0.30
ssh -i $IDENTITY_FILE root@$SERVER "
    [ -d $APP_DIR_PATH ] || mkdir -p $APP_DIR_PATH
    find $APP_DIR_PATH -mindepth 1 -exec rm -rf {} +
"
scp -i $IDENTITY_FILE -r env docker-compose.yml root@$SERVER:$APP_DIR_PATH

ssh -i $IDENTITY_FILE root@$SERVER "
    cd $APP_DIR_PATH
    docker-compose up --pull always -d $APP_NAME
    docker image prune -f
"

echo "Deploy translator-$APP_NAME success on server: $SERVER"

# 部署ws从服务器 192.168.0.31（当前执行机器）
if [ "$APP_NAME" == "ws-gateway" ]; then
  echo "Wait ws-gateway starting ......"
  sleep 30

  [ -d $APP_DIR_PATH ] || mkdir -p $APP_DIR_PATH
  find $APP_DIR_PATH -mindepth 1 -exec rm -rf {} +
  mkdir -p $APP_DIR_PATH/env
  cp env/env-ws-gateway $APP_DIR_PATH/env
  cp docker-compose.yml $APP_DIR_PATH

  cd $APP_DIR_PATH
  docker-compose up --pull always -d $APP_NAME
  docker image prune -f
  echo "Deploy translator-$APP_NAME success on server: 192.168.0.31"
fi

