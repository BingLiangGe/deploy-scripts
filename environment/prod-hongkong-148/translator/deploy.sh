#!/bin/bash
set -e

DEPLOY_NODE=$1
APP_NAME=$2
APP_DIR_NAME=translator
APP_DIR_PATH=app/$APP_DIR_NAME

is_first=0
APP_SERVERS=("192.168.0.43" "192.168.0.44") # 应用服务器

for server in "${APP_SERVERS[@]}" do
  if [ $is_first == 0 ]; then
    is_first=1
  else
    sleep 30
  fi

  ssh -i ssh_secret_key.pem root@$server "
    [ -d $APP_DIR_PATH ] || mkdir -p $APP_DIR_PATH
    rm -rf $APP_DIR_PATH/* && cd $APP_DIR_PATH
  "

  scp -i ssh_secret_key.pem -r \
  environment/$DEPLOY_NODE/$APP_DIR_NAME/env \
  environment/$DEPLOY_NODE/$APP_DIR_NAME/docker-compose.yml \
  root@$server:$APP_DIR_PATH

  ssh -i ssh_secret_key.pem root@$server "
    docker-compose up --pull always -d $APP_NAME
  "

  echo "Deploy translator-$APP_NAME success on server: $server"

  if [ "$APP_NAME" != "ws-gateway" ]; then
    break
  fi
done

