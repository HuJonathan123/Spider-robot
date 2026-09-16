#!/bin/bash
SCRIPT_DIR=$(cd $(dirname $0); pwd)

docker build -t docker_spider $SCRIPT_DIR