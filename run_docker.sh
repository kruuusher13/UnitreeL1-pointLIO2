#!/bin/bash

# Build the Docker Image
echo "Building Submission Image..."
docker build -t pointlio_humble --load .

# Run the Container
echo "------------------------------------------------"
echo "Container Starting..."
echo "To run Demo (Mac/Foxglove):   ros2 launch point_lio bringup.launch.py"
echo "To run Submission (Standard): ros2 launch point_lio_ros2 submission.launch.py"
echo "To play data:                 ros2 bag play /root/bags/wfc_lidar --storage sqlite3 --read-ahead-queue-size 5000"
echo "To kill floxglove bridge      pkill -9 foxglove_bridge"
echo "------------------------------------------------"

docker run -it --rm \
    -p 8765:8765 \
    -v $(pwd)/bags:/root/bags \
    pointlio_humble

# ros2 launch point_lio bringup.launch.py & sleep 5 ros2 bag play /root/bags/wfc_lidar --storage sqlite3 --read-ahead-queue-size 5000