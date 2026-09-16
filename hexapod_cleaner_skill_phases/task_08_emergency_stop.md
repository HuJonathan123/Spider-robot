# Task 08: 模擬安全停止與恢復

## 目的

在 Gazebo 模擬與未來實體版本中，停止所有新增的導航、機械臂與任務命令。安全層必須優先於 ROSBug 的一般鍵盤控制；不能只依賴停止發送新命令。

## Phase 8.1: 安全監控

- 持續監控 operator E-stop topic/service。
- 持續監控 `/imu/data`（若 simulation sensor 已啟用）與姿態角。
- 持續監控 Gazebo contact、joint limits、controller action status 與 node heartbeat。
- 實體版本再加入電池、servo 溫度與硬體 E-stop；模擬不能假裝這些訊號已存在。

```yaml
emergency_triggers:
  operator_estop: true
  max_roll_deg: 25
  max_pitch_deg: 25
  controller_error: true
  heartbeat_timeout_ms: 500
```

## Phase 8.2: 立即停止

- 發布安全狀態，拒絕新的 navigation-to-gait command。
- 取消未完成的 leg 與 arm trajectory action。
- 以 ROSBug `0` 執行 graceful stop；若 controller 失效，進入 hold/fault 狀態而不繼續重試。
- 暫停 Nav2 goal 與任務 FSM。

```yaml
publish:
  - /safety/estop
  - /safety/status
  - /mission_state
```

## Phase 8.3: 發布警報

```yaml
emergency_event:
  active: true
  reason: controller_error
  timestamp: 0.0
  simulation_time: true
```

## Phase 8.4: 人工解除與恢復

- 等待 operator reset，並要求 ROSBug controller 與 arm controller 都回報可用。
- 重新檢查安全條件。
- 若安全，回到 `SIM_IDLE`，不能直接恢復原本的導航 goal。

```yaml
if operator_reset == true and safety_status_ok == true and controllers_ready == true:
  next_state: SIM_IDLE
```
