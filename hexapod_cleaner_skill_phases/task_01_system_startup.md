# Task 01: ROSBug 模擬啟動與基線驗收

## 目的

在 ROS 2 Humble 中啟動 ROSBug-Hexapod 的 Gazebo Sim、RViz 與控制介面，確認模型、關節控制、時鐘與基本動作可用。本 task 只處理模擬，不假設真實電池、PCA9685、RealSense 或機械臂已存在。

## Phase 1.1: 模擬環境與基本檢查

### 動作

- 準備 Ubuntu 22.04、ROS 2 Humble、Gazebo Sim、RViz 與 colcon。
- 在 ROSBug repository 的 `ros2_ws` 執行 `colcon build --symlink-install`。
- 確認 `hexapod_sim` package、URDF/Gazebo 資源與 ros2_control 設定可被找到。
- 確認 simulator 使用 `/clock`，並記錄 spawn pose `(0, 0, 0.25)`。

### 輸入數據

```yaml
simulation_config:
  ros_distribution: humble
  simulator: gazebo_sim
  package: hexapod_sim
  joints: 18
  use_sim_time: true
  rviz: true
```

### 輸出數據

```yaml
simulation_status:
  gazebo_running: true
  robot_spawned: true
  controller_active: true
  joint_states_available: true
  rviz_available: true
```

## Phase 1.2: ROS 2 核心 node 啟動

### 動作

- 啟動 `ros2 launch hexapod_sim robot.launch.py sim:=true rviz:=true use_sim_time:=true`。
- 在另一個 sourced terminal 啟動 `ros2 run hexapod_sim sim_interface.py`。
- 由 ROSBug 的 `robot_core`、`gait_core` 與 `posture_core` 產生 tripod gait、IK 與 18-joint batches。
- 驗證 `joint_trajectory_controller` action server 與 `/joint_states`。

### ROS 2 介面

```yaml
publish:
  - /joint_states
  - /clock
  - /tf

action:
  - /joint_trajectory_controller/follow_joint_trajectory
```

## Phase 1.3: 安全狀態檢查

### 動作

- 完成 `u` standup，或以 `k` 明確略過 standup。
- 以 `0` 驗證 graceful gait stop，以 `j` 驗證 sit-down。
- 以 `w`、`a`、`o` 等按鍵驗證平移與旋轉，再以 `x` 正常離開。
- 確認 Gazebo、RViz、sim adapter 和 controller 沒有 error。

### 輸出數據

```yaml
safety_status:
  standup_ready: true
  gait_stop_verified: true
  controller_action_ready: true
  simulation_clock_ready: true
```

## Phase 1.4: 進入待命或巡邏

### 動作

- 若所有檢查成功，進入 `SIM_IDLE`。
- Task 01 的驗收條件是模型能站立、行走、旋轉並安全停止；完成後才進入感測器與導航整合。

### 狀態轉移

```yaml
if simulation_baseline_ok == true:
  next_state: SIM_IDLE
```
