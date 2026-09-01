# Task 09: 雲端與 Web UI 整合

## 目的

透過 FogROS2 將高算力任務卸載至雲端，並提供 Web UI 給操作員監控與控制。

## Phase 9.1: FogROS2 雲端連線

### 動作

- 檢查網絡狀態與 latency。
- 啟動 FogROS2 cloud nodes。
- 建立本地與雲端 topic bridge。

### 輸出數據

```yaml
cloud_status:
  connected: true
  latency_ms: 35
  offload_enabled: true
```

## Phase 9.2: 雲端高算力任務

### 可上雲任務

```yaml
cloud_tasks:
  - 3D_SLAM_RTAB_Map
  - motion_planning
  - grasp_planning
  - large_map_stitching
  - dashboard_analytics
  - model_retraining
```

### 保留本地任務

```yaml
edge_tasks:
  - gait_control
  - inverse_kinematics
  - servo_control
  - emergency_stop
  - basic_obstacle_avoidance
  - realtime_yolo_inference
```

## Phase 9.3: Rosbridge 與 Web UI

### 動作

- 啟動 rosbridge WebSocket。
- React UI 訂閱 robot status、camera stream、map、detections。
- 提供 auto / manual mode switch。
- 提供 E-stop button。

### Web UI 資料

```yaml
dashboard:
  show_camera: true
  show_map: true
  show_battery: true
  show_mission_state: true
  show_trash_count: true
  allow_estop: true
```

## Phase 9.4: 斷線降級

### 動作

- 若 cloud disconnected，本地保留巡邏、避障、E-stop。
- 暫停雲端 motion planning 與 3D map update。
- UI 顯示 degraded mode。

### 狀態

```yaml
degraded_mode:
  cloud_connected: false
  local_safety_active: true
  patrol_available: true
  cloud_planning_available: false
```

