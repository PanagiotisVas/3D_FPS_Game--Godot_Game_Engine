# 3D FPS Game Implementation (Godot Engine)

![Status](https://img.shields.io/badge/Status-Completed-success)
![University](https://img.shields.io/badge/Context-University%20Project-blue)
![Tech](https://img.shields.io/badge/Tech-GDScript%20%7C%20Spark%20%7C%20Godot%20%Game%20%Engine-orange)

**University of Patras - CEID**
**Course:** Game Development
**Student:** Vasilopoulos Panagiotis (ID: 1097453)

## 🎮 Project Overview
This project is a 3D First-Person Shooter (FPS) developed in the Godot Engine. It features a custom character controller, physics-based interactions, and combat mechanics.

## Key Features

### 🌍 World & Environment
* **Level Design:** Built using Low Poly assets with auto-generated Trimesh Collision shapes for accurate physics.
* **Lighting:** Enhanced with SSAO, Glow, and Filmic Tonemapping for visual depth.
* **Interactive Elements:** Includes functional elevators (moving physics bodies) and animated moving objects.

### 🏃 Character Controller
* **Movement:** Physics-based movement with gravity and jumping.
* **Crouch:** Smooth transition with overhead obstacle detection (RayCast3D).
* **Immersive Effects:** Implemented Head Bob and Weapon Sway for realistic movement feedback.

### ⚔️ Combat System
* **Shooting:** Raycast-based ballistics with recoil animation and a visual Laser Sight to correct parallax errors.
* **Grenades:** RigidBody physics with impulse application, particle explosions, and camera shake effects.
* **C4 Explosives:** Remote detonation mechanic with two states: **Place** and **Detonate**.
* **Enemies:** Damageable targets that react to both gunfire and explosions.

### ⚙️ Mechanics & UI
* **Reload System:** 3-stage animation (Mag Out → Mag In → Slide) with synchronized 3D audio. Prevents shooting/aiming during reload.
* **UI:** Dynamic Ammo Counter and a blinking "Press C to Detonate" warning.

## ⌨️ Controls

| Key | Action |
| :--- | :--- |
| **W, A, S, D** | Movement |
| **Space** | Jump |
| **Ctrl** | Crouch |
| **Mouse** | Camera Look |
| **Left Click** | Shoot |
| **Right Click** | Aim (ADS) |
| **R** | Reload |
| **G** | Throw Grenade |
| **C** | Place C4 / Detonate |

---

### 🧍 Assets Setup
Due to GitHub file size limits, the asset files are hosted externally.

1. **Download** the assets from this link: [https://www.dropbox.com/scl/fi/95xscf7kitw2f43ferw64/Assets-3D-Game-Godot-Game-Engine.zip?rlkey=bvg9rg03v3h340s46dhc6w7g5&st=xl8gunft&dl=1]
2. **Extract** the contents of the zip file.
3. **Place** the extracted folder into the root folder of the project. Make sure the name of the folder is `assets`
