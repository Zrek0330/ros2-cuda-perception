 GPU型號(目前的硬體是來自我的筆電4060 GEFORCE RTX)確認後釘住 CUDA / TensorRT / ROS 2 版本組合
FROM ros:jazzy-ros-base-noble

# 開發工具(目前安裝的套件)
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential cmake git python3-pip \
    ros-jazzy-vision-msgs ros-jazzy-cv-bridge \
    && rm -rf /var/lib/apt/lists/*

# TODO: 安裝 CUDA toolkit 與 TensorRT（依最終版本組合調整）
# 參考資料: https://docs.nvidia.com/cuda/cuda-installation-guide-linux/

WORKDIR /workspace
COPY ros2_ws /workspace/ros2_ws
COPY cuda_kernels /workspace/cuda_kernels

# 建置 ROS 2 workspace
# RUN cd /workspace/ros2_ws && . /opt/ros/jazzy/setup.sh && colcon build

CMD ["bash"]
