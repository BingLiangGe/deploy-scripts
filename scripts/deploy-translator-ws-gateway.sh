#!/bin/bash
# shellcheck disable=SC2164,SC2086,SC2120
JAR_DIR=${HOME}/jars/translator/ws-gateway
SOURCE_JAR_NAME=translator-ws-gateway.jar

backup() {
  local APP_DIR=$1
  echo "Deploy APP_DIR: $APP_DIR, JAR_NAME: $JAR_NAME"
  [ -d $APP_DIR/bak ] || mkdir -p $APP_DIR/bak
  [ -f $APP_DIR/$JAR_NAME ] && cp $APP_DIR/$JAR_NAME $APP_DIR/bak/${JAR_NAME}_$(date +"%Y%m%d%H%M%S")
}

deploy() {
  local APP_DIR=$1
  backup $APP_DIR

  cd $APP_DIR
  echo "Stopping service: $JAR_NAME"
  start.sh stop $JAR_NAME

  cp -f $JAR_DIR/$SOURCE_JAR_NAME .
  echo "Starting service: $JAR_NAME"
  start.sh start $JAR_NAME
}

JAR_NAME=translator-ws-gateway.jar
echo "==> Deploy cluster 1, $JAR_NAME"
deploy ${HOME}/app/translator/ws-gateway

[ $? -eq "0" ] || exit $?

JAR_NAME=translator-ws-gateway-cluster1.jar
echo "==> Deploy cluster 2, $JAR_NAME"
deploy ${HOME}/app/translator/ws-gateway-cluster1



