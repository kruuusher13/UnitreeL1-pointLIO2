import os
from ament_index_python.packages import get_package_share_directory
from launch import LaunchDescription
from launch_ros.actions import Node

def generate_launch_description():
    config_path = '/root/ros2_ws/src/point_lio_ros2/config/unitree_l1.yaml'

    return LaunchDescription([
        # Foxglove Bridge (Visualizer)
        Node(
            package='foxglove_bridge',
            executable='foxglove_bridge',
            name='foxglove_bridge',
            parameters=[{'port': 8765, 'send_buffer_limit': 10000000}],
            output='screen'
        ),

        # PointLIO
        Node(
            package='point_lio',
            executable='pointlio_mapping',
            name='point_lio_mapping',
            output='screen',
            parameters=[config_path],
            # Remapping 
            remappings=[
                ('/livox/lidar', '/utlidar/cloud'),
                ('/livox/imu', '/utlidar/imu')
            ]
        )
    ])