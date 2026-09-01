# Task 04: 3D 定位與座標轉換

## 目的

將 YOLO 2D bbox 與 RealSense depth 結合，計算垃圾在機器人座標系中的 3D pose。

## Phase 4.1: BBox 中心點與深度讀取

### 動作

- 取得 bbox 中心 pixel。
- 從 aligned depth image 讀取深度。
- 若中心深度無效，使用 bbox 內有效深度中位數。

### 輸入數據

```yaml
bbox:
  x_min: 320
  y_min: 180
  x_max: 410
  y_max: 295

camera_intrinsics:
  fx: 615.0
  fy: 615.0
  cx: 320.0
  cy: 240.0
```

## Phase 4.2: Pixel 轉 Camera Frame

### 動作

- 使用 camera intrinsics 將 pixel + depth 轉成 3D camera frame 座標。

### 計算

```yaml
x_camera: (u - cx) * depth / fx
y_camera: (v - cy) * depth / fy
z_camera: depth
```

## Phase 4.3: Camera Frame 轉 Base Frame

### 動作

- 使用 TF 查詢 `camera_link` 到 `base_link`。
- 將目標 pose 轉換到 `base_link`。
- 如需導航，另轉換到 `map`。

### ROS 2 Topics

```yaml
subscribe:
  - /tf
  - /camera/depth/color/points

publish:
  - /target_object_pose
```

## Phase 4.4: 抓取方向估算

### 動作

- 擷取 bbox 對應 point cloud。
- 使用 PCA 估算物件主軸。
- 產生 pre-grasp pose 與 grasp pose。

### 輸出數據

```yaml
target_object:
  id: obj_0001
  class_name: bottle
  pose:
    frame_id: base_link
    position:
      x: 0.82
      y: -0.18
      z: 0.05
    orientation:
      x: 0.0
      y: 0.0
      z: 0.38
      w: 0.92
  grasp_axis: horizontal
```

