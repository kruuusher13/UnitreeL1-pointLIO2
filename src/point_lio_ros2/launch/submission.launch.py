import os
from ament_index_python.packages import get_package_share_directory
from launch import LaunchDescription
from launch_ros.actions import Node

def generate_launch_description():
    config_path = os.path.join(get_package_share_directory('point_lio'), 'config', 'unitree_l1.yaml')
    return LaunchDescription([
        Node(
            package='point_lio',
            executable='pointlio_mapping',
            name='point_lio_mapping',
            output='screen',
            parameters=[config_path],
            remappings=[('/livox/lidar', '/utlidar/cloud'), ('/livox/imu', '/utlidar/imu')]
        )
    ])