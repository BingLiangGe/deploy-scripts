#!/bin/bash
unset http_proxy https_proxy no_porxy

JENKINS_URL=http://jks.hezehai.com:2222
JENKINS_AGENT_NAME=dev-company-internal
JENKINS_SECRET=ed5e52a033b79a16a971c7e10bce02507581f88595581553072ddf63a302dbee

JENKINS_AGENT_WORKDIR="$HOME/tools/jenkins"
JENKINS_AGENT_JAR_URL=$JENKINS_URL/jnlpJars/agent.jar
JAVA_BIN=$PWD/jdk11/bin

if [ ! -x $JAVA_BIN/java ]; then
   [ -d $PWD/jdk11 ] || mkdir $PWD/jdk11
   wget -O jdk11.tar.gz https://mirrors.huaweicloud.com/openjdk/11.0.2/openjdk-11.0.2_linux-x64_bin.tar.gz \
    && tar -zxf jdk11.tar.gz --strip-components=1 -C jdk11 \
    && rm -rf jdk11.tar.gz
fi

if [ ! -f $PWD/agent.jar ]; then
   curl -sO $JENKINS_AGENT_JAR_URL
fi

$JAVA_BIN/jps -l | grep agent.jar | awk '{print $1}' | xargs -r kill -9

nohup $JAVA_BIN/java -jar agent.jar \
  -url $JENKINS_URL \
  -secret $JENKINS_SECRET \
  -name "$JENKINS_AGENT_NAME" \
  -workDir "$JENKINS_AGENT_WORKDIR" \
  > agent.log 2>&1 &

sleep 3

echo "Starting jenkins agent server"
