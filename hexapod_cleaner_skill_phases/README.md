# 野外清潔六足機器人 Skill Phases

本計畫以 [A7med205/ROSBug-Hexapod](https://github.com/A7med205/ROSBug-Hexapod) 作為六足機器人與模擬基礎，並在其上逐步加入戶外巡邏、垃圾辨識、定位、夾取、回收與操作介面。

## 開始前：環境設定

先完成 [環境設定逐步指南](../docs/environment_setup.md)：Ubuntu / WSL → ROS Humble → clone 與依賴 → colcon build → Gazebo/RViz → 鍵盤控制與驗收。Linux Docker 可改走 [Docker 指南](../docker/README.md)。

建置目錄是 ROSBug-Hexapod/ros2_ws，本資料夾保存開發規劃。環境通過後執行 Task 01，後續 task 的新增模組不屬於基線依賴。

## 基礎平台約束

- ROS 2 Humble。
- Gazebo Sim（使用 ROSBug 提供的 `robot.launch.py`）。
- RViz 與 `hexapod_sim` ROS 2 package。
- ROSBug 的共用 `robot_core`、`gait_core`、`posture_core` 產生 IK 後的 18 關節 trajectory。
- 模擬啟動：`ros2 launch hexapod_sim robot.launch.py sim:=true rviz:=true use_sim_time:=true`。
- 鍵盤控制：`ros2 run hexapod_sim sim_interface.py`。
- ROSBug 原生支援的是 tripod gait、姿態控制、站立/坐下與 `FollowJointTrajectory`；`/cmd_vel`、Nav2、相機、垃圾偵測與機械臂均屬本計畫後續新增整合。

本計畫先以模擬完成驗收，再將相同 motion core 延伸到實體硬體。每個 task 都標示 ROSBug 已提供的能力與需要新增的模組，避免把尚未存在的 topic 或硬體當成既有功能。

## 檔案清單

1. `task_01_system_startup.md` - ROSBug 模擬啟動與基線驗收
2. `task_02_patrol_navigation.md` - 從 ROSBug gait 到巡邏導航
3. `task_03_trash_detection.md` - 模擬相機與垃圾偵測
4. `task_04_3d_localisation.md` - 深度、點雲與 3D 座標
5. `task_05_approach_target.md` - 以六足 gait 靠近目標
6. `task_06_grasp_object.md` - 模擬機械臂與夾取
7. `task_07_recycle_object.md` - 回收、任務狀態與記錄
8. `task_08_emergency_stop.md` - 模擬安全停止與恢復
9. `task_09_cloud_web_integration.md` - ROS 2 介面、Web UI 與雲端

## 建議執行順序

```text
Task 01 -> Task 02 -> Task 03 -> Task 04 -> Task 05 -> Task 06 -> Task 07
   |                                                        |
   +---------------- Task 08 always active ----------------+

Task 09 可在 Task 01 完成後開始，但其監控資料需隨 Task 02–07 逐步接入。
```
