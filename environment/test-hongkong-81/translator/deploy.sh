#!/bin/bash
set -e

DEPLOY_NODE=$1
APP_NAME=$2
APP_DIR=translator

rm -rf ~/app/$APP_DIR/* && cd ~/app/$APP_DIR
cp -r /var/jenkins/workspace/$APP_NAME/environment/$DEPLOY_NODE/$APP_NAME/* ~/app/$APP_DIR
docker-compose up --pull always -d $APP_NAME
