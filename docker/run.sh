#!/bin/bash
SCRIPT_DIR=$(cd $(dirname $0); pwd)

docker run -it --rm \
    --net=host \
    --ipc=host \
    --privileged \
    -v /dev:/dev \
    -v $SCRIPT_DIR/../:/ws \
    docker_spider \