#!/bin/bash
unset JAVA_OPTS
source $HOME/scripts/app_profile.sh
[ -e app_profile.sh ] && source $PWD/app_profile.sh

BASE_URL=$PWD
JAR_NAME=$2

if [ ! -f "$JAR_NAME" ]; then
   echo "请提供一个jar文件进行操作"
   exit 1
fi
APP_NAME=$(basename -- $JAR_NAME .jar)
JAVA_OPTS="$JAVA_OPTS -XX:+HeapDumpOnOutOfMemoryError -XX:HeapDumpPath=$BASE_URL/logs -XX:+PrintGCDetails -Xloggc:$BASE_URL/logs/gc.log"

#使用说明，用来提示输入参数
usage() {
    echo "Usage: sh 脚本名.sh [start|stop|restart|status] app.jar"
    exit 1
}

#检查程序是否在运行
is_exist(){
  pid=`ps -ef|grep java|grep $APP_NAME|grep -v grep|awk '{print $2}' `
  #如果不存在返回1，存在返回0
  if [ -z "${pid}" ]; then
   return 1
  else
    return 0
  fi
}

#启动方法
start(){
  is_exist
  if [ $? -eq "0" ]; then
    echo "${APP_NAME} is already running. pid=${pid} ."
  else
    echo "JAVA_OPTS: $JAVA_OPTS"
    nohup java $JAVA_OPTS -jar $APP_NAME.jar > /dev/null 2>&1 &
    sleep 1
    echo "${APP_NAME} start success"
  fi
}

#停止方法
stop(){
  is_exist
  if [ $? -eq "0" ]; then
    echo "${APP_NAME} is running, kill it, pid is ${pid}"
    kill -9 $pid
  else
    echo "${APP_NAME} is not running"
  fi
}

#输出���行状态
status(){
  is_exist
  if [ $? -eq "0" ]; then
    echo "${APP_NAME} is running. Pid is ${pid}"
  else
    echo "${APP_NAME} is NOT running."
  fi
}

#重启
restart(){
  stop
  start
}

#根据输入参数，选择执行对应方法，不输入则执行使用说明
case "$1" in
  "start")
    start
    ;;
  "stop")
    stop
    ;;
  "status")
    status
    ;;
  "restart")
    restart
    ;;
  *)
    usage
    ;;
esac
