// perception_node: ROS 2 感知管線主節點 (骨架)
//
// 資料流: 訂閱影像 -> 前處理 -> 推論 -> 發布偵測 + 延遲統計
// Milestone 2: 先用 OpenCV 前處理 + 假推論，量基準延遲
// Milestone 3: 前處理換成自寫 CUDA kernel
// Milestone 4: 接上 TensorRT 後端

#include <chrono>
#include <memory>
#include <string>

#include "rclcpp/rclcpp.hpp"
#include "sensor_msgs/msg/image.hpp"
#include "vision_msgs/msg/detection2_d_array.hpp"

class PerceptionNode : public rclcpp::Node {
 public:
  PerceptionNode() : Node("perception_node") {
    // 參數: 全部走參數檔，不寫死 (config/perception.yaml)
    model_path_ = declare_parameter<std::string>("model_path", "");
    input_topic_ = declare_parameter<std::string>("input_topic", "/camera/image_raw");
    backend_name_ = declare_parameter<std::string>("backend", "tensorrt");
    precision_ = declare_parameter<std::string>("precision", "fp16");
    input_width_ = declare_parameter<int>("input_width", 640);
    input_height_ = declare_parameter<int>("input_height", 640);
    stats_interval_sec_ = declare_parameter<double>("stats_interval_sec", 5.0);

    sub_ = create_subscription<sensor_msgs::msg::Image>(
        input_topic_, rclcpp::QoS(1).reliable(),
        [this](const sensor_msgs::msg::Image::SharedPtr msg) { onImage(msg); });

    pub_ = create_publisher<vision_msgs::msg::Detection2DArray>(
        "/perception/detections", 10);

    RCLCPP_INFO(get_logger(), "perception_node up. backend=%s precision=%s input=%s",
                backend_name_.c_str(), precision_.c_str(), input_topic_.c_str());
    // TODO: 依 backend_name_ 建立 InferenceBackend 並 load(model_path_)
  }

 private:
  void onImage(const sensor_msgs::msg::Image::SharedPtr msg) {
    const auto t0 = std::chrono::steady_clock::now();

    // TODO Milestone 2: OpenCV 前處理 (resize + 色彩轉換 + normalize)
    // TODO Milestone 3: 改呼叫 CUDA kernel，結果直接進推論輸入緩衝
    // TODO Milestone 4: backend_->infer(...) + NMS 後處理

    vision_msgs::msg::Detection2DArray out;
    out.header = msg->header;
    pub_->publish(out);

    const auto t1 = std::chrono::steady_clock::now();
    const double ms =
        std::chrono::duration<double, std::milli>(t1 - t0).count();
    // TODO: 累積延遲樣本，定期輸出 p50/p95/p99 (量測是管線的一部分)
    RCLCPP_DEBUG(get_logger(), "frame latency: %.2f ms", ms);
  }

  std::string model_path_, input_topic_, backend_name_, precision_;
  int input_width_, input_height_;
  double stats_interval_sec_;
  rclcpp::Subscription<sensor_msgs::msg::Image>::SharedPtr sub_;
  rclcpp::Publisher<vision_msgs::msg::Detection2DArray>::SharedPtr pub_;
};

int main(int argc, char** argv) {
  rclcpp::init(argc, argv);
  rclcpp::spin(std::make_shared<PerceptionNode>());
  rclcpp::shutdown();
  return 0;
}
