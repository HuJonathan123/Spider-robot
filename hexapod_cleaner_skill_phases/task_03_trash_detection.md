# Task 03: 垃圾偵測

## 目的

使用 RealSense RGB 影像與 YOLO 模型偵測山徑上的垃圾。

## Phase 3.1: 影像資料擷取

### 動作

- 擷取 RGB image。
- 擷取 aligned depth image。
- 確認 timestamp 同步。

### ROS 2 Topics

```yaml
subscribe:
  - /camera/color/image_raw
  - /camera/aligned_depth_to_color/image_raw
```

## Phase 3.2: YOLO 推理

### 動作

- 載入 TensorRT engine。
- 對 RGB frame 執行 YOLOv8n / YOLO11n 推理。
- 產生 class、confidence、bbox。

### 支援類別

```yaml
classes:
  - bottle
  - tissue
  - can
  - plastic_bag
  - cigarette
  - wrapper
```

## Phase 3.3: 偵測結果過濾

### 動作

- 移除 confidence 過低的 bbox。
- 移除 bbox 太小或深度無效的結果。
- 選擇最近或最高優先級垃圾。

### 篩選條件

```yaml
detection_filter:
  min_confidence: 0.6
  min_bbox_area_px: 200
  max_depth_m: 2.0
```

## Phase 3.4: 發布偵測資料

### ROS 2 Topics

```yaml
publish:
  - /detections
  - /detections_2d
```

### 輸出數據

```yaml
detection:
  id: det_0001
  class_name: bottle
  confidence: 0.91
  bbox:
    x_min: 320
    y_min: 180
    x_max: 410
    y_max: 295
  depth_m: 0.82
```

