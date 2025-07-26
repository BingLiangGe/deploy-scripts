#!/bin/bash
set -e

DEPLOY_NODE=$1
APP_NAME=$2
APP_DIR_NAME=translation-manager
APP_DIR_PATH=$HOME/app/$APP_DIR_NAME

[ -d $APP_DIR_PATH ] || mkdir -p $APP_DIR_PATH
find $APP_DIR_PATH -mindepth 1 -exec rm -rf {} +
mkdir -p $APP_DIR_PATH/env
cp -r env docker-compose.yml $APP_DIR_PATH

cd $APP_DIR_PATH
docker-compose up --pull always -d translation-manager-$APP_NAME
