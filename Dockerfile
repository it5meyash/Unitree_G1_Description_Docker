# Build stage
FROM ghcr.io/sloretz/ros:jazzy-ros-core AS build_stage

# Install build dependencies
RUN apt-get update && apt-get install -y \
    build-essential \
    cmake \
    python3-colcon-common-extensions \
    git \
    python3-rosdep \  
    ros-jazzy-rmw-cyclonedds-cpp \
    ros-jazzy-rosidl-generator-dds-idl \
    libyaml-cpp-dev \
    && rm -rf /var/lib/apt/lists/*

# Clone the repositories for the project
WORKDIR /ros2_ws/src
COPY ./g1_description ./g1_description

# Use /bin/bash for the next RUN command
SHELL ["/bin/bash", "-c"]

# Build the workspace
WORKDIR /ros2_ws
RUN source /ros_entrypoint.sh && colcon build

# Clone and build unitree_ros2 message packages
WORKDIR /
RUN git clone https://github.com/unitreerobotics/unitree_ros2.git && cd unitree_ros2/cyclonedds_ws && source /ros_entrypoint.sh && colcon build

# Runtime stage
FROM ghcr.io/sloretz/ros:jazzy-ros-core

RUN echo "deb [trusted=yes] https://github.com/qiayuanl/unitree_buildfarm/raw/noble-jazzy-arm64/ ./" | tee /etc/apt/sources.list.d/qiayuanl_unitree_buildfarm.list && \
    apt-get update && apt-get install -y \
    ros-jazzy-unitree-description \
    ros-jazzy-realsense2-description \
    ros-jazzy-robot-state-publisher \
    ros-jazzy-joint-state-publisher \
    ros-jazzy-rmw-cyclonedds-cpp \
    ros-jazzy-rosidl-generator-dds-idl \
    && rm -rf /var/lib/apt/lists/*

# Copy the build artifacts from the build stage
COPY --from=build_stage /ros2_ws /ros2_ws
COPY --from=build_stage /unitree_ros2/cyclonedds_ws /unitree_ros2/cyclonedds_ws

# Set the entrypoint for the runtime container
ENTRYPOINT [ "/ros_entrypoint.sh" ]
CMD [ "bash" ]
