#!/bin/bash
set -e

DEPLOY_NODE=$1
APP_NAME=$2
APP_DIR_NAME=translator
APP_DIR_PATH=$HOME/app/$APP_DIR_NAME

# 部署主服务器 prod-hongkong-106
[ ! -d $APP_DIR_PATH ] || mkdir -p $APP_DIR_PATH
find $APP_DIR_PATH -mindepth 1 -exec rm -rf {} +
cp -r \
env \
docker-compose.yml \
$APP_DIR_PATH

cd $APP_DIR_PATH
docker-compose up --pull always -d $APP_NAME

echo "Deploy translator-$APP_NAME success on server: prod-hongkong-106"

# 部署ws从服务器 47.89.21.2
WS_SLAVE_SERVER=47.89.21.2
APP_DIR_PATH=$HOME/app/ws-gateway
if [ "$APP_NAME" == "ws-gateway" ]; then
  echo "Wait ws-gateway starting ......"
  sleep 30

  ssh root@$WS_SLAVE_SERVER "
      cd $APP_DIR_PATH
      docker-compose up --pull always -d $APP_NAME
      docker image prune -f
    "
  echo "Deploy translator-$APP_NAME success on server: $WS_SLAVE_SERVER"
fi

