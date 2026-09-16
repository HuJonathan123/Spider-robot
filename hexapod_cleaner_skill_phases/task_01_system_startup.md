# Task 01: ROSBug 模擬啟動與基線驗收

## 目的

在 ROS 2 Humble 中啟動 ROSBug-Hexapod 的 Gazebo Sim、RViz 與控制介面，確認模型、關節控制、時鐘與基本動作可用。本 task 只處理模擬，不假設真實電池、PCA9685、RealSense 或機械臂已存在。

## Phase 1.1: 模擬環境與基本檢查

先完成 [環境設定指南](../docs/environment_setup.md) 步驟 1–6 的安裝、rosdep 與建置，再依步驟 7–9 開啟 Terminal A/B/C 驗收。Linux Docker 路徑見 [Docker 指南](../docker/README.md)，診斷命令需在 container 內執行。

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

- 完成 `u` standup 並等待完成；只有已確認站立才以 `k` 略過。
- 以 `0` 驗證 graceful gait stop，以 `j` 驗證 sit-down。
- 預設 auto 模式以 `5w`、`5o` 驗證平移與旋轉（步數至少 2）。若用單鍵 `w`、`a`、`o`，先按 `t` 切換到 normal；最後以 `x` 正常離開。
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

驗收時記錄 ROSBug commit、Ubuntu / ROS 版本、WSL / 原生 / Docker、build 結果、兩個 controller 狀態、18 joint states、遞增 clock 與動作結果。文件中的 YAML 是預期結果格式，不代表已完成測試。`0` 是平順 gait stop；實體急停另見 Task 08。

```yaml
if simulation_baseline_ok == true:
  next_state: SIM_IDLE
```
