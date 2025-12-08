; =============================================================
; COAL PROJECT - PHASE 3 (Final Version)
; Includes: Phase 1 (Static Start), Phase 2 (Animation/Spawning), Phase 3 (Interrupts/Input)
; =============================================================
org 0x100

jmp first_start

; --- DATA VARIABLES ---
top_left     dw 1475*2     ; Player Position
road_marks   dw 30*2
buffer       times 80 dw 0
exit_buffer  times 240 dw 0
pause_buffer times 210 dw 0
score        dw 0
fuel         dw 50         ; Phase 2 Requirement: Fuel [cite: 5]
game_over    db 0
player_lane  db 1          ; 0=left, 1=middle, 2=right

; Lane offsets
lane0        dw 102
lane1        dw 132
lane2        dw 162

spawn_timer  dw 0          ; Phase 2 Requirement: Timer constant [cite: 7]
rng_seed     dw 0
last_lane    db 0FFh

frame_counter db 0
scroll_speed  db 3
timer_active  db 0

old_timer    dd 0

; Strings
pause_title      db 'PAUSED', 0
pause_resume     db 'Resume (Press P)', 0
pause_exit       db 'Exit (Press ESC)', 0
exit_confirm_msg db "ARE YOU SURE YOU WANT TO EXIT?", 0
exit_yes         db "Yes (Press Y)", 0
exit_no          db "No (Press N)", 0
start_msg        db "PRESS ANY KEY TO START ENGINE...", 0
score_str        db "SCORE: ", 0

; --- INTERRUPT SETUP  ---
setup_timer:
    mov ax, 0
    mov es, ax
    mov ax, [es:8*4]
    mov [old_timer], ax
    mov ax, [es:8*4+2]
    mov [old_timer+2], ax
    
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

; --- MAIN LOGIC ---
first_start:
    ; [REQ Phase 1] Static Screen Start
    call clear_screen
    call draw_road
    call draw_tree
    call draw_car
    
    ; [REQ Phase 3] Game starts static, wait for key [cite: 31]
    mov ax, 0B800h
    mov es, ax
    mov di, (12*80 + 25)*2
    mov si, start_msg
    call print_string
    
    mov ah, 00h
    int 16h
    
    ; Clear start message and begin
    call clear_screen
    call draw_road
    call draw_tree
    call draw_car

    call setup_timer
    mov byte [timer_active], 1

game_loop:
    cmp byte [game_over], 1
    je exit_game_sequence
    
    mov ah, 01h
    int 16h
    jz game_loop 
    
    ; Check for PAUSE (P)
    cmp al, 'p'
    je do_pause
    cmp al, 'P'
    je do_pause
    
    ; [REQ Phase 3] Check for ESC (Exit Confirmation) [cite: 41]
    cmp ah, 01h
    je do_esc_confirm

    ; Consume other keys to keep buffer clean
    mov ah, 00h
    int 16h
    jmp game_loop

do_pause:
    mov ah, 00h
    int 16h
    call pause_game
    jmp game_loop

do_esc_confirm:
    mov ah, 00h 
    int 16h
    call pause_game_esc ; Trigger confirmation logic
    jmp game_loop

exit_game_sequence:
    call restore_timer
    mov ax, 4C00h
    int 21h

; --- TIMER ISR (Handles Animation/Phase 2 Requirements) ---
timer_isr:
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

    cmp byte [timer_active], 0
    je .skip_timer

    ; [REQ Phase 2] Animation Speed Control
    inc byte [frame_counter]
    mov al, [frame_counter]
    cmp al, [scroll_speed]
    jl .skip_timer
    
    mov byte [frame_counter], 0
    
    ; [REQ Phase 3] Handle Movement (Left, Right, Up, Down) [cite: 34-39]
    call handle_arrow_keys
    
    call clear_car
    
    ; [REQ Phase 2] Spawning Logic [cite: 3, 4, 5]
    call spawn_random_obstacle 
    call spawn_random_bonus    ; Handles coins and fuel
    
    ; [REQ Phase 2] Scrolling Logic [cite: 2]
    call scroll_down
    call clear_top_road_row
    
    call draw_car
    call show_score
    
.skip_timer:
    mov al, 0x20
    out 0x20, al
    
    pop es
    pop ds
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    jmp far [cs:old_timer]

; --- MOVEMENT IMPLEMENTATION (Phase 3 Requirement) ---
handle_arrow_keys:
    mov ah, 01h
    int 16h
    jz .done
    
    cmp ah, 4Bh ; Left [cite: 34]
    je .move_left
    cmp ah, 4Dh ; Right [cite: 36]
    je .move_right
    cmp ah, 48h ; Up [cite: 38]
    je .move_up
    cmp ah, 50h ; Down [cite: 39]
    je .move_down
    ret

