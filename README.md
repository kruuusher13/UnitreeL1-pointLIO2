# PointLIO for Unitree Go2 (Dockerized)
**Author:** Romir Malik

## Summary
This project implements a robust, containerized Point-LIO state estimation pipeline for the Unitree Go2 robot equipped with a Unitree L1 LiDAR. The system successfully ingests raw ROS 2 sensor data, corrects for extrinsic misalignments online, and generates a globally consistent 3D map and trajectory.

**Key Engineering Challenges Solved:**
* **Malformed Data Recovery:** The provided dataset was corrupted (metadata missing). A recovery and re-indexing strategy was implemented to restore the `sqlite3` database.
* **Cross-Platform Compatibility:** A universal Docker environment was built to ensure identical behavior on Apple Silicon (ARM64) and standard Linux (AMD64) machines.
* **Geometric Degeneracy:** The algorithm was tuned to handle "hallway" environments where symmetric geometry causes longitudinal drift.

---

## 2. Dataset Recovery
**Issue:** The provided bag file (`wfc_lidar.mcap/db3`) failed to open with standard tools, reporting missing metadata and index errors.

**Recovery Strategy:**
We utilized the `ros2 bag reindex` tool to rebuild the `metadata.yaml` file from the raw SQLite3 storage.

**Command Used:**
```bash
ros2 bag reindex wfc_lidar_0 sqlite3

```

**Result:** Restored 1615 LiDAR messages (**~15 Hz**) and 26713 IMU messages (**~245 Hz**).

---

## 3. Environment & Build Structure

The project uses a **Multi-Stage Docker Build** to isolate dependencies and ensure a clean runtime environment.

* **Base Image:** `ros:humble-ros-base`
* **Dependencies:** PCL, Glog/Gflags, Foxglove Bridge.
* **Build System:** `colcon build --symlink-install` via a custom `entrypoint.sh`.

**To Build:**

```bash
./run_docker.sh

```

---

## 4. Sanity Checks & Data Verification

Before running the SLAM pipeline, we performed a rigorous inspection of the input data to ensure integrity and correct coordinate systems.

### 4.1 Message Rates (Heartbeat Check)

**Objective:** Confirm sensor data is flowing at the expected frequency.

* **LiDAR (`/utlidar/cloud`):** Verified stable at **~15 Hz**.
* **IMU (`/utlidar/imu`):** Verified stable at **~245 Hz**.

*Figure 4.1: Terminal output showing message rates.*

### 4.2 Coordinate Frames & Raw Data

**Objective:** Verify message headers and correct data parsing.

* **Frame ID:** Confirmed as `unilidar_lidar`.
* **Visual Check:** The point cloud renders a coherent 360° FOV with no distortion, confirming `lidar_type: 2` is correct.

*Figure 4.2: Verification of Frame ID and Raw Data.*

---

## 5. Configuration Changes

The core configuration is located in `src/point_lio_ros2/config/unitree_l1.yaml`.

| Parameter | Value | Explanation |
| --- | --- | --- |
| **`lidar_type`** | **`2`** | Raw data is standard `sensor_msgs/PointCloud2`, not Livox custom format. |
| **`extrinsic_est_en`** | **`true`** | **Critical.** Enables online calibration to fix the sensor mounting tilt. |
| **`filter_size_surf`** | **`0.1`** | Voxel size. `0.1m` retains enough detail for the corridor. Increasing this causes drift. |
| **`blind`** | **`0.1`** | Minimum range. `0.1m` removes lens noise but keeps the robot body visible for verification. |

---

## 6. Experimental Results

### Phase 1: Baseline (Golden Run)

**Objective:** Establish standard performance with optimal settings.
**Config:** `extrinsic_est_en: true`, `filter: 0.1`, `blind: 0.1`.

**Result:** The system initializes correctly. However, drift occurs at **T+45s** when the robot rotates in a featureless corridor (Geometric Degeneracy).

| Initialization | Drift Point | Trajectory |
| --- | --- | --- |
|  |  |  |
| *Fig 6.1: Start* | *Fig 6.2: Drift* | *Fig 6.3: Path* |

---

### Phase 2: Debugging Experiments

#### Experiment A: Voxel Size Analysis

* **Hypothesis:** Increasing voxel size to 0.5m will reduce noise but remove critical features.
* **Change:** `filter_size_surf`: `0.1`  `0.5`.
* **Outcome:** **Degraded**. The map became sparse ("blocky"), and the estimator drifted earlier because it couldn't track the small features on the corridor walls.

*Figure 6.4: Sparse Map & Early Drift (Exp A).*

#### Experiment B: Blind Spot / Self-Reflection

* **Hypothesis:** The robot sees its own chassis. Filtering this out might improve velocity estimation.
* **Change:** `blind`: `0.1`  `0.5`.
* **Outcome:** **Neutral**. The map is cleaner (no "robot ghost"), but the corridor drift persisted. This confirms the drift is environmental, not due to self-reflection.

*Figure 6.5: Clean Map (No Robot Body) (Exp B).*

#### Experiment C: Extrinsic Necessity Test

* **Hypothesis:** Online extrinsic calibration is required for this specific dataset.
* **Change:** `extrinsic_est_en`: `true`  `false`.
* **Outcome:** **Failed**. The map immediately tilted (ramped), proving that the pre-configured extrinsics do not match the actual sensor mounting.

*Figure 6.6: Tilted Floor (Extrinsics OFF) (Exp C).*

---

## 7. How to Run

1. **Start Docker:**
```bash
./run_docker.sh

```


2. **Launch Algorithm (Terminal 1):**
```bash
# For Mac/Foxglove (Visualization on Port 8765):
ros2 launch point_lio demo_foxglove.launch.py

# For Ubuntu/RViz (Standard View):
ros2 launch point_lio submission.launch.py

```


3. **Play Data (Terminal 2):**
```bash
# Open new terminal inside container:
docker exec -it $(docker ps -lq) bash
source /entrypoint.sh

# Play bag:
ros2 bag play /root/bags/wfc_lidar_0

```



```

```