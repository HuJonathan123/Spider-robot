# Task 07: 回收與任務記錄

## 目的

將已夾取的垃圾放入機身回收倉，並更新任務統計。

## Phase 7.1: 移動至回收倉上方

### 動作

- 保持底盤靜止。
- 移動機械臂至 recycle bin pose。
- 檢查路徑是否與機身碰撞。

### 輸入數據

```yaml
recycle_bin_pose:
  frame_id: base_link
  x: -0.15
  y: 0.0
  z: 0.28
```

## Phase 7.2: 釋放垃圾

### 動作

- 開啟 gripper。
- 等待物件落入回收倉。
- 可使用重量感測器或視覺確認回收成功。

### 輸出數據

```yaml
recycle_check:
  gripper_opened: true
  object_released: true
  bin_confirmed: true
```

## Phase 7.3: 更新統計與 Mission Log

### 動作

- 記錄 object id、class、timestamp。
- 更新各類垃圾數量。
- 更新清理總數。

### 輸出數據

```yaml
recycle_event:
  object_id: obj_0001
  class_name: bottle
  recycled: true
  timestamp: 1725180009.456
```

## Phase 7.4: 回到巡邏

### 動作

- 收回機械臂。
- 清除目前 target object。
- 回到 `PATROL`。

### 狀態轉移

```yaml
if recycle_success == true:
  next_state: PATROL
```

