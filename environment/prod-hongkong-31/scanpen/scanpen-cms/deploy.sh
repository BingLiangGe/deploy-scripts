#!/bin/bash
set -e

DEPLOY_NODE=$1
APP_DIR_NAME=scanpen/scanpen-cms
APP_DIR_PATH=$HOME/app/$APP_DIR_NAME

[ -d $APP_DIR_PATH ] || mkdir -p $APP_DIR_PATH
find $APP_DIR_PATH -mindepth 1 -exec rm -rf {} +
cp docker-compose.yml $APP_DIR_PATH

cd $APP_DIR_PATH
docker-compose up --pull always -d
