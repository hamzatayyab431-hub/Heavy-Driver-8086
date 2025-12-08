org 0x100

jmp first_start

top_left dw 1475*2  ; car position
road_marks dw 30*2
buffer times 80 dw 0
pause_buffer times 210 dw 0
exit_buffer times 240 dw 0
score dw 0
game_over db 0

player_lane db 1   ; 0=left, 1=middle, 2=right

score_str db 'SCORE: ', 0

pause_title db 'PAUSED', 0
pause_resume db 'Resume (Press P)', 0
pause_exit db 'Exit (Press ESC)', 0

; Lane byte offsets from start-of-row (160). 
lane0 dw 102   ; left lane
lane1 dw 132    ; middle lane
lane2 dw 162     ; right lane

spawn_timer  dw 0       ; countdown to next spawn (frames)
rng_seed     dw 0       ; mutable seed
last_lane db 0FFh    
bonus_timer  dw 8
bonus_toggle db 0  

fuel         dw 50       ; starting fuel (50)
max_fuel     dw 99      ; cap after pickups
fuel_timer   dw 0         ; countdown until next fuel spawn
FUEL_SPAWN_TICKS equ 18   ; spawn cadence in frames

; fuel drain control
fuel_drain_ctr   db 0         ; counter, increments each tick
FUEL_DRAIN_TICKS equ 4        ; change this to 6/8 for slower drain





; Loading screen data
loading_title db 'LOADING...', 0
loading_bar_fill db 219    ; Full block character for filled portion
loading_bar_empty db 176   ; Light shade for empty portion
loading_bar_width equ 40   ; Width of loading bar
loading_progress db 0      ; Current progress (0-40)
;after loading_progress db 0
loading_tip1 db 'TIP: Use arrow keys to dodge!', 0
loading_tip2 db 'TIP: Collect yellow stars for bonus!', 0
loading_tip3 db 'TIP: Press P to pause anytime!', 0
game_over_title   db "  GAME OVER!  ", 0
final_score_str   db "FINAL SCORE:    ", 0
restart_msg       db "PRESS ANY KEY TO RESTART", 0

intro_title db "HEAVY DRIVER 8086", 0
intro_line1 db "Created by:", 0
intro_line2 db "Ibrahim Shah 24l-3064", 0
intro_line3 db "  Hamza Tayyab 24l-0933", 0
intro_line4 db "BCS 3G", 0
intro_line5 db "Fall 2025", 0
inst_title db "HOW TO PLAY", 0
inst_line1 db "CONTROLS:", 0
inst_line2 db "ARROWS : Move Car (Up/Down/Left/Right)", 0
inst_line3 db "P KEY  : Pause Game", 0
inst_line4 db "ESC    : Exit Game", 0
inst_key   db "PRESS ANY KEY TO CONTINUE...", 0

menu_title db "HEAVY DRIVER 8086", 0
menu_start db "Start Game (Press Y)", 0
menu_exit db "Exit (Press ESC)", 0

exit_confirm_msg db "ARE YOU SURE YOU WANT TO EXIT?", 0
exit_yes db "Yes (Press Y)", 0
exit_no db "No (Press N)", 0
exit_option db "Exit (Press ESC)", 0
restart_option db "Restart Game (Press R)", 0

frame_counter db 0
scroll_speed db 3        ; Adjust this value (2-5) for speed
timer_active db 0        ; 0=paused, 1=running

player_name db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0  ; Buffer for player name (max 19 chars + null)
name_length db 0            ; Current length of name
name_prompt db 'Enter Your Name:', 0
name_label db 'PLAYER: ', 0
cursor_pos dw 0
; --- Add these below player_name definition ---
player_roll_no db 0,0,0,0,0,0,0,0,0,0,0,0  ; Buffer for Roll No
roll_length db 0                           ; Length of Roll No
roll_prompt db 'Enter Roll No:', 0         ; Prompt text

; Music/Sound Data
; Note frequencies (in Hz) for PC speaker
note_C4  dw 262
note_D4  dw 294
note_E4  dw 330
note_F4  dw 349
note_G4  dw 392
note_A4  dw 440
note_B4  dw 494
note_C5  dw 523
note_D5  dw 587
note_E5  dw 659
note_REST dw 0

; Simple background music sequence (melody)
; Format: frequency (word), duration in timer ticks (word)
background_music:
    dw 392, 10    ; G4
    dw 440, 10    ; A4
    dw 494, 10    ; B4
    dw 523, 20    ; C5 (longer)
    dw 494, 10    ; B4
    dw 440, 10    ; A4
    dw 392, 20    ; G4 (longer)
    dw 330, 10    ; E4
    dw 392, 10    ; G4
    dw 440, 20    ; A4 (longer)
    dw 0, 10      ; REST
    dw 0, 0       ; End marker

music_index dw 0          ; Current position in music
music_timer dw 0          ; Timer for current note duration
music_enabled db 1        ; 1=music on, 0=music off


;;screen clearing
clear_screen:
    mov ax, 0xb800
    mov es, ax
    mov di, 0
    mov cx, 2000
    mov ax, 0x0720
    cld
    rep stosw
    ret


;;
;;road design
draw_road: 
;; Description: Draws the 3-lane road with lane dividers and road edges
;; Input:       [road_marks] - offset for road positioning
;; Output:      Road displayed on screen with white lane markers and red edges
;; Registers:   AX, BX, CX, DX, DI, ES (modified)
;; Details:     Creates gray lane dividers (0x7020) and red road edges (0x4020)
;;              across multiple rows to form the game's road layout
    mov di, [road_marks]
    add di, 160
    mov ax, 0xb800
    mov es, ax
    mov ax, 0x7020
    cld    
    mov dx, 9		
l2: 
    mov bx, 3
l3:
    mov cx, 2
    cld
    rep stosw
    mov cx, 2
    add di, 30
    cld
    rep stosw
    add di, 122
    
    dec bx
    jnz l3   
    add di, 320
    dec dx
    jnz l2   
    mov di, [road_marks]
    add di, 160
    sub di, 30
    mov ax, 0xb800
    mov es, ax
    cld   
    mov dx, 13
l4:
    mov ax, 0x4020
    mov cx, 2
    cld
    rep stosw
    mov cx, 2
    add di, 90
    cld
    rep stosw    
    mov ax, 0x7020
    add di, 62
    mov cx, 2
    cld
    rep stosw
    mov cx, 2
    add di, 90
    cld
    rep stosw
    add di, 62
    dec dx
    jnz l4   
    ret
;;
;;clearing car
clear_car:
;;Description: Erases the car sprite from its current position on screen
;; Input:       [top_left] - current car position
;; Output:      Car area cleared with blank spaces
;; Registers:   AX, BX, CX, DI, ES (modified)
;; Details:     Overwrites the 9x6 character car sprite with spaces (0x0720)
;;              to prepare for redrawing at new position
    mov ax, 0xb800
    mov es, ax
    cld
    
    mov di, [top_left]
    mov ax, 0x0720
    mov cx, 3
    rep stosw 
    mov ax, 0x0720
    stosw
    mov ax, 0x0720
    stosw
    mov ax, 0x0720
    stosw
    mov cx, 3
    mov ax, 0x0720
    rep stosw
    add di, 140  
    mov ax, 0x0720
    stosw
    mov ax, 0x0720
    stosw
    mov ax, 0x0720
    stosw
    mov ax, 0x0720
    mov cx, 5
    rep stosw
    mov ax, 0x0720
    stosw
    mov ax, 0x0720
    stosw
    mov ax, 0x0720
    stosw
    add di, 140
    
    mov bx, 2
l6:
    mov ax, 0x0720
    mov cx, 3
    rep stosw 
    mov ax, 0x0720
    stosw
    mov ax, 0x0720
    stosw
    mov ax, 0x0720
    stosw
    mov cx, 3
    mov ax, 0x0720
    rep stosw
    add di, 142
    dec bx
    jnz l6
    sub di, 2
    
    mov ax, 0x0720
    stosw
    mov ax, 0x0720
    stosw
    mov ax, 0x0720
    mov cx, 2
    rep stosw 
    mov ax, 0x0720
    stosw
    mov ax, 0x0720
    stosw
    mov ax, 0x0720
    stosw
    mov cx, 2
    mov ax, 0x0720
    rep stosw
    mov ax, 0x0720
    stosw
    mov ax, 0x0720
    stosw
    add di, 140
    
    mov ax, 0x0720
    stosw
    mov ax, 0x0720
    stosw
    mov ax, 0x0720
    stosw
    mov ax, 0x0720
    stosw
    mov ax, 0x0720
    stosw
    mov ax, 0x0720
    stosw
    mov ax, 0x0720
    stosw
    mov ax, 0x0720
    stosw
    mov ax, 0x0720
    stosw
    
    ret
	
;; 
;;clearing top row so obstacle does not appear after scroll
clear_top_road_row:
;; Description: Clears the top row of the road after scrolling
;; Input:       None
;; Output:      Top road row cleared to prevent obstacle duplication
;; Registers:   AX, CX, DI, ES (preserved via stack)
;; Details:     Clears three lane sections at row 1 to remove artifacts
;;              after screen scroll operation
    push ax
    push cx
    push di
    push es
  
    mov ax, 0B800h
    mov es, ax
    mov ax, 0x0720
    cld
    
    mov di, 160
    add di, 34
    mov cx, 12
    rep stosw
    
    add di, 6 
    mov cx, 13
    rep stosw
  
    add di, 8  
    mov cx, 13
    rep stosw
    
    pop es
    pop di
    pop cx
    pop ax
    ret
;;
;;tree design	
draw_tree:
;; Description: Draws decorative trees on both sides of the road
;; Input:       None
;; Output:      6 trees displayed on left and right margins
;; Registers:   AX, CX, DI, ES (modified)
;; Details:     Draws green foliage (0x2020) and brown trunks (0x0020)
;;              for 3 trees on each side at various row positions
;;              Also draws grass background (0x6020)
    mov ax, 0B800h
    mov es, ax
    cld
    
    ; First, draw the grass background (keep original)
    mov ax, 0x6020          ; Brown/dark green grass
    mov dx, 25
    mov di, 160
