# Task 08: 緊急停止與安全保護

## 目的

在任何危險情況下立即停止機器人，並等待人工解除。

## Phase 8.1: 安全監控

### 動作

- 持續監控 operator E-stop。
- 持續監控 IMU roll / pitch。
- 持續監控 battery percent。
- 持續監控 servo temperature。
- 持續監控 node heartbeat。

### 觸發條件

```yaml
emergency_triggers:
  operator_estop: true
  low_battery_percent: 10
  max_roll_deg: 25
  max_pitch_deg: 25
  heartbeat_timeout_ms: 500
```

## Phase 8.2: 立即停止

### 動作

- 停止 `/cmd_vel`。
- 停止 gait command。
- 停止機械臂 motion。
- 保持 servo 在安全姿態。
- 暫停 Nav2 goal。

### ROS 2 Topics

```yaml
publish:
  - /cmd_vel
  - /gait_command
  - /arm_stop
  - /mission_state
```

## Phase 8.3: 發布警報

### 動作

- 發送 emergency event。
- Web UI 顯示原因與時間。
- 記錄 mission log。

### 輸出數據

```yaml
emergency_event:
  active: true
  reason: low_battery
  battery_percent: 8
  timestamp: 1725180012.000
```

## Phase 8.4: 人工解除與恢復

### 動作

- 等待 operator reset。
- 重新檢查安全條件。
- 若安全，回到 `IDLE`。

### 狀態轉移

```yaml
if operator_reset == true and safety_status_ok == true:
  next_state: IDLE
```

