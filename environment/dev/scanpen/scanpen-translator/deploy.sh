#!/bin/bash
set -e

DEPLOY_NODE=$1
APP_NAME=$2
APP_DIR_NAME=scanpen/scanpen-translator
APP_DIR_PATH=$HOME/app/$APP_DIR_NAME

[ ! -d $APP_DIR_PATH ] || mkdir -p $APP_DIR_PATH
find $APP_DIR_PATH -mindepth 1 -exec rm -rf {} +
cp -r * $APP_DIR_PATH
rm -rf $APP_DIR_PATH/deploy.sh

cd $APP_DIR_PATH
docker-compose up --pull always -d scanpen-translator-$APP_NAME
