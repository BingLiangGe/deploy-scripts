#!/bin/bash
set -e

DEPLOY_NODE=$1
APP_NAME=$2
APP_DIR=translator

rm -rf ~/app/$APP_DIR/* && cd ~/app/$APP_DIR
cp -r /var/jenkins/workspace/$APP_DIR/environment/$DEPLOY_NODE/$APP_DIR/* ~/app/$APP_DIR
rm -rf ~/app/$APP_DIR/deploy.sh

docker-compose up --pull always -d $APP_NAME
