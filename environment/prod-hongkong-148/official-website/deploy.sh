#!/bin/bash
set -e

APP_NAME=official-website
APP_DIR_PATH=$HOME/app/$APP_NAME

[ ! -d $APP_DIR_PATH ] || mkdir -p $APP_DIR_PATH
find $APP_DIR_PATH -mindepth 1 -exec rm -rf {} +
cp -r * $APP_DIR_PATH
rm -rf $APP_DIR_PATH/deploy.sh

cd $APP_DIR_PATH
docker-compose up --pull always -d
