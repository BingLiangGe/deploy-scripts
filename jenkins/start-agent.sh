#!/bin/bash
WORK_DIR="$HOME/tools/jenkins"
SECRET=77e255ad2ce7ea1646e2592fdb7a2b976d92c970ab0aa25a6bee3465187b843b
JNLP_URL=http://47.112.130.100:18080/computer/%E6%B5%8B%E8%AF%95%E9%A6%99%E6%B8%AF%2D81/jenkins-agent.jnlp

AGENT_JAR_URL=http://47.112.130.100:18080/jnlpJars/agent.jar
JAVA_BIN=$PWD/jdk11/bin

if [ ! -x $JAVA_BIN/java ]; then
   [ -d $PWD/jdk11 ] || mkdir $PWD/jdk11
   wget -O jdk11.tar.gz https://mirrors.huaweicloud.com/openjdk/11.0.2/openjdk-11.0.2_linux-x64_bin.tar.gz \
    && tar -zxf jdk11.tar.gz --strip-components=1 -C jdk11 \
    && rm -rf jdk11.tar.gz
fi

if [ ! -f $PWD/agent.jar ]; then
   curl -sO $AGENT_JAR_URL
fi


$JAVA_BIN/jps -l | grep agent.jar | awk '{print $1}' | xargs -r kill -9


nohup $JAVA_BIN/java -jar agent.jar \
  -jnlpUrl $JNLP_URL \
  -secret $SECRET \
  -workDir $WORK_DIR \
  > agent.log 2>&1 &

sleep 3

echo "Starting jenkins agent server"
