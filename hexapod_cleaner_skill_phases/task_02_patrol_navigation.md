# Task 02: 巡邏、導航與避障

## 目的

讓六足機器人在山徑或崎嶇地形中穩定巡邏，並持續尋找垃圾。

## Phase 2.1: 地圖與定位啟動

### 動作

- 啟動 SLAM 或載入既有地圖。
- 啟動 odometry 與 TF。
- 使用 LiDAR / RealSense 更新局部障礙物。

### ROS 2 Topics

```yaml
subscribe:
  - /scan
  - /odom
  - /tf

publish:
  - /map
  - /local_costmap
```

## Phase 2.2: 巡邏路線產生

### 動作

- 根據地圖產生 patrol waypoints。
- 使用 Nav2 規劃路徑。
- 若路徑不可行，重新產生替代路線。

### 輸出數據

```yaml
patrol_plan:
  waypoints:
    - {x: 0.0, y: 0.0, yaw: 0.0}
    - {x: 2.0, y: 1.2, yaw: 0.4}
  planner: nav2
  route_valid: true
```

## Phase 2.3: 六足步態執行

### 動作

- 根據 `/cmd_vel` 產生 tripod gait。
- 將足端目標位置送到 IK solver。
- 將關節角度送到 servo driver。
- 使用 IMU 回授修正姿態。

### ROS 2 Topics

```yaml
subscribe:
  - /cmd_vel
  - /imu/data

publish:
  - /gait_command
  - /leg_foot_targets
  - /joint_angle_commands
```

## Phase 2.4: 避障與巡邏中斷

### 動作

- 若前方有障礙，降低速度或重新規劃。
- 若偵測到垃圾，切換到 `DETECT`。
- 若發生安全問題，切換到 `E_STOP`。

### 狀態轉移

```yaml
if detection_count > 0:
  next_state: DETECT

if obstacle_too_close == true:
  action: stop_and_replan

if safety_fault == true:
  next_state: E_STOP
```

