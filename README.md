# 🚗 Heavy Driver 8086

> A high-speed vertical scrolling arcade game developed entirely in **x86 Assembly** for the **COAL (Computer Organization & Assembly Language)** Final Project.

**Developers:**
* **Ibrahim** (24L-3064)
* **Hamza Tayyab** (24L-0933)

---

## 📖 Project Overview
**Heavy Driver 8086** demonstrates the power of low-level programming by creating a fully functional game engine without external libraries. The game runs directly on the 8086 architecture (simulated via DOSBox) and manages hardware resources manually.

The player pilots a car through heavy traffic on a three-lane highway. The objective is to survive as long as possible by dodging obstacles, managing a depleting fuel gauge, and collecting bonus stars.

## ✨ Key Features
* **4-Way Movement Mechanics:**Unlike simple lane-switchers, this game allows full freedom to move Up, Down, Left, and Right to navigate tight spaces.
* **Multitasking Engine:** Utilizes **Hardware Interrupts (Timer ISR 08h)** to play background music and update game logic simultaneously without freezing the CPU.
* **Visual Effects:** Features a custom **Spark/Explosion animation** rendered instantly upon collision.
* **Resource Management:** A functional **Fuel System** that drains over time, requiring the player to collect Fuel Tanks ('F') to survive.
* **Procedural Generation:** Obstacles, Coins, and Fuel spawn based on a Linear Feedback Shift Register (LFSR) algorithm for random gameplay.
* **User Interface:**
  * Animated Loading Screen with progress bar.
  * Two-stage input system (Name & Roll Number).
  * Real-time HUD displaying Score, Fuel, and Player Name.

## 🕹️ Controls
| Key | Action |
| :--- | :--- |
| **UP / DOWN** | Move Car Forward / Backward |
| **LEFT / RIGHT** | Change Lanes |
| **P** | Pause Game (Press P to Resume) |
| **ESC** | Exit Game |
| **R** | Restart (Available on Game Over Screen) |

## 🛠️ Technical Implementation
This project showcases mastery of the following Assembly concepts:
1.  **Direct Video Memory Access (0xB800):** - The game writes characters and attribute bytes directly to VRAM for high-performance rendering (60 FPS).
2.  **Interrupt Service Routines (ISR):** - **INT 08h (Timer):** Hooked to drive the game loop, scrolling, and background music notes.
    - **INT 16h (Keyboard):** Custom handling for non-blocking input.
    - **INT 21h (DOS):** Used for safe program termination.
3.  **Memory Management:** - Efficient use of `push/pop` for stack balancing during subroutine calls.
    - Custom buffers for saving/restoring screen states (Pause Menu).

## 🚀 How to Run
This game requires a DOS Emulator (like DOSBox).

1.  **Clone the Repository:**
    ```bash
    git clone [https://github.com/YourUsername/Heavy-Driver-8086.git](https://github.com/YourUsername/Heavy-Driver-8086.git)
    ```
2.  **Open DOSBox** and mount the project folder:
    ```bash
    mount c c:\path\to\Heavy-Driver-8086
    c:
    ```
3.  **Assemble and Run:**
    *(Requires NASM installed and configured)*
    ```bash
    nasm c5.asm -o c5.com
    c5.com
    ```

## 📸 Assets
* **Language:** x86 Assembly (NASM Syntax)
* **Environment:** MS-DOS (DOSBox)

---
*Developed for the Fall 2025 Semester.*
