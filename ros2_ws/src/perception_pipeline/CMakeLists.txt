cmake_minimum_required(VERSION 3.16)
project(perception_pipeline)

if(NOT CMAKE_CXX_STANDARD)
  set(CMAKE_CXX_STANDARD 17)
endif()

find_package(ament_cmake REQUIRED)
find_package(rclcpp REQUIRED)
find_package(sensor_msgs REQUIRED)
find_package(vision_msgs REQUIRED)
find_package(cv_bridge REQUIRED)

# TODO (Milestone 3): 啟用 CUDA 語言並連結自寫 kernel
# enable_language(CUDA)
# find_package(CUDAToolkit REQUIRED)

add_executable(perception_node src/perception_node.cpp)
ament_target_dependencies(perception_node
  rclcpp sensor_msgs vision_msgs cv_bridge)
target_include_directories(perception_node PRIVATE include)

install(TARGETS perception_node DESTINATION lib/${PROJECT_NAME})
install(DIRECTORY launch config DESTINATION share/${PROJECT_NAME})

ament_package()
