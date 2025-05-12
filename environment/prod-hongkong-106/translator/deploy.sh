#!/bin/bash
set -e

DEPLOY_NODE=$1
APP_NAME=$2
APP_DIR_NAME=translator
APP_DIR_PATH=$HOME/app/$APP_DIR_NAME

[ -d $APP_DIR_PATH ] || mkdir -p $APP_DIR_PATH
rm -rf $APP_DIR_PATH/* && cd $APP_DIR_PATH
cp -r /var/jenkins/workspace/$APP_DIR_NAME/environment/$DEPLOY_NODE/$APP_DIR_NAME/* $APP_DIR_PATH
rm -rf $APP_DIR_PATH/deploy.sh

docker-compose up --pull always -d $APP_NAME
