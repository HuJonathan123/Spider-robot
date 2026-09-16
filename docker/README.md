# Docker 模擬環境

[回首頁](../README.md) · [Windows / Ubuntu 安裝指南](../docs/environment_setup.md)

## 1. 使用 ROSBug 的完整 Docker 設定

Spider-robot/docker/Dockerfile 目前只安裝 ROS Humble desktop-full 與 nano。本資料夾的 scripts 不會安裝 ROSBug 依賴、建置 hexapod_sim 或設定 GUI forwarding；掛載 Spider-robot 到 /ws 也不會帶入旁邊的 ROSBug clone。

完整模擬請使用 **ROSBug-Hexapod 根目錄**的 Dockerfile、run_sim_docker.sh 和 docker/entrypoint.sh。它們會安裝依賴、建置並 source workspace，再啟動 Gazebo、RViz 與鍵盤介面。

## 2. 準備 Linux host

依 [Docker Engine Ubuntu 安裝文件](https://docs.docker.com/engine/install/ubuntu/) 安裝 Docker，確認目前使用者可存取 daemon。以下對應上游 Linux + X11 流程；Windows 建議使用 [WSL 原生 ROS 路徑](../docs/environment_setup.md)。上游的 X11 socket、host networking、/dev/dri 假設不應直接套用到 PowerShell / Docker Desktop。

在 Linux 桌面 terminal：

```bash
sudo apt update
sudo apt install -y x11-xserver-utils x11-apps
docker version
docker info
echo "$DISPLAY"
xclock
```

預期 Docker client/server 可用、DISPLAY 非空、時鐘視窗可開啟。關閉時鐘後繼續。先解決 daemon 權限與顯示錯誤。

## 3. 從完整 clone 建置並啟動

假設 clone 位於 ~/projects/ROSBug-Hexapod，其他路徑請替換。Windows clone 複製方式見環境指南步驟 3。

```bash
cd ~/projects/ROSBug-Hexapod
bash ./run_sim_docker.sh --help
bash ./run_sim_docker.sh
```

首次下載 image、安裝 package.xml / requirements.txt 依賴並 colcon build，需要網路與磁碟空間。預設 image 為 hexapod-gait:humble，container 為 hexapod-gait-sim。腳本暫時授予本機 root X11 存取，退出時撤回。

## 4. 驗證動作與控制器

在 script 所在 terminal 按 u，等站立完成後依序測試 5w、5o；以 0 停止，停止後 j 坐下。完整驗收見 [環境指南步驟 8–9](../docs/environment_setup.md)。

在第二個 Linux terminal 進入執行中的 container 做診斷：

```bash
docker exec -it hexapod-gait-sim bash
source /opt/ros/humble/setup.bash
source /opt/hexapod_gait/ros2_ws/install/setup.bash
ros2 control list_controllers
ros2 action list -t
ros2 topic echo /clock --once
ros2 topic echo /joint_states --once
```

預期兩個 controller 都為 active、trajectory action 存在、clock 和 18 joint states 有資料。以 exit 離開診斷 shell。

## 5. 關閉與再次啟動

鍵盤 terminal 按 0，停止後按 j、x。entrypoint 會停止 launch，script 會移除 container。

```bash
# 已成功建置且程式未變更時
bash ./run_sim_docker.sh --no-build

# 不啟動 RViz；Gazebo 仍需要 GUI
bash ./run_sim_docker.sh --no-rviz
```

原始碼在 build 時複製進 image，不會即時同步。修改 ROSBug 後重新執行不帶 --no-build 的 script。若出現 bash\r 或 CRLF 錯誤，將 ROSBug 的 run_sim_docker.sh 與 docker/entrypoint.sh 存為 LF 再建置。

此處僅更新操作文件，尚未在本機建置 image 或驗收模擬。上游參考：[ROSBug simulation](https://github.com/A7med205/ROSBug-Hexapod/blob/main/docs/simulation.md)。