.draw_grass:
    mov cx, 15
    rep stosw
    add di, 98
    mov cx, 16
    rep stosw
    dec dx
    jnz .draw_grass

    ; ========================================
    ; TREE 1 (Left side, rows 2-6)
    ; ========================================
    
    ; Tree 1 - Green leaves (top) - Row 2
    mov ax, 0x2020          ; Green block (leaves)
    mov di, (2*80 + 2)*2    ; Row 2, Column 2
    mov cx, 3
    rep stosw
    
    ; Tree 1 - More leaves - Row 3
    mov di, (3*80 + 1)*2
    mov cx, 5
    rep stosw
    
    ; Tree 1 - Dense foliage - Row 4
    mov di, (4*80 + 1)*2
    mov cx, 5
    rep stosw
    
    ; Tree 1 - Brown trunk - Row 5-6
    mov ax, 0x0020
    mov di, (5*80 + 2)*2
    mov cx, 1
    rep stosw
    
    mov di, (6*80 + 2)*2
    mov cx, 1
    rep stosw

    ; ========================================
    ; TREE 2 (Left side, rows 8-12)
    ; ========================================
    
    ; Tree 2 - Leaf top - Row 8
    mov ax, 0x2020          ; Green
    mov di, (8*80 + 4)*2
    mov cx, 4
    rep stosw
    
    ; Tree 2 - Wide foliage - Row 9
    mov di, (9*80 + 3)*2
    mov cx, 6
    rep stosw
    
    ; Tree 2 - Dense middle - Row 10
    mov di, (10*80 + 3)*2
    mov cx, 6
    rep stosw
    
    ; Tree 2 - Brown trunk - Rows 11-12
    mov ax, 0x0020
       
    mov di, (11*80 + 5)*2
    mov cx, 1
    rep stosw
    
    mov di, (12*80 + 5)*2
    mov cx, 1
    rep stosw

    ; ========================================
    ; TREE 3 (Left side, rows 15-20)
    ; ========================================
    
    ; Tree 3 - Small top - Row 15
    mov ax, 0x2020
    mov di, (15*80 + 3)*2
    mov cx, 3
    rep stosw
    
    ; Tree 3 - Wide leaves - Row 16-17
    mov di, (16*80 + 2)*2
    mov cx, 5
    rep stosw
    
    mov di, (17*80 + 2)*2
    mov cx, 5
    rep stosw
    
    ; Tree 3 - Thick trunk - Rows 18-20
    mov ax, 0x0020

    mov di, (18*80 + 3)*2
    mov cx, 1
    rep stosw
    
    mov di, (19*80 + 3)*2
    mov cx, 1
    rep stosw
    
    mov di, (20*80 + 3)*2
    mov cx, 1
    rep stosw

    ; ========================================
    ; TREE 4 (Right side, rows 2-6)
    ; ========================================
    
    ; Tree 4 - Leaf crown - Row 2
    mov ax, 0x2020
    mov di, (2*80 + 73)*2
    mov cx, 4
    rep stosw
    
    ; Tree 4 - Full foliage - Rows 3-4
    mov di, (3*80 + 72)*2
    mov cx, 6
    rep stosw
    
    mov di, (4*80 + 72)*2
    mov cx, 6
    rep stosw
    
    ; Tree 4 - Brown trunk - Rows 5-6
    mov ax, 0x0020

    mov di, (5*80 + 74)*2
    mov cx, 1
    rep stosw
    
    mov di, (6*80 + 74)*2
    mov cx, 1
    rep stosw

    ; ========================================
    ; TREE 5 (Right side, rows 9-14)
    ; ========================================
    
    ; Tree 5 - Top leaves - Row 9
    mov ax, 0x2020
    mov di, (9*80 + 71)*2
    mov cx, 5
    rep stosw
    
    ; Tree 5 - Wide crown - Rows 10-11
    mov di, (10*80 + 70)*2
    mov cx, 7
    rep stosw
    
    mov di, (11*80 + 70)*2
    mov cx, 7
    rep stosw
    
    ; Tree 5 - Thick trunk - Rows 12-14
    mov ax, 0x0020

    mov di, (12*80 + 73)*2
    mov cx, 1
    rep stosw
    
    mov di, (13*80 + 73)*2
    mov cx, 1
    rep stosw
    
    mov di, (14*80 + 73)*2
    mov cx, 1
    rep stosw

    ; ========================================
    ; TREE 6 (Right side, rows 17-22)
    ; ========================================
    
    ; Tree 6 - Small top - Row 17
    mov ax, 0x2020
    mov di, (17*80 + 72)*2
    mov cx, 4
    rep stosw
    
    ; Tree 6 - Wide foliage - Rows 18-20
    mov di, (18*80 + 71)*2
    mov cx, 6
    rep stosw
    
    mov di, (19*80 + 71)*2
    mov cx, 6
    rep stosw
    
    mov di, (20*80 + 71)*2
    mov cx, 6
    rep stosw
    
    ; Tree 6 - Brown trunk - Rows 21-22
    mov ax, 0x0020

    mov di, (21*80 + 73)*2
    mov cx, 1
    rep stosw
    
    mov di, (22*80 + 73)*2
    mov cx, 1
    rep stosw

    ret

;;drawing car design
draw_car:
;; Description: Draws player's car sprite and detects collisions
;; Input:       [top_left] - car position, [score] - current score
;; Output:      Car displayed at position, collision flag set if hit
;;              [game_over] set to 1 on collision, score incremented if bonus
;; Registers:   AX, BX, CX, DI, ES (modified)
;; Details:     Draws 9x6 character car with blue body (0x1020), cyan windows
;;              (0xB020), gray tires (0x6020), and white stripes (0x2020).
;;              Checks each pixel for obstacles (non-0x0720) or bonuses (0x0E2A)
;;              Returns collision status via stack
    mov ax, 0xb800
    mov es, ax
    cld

    push word 0         ; Push collision flag (0 = no collision)
    mov di, [top_left]

    ; Row 0: First line of car body
    mov cx, 3
.row0_left:
    mov ax, [es:di]
    cmp ax, 0x0720
    je .row0_left_ok
    cmp ax, 0x0E2A      ; Check if bonus
    je .collect_bonus_row0_left
    cmp ax, 0x0B46      ; Check if fuel
    je .collect_fuel_row0_left
    pop ax
    push word 1         ; Set collision flag
    jmp .row0_left_ok

.collect_bonus_row0_left:
    add word [score], 100
    call play_bonus_sound
    mov word [es:di], 0x0720
    jmp .row0_left_ok

.collect_fuel_row0_left:
    call collect_fuel_here
    jmp .row0_left_ok

.row0_left_ok:
    mov ax, 0x1020
    stosw
    loop .row0_left

    mov ax, [es:di]
    cmp ax, 0x0720
    je .row0_stripe1_ok
    cmp ax, 0x0E2A
    je .collect_bonus_row0_s1
    cmp ax, 0x0B46
    je .collect_fuel_row0_s1
    pop ax
    push word 1
    jmp .row0_stripe1_ok

.collect_bonus_row0_s1:
    add word [score], 100
    call play_bonus_sound
    mov word [es:di], 0x0720
    jmp .row0_stripe1_ok

.collect_fuel_row0_s1:
    call collect_fuel_here
    jmp .row0_stripe1_ok

.row0_stripe1_ok:
    mov ax, 0x2020
    stosw

    mov ax, [es:di]
    cmp ax, 0x0720
    je .row0_body1_ok
    cmp ax, 0x0E2A
    je .collect_bonus_row0_b1
    cmp ax, 0x0B46
    je .collect_fuel_row0_b1
    pop ax
    push word 1
    jmp .row0_body1_ok

.collect_bonus_row0_b1:
    add word [score], 100
    call play_bonus_sound
    mov word [es:di], 0x0720
    jmp .row0_body1_ok

.collect_fuel_row0_b1:
    call collect_fuel_here
    jmp .row0_body1_ok

.row0_body1_ok:
    mov ax, 0x1020
    stosw

    mov ax, [es:di]
    cmp ax, 0x0720
    je .row0_stripe2_ok
    cmp ax, 0x0E2A
    je .collect_bonus_row0_s2
    cmp ax, 0x0B46
    je .collect_fuel_row0_s2
    pop ax
    push word 1
    jmp .row0_stripe2_ok

.collect_bonus_row0_s2:
    add word [score], 100
    call play_bonus_sound
    mov word [es:di], 0x0720
    jmp .row0_stripe2_ok

.collect_fuel_row0_s2:
    call collect_fuel_here
    jmp .row0_stripe2_ok

.row0_stripe2_ok:
    mov ax, 0x2020
    stosw

    mov cx, 3
.row0_right:
    mov ax, [es:di]
    cmp ax, 0x0720
    je .row0_right_ok
    cmp ax, 0x0E2A      ; Check if bonus (star)
    je .collect_bonus_row0_right
    cmp ax, 0x0B46      ; Check if fuel
    je .collect_fuel_row0_right
    pop ax
    push word 1         ; Set collision flag
    jmp .row0_right_ok

.collect_bonus_row0_right:
    add word [score], 100
    call play_bonus_sound
    mov word [es:di], 0x0720
    jmp .row0_right_ok

.collect_fuel_row0_right:
    call collect_fuel_here
    jmp .row0_right_ok

.row0_right_ok:
    mov ax, 0x1020
    stosw
    loop .row0_right

    add di, 140

    ; Row 1: Tires and body
    mov ax, [es:di]
    cmp ax, 0x0720
    je .row1_tire1_ok
    cmp ax, 0x0E2A
    je .collect_bonus_row1_t1
    cmp ax, 0x0B46
    je .collect_fuel_row1_t1
    pop ax
    push word 1
    jmp .row1_tire1_ok

.collect_bonus_row1_t1:
    add word [score], 100
    call play_bonus_sound
    mov word [es:di], 0x0720
    jmp .row1_tire1_ok

.collect_fuel_row1_t1:
    call collect_fuel_here
    jmp .row1_tire1_ok

.row1_tire1_ok:
    mov ax, 0x6020
    stosw

    mov ax, [es:di]
    cmp ax, 0x0720
    je .row1_tire2_ok
    cmp ax, 0x0E2A
    je .collect_bonus_row1_t2
    cmp ax, 0x0B46
    je .collect_fuel_row1_t2
    pop ax
    push word 1
    jmp .row1_tire2_ok

.collect_bonus_row1_t2:
    add word [score], 100
    call play_bonus_sound
    mov word [es:di], 0x0720
    jmp .row1_tire2_ok

.collect_fuel_row1_t2:
    call collect_fuel_here
    jmp .row1_tire2_ok

.row1_tire2_ok:
    mov ax, 0x6020
    stosw

    mov ax, [es:di]
    cmp ax, 0x0720
    je .row1_body_ok
    cmp ax, 0x0E2A
    je .collect_bonus_row1_body
    cmp ax, 0x0B46
    je .collect_fuel_row1_body
    pop ax
    push word 1
    jmp .row1_body_ok

.collect_bonus_row1_body:
    add word [score], 100
    call play_bonus_sound
    mov word [es:di], 0x0720
    jmp .row1_body_ok

.collect_fuel_row1_body:
    call collect_fuel_here
    jmp .row1_body_ok

.row1_body_ok:
    mov ax, 0x1020
    stosw

    mov cx, 5
.row1_mirror:
    mov ax, [es:di]
    cmp ax, 0x0720
    je .row1_mirror_ok
    cmp ax, 0x0E2A
    je .collect_bonus_row1_mirror
    cmp ax, 0x0B46
    je .collect_fuel_row1_mirror
    pop ax
    push word 1
    jmp .row1_mirror_ok

.collect_bonus_row1_mirror:
    add word [score], 100
    call play_bonus_sound
    mov word [es:di], 0x0720
    jmp .row1_mirror_ok

.collect_fuel_row1_mirror:
    call collect_fuel_here
    jmp .row1_mirror_ok

.row1_mirror_ok:
    mov ax, 0xB020
    stosw
    loop .row1_mirror

    mov ax, [es:di]
    cmp ax, 0x0720
    je .row1_body2_ok
    cmp ax, 0x0E2A
    je .collect_bonus_row1_b2
    cmp ax, 0x0B46
    je .collect_fuel_row1_b2
    pop ax
    push word 1
    jmp .row1_body2_ok

.collect_bonus_row1_b2:
    add word [score], 100
    call play_bonus_sound
    mov word [es:di], 0x0720
    jmp .row1_body2_ok

.collect_fuel_row1_b2:
    call collect_fuel_here
    jmp .row1_body2_ok

.row1_body2_ok:
    mov ax, 0x1020
    stosw

    mov ax, [es:di]
    cmp ax, 0x0720
    je .row1_tire3_ok
    cmp ax, 0x0E2A
    je .collect_bonus_row1_t3
    cmp ax, 0x0B46
    je .collect_fuel_row1_t3
    pop ax
    push word 1
    jmp .row1_tire3_ok

.collect_bonus_row1_t3:
    add word [score], 100
    call play_bonus_sound
    mov word [es:di], 0x0720
    jmp .row1_tire3_ok

