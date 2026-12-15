#!/bin/bash
set -eo pipefail

source "/opt/ros/$ROS_DISTRO/setup.bash"
source /opt/orbbec/install/setup.bash

exec "$@"
