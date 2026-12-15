FROM ros:jazzy-ros-base

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    python3-rosdep \
    && if [ ! -e /etc/ros/rosdep/sources.list.d/20-default.list ]; then rosdep init; fi \
    && rosdep update --rosdistro "$ROS_DISTRO" \
    && rm -rf /var/lib/apt/lists/*

COPY orbbec_camera/package.xml /tmp/rosdeps/orbbec_camera/package.xml
COPY orbbec_camera_msgs/package.xml /tmp/rosdeps/orbbec_camera_msgs/package.xml
COPY orbbec_description/package.xml /tmp/rosdeps/orbbec_description/package.xml

RUN apt-get update \
    && rosdep install --from-paths /tmp/rosdeps --ignore-src --rosdistro "$ROS_DISTRO" \
       --dependency-types exec -y \
    && rm -rf /var/lib/apt/lists/*

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    cmake \
    git \
    python3-colcon-common-extensions \
    && rosdep install --from-paths /tmp/rosdeps --ignore-src --rosdistro "$ROS_DISTRO" -y \
    && rm -rf /var/lib/apt/lists/*

RUN apt-get update && apt-get install -y --no-install-recommends sudo \
    && rm -rf /var/lib/apt/lists/* \
    && echo 'ubuntu ALL=(root) NOPASSWD:ALL' > /etc/sudoers.d/ubuntu \
    && chmod 0440 /etc/sudoers.d/ubuntu \
    && mkdir -p /home/ubuntu/colcon_ws/src \
    && chown -R ubuntu:ubuntu /home/ubuntu/colcon_ws

RUN sudo -u ubuntu rosdep update --rosdistro "$ROS_DISTRO" \
    && echo 'source /opt/ros/${ROS_DISTRO}/setup.bash' >> /home/ubuntu/.bashrc

WORKDIR /opt/orbbec
COPY orbbec_camera src/OrbbecSDK_ROS2/orbbec_camera
COPY orbbec_camera_msgs src/OrbbecSDK_ROS2/orbbec_camera_msgs
COPY orbbec_description src/OrbbecSDK_ROS2/orbbec_description
RUN . "/opt/ros/$ROS_DISTRO/setup.sh" \
    && MAKEFLAGS=-j2 colcon build --merge-install --parallel-workers 2 \
       --event-handlers console_direct+ \
       --cmake-args -DCMAKE_BUILD_TYPE=Release -DINSTALL_UDEV_RULES=OFF

COPY .devcontainer/workspace_entrypoint.sh /workspace_entrypoint.sh
ENTRYPOINT ["/bin/bash", "/workspace_entrypoint.sh"]
CMD ["ros2", "launch", "orbbec_camera", "femto_bolt.launch.py"]