.collect_fuel_row1_t3:
    call collect_fuel_here
    jmp .row1_tire3_ok

.row1_tire3_ok:
    mov ax, 0x6020
    stosw

    mov ax, [es:di]
    cmp ax, 0x0720
    je .row1_tire4_ok
    cmp ax, 0x0E2A
    je .collect_bonus_row1_t4
    cmp ax, 0x0B46
    je .collect_fuel_row1_t4
    pop ax
    push word 1
    jmp .row1_tire4_ok

.collect_bonus_row1_t4:
    add word [score], 100
    call play_bonus_sound
    mov word [es:di], 0x0720
    jmp .row1_tire4_ok

.collect_fuel_row1_t4:
    call collect_fuel_here
    jmp .row1_tire4_ok

.row1_tire4_ok:
    mov ax, 0x6020
    stosw

    add di, 140

    ; Rows 2-3: Main body
    mov bx, 2
.body_rows:
    push bx

    mov cx, 3
.body_left:
    mov ax, [es:di]
    cmp ax, 0x0720
    je .body_left_ok
    cmp ax, 0x0E2A
    je .collect_bonus_body_left
    cmp ax, 0x0B46
    je .collect_fuel_body_left
    pop bx
    pop ax
    push word 1
    push bx
    jmp .body_left_ok

.collect_bonus_body_left:
    add word [score], 100
    call play_bonus_sound
    mov word [es:di], 0x0720
    jmp .body_left_ok

.collect_fuel_body_left:
    call collect_fuel_here
    jmp .body_left_ok

.body_left_ok:
    mov ax, 0x1020
    stosw
    loop .body_left

    mov ax, [es:di]
    cmp ax, 0x0720
    je .body_stripe1_ok
    cmp ax, 0x0E2A
    je .collect_bonus_body_s1
    cmp ax, 0x0B46
    je .collect_fuel_body_s1
    pop bx
    pop ax
    push word 1
    push bx
    jmp .body_stripe1_ok

.collect_bonus_body_s1:
    add word [score], 100
    call play_bonus_sound
    mov word [es:di], 0x0720
    jmp .body_stripe1_ok

.collect_fuel_body_s1:
    call collect_fuel_here
    jmp .body_stripe1_ok

.body_stripe1_ok:
    mov ax, 0x2020
    stosw

    mov ax, [es:di]
    cmp ax, 0x0720
    je .body_center_ok
    cmp ax, 0x0E2A
    je .collect_bonus_body_center
    cmp ax, 0x0B46
    je .collect_fuel_body_center
    pop bx
    pop ax
    push word 1
    push bx
    jmp .body_center_ok

.collect_bonus_body_center:
    add word [score], 100
    call play_bonus_sound
    mov word [es:di], 0x0720
    jmp .body_center_ok

.collect_fuel_body_center:
    call collect_fuel_here
    jmp .body_center_ok

.body_center_ok:
    mov ax, 0x1020
    stosw

    mov ax, [es:di]
    cmp ax, 0x0720
    je .body_stripe2_ok
    cmp ax, 0x0E2A
    je .collect_bonus_body_s2
    cmp ax, 0x0B46
    je .collect_fuel_body_s2
    pop bx
    pop ax
    push word 1
    push bx
    jmp .body_stripe2_ok

.collect_bonus_body_s2:
    add word [score], 100
    call play_bonus_sound
    mov word [es:di], 0x0720
    jmp .body_stripe2_ok

.collect_fuel_body_s2:
    call collect_fuel_here
    jmp .body_stripe2_ok

.body_stripe2_ok:
    mov ax, 0x2020
    stosw

    mov cx, 3
.body_right:
    mov ax, [es:di]
    cmp ax, 0x0720
    je .body_right_ok
    cmp ax, 0x0E2A
    je .collect_bonus_body_right
    cmp ax, 0x0B46
    je .collect_fuel_body_right
    pop bx
    pop ax
    push word 1
    push bx
    jmp .body_right_ok

.collect_bonus_body_right:
    add word [score], 100
    call play_bonus_sound
    mov word [es:di], 0x0720
    jmp .body_right_ok

.collect_fuel_body_right:
    call collect_fuel_here
    jmp .body_right_ok

.body_right_ok:
    mov ax, 0x1020
    stosw
    loop .body_right

    add di, 142
    pop bx
    dec bx
    jnz .body_rows

    sub di, 2

    ; Row 4: Bottom with tires (REAR TIRES!)
    mov ax, [es:di]
    cmp ax, 0x0720
    je .row4_tire1_ok
    cmp ax, 0x0E2A
    je .collect_bonus_row4_t1
    cmp ax, 0x0B46
    je .collect_fuel_row4_t1
    pop ax
    push word 1
    jmp .row4_tire1_ok

.collect_bonus_row4_t1:
    add word [score], 100
    call play_bonus_sound
    mov word [es:di], 0x0720
    jmp .row4_tire1_ok

.collect_fuel_row4_t1:
    call collect_fuel_here
    jmp .row4_tire1_ok

.row4_tire1_ok:
    mov ax, 0x6020
    stosw

    mov ax, [es:di]
    cmp ax, 0x0720
    je .row4_tire2_ok
    cmp ax, 0x0E2A
    je .collect_bonus_row4_t2
    cmp ax, 0x0B46
    je .collect_fuel_row4_t2
    pop ax
    push word 1
    jmp .row4_tire2_ok

.collect_bonus_row4_t2:
    add word [score], 100
    call play_bonus_sound
    mov word [es:di], 0x0720
    jmp .row4_tire2_ok

.collect_fuel_row4_t2:
    call collect_fuel_here
    jmp .row4_tire2_ok

.row4_tire2_ok:
    mov ax, 0x6020
    stosw

    mov cx, 2
.row4_body1:
    mov ax, [es:di]
    cmp ax, 0x0720
    je .row4_body1_ok
    cmp ax, 0x0E2A
    je .collect_bonus_row4_b1
    cmp ax, 0x0B46
    je .collect_fuel_row4_b1
    pop ax
    push word 1
    jmp .row4_body1_ok

.collect_bonus_row4_b1:
    add word [score], 100
    call play_bonus_sound
    mov word [es:di], 0x0720
    jmp .row4_body1_ok

.collect_fuel_row4_b1:
    call collect_fuel_here
    jmp .row4_body1_ok

.row4_body1_ok:
    mov ax, 0x1020
    stosw
    loop .row4_body1

    mov ax, [es:di]
    cmp ax, 0x0720
    je .row4_stripe1_ok
    cmp ax, 0x0E2A
    je .collect_bonus_row4_s1
    cmp ax, 0x0B46
    je .collect_fuel_row4_s1
    pop ax
    push word 1
    jmp .row4_stripe1_ok

.collect_bonus_row4_s1:
    add word [score], 100
    call play_bonus_sound
    mov word [es:di], 0x0720
    jmp .row4_stripe1_ok

.collect_fuel_row4_s1:
    call collect_fuel_here
    jmp .row4_stripe1_ok

.row4_stripe1_ok:
    mov ax, 0x2020
    stosw

    mov ax, [es:di]
    cmp ax, 0x0720
    je .row4_body2_ok
    cmp ax, 0x0E2A
    je .collect_bonus_row4_b2
    cmp ax, 0x0B46
    je .collect_fuel_row4_b2
    pop ax
    push word 1
    jmp .row4_body2_ok

.collect_bonus_row4_b2:
    add word [score], 100
    call play_bonus_sound
    mov word [es:di], 0x0720
    jmp .row4_body2_ok

.collect_fuel_row4_b2:
    call collect_fuel_here
    jmp .row4_body2_ok

.row4_body2_ok:
    mov ax, 0x1020
    stosw

    mov ax, [es:di]
    cmp ax, 0x0720
    je .row4_stripe2_ok
    cmp ax, 0x0E2A
    je .collect_bonus_row4_s2
    cmp ax, 0x0B46
    je .collect_fuel_row4_s2
    pop ax
    push word 1
    jmp .row4_stripe2_ok

.collect_bonus_row4_s2:
    add word [score], 100
    call play_bonus_sound
    mov word [es:di], 0x0720
    jmp .row4_stripe2_ok

.collect_fuel_row4_s2:
    call collect_fuel_here
    jmp .row4_stripe2_ok

.row4_stripe2_ok:
    mov ax, 0x2020
    stosw

    mov cx, 2
.row4_body3:
    mov ax, [es:di]
    cmp ax, 0x0720
    je .row4_body3_ok
    cmp ax, 0x0E2A
    je .collect_bonus_row4_b3
    cmp ax, 0x0B46
    je .collect_fuel_row4_b3
    pop ax
    push word 1
    jmp .row4_body3_ok

.collect_bonus_row4_b3:
    add word [score], 100
    call play_bonus_sound
    mov word [es:di], 0x0720
    jmp .row4_body3_ok

.collect_fuel_row4_b3:
    call collect_fuel_here
    jmp .row4_body3_ok

.row4_body3_ok:
    mov ax, 0x1020
    stosw
    loop .row4_body3

    mov ax, [es:di]
    cmp ax, 0x0720
    je .row4_tire3_ok
    cmp ax, 0x0E2A
    je .collect_bonus_row4_t3
    cmp ax, 0x0B46
    je .collect_fuel_row4_t3
    pop ax
    push word 1
    jmp .row4_tire3_ok

.collect_bonus_row4_t3:
    add word [score], 100
    call play_bonus_sound
    mov word [es:di], 0x0720
    jmp .row4_tire3_ok

.collect_fuel_row4_t3:
    call collect_fuel_here
    jmp .row4_tire3_ok

.row4_tire3_ok:
    mov ax, 0x6020
    stosw

    mov ax, [es:di]
    cmp ax, 0x0720
    je .row4_tire4_ok
    cmp ax, 0x0E2A
    je .collect_bonus_row4_t4
    cmp ax, 0x0B46
    je .collect_fuel_row4_t4
    pop ax
    push word 1
    jmp .row4_tire4_ok

.collect_bonus_row4_t4:
    add word [score], 100
    call play_bonus_sound
    mov word [es:di], 0x0720
    jmp .row4_tire4_ok

.collect_fuel_row4_t4:
    call collect_fuel_here
    jmp .row4_tire4_ok

.row4_tire4_ok:
    mov ax, 0x6020
    stosw

    add di, 140

    ; Row 5: Back lights
    mov ax, [es:di]
    cmp ax, 0x0720
    je .row5_body1_ok
    cmp ax, 0x0E2A
    je .collect_bonus_row5_b1
    cmp ax, 0x0B46
    je .collect_fuel_row5_b1
    pop ax
    push word 1
    jmp .row5_body1_ok

.collect_bonus_row5_b1:
    add word [score], 100
    call play_bonus_sound
    mov word [es:di], 0x0720
    jmp .row5_body1_ok

.collect_fuel_row5_b1:
    call collect_fuel_here
    jmp .row5_body1_ok

.row5_body1_ok:
    mov ax, 0x1020
    stosw

    mov ax, [es:di]
    cmp ax, 0x0720
    je .row5_light1_ok
    cmp ax, 0x0E2A
    je .collect_bonus_row5_l1
    cmp ax, 0x0B46
    je .collect_fuel_row5_l1
    pop ax
    push word 1
    jmp .row5_light1_ok

.collect_bonus_row5_l1:
    add word [score], 100
    call play_bonus_sound
    mov word [es:di], 0x0720
    jmp .row5_light1_ok

.collect_fuel_row5_l1:
    call collect_fuel_here
    jmp .row5_light1_ok

