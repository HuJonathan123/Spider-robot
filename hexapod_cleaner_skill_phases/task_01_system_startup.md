# Task 01: 系統啟動與硬件初始化

## 目的

啟動六足清潔機器人的硬件、ROS 2 node、安全監控與雲端連線能力。

## Phase 1.1: 硬件上電與基本檢查

### 動作

- 啟動 Jetson Nano / Orin Nano。
- 檢查電池電壓與電量百分比。
- 檢查 PCA9685 PWM 控制板是否可連線。
- 檢查 18 個腿部 servo 與 gripper / arm servo。
- 檢查 RealSense D435i、LiDAR、IMU 是否可被系統識別。

### 輸入數據

```yaml
hardware_config:
  compute_platform: jetson_nano
  pwm_driver: PCA9685
  leg_servo_count: 18
  gripper_servo_count: 1
  camera: RealSense_D435i
  lidar: 2D_LiDAR
  imu: D435i_IMU
```

### 輸出數據

```yaml
hardware_status:
  battery_percent: 100
  pwm_ready: true
  servos_ready: true
  camera_ready: true
  lidar_ready: true
  imu_ready: true
```

## Phase 1.2: ROS 2 核心 node 啟動

### 動作

- 初始化 ROS 2 Humble workspace。
- 啟動 camera driver node。
- 啟動 LiDAR driver node。
- 啟動 gait controller node。
- 啟動 IK solver node。
- 啟動 servo driver node。
- 啟動 mission FSM node。

### ROS 2 Topics

```yaml
publish:
  - /robot_status
  - /servo_status
  - /mission_state

subscribe:
  - /cmd_vel
  - /gait_command
  - /emergency_stop
```

## Phase 1.3: 安全狀態檢查

### 動作

- 確認 E-stop 訊號正常。
- 確認 IMU 姿態未超出安全角度。
- 確認 servo 未過熱。
- 確認控制 node heartbeat 正常。

### 輸出數據

```yaml
safety_status:
  emergency_stop_active: false
  roll_safe: true
  pitch_safe: true
  servo_temperature_safe: true
  heartbeat_ok: true
```

## Phase 1.4: 進入待命或巡邏

### 動作

- 若所有檢查成功，進入 `IDLE`。
- 收到 operator 的 start command 後，進入 `PATROL`。

### 狀態轉移

```yaml
if system_ready == true:
  next_state: IDLE

if operator_command == start_auto_mission:
  next_state: PATROL
```

