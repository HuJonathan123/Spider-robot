# Task 07: 回收、任務狀態與記錄

## 目的

將模擬中已夾取的垃圾放入新增的 recycle bin collision model，並更新任務統計。回收倉與其 sensor/pose 不是 ROSBug 原生資源，需固定在 robot description 或 simulation world 中定義。

## Phase 7.1: 移動至回收倉上方

- 保持 ROSBug 底盤靜止並維持 posture hold。
- 移動機械臂至 recycle bin pose。
- 檢查路徑是否與機身、腿與回收倉碰撞。

## Phase 7.2: 釋放垃圾

- 開啟 gripper。
- 等待物件落入回收倉。
- 第一版使用 bin collision/contact 或物件進入 bin volume 確認回收成功；之後可替換重量感測器。

```yaml
recycle_check:
  gripper_opened: true
  object_released: true
  bin_confirmed: true
```

## Phase 7.3: 更新統計與 Mission Log

- 記錄 object id、class、simulation timestamp。
- 更新各類垃圾數量與清理總數。
- 將事件寫入本地 JSON/SQLite 或 ROS 2 logging topic。

```yaml
recycle_event:
  object_id: obj_0001
  class_name: bottle
  recycled: true
  timestamp: 0.0
  simulation_time: true
```

## Phase 7.4: 回到巡邏

- 收回機械臂。
- 清除 target object。
- 回到 `PATROL` 的下一個 waypoint。

```yaml
if recycle_success == true:
  next_state: PATROL
```
