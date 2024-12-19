#!/bin/bash
source ${HOME}/scripts/tools.sh

# 变量来自于Jenkins构建传递
APP_NAME=${1#translator-}
PROJECT_NAME=translator/$APP_NAME
JAR_NAME=translator-$APP_NAME.jar

JAR_DIR=${HOME}/jars/$PROJECT_NAME
APP_DIR=${HOME}/app/$PROJECT_NAME

[ -d $JAR_DIR ] || mkdir -p $JAR_DIR

cd $JAR_DIR
download_repo_jar com.yunjivip $(basename -- $JAR_NAME .jar) 1.0-SNAPSHOT $JAR_NAME
[ $? -eq "0" ] || exit $?

if [ "$APP_NAME" == "ws-gateway" ]; then
  deploy-translator-ws-gateway.sh
  exit $?
fi

echo "Deploy APP_DIR: $APP_DIR, JAR_NAME: $JAR_NAME"

[ -d $JAR_DIR ] || mkdir -p $JAR_DIR
[ -d $APP_DIR/bak ] || mkdir -p $APP_DIR/bak
[ -f $APP_DIR/$JAR_NAME ] && cp $APP_DIR/$JAR_NAME $APP_DIR/bak/${JAR_NAME}_$(date +"%Y%m%d%H%M%S")

cd $APP_DIR
echo "Stopping service: $JAR_NAME"
start.sh stop $JAR_NAME

cp -f $JAR_DIR/$JAR_NAME .
echo "Starting service: $JAR_NAME"
start.sh start $JAR_NAME