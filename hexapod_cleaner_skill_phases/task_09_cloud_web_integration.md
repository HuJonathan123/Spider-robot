# Task 09: ROS 2 介面、Web UI 與雲端

## 目的

先建立本地 ROS 2 的可觀測與可控制介面，再評估 FogROS2 或其他雲端 bridge。所有 gait、IK、trajectory execution、E-stop 與 controller safety 必須留在本地；雲端斷線時不能影響安全停止。

## Phase 9.1: 本地資料介面

- 定義 robot status、mission state、detections、target pose、controller state 與 safety status 的 ROS 2 message。
- 先以 rosbag 與本地 network 測量延遲、頻寬及資料遺失。
- 雲端需求確認後才啟動 FogROS2 或等效 topic/service bridge。

```yaml
cloud_status:
  connected: false
  latency_ms: null
  offload_enabled: false
```

## Phase 9.2: 可選雲端任務

```yaml
cloud_tasks:
  - map_analytics
  - dashboard_analytics
  - model_retraining
  - optional_detection_inference

edge_tasks:
  - ROSBug_gait_core
  - ROSBug_inverse_kinematics
  - FollowJointTrajectory_execution
  - emergency_stop
  - local_obstacle_stop
  - mission_state_machine
```

## Phase 9.3: rosbridge 與 Web UI

- 啟動 rosbridge WebSocket 或 ROS 2 compatible WebSocket bridge。
- UI 訂閱 `/joint_states`、`/tf`、camera stream、map、detections、mission 與 safety status。
- 提供 auto/manual mode switch。
- 提供 E-stop button；按鈕只觸發本地 safety node，不直接控制 Gazebo joints。

```yaml
dashboard:
  show_camera: true
  show_map: true
  show_battery: false
  show_mission_state: true
  show_trash_count: true
  allow_estop: true
```

## Phase 9.4: 斷線降級

- 若 cloud disconnected，本地保留 ROSBug gait、避障停止、任務安全狀態與 E-stop。
- 暫停所有非必要 cloud analytics/inference，不停止本地安全控制。
- UI 顯示 degraded mode。

```yaml
degraded_mode:
  cloud_connected: false
  local_safety_active: true
  patrol_available: true
  local_gait_available: true
  cloud_planning_available: false
```