.row5_light1_ok:
    mov ax, 0x4020
    stosw

    mov ax, [es:di]
    cmp ax, 0x0720
    je .row5_body2_ok
    cmp ax, 0x0E2A
    je .collect_bonus_row5_b2
    cmp ax, 0x0B46
    je .collect_fuel_row5_b2
    pop ax
    push word 1
    jmp .row5_body2_ok

.collect_bonus_row5_b2:
    add word [score], 100
    call play_bonus_sound
    mov word [es:di], 0x0720
    jmp .row5_body2_ok

.collect_fuel_row5_b2:
    call collect_fuel_here
    jmp .row5_body2_ok

.row5_body2_ok:
    mov ax, 0x1020
    stosw

    mov ax, [es:di]
    cmp ax, 0x0720
    je .row5_stripe1_ok
    cmp ax, 0x0E2A
    je .collect_bonus_row5_s1
    cmp ax, 0x0B46
    je .collect_fuel_row5_s1
    pop ax
    push word 1
    jmp .row5_stripe1_ok

.collect_bonus_row5_s1:
    add word [score], 100
    call play_bonus_sound
    mov word [es:di], 0x0720
    jmp .row5_stripe1_ok

.collect_fuel_row5_s1:
    call collect_fuel_here
    jmp .row5_stripe1_ok

.row5_stripe1_ok:
    mov ax, 0x2020
    stosw

    mov ax, [es:di]
    cmp ax, 0x0720
    je .row5_body3_ok
    cmp ax, 0x0E2A
    je .collect_bonus_row5_b3
    cmp ax, 0x0B46
    je .collect_fuel_row5_b3
    pop ax
    push word 1
    jmp .row5_body3_ok

.collect_bonus_row5_b3:
    add word [score], 100
    call play_bonus_sound
    mov word [es:di], 0x0720
    jmp .row5_body3_ok

.collect_fuel_row5_b3:
    call collect_fuel_here
    jmp .row5_body3_ok

.row5_body3_ok:
    mov ax, 0x1020
    stosw

    mov ax, [es:di]
    cmp ax, 0x0720
    je .row5_stripe2_ok
    cmp ax, 0x0E2A
    je .collect_bonus_row5_s2
    cmp ax, 0x0B46
    je .collect_fuel_row5_s2
    pop ax
    push word 1
    jmp .row5_stripe2_ok

.collect_bonus_row5_s2:
    add word [score], 100
    call play_bonus_sound
    mov word [es:di], 0x0720
    jmp .row5_stripe2_ok

.collect_fuel_row5_s2:
    call collect_fuel_here
    jmp .row5_stripe2_ok

.row5_stripe2_ok:
    mov ax, 0x2020
    stosw

    mov ax, [es:di]
    cmp ax, 0x0720
    je .row5_body4_ok
    cmp ax, 0x0E2A
    je .collect_bonus_row5_b4
    cmp ax, 0x0B46
    je .collect_fuel_row5_b4
    pop ax
    push word 1
    jmp .row5_body4_ok

.collect_bonus_row5_b4:
    add word [score], 100
    call play_bonus_sound
    mov word [es:di], 0x0720
    jmp .row5_body4_ok

.collect_fuel_row5_b4:
    call collect_fuel_here
    jmp .row5_body4_ok

.row5_body4_ok:
    mov ax, 0x1020
    stosw

    mov ax, [es:di]
    cmp ax, 0x0720
    je .row5_light2_ok
    cmp ax, 0x0E2A
    je .collect_bonus_row5_l2
    cmp ax, 0x0B46
    je .collect_fuel_row5_l2
    pop ax
    push word 1
    jmp .row5_light2_ok

.collect_bonus_row5_l2:
    add word [score], 100
    call play_bonus_sound
    mov word [es:di], 0x0720
    jmp .row5_light2_ok

.collect_fuel_row5_l2:
    call collect_fuel_here
    jmp .row5_light2_ok

.row5_light2_ok:
    mov ax, 0x4020
    stosw

    mov ax, [es:di]
    cmp ax, 0x0720
    je .row5_body5_ok
    cmp ax, 0x0E2A
    je .collect_bonus_row5_b5
    cmp ax, 0x0B46
    je .collect_fuel_row5_b5
    pop ax
    push word 1
    jmp .row5_body5_ok

.collect_bonus_row5_b5:
    add word [score], 100
    call play_bonus_sound
    mov word [es:di], 0x0720
    jmp .row5_body5_ok

.collect_fuel_row5_b5:
    call collect_fuel_here
    jmp .row5_body5_ok

.row5_body5_ok:
    mov ax, 0x1020
    stosw

    add di, 142

    ; Row 6: Road color below car
    mov ax, 0x0720
    mov cx, 9
    rep stosw

    ; Check collision flag
    pop ax
    cmp ax, 1
    je .set_collision

    ; No collision - car drawn successfully
    mov byte [game_over], 0
    ret

