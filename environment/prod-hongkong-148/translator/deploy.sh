#!/bin/bash
set -e

DEPLOY_NODE=$1
APP_NAME=$2
APP_DIR_NAME=translator
APP_DIR_PATH=app/$APP_DIR_NAME

is_first=0
APP_SERVERS=("192.168.0.43" "192.168.0.44") # 应用服务器

chmod 600 ../ssh_secret_key.pem

for server in "${APP_SERVERS[@]}"; do
  if [ $is_first -eq 0 ]; then
    is_first=1
  else
    echo "Wait ws-gateway starting ......"
    sleep 30
  fi

  ssh -i ../ssh_secret_key.pem root@$server "
    [ -d $APP_DIR_PATH ] || mkdir -p $APP_DIR_PATH
    rm -rf $APP_DIR_PATH/*
  "

  scp -i ../ssh_secret_key.pem -r \
  env \
  docker-compose.yml \
  root@$server:$APP_DIR_PATH

  ssh -i ../ssh_secret_key.pem root@$server "
    cd $APP_DIR_PATH
    [ -e $HOME/scripts/app.env ] && source $HOME/scripts/app.env
    docker-compose up --pull always -d $APP_NAME
    docker image prune -f
  "

  echo "Deploy translator-$APP_NAME success on server: $server"

  if [ "$APP_NAME" != "ws-gateway" ]; then
    break
  fi
done

