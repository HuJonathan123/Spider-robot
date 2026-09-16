# Task 03: 模擬相機與垃圾偵測

## 目的

在 ROSBug Gazebo 模型上新增 simulated RGB/RGB-D camera，建立可重現的垃圾場景與 ROS 2 YOLO detector。相機與 YOLO 不是 ROSBug 原生功能，需以獨立 package 接入。

## Phase 3.1: 影像資料擷取

### 動作

- 在 URDF/Gazebo model 加入 camera link 與 sensor plugin。
- 發布 `/camera/color/image_raw`、`/camera/aligned_depth_to_color/image_raw`、`/camera/color/camera_info`。
- 用 simulation time 及 message header 確認 RGB/depth 同步。

## Phase 3.2: YOLO 推理

### 動作

- 先使用可在開發機執行的 YOLOv8n 或 YOLO11n ROS 2 node，之後再選擇 ONNX/TensorRT。
- 對 RGB frame 執行推理，產生 class、confidence、bbox。

```yaml
classes:
  - bottle
  - can
  - plastic_bag
  - wrapper
```

## Phase 3.3: 偵測結果過濾

- 移除 confidence 過低的 bbox。
- 移除 bbox 太小或深度無效的結果。
- 先以最近物件作為下一個 target，並保留全部 detections 給 UI。

```yaml
detection_filter:
  min_confidence: 0.6
  min_bbox_area_px: 200
  max_depth_m: 2.0
```

## Phase 3.4: 發布偵測資料

```yaml
publish:
  - /trash/detections
  - /trash/detections_2d

detection:
  id: det_0001
  class_name: bottle
  confidence: 0.91
  bbox: {x_min: 320, y_min: 180, x_max: 410, y_max: 295}
  depth_m: 0.82
  frame_id: camera_color_optical_frame
```