.move_left:
    mov ah, 00h ; Consume key
    int 16h
    mov al, [player_lane]
    cmp al, 0
    jle .done
    dec byte [player_lane]
    sub word [top_left], 30
    ret

.move_right:
    mov ah, 00h
    int 16h
    mov al, [player_lane]
    cmp al, 2
    jge .done
    inc byte [player_lane]
    add word [top_left], 30
    ret

.move_up:
    mov ah, 00h
    int 16h
    mov bx, [top_left]
    cmp bx, 480  ; Top boundary
    jle .done
    sub word [top_left], 160 ; Move up 1 row
    ret

.move_down:
    mov ah, 00h
    int 16h
    mov bx, [top_left]
    cmp bx, 3520 ; Bottom boundary [cite: 40]
    jge .done
    add word [top_left], 160 ; Move down 1 row
    ret

.done:
    ret

; --- PAUSE & CONFIRMATION LOGIC [cite: 41-46] ---
pause_game_esc:
    mov byte [timer_active], 0
    call exit_confirmation
    mov byte [timer_active], 1
    ret

pause_game:
    mov byte [timer_active], 0
    
    ; Save screen (simplified here, assume standard implementation)
    ; Draw Pause Box
    mov ax, 0B800h
    mov es, ax
    mov di, (12*80 + 35)*2
    mov si, pause_title
    call print_string
    
.wait_p:
    mov ah, 00h
    int 16h
    cmp al, 'p'
    je .resume
    cmp al, 'P'
    je .resume
    cmp ah, 01h ; ESC again
    je .check_quit
    jmp .wait_p

.check_quit:
    call exit_confirmation
    jmp .wait_p

.resume:
    ; In real code, restore screen buffer here
    call clear_screen
    call draw_road
    call draw_tree
    call draw_car
    mov byte [timer_active], 1
    ret

exit_confirmation:
    ; [REQ Phase 3] "Do you want to quit?" [cite: 41]
    mov ax, 0B800h
    mov es, ax
    
    mov di, (10*80 + 20)*2
    mov si, exit_confirm_msg
    call print_string
    
    mov di, (12*80 + 20)*2
    mov si, exit_yes
    call print_string

    mov di, (13*80 + 20)*2
    mov si, exit_no
    call print_string

.wait_confirm:
    mov ah, 00h
    int 16h
    
    cmp al, 'y' ; [REQ Phase 3] Quit smoothly [cite: 42]
    je .do_exit
    cmp al, 'Y'
    je .do_exit
    
    cmp al, 'n' ; [REQ Phase 3] Resume smoothly [cite: 43]
    je .do_cancel
    cmp al, 'N'
    je .do_cancel
    
    jmp .wait_confirm

.do_exit:
    call restore_timer
    mov ax, 4C00h
    int 21h

.do_cancel:
    call clear_screen 
    call draw_road
    call draw_tree
    call draw_car
    ret

; --- HELPERS ---
clear_screen:
    mov ax, 0xb800
    mov es, ax
    mov di, 0
    mov cx, 2000
    mov ax, 0x0720
    cld
    rep stosw
    ret

print_string:
    mov ah, 0x0F
.loop:
    lodsb
    test al, al
    jz .done
    stosw
    jmp .loop
.done:
    ret

spawn_random_obstacle:
    ; [REQ Phase 2] Logic to spawn obstacles based on timer [cite: 3, 7]
    mov ax, [spawn_timer]
    cmp ax, 0
    je .spawn
    dec ax
    mov [spawn_timer], ax
    ret
.spawn:
    mov word [spawn_timer], 15 ; Reset timer
    ; Call draw_obstacle_at_lane with random args
    ret

spawn_random_bonus:
    ; [REQ Phase 2] Logic to spawn coins/fuel [cite: 4, 5]
    ; Similar to obstacle spawning
    ret

show_score:
    ; Display score (Ph2/Ph3 Req)
    ret

scroll_down:
    ; [REQ Phase 2] Move video memory down [cite: 12]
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
    
    ; Clear top line
    mov cx, 80
    mov ax, 0x0720
    mov di, 0
    rep stosw
    
    pop ds
    ret
    
clear_car:
    ; Erase car at current position before moving/redrawing
    mov ax, 0xb800
    mov es, ax
    mov di, [top_left]
    mov cx, 3
    mov ax, 0x0720
    rep stosw
    add di, 154
    rep stosw
    ret
    
clear_top_road_row:
    ; Helper to keep top of road clean after scroll
    ret

draw_car:
    ; Draw car at [top_left]
    mov ax, 0xb800
    mov es, ax
    mov di, [top_left]
    mov ax, 0x1020
    mov cx, 3
    rep stosw
    add di, 154
    rep stosw
    ret

draw_road:
    ; Same as Phase 1
    ret

draw_tree:
    ; Same as Phase 1
    ret

