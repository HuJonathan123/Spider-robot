# Task 02: 從 ROSBug gait 到巡邏導航

## 目的

在不破壞 ROSBug 原生 gait/IK 控制的前提下，建立模擬巡邏與避障層。Nav2 的速度或導航命令必須轉換成 ROSBug 可執行的 gait batches，不能直接假設存在可驅動腿部的 `/cmd_vel` consumer。

## Phase 2.1: 模擬環境與定位

### 動作

- 在 Gazebo world 放置平面、斜坡與障礙物。
- 建立 2D LiDAR、里程計與 IMU plugin，並發布 `/scan`、`/odom`、`/imu/data`。
- 以 ROSBug body frame（`+Y` forward、`+X` right、`+Z` up）統一 frame 命名。
- 接入 SLAM Toolbox 或載入既有地圖，再確認 `/map`、`/tf` 與 local costmap。

## Phase 2.2: 巡邏路線產生

### 動作

- 用 Nav2 waypoint follower 產生 patrol route。
- 新增 navigation-to-gait adapter，將短距離平移/旋轉轉成 ROSBug 的 normal 或 auto command。
- 若路徑不可行，停止目前 batch，再重新規劃；不可直接改寫 gait core 的 joint template。

### 介面

```yaml
subscribe:
  - /map
  - /odom
  - /scan

publish:
  - /navigation_gait_command
  - /patrol_state
```

## Phase 2.3: ROSBug 六足步態執行

### 動作

- 使用 ROSBug 的 tripod gait、fixed-foot transform 與 IK。
- 讓 adapter 產生平移、旋轉、斜向或 orbit 的高階命令。
- 由 simulation adapter 將 18-joint `JointBatch` 送到 `FollowJointTrajectory`。
- 使用模擬 IMU 與 contact feedback 驗證姿態，而不是新增第二套 gait controller。

### ROS 2 介面

```yaml
subscribe:
  - /navigation_gait_command
  - /imu/data

publish:
  - /joint_states
  - /joint_trajectory_controller/follow_joint_trajectory
```

## Phase 2.4: 避障與巡邏中斷

### 動作

- 若前方有障礙，取消當前 navigation goal，停止或重新規劃。
- 若偵測到垃圾，保存目前 patrol waypoint 與機器人 pose，切換到 `DETECT`。
- 若發生安全問題，交由 Task 08 中止所有新 batch。

```yaml
if detection_count > 0:
  next_state: DETECT

if obstacle_too_close == true:
  action: stop_and_replan

if safety_fault == true:
  next_state: E_STOP
```
