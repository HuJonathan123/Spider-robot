# Spider-robot

以 [A7med205/ROSBug-Hexapod](https://github.com/A7med205/ROSBug-Hexapod) 為基礎的六足清潔機器人規劃。

1. 依 [環境設定逐步指南](docs/environment_setup.md) 準備 Ubuntu 22.04 / WSL 2、ROS 2 Humble 與 ROSBug workspace。
2. 啟動 Gazebo、RViz 與鍵盤介面，完成控制器與動作檢查。
3. 完成 [Task 01 驗收](hexapod_cleaner_skill_phases/task_01_system_startup.md)，再進入 [後續開發階段](hexapod_cleaner_skill_phases/README.md)。

Linux Docker 使用者可改走 [Docker 指南](docker/README.md)。兩條安裝路徑選一條即可。

`Spider-robot` 保存規劃文件與初步 Docker 工具；可建置的 ROS package 在旁邊的 `ROSBug-Hexapod/ros2_ws`。Nav2、相機、垃圾辨識與機械臂屬後續整合。
