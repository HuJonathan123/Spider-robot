# Task 06: 夾取垃圾

## 目的

使用機械臂與 gripper 夾取垃圾，完成 pick 階段。

## Phase 6.1: 抓取前準備

### 動作

- 停止六足移動。
- 鎖定 body pose。
- 開啟 gripper。
- 移動機械臂到 pre-grasp pose。

### ROS 2 Topics

```yaml
publish:
  - /arm_servo_command
  - /gripper_command

subscribe:
  - /target_object_pose
```

## Phase 6.2: MoveIt2 路徑規劃

### 動作

- 建立 grasp target pose。
- 規劃 approach vector。
- 檢查與機身、地面、回收倉的碰撞。
- 若雲端可用，可將 motion planning 交由 cloud node。

### MoveIt2 Stages

```yaml
moveit_task:
  stages:
    - open_gripper
    - move_to_pre_grasp
    - approach_object
```

## Phase 6.3: 關閉 Gripper 與夾取確認

### 動作

- 沿 approach vector 靠近垃圾。
- 關閉 gripper。
- 使用 servo current、gripper position 或視覺確認是否夾取成功。

### 輸出數據

```yaml
grasp_check:
  gripper_closed: true
  object_detected_in_gripper: true
  grasp_score: 0.86
```

## Phase 6.4: 抬升與結果發布

### 動作

- 抬升物件到安全高度。
- 若成功，發布 grasp result 並進入 `RECYCLE`。
- 若失敗，最多重試指定次數。

### 輸出數據

```yaml
grasp_result:
  object_id: obj_0001
  success: true
  retry_count: 0
```

