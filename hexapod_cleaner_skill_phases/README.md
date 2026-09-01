# 野外清潔六足機器人 Skill Phases

本資料夾將原本 Skill 中的主要 tasks 拆成多個 phase，並以獨立檔案儲存，方便後續實作、分工、測試與驗收。

## 檔案清單

1. `task_01_system_startup.md` - 系統啟動與硬件初始化
2. `task_02_patrol_navigation.md` - 巡邏、導航與避障
3. `task_03_trash_detection.md` - 垃圾偵測
4. `task_04_3d_localisation.md` - 3D 定位與座標轉換
5. `task_05_approach_target.md` - 靠近目標
6. `task_06_grasp_object.md` - 夾取垃圾
7. `task_07_recycle_object.md` - 回收與任務記錄
8. `task_08_emergency_stop.md` - 緊急停止與安全保護
9. `task_09_cloud_web_integration.md` - 雲端與 Web UI 整合

## 建議執行順序

```text
Task 01 -> Task 02 -> Task 03 -> Task 04 -> Task 05 -> Task 06 -> Task 07
                       \_______________________________________________/
                                      Task 08 always active

Task 09 可與 Task 02 至 Task 07 平行開發。
```

