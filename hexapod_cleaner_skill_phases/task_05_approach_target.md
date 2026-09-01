# Task 05: 靠近目標

## 目的

控制六足機器人移動到適合機械臂抓取垃圾的位置。

## Phase 5.1: Approach Pose 計算

### 動作

- 根據 target object pose 計算 pre-grasp base pose。
- 保持機器人與垃圾距離約 0.35 m。
- 調整 yaw，使 gripper 面向目標。

### 輸入數據

```yaml
target_object_pose:
  frame_id: base_link
  x: 0.82
  y: -0.18
  z: 0.05

approach_parameters:
  target_distance_m: 0.35
  yaw_tolerance_deg: 10
```

## Phase 5.2: 短距離路徑規劃

### 動作

- 使用 Nav2 產生短距離 path。
- 檢查 local costmap 是否有障礙。
- 若路徑不安全，重新定位目標或放棄該目標。

### ROS 2 Topics

```yaml
publish:
  - /cmd_vel
  - /navigation_goal

subscribe:
  - /target_object_pose
  - /local_costmap
```

## Phase 5.3: 慢速靠近

### 動作

- 使用低速 tripod gait 靠近。
- 持續更新目標位置。
- 保持 IMU 姿態穩定。

### 控制參數

```yaml
approach_control:
  max_linear_speed_mps: 0.08
  max_angular_speed_radps: 0.2
  stop_distance_m: 0.35
```

## Phase 5.4: 到達抓取位置

### 動作

- 停止底盤移動。
- 確認距離與 yaw 誤差在容許範圍內。
- 切換到 `GRASP`。

### 輸出數據

```yaml
approach_result:
  reached_pre_grasp_pose: true
  final_distance_to_target_m: 0.32
  robot_stable: true
```

