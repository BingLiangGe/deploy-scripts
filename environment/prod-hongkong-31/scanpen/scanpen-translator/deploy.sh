#!/bin/bash
set -e

SERVER=192.168.0.30
IDENTITY_FILE=../../ssh_secret_key.pem
DEPLOY_NODE=$1
APP_NAME=$2
APP_DIR_NAME=scanpen/scanpen-translator
APP_DIR_PATH=$HOME/app/$APP_DIR_NAME

chmod 600 $IDENTITY_FILE

ssh -i $IDENTITY_FILE root@$SERVER "
    [ -d $APP_DIR_PATH ] || mkdir -p $APP_DIR_PATH
    find $APP_DIR_PATH -mindepth 1 -exec rm -rf {} +
"

scp -i $IDENTITY_FILE -r \
  env \
  docker-compose.yml \
  root@$SERVER:$APP_DIR_PATH

ssh -i $IDENTITY_FILE root@$SERVER "
    cd $APP_DIR_PATH
    docker-compose up --pull always -d scanpen-translator-$APP_NAME
    docker image prune -f
"
