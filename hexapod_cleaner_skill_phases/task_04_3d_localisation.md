# Task 04: 深度、點雲與 3D 座標

## 目的

將 simulated RGB-D camera 的 detection 與 depth 結合，計算垃圾在 ROSBug `base_link` 中的 3D pose，並為後續 approach/grasp 保留可追蹤的 TF chain。真實 RealSense 可在此介面穩定後替換模擬相機。

## Phase 4.1: BBox 中心點與深度

- 取得 bbox 中心 pixel。
- 從 aligned depth image 或 camera point cloud 取樣。
- 若中心深度無效，使用 bbox 內有效深度中位數。

## Phase 4.2: Pixel 轉 Camera Frame

```yaml
x_camera: (u - cx) * depth / fx
y_camera: (v - cy) * depth / fy
z_camera: depth
```

## Phase 4.3: Camera Frame 轉 Base Frame

- 使用 TF 查詢 `camera_color_optical_frame` 到 `base_link`。
- 將目標 pose 轉換到 `base_link`；如需導航，另轉換到 `map`。

```yaml
subscribe:
  - /tf
  - /camera/depth/color/points

publish:
  - /trash/target_object_pose
```

## Phase 4.4: 抓取方向估算

- 擷取 bbox 對應 point cloud。
- 先以物件中心與固定抓取方向建立 baseline；資料足夠後再用 PCA 估算主軸。
- 產生 pre-grasp pose 與 grasp pose，並檢查高度、距離與地面碰撞。

```yaml
target_object:
  id: obj_0001
  class_name: bottle
  pose:
    frame_id: base_link
    position: {x: 0.35, y: -0.10, z: 0.05}
  grasp_axis: horizontal
```
