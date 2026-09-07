# Unitree G1 Description — Docker

Dockerized ROS 2 setup for the **Unitree G1 humanoid robot**.

This repository provides:

* G1 robot description and TF publishing
* Conversion of Unitree `LowState` data to ROS 2 `/joint_states`
* ROS 2 Jazzy + Unitree ROS 2 dependencies inside Docker
* CycloneDDS support for communication with the G1

## How It Works

```text
Unitree G1
    │
    │ LowState
    ▼
lowstate_jointstate_bridge
    │
    │ /joint_states
    ▼
robot_state_publisher
    │
    │ TF
    ▼
G1 Robot Model
```

## Requirements

* Docker
* Docker Compose
* Unitree G1
* Network connection to the G1

## Usage

Clone the repository:

```bash
git clone https://github.com/it5meyash/Unitree_G1_Description_Docker.git
cd Unitree_G1_Description_Docker
```

Build the Docker image:

```bash
docker compose build
```

Start:

```bash
docker compose up
```

Or run in the background:

```bash
docker compose up -d
```

Stop:

```bash
docker compose down
```

## Check ROS 2 Topics

Inside a running container:

```bash
ros2 topic list
```

Check Unitree state:

```bash
ros2 topic echo /lf/lowstate
```

Check generated joint states:

```bash
ros2 topic echo /joint_states
```

## Main Components

```text
Dockerfile
docker-compose.yaml

g1_description/
├── g1_description/
│   └── lowstate_jointstate_bridge.py
└── launch/
    └── robot_state_publisher.launch.py
```

The repository is intended to provide a simple ROS 2 interface to the G1 robot state, which can then be used by other applications such as **RViz, Nav2, SLAM, MoveIt, and custom autonomy stacks**.
