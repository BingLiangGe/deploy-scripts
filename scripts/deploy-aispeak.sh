#!/bin/bash
source ${HOME}/scripts/tools.sh

PROJECT_NAME=aispeak
JAR_NAME=ai-smart-app-api.jar

JAR_DIR=${HOME}/jars/$PROJECT_NAME
APP_DIR=${HOME}/app/$PROJECT_NAME

echo "Deploy APP_DIR: $APP_DIR, JAR_NAME: $JAR_NAME"

[ -d $JAR_DIR ] || mkdir -p $JAR_DIR
[ -d $APP_DIR/bak ] || mkdir -p $APP_DIR/bak
[ -f $APP_DIR/$JAR_NAME ] && cp $APP_DIR/$JAR_NAME $APP_DIR/bak/${JAR_NAME}_$(date +"%Y%m%d%H%M%S")

cd $JAR_DIR
download_repo_jar com.yunji.cloud.smart $(basename -- $JAR_NAME .jar) 1.0-SNAPSHOT $JAR_NAME

[ $? -eq "0" ] || exit $?

cd $APP_DIR
echo "Stopping service: $JAR_NAME"
start.sh stop $JAR_NAME

cp -f $JAR_DIR/$JAR_NAME .
echo "Starting service: $JAR_NAME"
start.sh start $JAR_NAME