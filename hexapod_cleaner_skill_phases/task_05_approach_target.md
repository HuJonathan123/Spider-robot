# Task 05: 以六足 gait 靠近目標

## 目的

控制 ROSBug 六足模型移動到適合抓取的位置。第一版不使用尚未存在的 `/cmd_vel` 腳本，而是由 navigation-to-gait adapter 呼叫 ROSBug 的 normal/auto gait，並在最後用 posture mode 穩定機身。

## Phase 5.1: Approach Pose 計算

- 根據 target object pose 計算 pre-grasp base pose。
- 以 0.35 m 作為初始停止距離，之後依機身、腿部可達範圍與手臂 reach 重新標定。
- 調整 yaw，使 gripper 面向目標。

## Phase 5.2: 短距離路徑規劃

- 使用 Nav2 產生短距離 path，或在第一版用局部 waypoint 測試 adapter。
- 檢查 local costmap 是否有障礙。
- 若路徑不安全，重新定位目標或放棄該目標。

```yaml
publish:
  - /navigation_gait_command
  - /navigation_goal

subscribe:
  - /trash/target_object_pose
  - /local_costmap
```

## Phase 5.3: 慢速靠近

- 將低速目標轉成 ROSBug tripod gait 的 auto command 或受控 batch。
- 持續更新目標位置。
- 到達停止距離後先以 `0` graceful stop，再用 posture mode 固定高度與姿態。

```yaml
approach_control:
  max_linear_speed_mps: 0.05
  max_angular_speed_radps: 0.15
  stop_distance_m: 0.35
```

## Phase 5.4: 到達抓取位置

- 完成當前 ROSBug trajectory batch 並停止底盤移動。
- 確認距離與 yaw 誤差在容許範圍內。
- 確認姿態處於可抓取的 elevation/pitch/roll 範圍。

```yaml
approach_result:
  reached_pre_grasp_pose: true
  robot_stable: true
```
