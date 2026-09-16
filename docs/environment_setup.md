# ROSBug 環境設定：逐步操作

[回首頁](../README.md) · [Task 01](../hexapod_cleaner_skill_phases/task_01_system_startup.md)

依據本機 ROSBug clone 的 package.xml、CMakeLists.txt、launch、Dockerfile 與 controls 整理。參考 commit：`e1a72dbae9f96d6df1ab8395d7f4f11cb3a15c8e`。本指南先完成模擬，不連接實體馬達。

## 1. 選擇環境

| 環境 | 操作路徑 |
| --- | --- |
| Windows | WSL 2 + Ubuntu 22.04 + WSLg，繼續本指南 |
| Ubuntu 22.04 桌面 | 從步驟 2 開始 |
| Linux + Docker + X11 | 改用 [Docker 指南](../docker/README.md)，host 不需安裝 ROS |

使用 ROS 2 Humble 及其預設 Gazebo Sim / Fortress 配對，由 rosdep 安裝 `ros_gz_sim`、`ros_gz_bridge`、`gz_ros2_control`；不要以 Gazebo Classic 的 gazebo_ros 取代它們，也不要混用其他 ROS distribution。

Windows GUI 需 Windows 10 build 19044+ 或 Windows 11、WSL 2 與適合的 GPU 驅動，見 [Microsoft WSLg 文件](https://learn.microsoft.com/en-us/windows/wsl/tutorials/gui-apps)。在**管理員 PowerShell**檢查 distro；若尚無 Ubuntu 22.04 才執行 install：

```powershell
wsl --list --verbose
wsl --install -d Ubuntu-22.04
wsl --update
```

按提示重新開機並建立 Linux 使用者。若 Ubuntu-22.04 顯示 VERSION 1，執行 `wsl --set-version Ubuntu-22.04 2`。開啟 Ubuntu：

```powershell
wsl -d Ubuntu-22.04
```

**以下 bash 命令全部在 Ubuntu terminal 執行。所有 terminal 使用同一個 distro。**

## 2. 檢查系統與 GUI

```bash
cat /etc/os-release
echo "$DISPLAY"
sudo apt update
sudo apt install -y locales software-properties-common curl git rsync x11-apps
sudo locale-gen en_US en_US.UTF-8
sudo update-locale LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8
export LANG=en_US.UTF-8
xclock
```

預期 Ubuntu 為 `22.04` / `jammy`，時鐘視窗能開啟。關閉時鐘後繼續。WSL 的 DISPLAY 空白或 GUI 失敗時先修復 WSLg，不要自行將 DISPLAY 改成 Windows IP。

## 3. 使用已 clone 的資料夾

目前 Windows 目錄：

```text
C:\Users\Luka\Documents\Project\
├── Spider-robot\      規劃文件
└── ROSBug-Hexapod\    原始碼與 ros2_ws
```

WSL 建議在 Linux filesystem 建置。以下將現有 clone 複製到 Linux，略過其他平台的 build/install/log；只在第一次、目標不存在時執行：

```bash
mkdir -p ~/projects
test ! -e ~/projects/ROSBug-Hexapod && rsync -a \
  --exclude='/ros2_ws/build/' --exclude='/ros2_ws/install/' --exclude='/ros2_ws/log/' \
  /mnt/c/Users/Luka/Documents/Project/ROSBug-Hexapod/ \
  ~/projects/ROSBug-Hexapod/
```

若目標已存在，直接檢查並使用，不要反覆覆寫。Linux 與 Windows 副本不會自動同步；後續程式修改與建置使用 Linux 副本。

原生 Ubuntu 將既有 clone 放在 `~/projects/ROSBug-Hexapod`。只有尚無 clone 時才使用：

```bash
mkdir -p ~/projects
git clone https://github.com/A7med205/ROSBug-Hexapod.git ~/projects/ROSBug-Hexapod
```

檢查原始碼：

```bash
cd ~/projects/ROSBug-Hexapod
git remote -v
git rev-parse HEAD
test -f ros2_ws/src/hexapod_sim/package.xml && echo "ROS package found"
ls common robot_core gait_core posture_core
```

origin 應指向 A7med205 repository。保留完整 repository：CMake 需要 workspace 外的共用 Python core，不能只複製 hexapod_sim。其他 clone 路徑需同步替換後續 cd。

## 4. 安裝 ROS 2 Humble

依 [ROS 官方安裝指南](https://docs.ros.org/en/humble/Installation/Ubuntu-Install-Debs.html) 設定 ROS apt repository：

```bash
sudo add-apt-repository -y universe
sudo apt update
export ROS_APT_SOURCE_VERSION=$(curl -fsSL https://api.github.com/repos/ros-infrastructure/ros-apt-source/releases/latest | python3 -c 'import json,sys; print(json.load(sys.stdin)["tag_name"])')
curl -fL -o /tmp/ros2-apt-source.deb "https://github.com/ros-infrastructure/ros-apt-source/releases/download/${ROS_APT_SOURCE_VERSION}/ros2-apt-source_${ROS_APT_SOURCE_VERSION}.jammy_all.deb"
sudo dpkg -i /tmp/ros2-apt-source.deb
sudo apt update
sudo apt upgrade
sudo apt install -y ros-humble-desktop ros-dev-tools
source /opt/ros/humble/setup.bash
echo "$ROS_DISTRO"
ros2 --help
```

預期為 humble。若 upgrade 要求重啟，重啟後重新開 terminal 並 source。若已安裝 Humble，可略過 apt source 設定，但仍需下列工具與依賴。使用 Ubuntu 系統 Python，避免 Conda 或其他 virtual environment 干擾 ROS。

## 5. 安裝 ROSBug 依賴

```bash
sudo apt install -y build-essential python3-colcon-common-extensions python3-rosdep python3-pip
source /opt/ros/humble/setup.bash
cd ~/projects/ROSBug-Hexapod
```

首次才執行 `sudo rosdep init`；若 `/etc/ros/rosdep/sources.list.d/20-default.list` 已存在則略過。接著：

```bash
rosdep update
sudo apt update
rosdep install --from-paths ros2_ws/src --ignore-src --rosdistro humble -y
python3 -m pip install --user -r requirements.txt
rosdep check --from-paths ros2_ws/src --ignore-src --rosdistro humble
ros2 pkg prefix ros_gz_sim
ros2 pkg prefix ros_gz_bridge
ros2 pkg prefix gz_ros2_control
```

預期所有依賴解析成功。requirements.txt 目前只列 pyserial；ROS/Gazebo 依賴由 package.xml 決定。不要略過 rosdep 錯誤。版本配對見 [Gazebo ROS 安裝文件](https://gazebosim.org/docs/fortress/ros_installation/)。

## 6. 建置 workspace

```bash
cd ~/projects/ROSBug-Hexapod/ros2_ws
source /opt/ros/humble/setup.bash
colcon build --symlink-install --packages-select hexapod_sim
source install/setup.bash
ros2 pkg prefix hexapod_sim
ros2 launch hexapod_sim robot.launch.py --show-args
```

預期 `1 package finished`，prefix 指向此 workspace 的 install/hexapod_sim。失敗時先修正第一個錯誤；不要繼續 source 不完整的 install。修改 core 後重新 build 並重啟介面。

## 7. Terminal A：Gazebo 與 RViz

```bash
cd ~/projects/ROSBug-Hexapod/ros2_ws
source /opt/ros/humble/setup.bash
source install/setup.bash
ros2 launch hexapod_sim robot.launch.py sim:=true rviz:=true use_sim_time:=true
```

保持 terminal 開啟，等待控制器啟動。預期 Gazebo 顯示六足模型，RViz 開啟；spawn 位置 `(0, 0, 0.25)` m。

## 8. Terminal B：鍵盤控制

```bash
cd ~/projects/ROSBug-Hexapod/ros2_ws
source /opt/ros/humble/setup.bash
source install/setup.bash
ros2 run hexapod_sim sim_interface.py --ros-args -p wait_timeout:=60.0
```

將鍵盤焦點放在 B。預設 auto 模式：

1. 按 `u`，等站立完成。只有已確認站立才可用 `k` 略過。
2. 依序按 `5`、`w`（`5w`），觀察五步前進並等停止。
3. 輸入 `5o`，驗證旋轉並等停止。
4. 再輸入 `5w`，運動期間按 `0`，確認平順停止。
5. 停止後按 `j` 坐下；再次行走需先按 `u`。

auto 步數至少 2。要用單鍵 w/a/s/d/o/p 連續控制，按 `t` 循環到 normal（auto → posture → normal），以畫面模式為準。`0` 是 graceful gait stop，不是實體急停。

## 9. Terminal C：驗收介面

保持 A、B 執行，在第三個 terminal：

```bash
cd ~/projects/ROSBug-Hexapod/ros2_ws
source /opt/ros/humble/setup.bash
source install/setup.bash
ros2 control list_controllers
ros2 action list -t
ros2 topic echo /clock --once
ros2 topic echo /joint_states --once
ros2 param get /robot_state_publisher use_sim_time
```

通過條件：

- joint_state_broadcaster 與 joint_trajectory_controller 均為 active。
- `/joint_trajectory_controller/follow_joint_trajectory` 存在，型別為 control_msgs/action/FollowJointTrajectory。
- clock 有訊息，重複執行可見時間增加；Gazebo 未暫停。
- joint_states 包含 18 個關節及位置資料。
- use_sim_time 為 True，且模型可站立、行走、旋轉、停止、坐下。

echo 若一直等待，按 Ctrl+C 後排查。將 commit、版本與以上結果記入 Task 01，通過後才開始 Task 02。

## 10. 關閉與下次啟動

B 按 `0` 等停止，按 `j` 坐下，再按 `x` 離開。A 按 Ctrl+C 停止 launch。下次重做步驟 7–9；每個新 terminal 都需 source ROS 與 workspace。程式或依賴變更時才重做對應 build/install。

## 常見問題

| 症狀 | 處理 |
| --- | --- |
| ros2 找不到 | 確認在 Ubuntu Bash，source /opt/ros/humble/setup.bash。 |
| hexapod_sim 找不到 | 檢查 build 成功，source 正確的 install/setup.bash。 |
| Gazebo/control plugin 找不到 | 重做依賴檢查，確認 Humble apt source、rosdep 無錯誤且未混裝其他版本。 |
| robot_core 等 import 失敗 | 保留完整 clone，使用系統 Python，重新 build/source。 |
| GUI 無法顯示 | 先測 xclock，檢查 WSL 2、WSLg、GPU 驅動。 |
| OpenGL 錯誤或黑畫面 | 可在 A 暫用 `export LIBGL_ALWAYS_SOFTWARE=1` 後重新 launch 作診斷，效能會降低。 |
| action timeout | 查 A 第一個錯誤與 controller 狀態，確認 sim:=true；修復後重啟 B。 |
| w 無反應 | 確認 B 有焦點、u 已完成；auto 使用 5w 等 counted command。 |
| clock 不前進 | 確認 Gazebo 播放中且 bridge 已啟動。 |

只看模型可在關閉其他 launch 後執行 `ros2 launch hexapod_sim robot.launch.py sim:=false rviz:=true use_sim_time:=false`。此模式沒有 trajectory action server，不能驗收行走。

實體部署另見 ROSBug clone 的 docs/hardware-setup.md，需要 Raspberry Pi 與 Servo 2040。本指南已核對原始碼與官方資料；尚未在本機執行 Ubuntu 安裝、colcon build 或 GUI 模擬驗收。
