from launch import LaunchDescription
from launch_ros.actions import Node
from ament_index_python.packages import get_package_share_directory
import os


def generate_launch_description():
    config = os.path.join(
        get_package_share_directory("perception_pipeline"),
        "config",
        "perception.yaml",
    )
    return LaunchDescription([
        Node(
            package="perception_pipeline",
            executable="perception_node",
            name="perception_node",
            parameters=[config],
            output="screen",
        ),
    ])
