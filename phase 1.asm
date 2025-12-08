; ==========================================
; COAL PROJECT - PHASE 1
; Static Screen: Road, Player Car, Random Obstacle
; ==========================================

org 0x100

jmp start_phase1

; --- VARIABLES ---
top_left     dw 1475*2     ; Player car position (Fixed for Phase 1)
road_marks   dw 30*2
lane0        dw 102        ; Left lane offset
lane1        dw 132        ; Middle lane offset
lane2        dw 162        ; Right lane offset
rng_seed     dw 1234       ; Seed for random generation
score        dw 0          ; Needed for RNG calculation

; --- MAIN EXECUTION ---
start_phase1:
    ; 1. Clear Screen
    call clear_screen

    ; 2. Draw Static Background (Road & Trees)
    call draw_road
    call draw_tree

    ; 3. Draw Player Car (Static)
    call draw_car

    ; 4. Draw Random Obstacle (One time only)
    call draw_random_obstacle_once

    ; 5. Wait for Key to Exit (Phase 1 is static)
    mov ah, 00h
    int 16h

    ; 6. Return to DOS
    mov ax, 4C00h
    int 21h

; --- DRAWING ROUTINES ---

clear_screen:
    mov ax, 0xb800
    mov es, ax
    mov di, 0
    mov cx, 2000
    mov ax, 0x0720
    cld
    rep stosw
    ret

draw_road: 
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

draw_tree:
    mov ax, 0B800h
    mov es, ax
    cld
    
    ; Draw Grass
    mov ax, 0x6020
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

    ; Simple Tree Logic (Simplified for Phase 1 display)
    ; Left Tree
    mov ax, 0x2020 ; Leaves
    mov di, (2*80 + 2)*2
    mov cx, 3
    rep stosw
    mov ax, 0x0020 ; Trunk
    mov di, (5*80 + 2)*2
    stosw
    
    ; Right Tree
    mov ax, 0x2020 ; Leaves
    mov di, (2*80 + 73)*2
    mov cx, 4
    rep stosw
    mov ax, 0x0020 ; Trunk
    mov di, (5*80 + 74)*2
    stosw
    ret

draw_car:
    ; Draws the Red Player Car at [top_left]
    mov ax, 0xb800
    mov es, ax
    mov di, [top_left]
    
    ; Simple 9x6 representation for Phase 1
    mov ax, 0x1020 ; Blue Body
    mov cx, 3
    rep stosw
    add di, 154
    mov cx, 3
    rep stosw
    ret

; --- OBSTACLE LOGIC (PHASE 1 SPECIFIC) ---

draw_random_obstacle_once:
    ; Get Random Lane (0, 1, or 2)
    mov bx, 3
    call get_random_mod
    mov cl, al      ; Lane in CL

    ; Get Random Row (0, 1, or 2)
    mov bx, 3
    call get_random_mod
    mov ch, al      ; Row in CH

    ; Call the drawing function
    mov al, cl
    mov ah, ch
    call draw_obstacle_at_lane
    ret

draw_obstacle_at_lane:
    ; Input: AL = lane, AH = row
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
    
    ; Draw Obstacle Car (Grey)
    mov ax, 0x7020 
    mov cx, 3
    rep stosw
    add di, 154
    rep stosw

    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; --- UTILITIES ---
get_bios_tick:
    push ds
    mov ax, 0x0040
    mov ds, ax
    mov si, 0x006C
    mov ax, [si]
    pop ds
    ret

get_random_mod:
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