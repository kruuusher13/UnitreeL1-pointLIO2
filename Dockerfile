FROM ros:humble

# Install Dependencies
RUN apt-get update && apt-get install -y \
    python3-colcon-common-extensions \
    python3-rosdep \
    git \
    wget \
    ros-humble-foxglove-bridge \
    ros-humble-pcl-conversions \
    ros-humble-pcl-ros \
    ros-humble-std-srvs \
    ros-humble-geometry-msgs \
    ros-humble-sensor-msgs \
    ros-humble-nav-msgs \
    ros-humble-tf2-geometry-msgs \
    ros-humble-tf2-eigen \
    libgoogle-glog-dev \
    && rm -rf /var/lib/apt/lists/*

# Setup Workspace
WORKDIR /root/ros2_ws
COPY src ./src

# Build 
RUN . /opt/ros/humble/setup.sh && colcon build --symlink-install

# Entrypoint
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh
ENTRYPOINT ["/entrypoint.sh"]

CMD ["bash"]