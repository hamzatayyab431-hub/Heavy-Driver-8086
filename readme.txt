==============================================================================
  _    _  ______   ___  __      __ __   __  
 | |  | ||  ____| / _ \ \ \    / / \ \ / /  
 | |__| || |__   / /_\ \ \ \  / /   \ V /   
 |  __  ||  __|  |  _  |  \ \/ /     \ /    
 | |  | || |____ | | | |   \  /      | |    
 |_|  |_||______| \_| |_/    \/       |_|    
                                            
      D R I V E R   8 0 8 6
==============================================================================

PROJECT TITLE: Heavy Driver 8086
COURSE:        Computer Organization & Assembly Language (COAL)
LANGUAGE:      x86 Assembly (NASM Syntax)
PLATFORM:      DOSBox

DEVELOPERS:
1. Ibrahim (24L-3064)
2. Hamza   (24L-0933)

==============================================================================
[ DESCRIPTION ]
"Heavy Driver 8086" is a high-speed vertical scrolling arcade game written 
entirely in x86 Assembly. The player controls a car racing through a three-lane 
road, dodging enemy vehicles and collecting fuel and coins. The game features 
smooth scrolling, background music, collision physics, and 4-way movement.

==============================================================================
[ KEY FEATURES ]
- **4-Way Movement:** Move Up, Down, Left, and Right to dodge traffic.
- **Multitasking:** Background music plays simultaneously with game logic 
  using Timer Interrupts (ISR).
- **Procedural Generation:** Obstacles, Coins, and Fuel spawn randomly.
- **Physics:** - Fuel decreases over time; refuel by collecting 'F'.
    - Score increases by distance and collecting Coins (*).
    - Visual "Spark" explosion effect upon collision.
- **User Interface:**
    - Animated Loading Screen with Progress Bar.
    - Two-step Player Input (Name & Roll Number).
    - In-game HUD (Score, Fuel, Player Name).
    - Pause (P) and Restart (R) functionality.

==============================================================================
[ HOW TO PLAY ]
1. Run the game in DOSBox.
2. Enter your Name and Roll Number when prompted.
3. Wait for the Loading Screen to complete.
4. **Controls:**
   [UP]    : Move Forward
   [DOWN]  : Move Backward
   [LEFT]  : Change Lane Left
   [RIGHT] : Change Lane Right
   [P]     : Pause Game (Resume with P)
   [R]     : Restart Game (On Game Over screen)
   [ESC]   : Exit Game

==============================================================================
[ HOW TO COMPILE & RUN ]
1. Open DOSBox.
2. Mount your directory.
3. Assemble: nasm c5.asm -o c5.com
4. Run: c5.com
==============================================================================