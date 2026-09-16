# Task 06: 模擬機械臂與夾取

## 目的

在 ROSBug 六足模型上新增模擬機械臂與 gripper，並以 MoveIt 2 或 Gazebo ros2_control 完成 pick。ROSBug repository 目前只提供六條腿與 18-joint controller，機械臂必須是獨立的 URDF、controller 與 planning group。

## Phase 6.1: 抓取前準備

- 等待六足最後一個 trajectory action 完成，停止 gait。
- 使用 ROSBug posture mode 鎖定 body elevation、pitch 與 roll。
- 開啟 gripper，並移動機械臂到 pre-grasp pose。

```yaml
publish:
  - /arm_controller/follow_joint_trajectory
  - /gripper_controller/command

subscribe:
  - /trash/target_object_pose
```

## Phase 6.2: MoveIt 2 路徑規劃

- 將 `base_link` 下的 target pose 轉到 arm planning frame。
- 建立 grasp target pose 與 approach vector。
- 檢查與機身、腿、地面及回收倉的碰撞。
- 第一版在本地完成 motion planning；雲端卸載延後到 Task 09。

```yaml
moveit_task:
  stages:
    - open_gripper
    - move_to_pre_grasp
    - approach_object
```

## Phase 6.3: 關閉 Gripper 與夾取確認

- 沿 approach vector 靠近垃圾。
- 關閉 gripper。
- 在模擬中使用 gripper joint/contact sensor 或物件 attachment 狀態確認是否夾取成功。

## Phase 6.4: 抬升與結果發布

- 抬升物件到安全高度，避免與六足 body 和地面碰撞。
- 成功時發布 grasp result 並進入 `RECYCLE`。
- 失敗時最多重試指定次數，超過次數回報任務失敗。

```yaml
grasp_result:
  object_id: obj_0001
  success: true
  retry_count: 0
```