.set_collision:
 
    
    ; 1. Draw the Spark (Star and X pattern)
    mov di, [top_left]
    add di, 164         ; Approximate center of car
    
    mov ax, 0B800h
    mov es, ax
    
    mov word [es:di], 0x4E2A      ; Center: Yellow '*' on Red background
    mov word [es:di-2], 0x0C78    ; Left:   Light Red 'x'
    mov word [es:di+2], 0x0C78    ; Right:  Light Red 'x'
    mov word [es:di-160], 0x0C78  ; Up:     Light Red 'x'
    mov word [es:di+160], 0x0C78  ; Down:   Light Red 'x'
    
    ; 2. Play Sound (This acts as the delay so you can see the spark)
    call play_collision_sound
    
    ; 3. Trigger Game Over
    mov byte [game_over], 1
    
    ; 4. Return immediately (Don't loop here!)
    ret
;;
;; generating random numbers utility
get_bios_tick:
;; Description: Retrieves BIOS timer tick count for random number generation
;; Input:       None
;; Output:      AX = current BIOS tick count
;; Registers:   AX, DS, SI (DS preserved via stack)
;; Details:     Reads from BIOS data area at 0040:006C to get system timer
;;              Used as entropy source for random number generation
    push ds
    mov ax, 0x0040
    mov ds, ax
    mov si, 0x006C
    mov ax, [si]
    pop ds
    ret

get_random_mod:
;; Description: Generates pseudo-random number using modulo operation
;; Input:       BX = modulo value (maximum + 1)
;; Output:      AL = random number in range [0, BX-1]
;; Registers:   AX, DX, BX (BX preserved via stack)
;; Details:     Uses BIOS tick, score, and mutable seed ([rng_seed]) for
;;              randomness. Result = (tick XOR score XOR seed) MOD BX
    push bx
    call get_bios_tick
    xor ax, [score]
    mov dx, ax
    xor dx, [rng_seed]
    mov [rng_seed], dx
    mov ax, dx
    xor dx, dx
    div bx
    mov al, dl
    pop bx
    ret


;; obstacles design
draw_obstacle_at_lane:
;; Description: Draws enemy car obstacle at specified lane and row
;; Input:       AL = lane number (0=left, 1=middle, 2=right)
;;              AH = row number (0-2 for top three rows)
;; Output:      Obstacle car drawn on screen if position is valid road space
;; Registers:   AX, BX, CX, DX, SI, DI (all preserved via stack)
;; Details:     Draws 9x6 character enemy car with gray/brown colors.
;;              Only draws if target position contains road (0x0720)
;;              Uses [lane0], [lane1], [lane2] for horizontal positioning
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    movzx bx, ah
    mov di, bx
    shl di, 7
    add di, bx
    shl di, 1
    add di, 160

    cmp al, 0
    je .use_lane0
    cmp al, 1
    je .use_lane1
    mov ax, [lane2]
    add di, ax
    jmp .lane_selected

.use_lane0:
    mov ax, [lane0]
    add di, ax
    jmp .lane_selected

.use_lane1:
    mov ax, [lane1]
    add di, ax
.lane_selected:
    mov ax, 0B800h
    mov es, ax
	
	    ; CHECK if position is on road (0x0720) before drawing
    mov ax, [es:di]
    cmp ax, 0x0720
    je .draw_it         ; If road, draw
    jmp .done_drawing   ; Otherwise skip (use regular jmp)
    
.draw_it:
	
    cld

    mov ax, 0x7010
    mov cx, 3
    rep stosw
    mov ax, 0x6010
    stosw
    mov ax, 0x7010
    stosw
    mov ax, 0x6010
    stosw
    mov cx, 3
    mov ax, 0x7010
    rep stosw
    add di, 140

    mov ax, 0x6020
    stosw
    mov ax, 0x6020
    stosw
    mov ax, 0x7010
    stosw
    mov ax, 0x7020
    mov cx, 5
    rep stosw
    mov ax, 0x7010
    stosw
    mov ax, 0x6020
    stosw
    mov ax, 0x6020
    stosw
    add di, 140

    mov bx, 2
.ob_l1:
    mov ax, 0x7010
    mov cx, 3
    rep stosw
    mov ax, 0x6010
    stosw
    mov ax, 0x7010
    stosw
    mov ax, 0x6010
    stosw
    mov cx, 3
    mov ax, 0x7010
    rep stosw
    add di, 142
    dec bx
    jnz .ob_l1
    sub di, 2

    mov ax, 0x6020
    stosw
    mov ax, 0x6020
    stosw
    mov ax, 0x7010
    mov cx, 2
    rep stosw
    mov ax, 0x6010
    stosw
    mov ax, 0x7010
    stosw
    mov ax, 0x6010
    stosw
    mov cx, 2
    mov ax, 0x7010
    rep stosw
    mov ax, 0x6020
    stosw
    mov ax, 0x6020
    stosw
    add di, 140

    mov ax, 0x7010
    stosw
    mov ax, 0x4020
    stosw
    mov ax, 0x7010
    stosw
    mov ax, 0x6010
    stosw
    mov ax, 0x7010
    stosw
    mov ax, 0x6010
    stosw
    mov ax, 0x7010
    stosw
    mov ax, 0x4020
    stosw
    mov ax, 0x7010
    stosw

.done_drawing:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret


;;
;;bonus Start
;;
;; drawing bonus (yellow asterisk)
draw_bonus_at_lane:
;; Description: Draws collectible bonus star at specified lane and row
;; Input:       AL = lane number (0=left, 1=middle, 2=right)
;;              AH = row number (0-2)
;; Output:      Yellow asterisk (0x0E2A) drawn if position is valid
;; Registers:   AX, BX, CX, DX, SI, DI (all preserved via stack)
;; Details:     Places bright yellow '*' character in center of lane.
;;              Only draws on empty road space (0x0720)
;;              Awards 100 points when collected by player
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    ; Calculate row position (ah = row 0-2)
    movzx bx, ah
    mov di, bx
    shl di, 7
    add di, bx
    shl di, 1
    add di, 160

    ; Select lane (al = 0, 1, or 2)
    cmp al, 0
    je .use_lane0_bonus
    cmp al, 1
    je .use_lane1_bonus
    mov ax, [lane2]
    add di, ax
    jmp .lane_selected_bonus

.use_lane0_bonus:
    mov ax, [lane0]
    add di, ax
    jmp .lane_selected_bonus

.use_lane1_bonus:
    mov ax, [lane1]
    add di, ax
    
.lane_selected_bonus:
    mov ax, 0B800h
    mov es, ax
    
    ; Center it in the lane
    add di, 8
    
    ; CHECK if position is on road (0x0720) before drawing
    mov ax, [es:di]
    cmp ax, 0x0720
    jne .skip_draw      ; If not road, don't draw
    
    ; Draw yellow asterisk only on road
    mov ax, 0x0E2A      ; Bright yellow '*'
    stosw
    jmp .done_draw

.skip_draw:
    ; Don't draw if not on road
    
.done_draw:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret


;;
;;generating random obstacles
; draw_fuel_at_lane - tiny helper, same style as draw_bonus_at_lane
; Inputs: AL = lane (0..2), AH = row (0..2)
draw_fuel_at_lane:
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    movzx bx, ah
    mov di, bx
    shl di, 7
    add di, bx
    shl di, 1
    add di, 160

    cmp al, 0
    je .use_lane0_f
    cmp al, 1
    je .use_lane1_f
    mov ax, [lane2]
    add di, ax
    jmp .lane_selected_f

.use_lane0_f:
    mov ax, [lane0]
    add di, ax
    jmp .lane_selected_f

.use_lane1_f:
    mov ax, [lane1]
    add di, ax

.lane_selected_f:
    mov ax, 0B800h
    mov es, ax

    add di, 8               ; center in lane
    mov ax, [es:di]
    cmp ax, 0x0720         ; only draw on road
    jne .skip_draw_fuel

    ; bright cyan 'F' (attribute 0x0B, 'F' = 0x46)
    mov ax, 0x0B46
    stosw

.skip_draw_fuel:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret


collect_fuel_here:
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    ; --- verify tile is a fuel tile (word match) ---
    mov ax, [es:di]          ; read current word at tile
    cmp ax, 0x0B46
    jne .no_collect          ; not a fuel tile -> bail

    ; Clear the tile immediately to prevent any other collect handler from double-counting
    mov word [es:di], 0x0720 ; restore to road (or whatever space tile you use)

    ; Now safely update fuel (AX scratch)
    mov ax, [fuel]           ; current fuel (word)
    add ax, 10              ; +50 per pickup

    ; clamp to max_fuel (word)
    mov bx, [max_fuel]
    cmp ax, bx
    jle .store_it
    mov ax, bx
.store_it:
    mov [fuel], ax

    ; optional: play sound here (uncomment if you have sound routine)
    call play_bonus_sound

.no_collect:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
collect_coin_here:
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    ; check whether the tile at ES:DI is a coin (yellow star)
    mov ax, [es:di]
    cmp ax, 0x0E2A          ; '*' with yellow attr
    jne .no_collect

    ; clear the tile
    mov word [es:di], 0x0720

    ; update score
    add word [score], 100
    call show_score

    ; play pickup sound (same as fuel or change later)
    call play_bonus_sound

.no_collect:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret



spawn_random_obstacle:
;; Description: Spawns enemy cars at random intervals and lanes
;; Input:       [spawn_timer] - countdown to next spawn
;;              [last_lane] - previous obstacle lane
;; Output:      New obstacle drawn on road, timers updated
;; Registers:   AX, BX, CX, DX (all preserved via stack)
;; Details:     Uses timer-based spawning (12-24 frames between spawns).
;;              Attempts to avoid placing consecutive obstacles in same lane
;;              (5 retry attempts, defaults to middle if all fail)
    push ax
    push bx
    push cx
    push dx
    
    mov ax, [spawn_timer]
    cmp ax, 0
    je .need_spawn
    dec ax
    mov [spawn_timer], ax
    jmp .done
    
.need_spawn:
    mov bx, 13
    call get_random_mod
    add al, 12
    movzx ax, al
    mov [spawn_timer], ax
    
    ; Pick lane with retry limit
    mov cx, 5           ; Maximum 5 retries
.pick_lane:
    mov bx, 3
    call get_random_mod
    mov dl, al          ; Save in DL (safer)
    mov al, [last_lane]
    cmp dl, al
    jne .lane_ok        ; Different lane found!
    
    loop .pick_lane     ; Try again (max 5 times)
    
    ; If all retries failed, just use any lane
    mov dl, 1           ; Default to middle lane
    
.lane_ok:
    mov [last_lane], dl
    mov al, dl          ; Lane in AL
    
    ; Pick random row
    mov bx, 3
    call get_random_mod
    mov ah, al          ; Row in AH
    mov al, dl          ; Lane back in AL
    
    call draw_obstacle_at_lane
    
.done:
    pop dx
    pop cx
    pop bx
    pop ax
    ret
;;


spawn_random_bonus:
    push ax
    push bx
    push cx
    push dx

    ; --- countdown like obstacle spawn ---
    mov ax, [bonus_timer]
    cmp ax, 0
    je  .need_bonus_spawn
    dec ax
    mov [bonus_timer], ax
    jmp .bonus_done

.need_bonus_spawn:
    ; reset timer (same behaviour for both fuel and coin)
    mov word [bonus_timer], 8      ; tune frequency as you like

    ; ---------- common lane + row selection (same for fuel & coin) ----------
    ; lane: 0..2
    mov bx, 3
    call get_random_mod
    mov cl, al                      ; lane cached in CL

    ; row: 0..2
    mov bx, 3
    call get_random_mod
    mov ah, al                      ; row in AH, shared

    ; ---------- shared type selection using toggle ----------
    mov al, [bonus_toggle]
    xor al, 1                       ; flip 0 <-> 1 each spawn
    mov [bonus_toggle], al          ; persist new state

    cmp al, 0
    je  .spawn_coin                 ; 0 -> coin, 1 -> fuel

    ; ---------- fuel path ----------
    mov al, cl                      ; lane back into AL
    ; AH already has row
    call draw_fuel_at_lane
    jmp .bonus_done

.spawn_coin:
    ; ---------- coin path ----------
    mov al, cl                      ; lane in AL
    ; AH already has row
    call draw_bonus_at_lane

.bonus_done:
    pop dx
    pop cx
    pop bx
    pop ax
    ret


;;ISR
timer_isr:
;; Description: Timer interrupt service routine - main game loop handler
;; Input:       [timer_active] - enable/disable flag
;;              [frame_counter], [scroll_speed] - frame timing
;; Output:      Game state updated, screen scrolled, objects moved
;; Registers:   All registers preserved via stack
;; Details:     Called ~18.2 times per second by hardware timer.
;;              Updates music, handles arrow keys, scrolls screen, spawns
;;              obstacles/bonuses, detects collisions, updates score.
;;              Chains to original timer ISR via [old_timer]
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push ds
    push es
    
    mov ax, cs
    mov ds, ax
    
    ; Update background music
    call update_music
    call show_score
    call show_fuel

    
    ; Check if timer should be active
    cmp byte [timer_active], 0
    je .skip_scroll
    
    ; Increment frame counter
    inc byte [frame_counter]
    mov al, [frame_counter]
    cmp al, [scroll_speed]
    jl .skip_scroll              ; If counter < speed, skip
    
    ; Reset counter
    mov byte [frame_counter], 0
    
    ; Only scroll if game not over
    cmp byte [game_over], 0
    jne .skip_scroll
    
    ; Handle ONLY arrow keys (not pause)
    call handle_arrow_keys
    
    call clear_car
    call spawn_random_obstacle
	 call spawn_random_bonus
    call scroll_down
    call clear_top_road_row
    call draw_car
    ; --- controlled fuel decrement (throttled) ---
    ; increment per-tick counter
    mov al, [fuel_drain_ctr]
    inc al
    cmp al, FUEL_DRAIN_TICKS
    jb .fd_skip_decr
    ; reached threshold -> reset counter and decrement fuel
    mov al, 0
    mov [fuel_drain_ctr], al

    mov ax, [fuel]
    cmp ax, 0
    je .FUEL_ZERO_HANDLER
    dec ax
    mov [fuel], ax
    cmp ax, 0
    jne .FUEL_CONTINUE
    ; fallthrough to zero handler if it became zero
.FUEL_ZERO_HANDLER:
    mov byte [game_over], 1
    mov byte [timer_active], 0
.FUEL_CONTINUE:
    jmp .fd_after
.fd_skip_decr:
    mov [fuel_drain_ctr], al
.fd_after:


    
    ; Check if collision occurred
    cmp byte [game_over], 1
    je .collision_detected
    
    inc word [score]
    call show_score
    jmp .skip_scroll
    
.collision_detected:
    ; Stop timer when collision happens
    mov byte [timer_active], 0
    
.skip_scroll:
    pop es
    pop ds
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    
    jmp far [cs:old_timer]
	
	;;screen scrolling 
scroll_down:

    push ds

    mov ax, 0b800h
    mov es, ax
    mov ds, ax
    mov cx, 1920
    mov si, 3838
    mov di, 3998
    std
    rep movsw
    cld

    mov ax, 0b800h
    mov ds, ax
    mov ax, cs
    mov es, ax
    mov cx, 80
    mov si, 3840
    mov di, buffer
    cld
    rep movsw

    mov ax, cs
    mov ds, ax
    mov ax, 0b800h
    mov es, ax
    mov cx, 80
    mov si, buffer
    mov di, 160
    cld
    rep movsw

    pop ds
    ret
	
	;;
;; Clear keyboard buffer
clear_keyboard_buffer:

    push ax
.clear_loop:
    mov ah, 01h
    int 16h
    jz .done
    mov ah, 00h
    int 16h
    jmp .clear_loop
.done:
    pop ax
    ret
;;
;;delay
big_delay:
;; Description: Creates time delay using nested loops
;; Input:       None
;; Output:      ~20 iterations of 65535-count delay
;; Registers:   BX, CX (modified)
;; Details:     Outer loop (BX=20) * inner loop (CX=0xFFFF)
;;              Used for timed pauses in menus and transitions
    mov bx, 20
delay:
    mov cx, 0xFFFF
delay_loop:
    loop delay_loop
    dec bx
    jnz delay	
    ret

;;
;;score logic
show_score:
;; Description: Displays current score in top-right corner of screen
;; Input:       [score] - current game score
;;              [score_str] - "SCORE: " label
;; Output:      Score displayed as "SCORE: XXXX" at row 0
;; Registers:   AX, BX, CX, DX, SI, DI (all preserved via stack)
;; Details:     Converts score to 4-digit decimal string using division
;;              Displays label in white (0x0F) at position 136

    push ax
    push bx
    push cx
    push dx
    push si
    push di

    mov ax, 0B800h
    mov es, ax
    mov di, 136

    mov si, score_str
.print_label:
    lodsb
    cmp al, 0
    je .print_digits
    mov ah, 0x0F
    stosw
    jmp .print_label

.print_digits:
    mov ax, [score]
    mov cx, 4
    lea si, [buffer + 8]
.convert_loop:
    xor dx, dx
    mov bx, 10
    div bx
    add dl, '0'
    dec si
    mov [si], dl
    loop .convert_loop

    mov cx, 4
.print_loop:
    mov al, [si]
    mov ah, 0x0F
    stosw
    inc si
    loop .print_loop

    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret


show_fuel:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push es

    mov ax, 0B800h
    mov es, ax

    ; row 0, col 40 -> di = 40 * 2 = 80
    mov di, 80

    ; write "FUEL: " (white, attr 0x0F) — 6 chars
    mov cx, 6
    mov si, fuel_label_chars  ; inline char table below
.sf_write_label:
    lodsb               ; AL = char
    cmp al, 0
    je .sf_done_label
    mov ah, 0x0F
    stosw
    loop .sf_write_label
.sf_done_label:

    ; fetch fuel (0..100)
    mov ax, [fuel]
    cmp ax, 100
    jae .sf_print_100

    ; compute tens & units (we want at least two digits)
    xor dx, dx
    mov bx, 10
    div bx              ; ax=tens, dx=units

    ; if tens==0, print ' ' then units (so " F" becomes " 5"?) — prefer leading zero? We'll print two digits, leading space if tens=0
    mov bl, al          ; tens in bl
    mov bh, dl          ; units in bh (temp)

    ; print tens digit or space (bright cyan attr 0x0B)
    cmp bl, 0
    jne .sf_print_tens_digit
    mov al, ' '         ; space
    mov ah, 0x0B
    stosw
    jmp .sf_print_units
.sf_print_tens_digit:
    add bl, '0'
    mov al, bl
    mov ah, 0x0B
    stosw

.sf_print_units:
    mov al, bh
    add al, '0'
    mov ah, 0x0B
    stosw
    jmp .sf_done

.sf_print_100:
    mov ax, (0x0B << 8) | '1'
    stosw
    mov ax, (0x0B << 8) | '0'
    stosw
    mov ax, (0x0B << 8) | '0'
    stosw

.sf_done:
    pop es
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; inline label characters (zero-terminated)
fuel_label_chars db 'F','U','E','L',':',' ',0


show_player_name:
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    mov ax, 0B800h
    mov es, ax
    mov di, 8           ; Start at column 4 (8 bytes from left)

    ; Print "PLAYER: " label
    mov si, name_label
.print_label:
    lodsb
    cmp al, 0
    je .print_name
    mov ah, 0x0F
    stosw
    jmp .print_label

.print_name:
    ; Print player name
    mov si, player_name
    movzx cx, byte [name_length]
.print_loop:
    lodsb
    mov ah, 0x0E        ; Bright yellow
    stosw
    loop .print_loop

    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

handle_arrow_keys:
    mov ah, 01h
    int 16h
    jz .keys_done_trampoline

    ; --- Check Scan Codes ---
    cmp ah, 4Bh     ; Left arrow
    je .do_left_jump
    cmp ah, 4Dh     ; Right arrow
    je .do_right_jump
    cmp ah, 48h     ; UP arrow
    je .do_up_jump
    cmp ah, 50h     ; DOWN arrow
    je .do_down_jump
    
    ; Consume unhandled keys
    mov ah, 00h
    int 16h
    ret

.keys_done_trampoline:
    ret

; --- Jump Relays ---
.do_left_jump:
    jmp .read_and_move_left
.do_right_jump:
    jmp .read_and_move_right
.do_up_jump:
    jmp .read_and_move_up
.do_down_jump:
    jmp .read_and_move_down

; --- MOVEMENT LOGIC ---

.read_and_move_left:
    mov ah, 00h
    int 16h
    mov al, [player_lane]
    cmp al, 0
    jle .done_move
    
    call clear_car
    dec byte [player_lane]
    sub word [top_left], 30   ; CORRECTED: 30 bytes left
    call draw_car
    jmp .done_move

.read_and_move_right:
    mov ah, 00h
    int 16h
    mov al, [player_lane]
    cmp al, 2
    jge .done_move
    
    call clear_car
    inc byte [player_lane]
    add word [top_left], 30   ; CORRECTED: 30 bytes right
    call draw_car
    jmp .done_move

.read_and_move_up:
    mov ah, 00h
    int 16h
    ; Boundary: Don't go too high (e.g. Row 3 = 480)
    mov bx, [top_left]
    cmp bx, 480     
    jle .done_move
    
    call clear_car
    sub word [top_left], 160  ; Move Up 1 row
    call draw_car
    jmp .done_move

.read_and_move_down:
    mov ah, 00h
    int 16h
    ; Boundary: Don't go too low (e.g. Row 22 = 3520)
    mov bx, [top_left]
    cmp bx, 3520    
    jge .done_move
    
    call clear_car
    add word [top_left], 160  ; Move Down 1 row
    call draw_car
    jmp .done_move

.done_move:
    ret
pause_game:
    mov byte [timer_active], 0
    
    ; Clear keyboard buffer
    call clear_keyboard_buffer
    
    ; Save the screen area that will be covered by pause box
    ; Box is at rows 10-16 (7 rows), cols 25-55 (30 cols)
    push es
    push ds
    
    mov ax, 0B800h
    mov ds, ax
    mov ax, cs
    mov es, ax
    
    ; Save screen buffer to pause_buffer
    mov si, (10*80 + 25)*2  ; Source: screen position
    mov di, pause_buffer     ; Destination: pause buffer
    mov bx, 7               ; 7 rows
.save_loop:
    push si
    push di
    mov cx, 30              ; 30 columns
    rep movsw
    pop di
    pop si
    add si, 160             ; Next screen row
    add di, 60              ; Next buffer row (30 words = 60 bytes)
    dec bx
    jnz .save_loop
    
    pop ds
    pop es
    
    ; Now draw pause box
    mov ax, 0B800h
    mov es, ax
    
    ; Draw gray box (rows 10-16, cols 25-55)
    mov di, (10*80 + 25)*2
    mov cx, 30
    mov ax, 0x7020      ; Gray background
    mov bx, 7           ; 7 rows
.draw_box:
    push cx
    push di
.draw_row:
    stosw
    loop .draw_row
    pop di
    add di, 160
    pop cx
    dec bx
    jnz .draw_box

    ; "PAUSED" title (Row 11)
    mov di, (11*80 + 37)*2
    mov si, pause_title
.print_pause:
    lodsb
    cmp al, 0
    je .print_resume
    mov ah, 0x7E      ; Bright yellow on gray
    stosw
    jmp .print_pause

.print_resume:
    ; "Resume (Press P)" (Row 13)
    mov di, (13*80 + 32)*2
    mov si, pause_resume
.print_res:
    lodsb
    test al, al
    jz .print_exit
    mov ah, 0x72      ; Green on gray
    stosw
    jmp .print_res

.print_exit:
    ; "Exit (Press ESC)" (Row 14)
    mov di, (14*80 + 32)*2
    mov si, pause_exit
.print_ex:
    lodsb
    test al, al
    jz .wait_resume
    mov ah, 0x74      ; Red on gray
    stosw
    jmp .print_ex

.wait_resume:
    ; Clear buffer before waiting
    call clear_keyboard_buffer
    
.wait_key:
    ; Wait for keypress
    mov ah, 00h
    int 16h
    
    ; Check for P to resume
    cmp al, 'p'
    je .restore
    cmp al, 'P'
    je .restore
    
    ; Check for ESC to exit
    cmp ah, 01h       ; ESC scan code
    je .do_exit
    
    jmp .wait_key

.do_exit:
    call exit_confirmation
    ; If user chose "No", exit_confirmation already restored the pause screen
    ; Just continue waiting for input
    jmp .wait_key

.restore:
    ; Restore the saved screen area
    push es
    push ds
    
    mov ax, cs
    mov ds, ax
    mov ax, 0B800h
    mov es, ax
    
    mov si, pause_buffer     ; Source: saved buffer
    mov di, (10*80 + 25)*2  ; Destination: screen position
    mov bx, 7               ; 7 rows
.restore_loop:
    push si
    push di
    mov cx, 30              ; 30 columns
    rep movsw
    pop di
    pop si
    add di, 160             ; Next screen row
    add si, 60              ; Next buffer row
    dec bx
    jnz .restore_loop
    
    pop ds
    pop es
    
    ; Clear buffer before resuming
    call clear_keyboard_buffer
    
    ; Resume timer
    mov byte [timer_active], 1
    
    ret
	
;;
;; reseting GAME
reset_game:
;; Description: Resets all game variables to initial state for new game
    ; Reset all game variables
    mov word [score], 0
    mov word [fuel], 50
    mov word [fuel_timer], 18       ; Reset to constant (FUEL_SPAWN_TICKS)
    mov byte [fuel_drain_ctr], 0

    mov byte [game_over], 0
    mov byte [player_lane], 1
    mov word [top_left], 1475*2
    mov word [spawn_timer], 30
    mov word [bonus_timer], 18
    mov byte [last_lane], 0FFh
    
    ; Clear the entire screen properly
    call clear_screen
    
    
    
    ; Redraw fresh game elements
    call draw_road
    call draw_tree
    call show_player_name
    call draw_car
    call start_music
    call show_score
    call show_fuel    ; Make sure fuel is shown on restart
    
    mov byte [timer_active], 1
    ret
;;
;; Introduction Screen
intro_screen:
;; Description: Displays game introduction with credits
;; Input:       None
;; Output:      Intro screen displayed for 3 seconds
;; Registers:   AX, CX, SI, DI, ES (modified)
;; Details:     Shows "ROAD DODGER 8086" title, creator names, course info.
;;              Uses various colors for different text elements.
;;              Auto-advances after delay to menu screen
   mov byte [timer_active], 0 
    call clear_screen
    
    mov ax, 0B800h
    mov es, ax
    
    ; Title: "ROAD DODGER 8086" (Row 8, Centered)
    mov di, (8*80 + 32)*2
    mov si, intro_title
.print_title:
    lodsb
    test al, al
    jz .print_line1
    mov ah, 0x0E        ; Bright yellow on black
    stosw
    jmp .print_title
    
.print_line1:
    ; "Created by:" (Row 11)
    mov di, (11*80 + 35)*2
    mov si, intro_line1
.print_l1:
    lodsb
    test al, al
    jz .print_line2
    mov ah, 0x0F        ; Bright white
    stosw
    jmp .print_l1
    
.print_line2:
    
    mov di, (13*80 + 27)*2
    mov si, intro_line2
.print_l2:
    lodsb
    test al, al
    jz .print_line3
    mov ah, 0x0B        ; Bright cyan
    stosw
    jmp .print_l2
    
.print_line3:
   
    mov di, (14*80 + 26)*2
    mov si, intro_line3
.print_l3:
    lodsb
    test al, al
    jz .print_line4
    mov ah, 0x0B        ; Bright cyan
    stosw
    jmp .print_l3
    
.print_line4:
    ; "BCS 3H" (Row 16)
    mov di, (16*80 + 37)*2
    mov si, intro_line4
.print_l4:
    lodsb
    test al, al
    jz .print_line5
    mov ah, 0x0A        ; Bright green
    stosw
    jmp .print_l4
    
.print_line5:
    ; "Fall 2025" (Row 17)
    mov di, (17*80 + 35)*2
    mov si, intro_line5
.print_l5:
    lodsb
    test al, al
    jz .intro_delay
    mov ah, 0x0A        ; Bright green
    stosw
    jmp .print_l5
    
.intro_delay:
    ; Wait 3 seconds
    mov cx, 3
.delay_loop:
    push cx
    call big_delay
    call big_delay
    call big_delay
    pop cx
    loop .delay_loop
    
    ret

;;

;;
;; Start background music
start_music:
    mov byte [music_enabled], 1
    mov word [music_index], 0
    mov word [music_timer], 0
    ret

;;
;; Stop background music
stop_music:
    mov byte [music_enabled], 0
    call stop_sound
    ret
	
	
;;
;; Name Input Screen
name_input_screen:
    mov byte [timer_active], 0
    call clear_screen
    
    mov ax, 0B800h
    mov es, ax
    
    ; Draw input box border (rows 9-16, cols 20-59) - Made it TALLER
    mov di, (9*80 + 20)*2
    mov cx, 40
    mov ax, 0x7020      ; Gray background
    mov bx, 8           ; 8 rows height now
.draw_box:
    push cx
    push di
.draw_row:
    stosw
    loop .draw_row
    pop di
    add di, 160
    pop cx
    dec bx
    jnz .draw_box
    
    ; ------------------------------------------
    ; STAGE 1: ENTER NAME
    ; ------------------------------------------
    
    ; "Enter Your Name:" prompt (Row 10)
    mov di, (10*80 + 27)*2
    mov si, name_prompt
.print_prompt_name:
    lodsb
    test al, al
    jz .setup_name_input
    mov ah, 0x7E      ; Bright yellow on gray
    stosw
    jmp .print_prompt_name
    
.setup_name_input:
    mov byte [name_length], 0
    mov di, player_name
    mov cx, 20
    mov al, 0
    rep stosb
    
    ; Name Input Position (Row 11)
    mov word [cursor_pos], (11*80 + 25)*2
    
.name_input_loop:
    ; Draw current name
    mov ax, 0B800h
    mov es, ax
    mov di, [cursor_pos]
    
    ; Clear line area
    push di
    mov cx, 20
    mov ax, 0x7020
    rep stosw
    pop di
    
    ; Print char buffer
    mov si, player_name
    movzx cx, byte [name_length]
    cmp cx, 0
    je .show_cursor_name
.draw_name_chars:
    lodsb
    mov ah, 0x7F      ; White on Gray
    stosw
    loop .draw_name_chars
    
.show_cursor_name:
    mov ax, 0x705F    ; Underscore cursor
    stosw
    
    ; Wait for key
    mov ah, 00h
    int 16h
    
    cmp ah, 1Ch       ; ENTER Key
    je .name_done
    
    cmp ah, 0Eh       ; Backspace
    je .handle_backspace_name
    
    ; Check valid chars
    cmp al, ' '
    jl .name_input_loop
    cmp al, 'z'
    jg .name_input_loop
    
    ; Add char
    cmp byte [name_length], 19
    jge .name_input_loop
    
    movzx bx, byte [name_length]
    mov [player_name + bx], al
    inc byte [name_length]
    jmp .name_input_loop
    
.handle_backspace_name:
    cmp byte [name_length], 0
    je .name_input_loop
    dec byte [name_length]
    movzx bx, byte [name_length]
    mov byte [player_name + bx], 0
    jmp .name_input_loop

.name_done:
    cmp byte [name_length], 0
    je .name_input_loop   ; Don't allow empty name

    ; ------------------------------------------
    ; STAGE 2: ENTER ROLL NO
    ; ------------------------------------------

    ; "Enter Roll No:" prompt (Row 13)
    mov di, (13*80 + 27)*2
    mov si, roll_prompt
.print_prompt_roll:
    lodsb
    test al, al
    jz .setup_roll_input
    mov ah, 0x7E      ; Bright yellow on gray
    stosw
    jmp .print_prompt_roll

.setup_roll_input:
    mov byte [roll_length], 0
    mov di, player_roll_no
    mov cx, 12
    mov al, 0
    rep stosb
    
    ; Roll Input Position (Row 14)
    mov word [cursor_pos], (14*80 + 25)*2

.roll_input_loop:
    ; Draw current roll no
    mov ax, 0B800h
    mov es, ax
    mov di, [cursor_pos]
    
    ; Clear line
    push di
    mov cx, 15
    mov ax, 0x7020
    rep stosw
    pop di
    
    ; Print chars
    mov si, player_roll_no
    movzx cx, byte [roll_length]
    cmp cx, 0
    je .show_cursor_roll
.draw_roll_chars:
    lodsb
    mov ah, 0x7F      ; White on Gray
    stosw
    loop .draw_roll_chars
    
.show_cursor_roll:
    mov ax, 0x705F    ; Underscore cursor
    stosw
    
    mov ah, 00h
    int 16h
    
    cmp ah, 1Ch       ; ENTER Key
    je .all_done      ; Finished both inputs!
    
    cmp ah, 0Eh       ; Backspace
    je .handle_backspace_roll
    
    ; Accept Alphanumeric + Dash
    cmp al, '-'
    je .add_roll_char
    cmp al, '0'
    jl .roll_input_loop
    cmp al, 'z'
    jg .roll_input_loop
    
.add_roll_char:
    cmp byte [roll_length], 11
    jge .roll_input_loop
    
    movzx bx, byte [roll_length]
    mov [player_roll_no + bx], al
    inc byte [roll_length]
    jmp .roll_input_loop
    
.handle_backspace_roll:
    cmp byte [roll_length], 0
    je .roll_input_loop
    dec byte [roll_length]
    movzx bx, byte [roll_length]
    mov byte [player_roll_no + bx], 0
    jmp .roll_input_loop

.all_done:
    ; Both Name and Roll Number are entered. 
    ; We act like nothing happened and proceed.
    ret
;;
;; Loading Screen with Progress Bar
loading_screen:
;; Description: Shows animated loading bar with random gameplay tip
;; Input:       None
;; Output:      Loading animation displayed, completes after 40 steps
;; Registers:   AX, BX, CX, SI, DI, ES (modified)
;; Details:     Displays progress bar from 0-100%, shows random tip.
;;              Uses [loading_progress], updates percentage display.
;;              Simulates loading time with delays
    mov byte [timer_active], 0
    call clear_screen          ; Clear the name input screen first!
    
    mov ax, 0B800h
    mov es, ax
    
    ; Draw loading box border (rows 10-14, cols 20-59)
    mov di, (10*80 + 20)*2
    mov cx, 40
    mov ax, 0x7020      ; Gray background
    mov bx, 5           ; 5 rows
.draw_box:
    push cx
    push di
.draw_row:
    stosw
    loop .draw_row
    pop di
    add di, 160
    pop cx
    dec bx
    jnz .draw_box
    
    ; "LOADING..." title (Row 11, centered)
    mov di, (11*80 + 35)*2
    mov si, loading_title
.print_title:
    lodsb
    test al, al
    jz .print_tip
    mov ah, 0x7E      ; Bright yellow on gray
    stosw
    jmp .print_title

.print_tip:
    ; Show a random tip (Row 12)
    mov di, (12*80 + 25)*2      ; Adjusted position
    
    ; Get random tip (0, 1, or 2)
    mov bx, 3
    call get_random_mod
    
    cmp al, 0
    je .tip1
    cmp al, 1
    je .tip2
    mov si, loading_tip3
    jmp .show_tip
    
.tip1:
    mov si, loading_tip1
    jmp .show_tip
    
.tip2:
    mov si, loading_tip2
    
.show_tip:
    lodsb
    test al, al
    jz .init_progress
    mov ah, 0x73      ; Cyan on gray
    stosw
    jmp .show_tip
    
.init_progress:
    ; Initialize progress
    mov byte [loading_progress], 0
    
.loading_loop:
    ; Draw loading bar border (Row 13, cols 20-59)
    mov di, (13*80 + 20)*2
    
    ; Draw '[' at start
    mov ax, 0x705B    ; '[' on gray
    stosw
    
    ; Draw the progress bar
    movzx cx, byte [loading_progress]
    cmp cx, 0
    je .draw_empty
    
    ; Draw filled portion
    push cx
    mov al, [loading_bar_fill]
    mov ah, 0x72      ; Green on gray
.draw_filled:
    stosw
    loop .draw_filled
    pop cx
    
.draw_empty:
    ; Calculate remaining empty space
    mov bx, loading_bar_width
    movzx cx, byte [loading_progress]
    sub bx, cx
    mov cx, bx
    cmp cx, 0
    je .draw_end_bracket
    
    ; Draw empty portion
    mov al, [loading_bar_empty]
    mov ah, 0x78      ; Gray on gray
.draw_empty_loop:
    stosw
    loop .draw_empty_loop
    
.draw_end_bracket:
    ; Draw ']' at end
    mov ax, 0x705D    ; ']' on gray
    stosw
    
    ; Draw percentage (Row 13, right side)
    mov di, (13*80 + 62)*2
    
    ; Calculate percentage (progress * 100 / 40)
    movzx ax, byte [loading_progress]
    mov bx, 100
    mul bx
    mov bx, loading_bar_width
    div bx
    
    ; Convert to ASCII and display
    xor dx, dx
    mov bx, 10
    div bx
    push dx           ; Save ones digit
    
    ; Print tens digit
    add al, '0'
    mov ah, 0x7F      ; White on gray
    stosw
    
    ; Print ones digit
    pop ax
    add al, '0'
    mov ah, 0x7F
    stosw
    
    ; Print '%'
    mov ax, 0x7F25    ; '%' on gray
    stosw
    
    ; Delay to simulate loading
    push cx
    mov cx, 0xBFFF
.tiny_delay:
    loop .tiny_delay
    pop cx
    
    ; Increment progress
    inc byte [loading_progress]
    
    ; Check if loading complete
    mov al, [loading_progress]
    cmp al, loading_bar_width
    jl .loading_loop
    
    ; Loading complete - small final delay
    call big_delay
    
    ret
	
play_tone:
    ; AX = desired frequency in Hz (e.g. 440, 800, etc.)
    push ax
    push bx
    push cx
    push dx

    cmp ax, 0
    je .silence

    ; --- compute divisor = 1193180 / frequency ---
    mov bx, ax              ; BX = frequency

    ; DX:AX = 1193180 (0x0012_34DC)
    mov ax, 0x34DC          ; low word
    mov dx, 0x0012          ; high word

    div bx                  ; DX:AX / BX -> AX = divisor

    ; defensive clamp: divisor must be >= 1
    cmp ax, 1
    jae .have_divisor
    mov ax, 1
.have_divisor:
    mov bx, ax              ; BX = divisor

    ; --- program PIT channel 2 ---
    mov al, 0xB6            ; ch2, lobyte/hibyte, mode 3
    out 0x43, al

    mov al, bl              ; low byte of divisor
    out 0x42, al
    mov al, bh              ; high byte of divisor
    out 0x42, al

    ; --- enable speaker ---
    in  al, 0x61
    or  al, 00000011b       ; turn on speaker + gate
    out 0x61, al

    jmp .done

.silence:
    ; hard-mute speaker
    in  al, 0x61
    and al, 11111100b
    out 0x61, al

.done:
    pop dx
    pop cx
    pop bx
    pop ax
    ret


stop_sound:
    push ax
    in al, 0x61
    and al, 0xFC
    out 0x61, al
    pop ax
    ret

update_music:
    push ax
    push bx
    push si
    
    ; Check if music is enabled
    cmp byte [music_enabled], 0
    je .music_off
    
    ; Decrement music timer
    mov ax, [music_timer]
    cmp ax, 0
    je .play_next_note
    dec ax
    mov [music_timer], ax
    jmp .done
    
.play_next_note:
    ; Get current note
    mov si, [music_index]
    mov ax, [background_music + si]     ; Frequency
    mov bx, [background_music + si + 2] ; Duration
    
    ; Check for end of music
    cmp bx, 0
    je .restart_music
    
    ; Play the note
    call play_tone
    
    ; Seting timer for note duration
    mov [music_timer], bx
    
    ; Move to next note
    add word [music_index], 4
    jmp .done
    
.restart_music:
   
    mov word [music_index], 0
    jmp .play_next_note
    
.music_off:
    call stop_sound
    
.done:
    pop si
    pop bx
    pop ax
    ret
	
; -------------------------------------------------
; SFX: Crash sound = two bonus pings back-to-back
; -------------------------------------------------
play_collision_sound:
    push ax
    push cx

    ; first ping (same as coin/fuel)
    call play_bonus_sound

    ; small delay so the second ping is audible
    mov cx, 8000
.pc_delay:
    loop .pc_delay

    ; second ping
    call play_bonus_sound

    pop cx
    pop ax
    ret



play_bonus_sound:
    mov ax, 800
    mov bx, 3
    call play_tone
    push cx
    mov cx, 0x5FFF
.delay:
    loop .delay
    pop cx
    call stop_sound
    ret

 instruction_screen:
    mov byte [timer_active], 0
    call clear_screen
    
    mov ax, 0B800h
    mov es, ax
    
    ; Title
    mov di, (6*80 + 30)*2
    mov si, inst_title
    call print_string_yellow
    
    ; Line 1: Controls
    mov di, (9*80 + 20)*2
    mov si, inst_line1
    call print_string_white
    
    ; Line 2: Movement
    mov di, (11*80 + 20)*2
    mov si, inst_line2
    call print_string_cyan

    ; Line 3: Pause
    mov di, (13*80 + 20)*2
    mov si, inst_line3
    call print_string_cyan
    
    ; Line 4: Exit
    mov di, (15*80 + 20)*2
    mov si, inst_line4
    call print_string_cyan

    ; Press any key
    mov di, (18*80 + 25)*2
    mov si, inst_key
    call print_string_green
    
    call clear_keyboard_buffer
    mov ah, 00h
    int 16h
    ret


; Helper print functions to save space
print_string_yellow:
    mov ah, 0x0E
    jmp common_print
print_string_white:
    mov ah, 0x0F
    jmp common_print
print_string_cyan:
    mov ah, 0x0B
    jmp common_print
print_string_green:
    mov ah, 0x0A
common_print:
.loop:
    lodsb
    test al, al
    jz .done
    stosw
    jmp .loop
.done:
    ret
;;
;; Menu Screen
menu_screen:

  mov byte [timer_active], 0
    call clear_screen
    
    mov ax, 0B800h
    mov es, ax
    
    ; Title: "ROAD DODGER 8086" (Row 8)
    mov di, (8*80 + 32)*2
    mov si, menu_title
.print_title:
    lodsb
    test al, al
    jz .print_start
    mov ah, 0x0E        ; Bright yellow
    stosw
    jmp .print_title
    
.print_start:
    ; "Start Game (Press Y)" (Row 12)
    mov di, (12*80 + 30)*2
    mov si, menu_start
.print_s:
    lodsb
    test al, al
    jz .print_exit
    mov ah, 0x0A        ; Bright green
    stosw
    jmp .print_s
    
.print_exit:
    ; "Exit (Press ESC)" (Row 14)
    mov di, (14*80 + 32)*2
    mov si, menu_exit
.print_e:
    lodsb
    test al, al
    jz .wait_input
    mov ah, 0x0C        ; Bright red
    stosw
    jmp .print_e
    
.wait_input:
    ; Wait for Y or ESC
    mov ah, 00h
    int 16h
    
    cmp al, 'y'
    je .start_game
    cmp al, 'Y'
    je .start_game
    
    cmp ah, 01h         ; ESC scan code
    je exit.program
    
    jmp .wait_input
    
.start_game:
    call name_input_screen
    call loading_screen    ; Add loading screen here
    ret

exit.program:
 call restore_timer  
  mov ax, 4C00h
    int 21h
	
	;;
;; game over screen
game_over_screen:

mov byte [timer_active], 0
    call stop_music         ; Stop music on game over
    call clear_keyboard_buffer
    call clear_screen
    call draw_road
    call draw_tree
    
    ; Reset car to starting position (middle lane)
    mov word [top_left], 1475*2
    mov byte [player_lane], 1
    call draw_car
    
    mov ax, 0B800h
    mov es, ax
    
    ; "GAME OVER!" title (Row 10)
    mov di, (10*80 + 28)*2
    mov si, game_over_title
.title_loop:
    lodsb
    test al, al
    jz .final_score_msg
    mov ah, 0x4F
    stosw
    jmp .title_loop
    
.final_score_msg:
    ; "FINAL SCORE: " label (Row 12)
    mov di, (12*80 + 28)*2
    mov si, final_score_str
.print_final_score:
    lodsb
    test al, al
    jz .print_score_value
    mov ah, 0x0F
    stosw
    jmp .print_final_score
    
.print_score_value:
    ; Convert score to digits and print
    mov ax, [score]
    mov cx, 4
    lea si, [buffer + 8]
.convert_score:
    xor dx, dx
    mov bx, 10
    div bx
    add dl, '0'
    dec si
    mov [si], dl
    loop .convert_score
    
    ; Print 4 digits
    mov cx, 4
.print_digits:
    mov al, [si]
    mov ah, 0x0E        ; Bright yellow
    stosw
    inc si
    loop .print_digits
    
.restart_msg:
    ; "Restart Game (Press R)" (Row 15)
    mov di, (15*80 + 29)*2
    mov si, restart_option
.restart_loop:
    lodsb
    test al, al
    jz .exit_msg
    mov ah, 0x0A        ; Green
    stosw
    jmp .restart_loop
    
.exit_msg:
    ; "Exit (Press ESC)" (Row 16)
    mov di, (16*80 + 32)*2
    mov si, exit_option
.exit_loop:
    lodsb
    test al, al
    jz .wait_key_loop
    mov ah, 0x0C        ; Red
    stosw
    jmp .exit_loop
    
.wait_key_loop:
call clear_keyboard_buffer
    mov ah, 00h
    int 16h
    
    ; Checking for R (restart)
    cmp al, 'r'
    je .do_restart
    cmp al, 'R'
    je .do_restart
    
    ; Checking for ESC (exit)
    cmp ah, 01h         ; ESC scan code
    je .do_exit
    
    jmp .wait_key_loop
    
.do_restart:
    call reset_game
    jmp scroll_loop    ; Going directly to game loop
    
.do_exit:
    call exit_confirmation
   
    jmp game_over_screen
	

exit_confirmation:

    call clear_keyboard_buffer
    
    
    push es
    push ds
    
    mov ax, 0B800h
    mov ds, ax
    mov ax, cs
    mov es, ax
    
    ; Save screen buffer to exit_buffer
    mov si, (10*80 + 20)*2  ; Source: screen position
    mov di, exit_buffer      ; Destination: exit buffer
    mov bx, 6                ; 6 rows
.save_loop:
    push si
    push di
    mov cx, 40               ; 40 columns
    rep movsw
    pop di
    pop si
    add si, 160              ; Next screen row
    add di, 80               ; Next buffer row (40 words = 80 bytes)
    dec bx
    jnz .save_loop
    
    pop ds
    pop es
    
    ; Now draw exit confirmation box
    mov ax, 0B800h
    mov es, ax
    
    ; Draw a box background
    mov di, (10*80 + 20)*2
    mov cx, 40
    mov ax, 0x7020      ; Gray background
    mov bx, 6           ; 6 rows
.draw_box:
    push cx
    push di
.draw_row:
    stosw
    loop .draw_row
    pop di
    add di, 160
    pop cx
    dec bx
    jnz .draw_box
    
    ; "ARE YOU SURE YOU WANT TO EXIT?" (Row 11)
    mov di, (11*80 + 24)*2
    mov si, exit_confirm_msg
.print_msg:
    lodsb
    test al, al
    jz .print_yes
    mov ah, 0x74        ; Red on gray
    stosw
    jmp .print_msg
    
.print_yes:
    ; "Yes (Press Y)" (Row 13)
    mov di, (13*80 + 28)*2
    mov si, exit_yes
.print_y:
    lodsb
    test al, al
    jz .print_no
    mov ah, 0x72        ; Green on gray
    stosw
    jmp .print_y
    
.print_no:
    ; "No (Press N)" (Row 14)
    mov di, (14*80 + 30)*2
    mov si, exit_no
.print_n:
    lodsb
    test al, al
    jz .wait_input
    mov ah, 0x7C        ; Red on gray
    stosw
    jmp .print_n
    
.wait_input:
   
    call clear_keyboard_buffer
    
.wait_key:
    
    mov ah, 00h
    int 16h
    
    cmp al, 'y'
    je .exit_yes
    cmp al, 'Y'
    je .exit_yes
    
    cmp al, 'n'
    je .exit_no
    cmp al, 'N'
    je .exit_no
    
    jmp .wait_key
    
.exit_yes:
   
    call clear_screen
    mov ax, 0B800h
    mov es, ax
    
    ; "GAME OVER!" title
    mov di, (10*80 + 30)*2
    mov si, game_over_title
.print_thanks:
    lodsb
    test al, al
    jz .print_final
    mov ah, 0x0E
    stosw
    jmp .print_thanks
    
.print_final:
    ; "FINAL SCORE: " label
    mov di, (12*80 + 28)*2
    mov si, final_score_str
.print_score_label:
    lodsb
    test al, al
    jz .print_score_value
    mov ah, 0x0F
    stosw
    jmp .print_score_label
    
.print_score_value:
    
    mov ax, [score]
    mov cx, 4
    lea si, [buffer + 8]
.convert_score:
    xor dx, dx
    mov bx, 10
    div bx
    add dl, '0'
    dec si
    mov [si], dl
    loop .convert_score
    
    
    mov cx, 4
.print_digits:
    mov al, [si]
    mov ah, 0x0E        ; Bright yellow
    stosw
    inc si
    loop .print_digits
    
.exit_now:
    call big_delay
    call big_delay
    call big_delay
    call restore_timer
    mov ax, 4C00h
    int 21h
    
.exit_no:
    
    push ds
    
    mov ax, cs
    mov ds, ax
    mov ax, 0B800h
    mov es, ax
    
    mov si, exit_buffer      
    mov di, (10*80 + 20)*2   ; Destination: screen position
    mov bx, 6                ; 6 rows
.restore_loop:
    push si
    push di
    mov cx, 40               ; 40 columns
    rep movsw
    pop di
    pop si
    add di, 160              ; Next screen row
    add si, 80               ; Next buffer row
    dec bx
    jnz .restore_loop
    
    pop ds
    pop es
    
    
    ret

old_timer dd 0

setup_timer:

    mov ax, 0
    mov es, ax
    mov ax, [es:8*4]
    mov [old_timer], ax
    mov ax, [es:8*4+2]
    mov [old_timer+2], ax
    
    ; Install new timer
    cli
    mov word [es:8*4], timer_isr
    mov [es:8*4+2], cs
    sti
    ret

restore_timer:

    push ds
    mov ax, 0
    mov es, ax
    cli
    mov ax, [old_timer]
    mov [es:8*4], ax
    mov ax, [old_timer+2]
    mov [es:8*4+2], ax
    sti
    pop ds
    ret

first_start:

    call intro_screen
    call instruction_screen
    call menu_screen

	call setup_timer
    jmp start

start:

    call clear_screen
    call draw_road
    call draw_tree
    call draw_car
    call show_player_name
    call show_score
    call start_music        
    mov byte [timer_active], 1
 
scroll_loop:
    cmp byte [game_over], 1
    jne .continue_game
    jmp game_over_screen
    
.continue_game:
    mov ah, 01h
    int 16h
    jz .no_pause
    
    ; Check for Pause
    cmp al, 'p'
    je .do_pause
    cmp al, 'P'
    je .do_pause
    
    ; --- FIX: Ignore ALL arrow keys so ISR can handle them ---
    cmp ah, 4Bh     ; Left arrow
    je .no_pause    
    cmp ah, 4Dh     ; Right arrow
    je .no_pause    
    cmp ah, 48h     ; UP arrow (ADDED)
    je .no_pause
    cmp ah, 50h     ; DOWN arrow (ADDED)
    je .no_pause
    
    ; Consume other keys (like garbage inputs)
    push ax
    mov ah, 00h
    int 16h
    pop ax
    jmp .no_pause
    
.do_pause:
    mov ah, 00h     ; Consume 'P'
    int 16h
    call pause_game
    
.no_pause:
    cmp byte [game_over], 1
    je game_over_screen
    jmp scroll_loop
;;exit code
finish_program:

 call restore_timer  
    mov ax, 4C00h
    int 21h