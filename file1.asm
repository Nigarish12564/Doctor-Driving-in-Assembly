[org 0x0100]
jmp start

; ---- Phase 2 constants (Partner B) ----
BUF_SEG        equ 5000h        ; hidden screen buffer (segment), copied to A000h each frame
TIME_DIV       equ 11           ; ticks per pixel of the time bar
TIME_TOTAL     equ 1276         ; 116 pixels * 11 ticks = about 70 seconds
FUEL_MAX       equ 40           ; width of the fuel bar in pixels
FUEL_DIV       equ 3000      ; speed units that use up 1 pixel of fuel
FUEL_IDLE      equ 30           ; fuel use per tick even when stopped
FUEL_LOW       equ 8            ; bar turns red at or below this
GOAL_M         equ 1000         ; level length in metres
CRASH_PENALTY  equ 50           ; points lost per collision
CAR_START_Y    equ 90           ; row where a new car appears (horizon is 88)
CAR_GONE_Y     equ 150          ; row where a car has passed the player
HIT_Y          equ 150          ; car bottom at this row = touching the bonnet
PATTERN_LEN    equ 12           ; entries in lane_pattern

; ---- Phase 3 Parking constants (Partner B) ----
HORIZON        equ 88           ; row of the horizon
REF_F          equ 62           ; scale: at 62 rows below the horizon 1 world unit = 1 pixel
LANE_W         equ 50           ; world units between two lanes
CAR_HW         equ 30           ; half width of the player's car (world units)
SIDE_NEAR      equ 24           ; the sensor also looks this far to the side
CAR_BACK       equ 167          ; row of the back of the player's car
CLIP_BOTTOM    equ 168          ; nothing is drawn below this row (dashboard starts here)
PARK_MIN       equ -10          ; how far the lot can slide away when reversing
PARK_MAX       equ 90           ; how far it can slide towards us (end of the bay)
PARK_SCORE     equ 1200         ; score at the start of the Parking level
HIT_BACK       equ 8            ; rows the lot slides back after a hit
BAY_L          equ 12           ; bay: left edge  (world x)
BAY_R          equ 88           ;      right edge (world x)
BAY_BASE       equ 118          ;      near edge (bottom row) at the start
BAY_DEPTH      equ 30           ;      depth (world units)
road_shift: dw 0                ; sideways shift of the road on the current row
sky_blue: db 16, 33, 51, 59
grass_green: db 17, 30, 42, 25
road_grey: db 18, 22, 22, 25
bonnet_orange: db 19, 57, 30,  7
bonnet_light: db 27
dashboard_colour: db 20, 12, 12, 14
car_colour: db 0
window_colour: db 22
light_colour: db 21
blue_car_colour: db 24
teal_car_colour: db 25
gold_car_colour: db 26
score_colour: db 26
distance_colour: db 15
time_left_colour: db 21
time_bar_empty_colour: db 22
time_text_colour: db 15
text_colour: db 0


palette_table:
    db 16, 33, 51, 59           ; sky blue
    db 17, 30, 42, 25           ; grass green
    db 18, 22, 22, 25           ; road grey
    db 19, 57, 30,  7           ; bonnet orange
    db 20, 12, 12, 14           ; dashboard
    db 21, 58, 17, 10           ; red
    db 22,  3,  3,  5           ; almost black
    db 23, 15, 50, 22           ; fuel green
    db 24, 10, 21, 50           ; car blue
    db 25,  8, 40, 37           ; car teal
    db 26, 63, 50, 10           ; gold
    db 27, 61, 40, 14           ; light orange
     db 28, 52, 40, 28           ; building tan
    db 29, 30, 36, 50           ; building blue-grey
    db 30, 63, 58, 30           ; window yellow
    db 27, 61, 40, 14           ; light orange   (already there)
    db 28, 52, 40, 28           ; building tan   <- new
    db 29, 30, 36, 50           ; building blue-grey   <- new
    db 30, 63, 58, 30           ; window yellow  <- new
    db 0FFh

    ; each line = x, y, width (every row is 1 pixel tall)
left_arrow_rows:
    dw 174, 178, 1
    dw 172, 179, 3
    dw 170, 180, 5
    dw 172, 181, 3
    dw 174, 182, 1
    dw 175, 179, 3              ; stem
    dw 175, 180, 3
    dw 175, 181, 3
    dw 0FFFFh

right_arrow_rows:
    dw 193, 178, 1
    dw 193, 179, 3
    dw 193, 180, 5
    dw 193, 181, 3
    dw 193, 182, 1
    dw 190, 179, 3              ; stem
    dw 190, 180, 3
    dw 190, 181, 3
    dw 0FFFFh

hazard_rows:
    dw 185, 177, 1
    dw 184, 178, 3
    dw 183, 179, 5
    dw 182, 180, 7
    dw 181, 181, 9
    dw 0FFFFh

building_table:
    dw 106, 62, 30,  36, 28     ; left side, far
    dw  70, 48, 36,  64, 29
    dw  20, 30, 50, 100, 28
    dw   0, 30, 20, 120, 29
    dw 184, 62, 30,  36, 29     ; right side, far
    dw 214, 48, 36,  64, 28
    dw 250, 30, 50, 100, 29
    dw 300, 30, 20, 120, 28
    dw 0FFFFh                   ; end of the list


; ---- shared by the rectangle routine ----
rect_x: dw 0
rect_y: dw 0
rect_w: dw 0
rect_h: dw 0
rect_c: db 0

; ---- shared by the traffic car routine ----
car_x: dw 0
car_y: dw 0
car_w: dw 0
car_h: dw 0

; ---- the three traffic cars ----
blue_car_x: dw 120
blue_car_y: dw 118
blue_car_w: dw 18
blue_car_h: dw 14

teal_car_x: dw 174
teal_car_y: dw 104
teal_car_w: dw 11
teal_car_h: dw 9

gold_car_x: dw 155
gold_car_y: dw 96
gold_car_w: dw 10
gold_car_h: dw 7

; ---- shared by the text routine ----
text_row: db 0
text_col: db 0

; ---- time ----
time_text: db 'Time', 0
time_row: db 2
time_col: db 0
time_bar_x: dw 8
time_bar_y: dw 26
time_bar_w: dw 8
time_bar_h: dw 116
time_left_y: dw 80
time_left_h: dw 62

; ---- distance ----
distance_text: db 'DIST 0000 / 1000 m', 0
distance_row: db 1
distance_col: db 5

; ---- score ----
score_text: db 'SCORE  0000', 0
score_row: db 2
score_col: db 5

; ---- fuel bar ----
fuel_text: db 'FUEL', 0
fuel_empty_text: db 'E', 0
fuel_full_text: db 'F', 0

; ---- speed display ----
speed_text: db '078', 0
speed_unit_text: db 'km/h', 0
;----steering wheel:
wheel_dy2: dw 0
;---- steering animation ----
STEER_MAX      equ 4            ; max wheel angle step (4 * 12 degrees = 48 degrees)
steer_angle:   db 0             ; signed: negative = left, positive = right
sin_table:     dw 0, 13, 26, 38, 48     ; sin(k*12 deg) * 64
cos_table:     dw 64, 63, 58, 52, 43    ; cos(k*12 deg) * 64
wheel_dx:      dw 0
wheel_dy:      dw 0
wheel_d2:      dw 0
wheel_sin:     dw 0
wheel_cos:     dw 0
wheel_t:       dw 0
wheel_u:       dw 0
wheel_v:       dw 0

;===gear
gear_text: db 'D', 0            ; change to 'R' later when reversing

;--lane guide
current_lane: db 1              ; 0 = left, 1 = middle, 2 = right
arrow_x: dw 0                   ; centre x of the arrow being drawn

;---indicator---
indicator_left:  db 0           ; 1 = left arrow lit
indicator_right: db 0           ; 1 = right arrow lit


; set_colour: BX = colour number, DH = red, CH = green, CL = blue (0..63)
set_palette:
    mov si, palette_table
palette_loop:
    cmp byte [si], 0FFh
    je palette_done
    mov bl, [si]
    mov bh, 0
    mov dh, [si+1]              ; red
    mov ch, [si+2]              ; green
    mov cl, [si+3]              ; blue
    mov ax, 1010h               ; BIOS: set one palette colour
    int 10h
    add si, 4                   ; next table line
    jmp palette_loop
palette_done:
    ret



drawSky:
    push ax
    push cx
    push di

    mov cx, 28160
    mov di, 0
    mov al, [sky_blue]
    rep stosb

    pop di
    pop cx
    pop ax
    ret



drawGrass:
    push ax
    push cx
    push di

    mov cx, 35840
    mov di, 28160               ; row 88, column 0
    mov al, [grass_green]
    rep stosb

    pop di
    pop cx
    pop ax
    ret


drawRoad:
    push ax
    push bx
    push cx
    push dx
    push si
    push di

     mov di, 28290               ; row 88, x = 130  (88 * 320 + 130)
    mov cx, 60                  ; width of the first row (was 28)
    mov dx, 80                  ; rows 88 to 167
    mov al, [road_grey]
road_row:
    push ax                     ; work out the shift for this row
    push bx
    push dx
    mov ax, cx
    xor dx, dx
    mov bx, 3
    div bx                      ; AX = lane spacing on this row (width / 3)
    mov bl, [current_lane]
    xor bh, bh
    neg bx
    inc bx                      ; BX = 1 - lane  (+1, 0 or -1)
    imul bx                     ; AX = spacing * (1 - lane)
    mov [road_shift], ax
    pop dx
    pop bx
    pop ax
    add di, [road_shift]        ; slide this row sideways

    push cx                     ; save the width (rep stosb makes CX = 0)
    push di                     ; save where this row started
    rep stosb                   ; draw one row of grey
    pop di                      ; DI = start of the row again
    pop cx                      ; CX = width again

    mov byte [es:di], 15        ; left edge, 2 white pixels
    mov byte [es:di+1], 15
    mov bx, di
    add bx, cx                  ; BX = just after the last pixel of the row
    mov byte [es:bx-1], 15      ; right edge, 2 white pixels
    mov byte [es:bx-2], 15

    push ax
    mov al, dl
    add al, [road_scroll]       ; dashes slide down the road
    test al, 8                  ; dashes: 8 rows on, 8 rows off
    pop ax
    jz skip_dashes
    push ax                     ; keep the grey colour in AL safe
    mov ax, cx
    mov bl, 6
    div bl                      ; AL = width / 6 = lane line distance
    mov ah, 0
    mov si, ax                  ; SI = distance from the centre
    pop ax                      ; grey colour back in AL

    mov bx, cx
    shr bx, 1                   ; BX = half the width
    add bx, di                  ; BX = address of the centre pixel of this row
    mov byte [es:bx+si], 15     ; right lane line, 2 white pixels
    mov byte [es:bx+si+1], 15
    sub bx, si
    mov byte [es:bx-1], 15      ; left lane line, 2 white pixels
    mov byte [es:bx-2], 15
skip_dashes:
    sub di, [road_shift]        ; undo the shift before moving to the next row
    test dl, 3                  ; 3 rows out of 4 grow, 1 stays flat
    jz road_flat
    add di, 319                 ; every second row: one pixel left
    add cx, 2                   ; and 1 pixel wider on each side
    jmp road_next
road_flat:
    add di, 320                 ; other rows: straight down, same width
road_next:
    dec dx
    jnz road_row

    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret




drawDashboard:
    push ax
    push cx
    push di
    mov cx, 10240               ; 32 rows * 320 pixels (rows 168 to 199)
    mov di, 53760               ; row 168, column 0  (168 * 320)
    mov al, [dashboard_colour]
    rep stosb
    pop di
    pop cx
    pop ax
    ret



drawCar:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    mov bx, 0                   ; BX = current column x (0..319)
car_column:
    mov ax, bx
    cmp ax, 160
    jb car_left_side
    sub ax, 160                 ; right side: u = x - 160
    jmp car_have_u
car_left_side:
    mov dx, 160                 ; left side: u = 160 - x
    sub dx, ax
    mov ax, dx
car_have_u:
    mul ax                      ; AX = u * u
    mov si, 1700
    div si                      ; AX = u * u / 1700
    add ax, 152                 ; AX = top row of this column
    mov cx, 168
    sub cx, ax                  ; CX = height of this column
    mov dx, 320
    mul dx                      ; AX = top * 320
    add ax, bx                  ; AX = top * 320 + x
    mov di, ax                  ; DI = first pixel of the column
    mov al, [bonnet_light]
    mov byte [es:di], al        ; light orange pixel on top
    add di, 320                 ; one row down
    dec cx
    jcxz car_next_column        ; column was only 1 pixel tall
    mov al, [bonnet_orange]
car_strip:
    mov byte [es:di], al        ; normal orange for the rest of the column
    add di, 320
    loop car_strip
car_next_column:
    inc bx
    cmp bx, 320
    jb car_column
    call drawDashboard          ; draw the dashboard under the bonnet
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret


; drawRect: draws one rectangle from rect_x, rect_y, rect_w, rect_h, rect_c
drawRect:
    push ax
    push bx
    push cx
    push dx
    push di

    mov ax, [rect_y]
    mov bx, 320
    mul bx                      ; AX = y * 320
    add ax, [rect_x]
    mov bx, ax                  ; BX = start of the current row
    mov dx, [rect_h]            ; DX = rows left to draw
    test dx, dx
    jz rect_done                ; height 0 = draw nothing
    mov al, [rect_c]
rect_row:
    mov di, bx
    mov cx, [rect_w]
    rep stosb
    add bx, 320                 ; next row
    dec dx
    jnz rect_row
rect_done:

    pop di
    pop dx
    pop cx
    pop bx
    pop ax
    ret


; printString: SI = text ending in 0, uses text_row, text_col, text_colour
printString:
    push ax
    push bx
    push dx
    push si

    mov dh, [text_row]
    mov dl, [text_col]
    mov ah, 02h                 ; BIOS: put the cursor there
    mov bh, 0
    int 10h
print_loop:
    lodsb                       ; AL = next letter
    cmp al, 0
    je print_done
    mov ah, 0Eh                 ; BIOS: print the letter in AL
    mov bh, 0
    mov bl, [text_colour]
    int 10h
    jmp print_loop
print_done:
    pop si
    pop dx
    pop bx
    pop ax
    ret


; drawTrafficCar: box car from car_x, car_y, car_w, car_h, car_colour
drawTrafficCar:
    push ax
    push bx

    mov ax, [car_x]             ; body
    mov [rect_x], ax
    mov ax, [car_y]
    mov [rect_y], ax
    mov ax, [car_w]
    mov [rect_w], ax
    mov ax, [car_h]
    mov [rect_h], ax
    mov al, [car_colour]
    mov [rect_c], al
    call drawRect

    mov ax, [car_x]             ; rear window: x+2, y+2, w-4, h/3
    add ax, 2
    mov [rect_x], ax
    mov ax, [car_y]
    add ax, 2
    mov [rect_y], ax
    mov ax, [car_w]
    sub ax, 4
    mov [rect_w], ax
    mov ax, [car_h]
    mov bl, 3
    div bl                      ; AL = h / 3
    mov ah, 0
    mov [rect_h], ax
    mov al, [window_colour]
    mov [rect_c], al
    call drawRect

    mov word [rect_w], 3        ; tail lights, 3 x 3 pixels
    mov word [rect_h], 3
    mov ax, [car_y]
    add ax, [car_h]
    sub ax, 4
    mov [rect_y], ax
    mov al, [light_colour]
    mov [rect_c], al

    mov ax, [car_x]             ; left light
    inc ax
    mov [rect_x], ax
    call drawRect

    mov ax, [car_x]             ; right light
    add ax, [car_w]
    sub ax, 4
    mov [rect_x], ax
    call drawRect

    pop bx
    pop ax
    ret



drawBlueCar:
    push ax
    mov ax, [blue_car_x]
    mov [car_x], ax
    mov ax, [blue_car_y]
    mov [car_y], ax
    mov ax, [blue_car_w]
    mov [car_w], ax
    mov ax, [blue_car_h]
    mov [car_h], ax
    mov al, [blue_car_colour]
    mov [car_colour], al
    call drawTrafficCar
    pop ax
    ret


drawTealCar:
    push ax
    mov ax, [teal_car_x]
    mov [car_x], ax
    mov ax, [teal_car_y]
    mov [car_y], ax
    mov ax, [teal_car_w]
    mov [car_w], ax
    mov ax, [teal_car_h]
    mov [car_h], ax
    mov al, [teal_car_colour]
    mov [car_colour], al
    call drawTrafficCar
    pop ax
    ret


drawGoldCar:
    push ax
    mov ax, [gold_car_x]
    mov [car_x], ax
    mov ax, [gold_car_y]
    mov [car_y], ax
    mov ax, [gold_car_w]
    mov [car_w], ax
    mov ax, [gold_car_h]
    mov [car_h], ax
    mov al, [gold_car_colour]
    mov [car_colour], al
    call drawTrafficCar
    pop ax
    ret


drawTraffic:                    ; farthest car first
    call drawGoldCar
    call drawTealCar
    call drawBlueCar
    ret


drawTime:                       ; "Time" label and the time bar
    push ax
    push si

    mov al, [time_row]
    mov [text_row], al
    mov al, [time_col]
    mov [text_col], al
    mov al, [time_text_colour]
    mov [text_colour], al
    mov si, time_text
    call printStringT

    mov ax, [time_bar_x]        ; empty part of the bar
    mov [rect_x], ax
    mov ax, [time_bar_y]
    mov [rect_y], ax
    mov ax, [time_bar_w]
    mov [rect_w], ax
    mov ax, [time_bar_h]
    mov [rect_h], ax
    mov al, [time_bar_empty_colour]
    mov [rect_c], al
    call drawRect

    mov ax, [time_left_y]       ; red part = time left
    mov [rect_y], ax
    mov ax, [time_left_h]
    mov [rect_h], ax
    mov al, [time_left_colour]
    mov [rect_c], al
    call drawRect

    pop si
    pop ax
    ret


drawDistance:
    push ax
    push si
    mov al, [distance_row]
    mov [text_row], al
    mov al, [distance_col]
    mov [text_col], al
    mov al, [distance_colour]
    mov [text_colour], al
    mov si, distance_text
    call printStringT
    pop si
    pop ax
    ret


drawScore:
    push ax
    push si
    mov al, [score_row]
    mov [text_row], al
    mov al, [score_col]
    mov [text_col], al
    mov al, [score_colour]
    mov [text_colour], al
    mov si, score_text
    call printStringT
    pop si
    pop ax
    ret


drawFuel:
    push ax
    push si

    ; Print FUEL label
    mov byte [text_row], 22
    mov byte [text_col], 25
    mov byte [text_colour], 15
    mov si, fuel_text
    call printStringT

    ; Draw the outer white border
    mov word [rect_x], 204
    mov word [rect_y], 184
    mov word [rect_w], 42
    mov word [rect_h], 8
    mov byte [rect_c], 15
    call drawRect

    ; Thin white border: dark inner area
    mov word [rect_x], 205
    mov word [rect_y], 185
    mov word [rect_w], 40
    mov word [rect_h], 6
    mov byte [rect_c], 22
    call drawRect

    ; Fuel left: width = fuel_level, red when low
    mov word [rect_x], 205
    mov word [rect_y], 185
    mov al, [fuel_level]
    mov ah, 0
    mov [rect_w], ax
    mov word [rect_h], 6
    mov byte [rect_c], 23
    cmp al, FUEL_LOW
    ja fuel_colour_ok
    mov byte [rect_c], 21       ; low fuel = red
fuel_colour_ok:
    call drawRect

    ; Print E below the bar
    mov byte [text_row], 24
    mov byte [text_col], 25
    mov byte [text_colour], 15
    mov si, fuel_empty_text
    call printStringT

    ; Print F below the bar
    mov byte [text_row], 24
    mov byte [text_col], 30
    mov byte [text_colour], 15
    mov si, fuel_full_text
    call printStringT

    pop si
    pop ax
    ret


drawSpeed:
    push ax
    push si

    ; Draw the outer white border
    mov word [rect_x], 104
    mov word [rect_y], 176
    mov word [rect_w], 64
    mov word [rect_h], 22
    mov byte [rect_c], 15
    call drawRect

    ; Draw the dark inner box
    mov word [rect_x], 105
    mov word [rect_y], 177
    mov word [rect_w], 62
    mov word [rect_h], 20
    mov byte [rect_c], 22
    call drawRect

    ; Print the speed in gold
    mov byte [text_row], 22
    mov byte [text_col], 15
    mov byte [text_colour], 26
    mov si, speed_text
    call printStringT

    ; Print km/h below the speed
    mov byte [text_row], 23
    mov byte [text_col], 15
    mov byte [text_colour], 15
    mov si, speed_unit_text
    call printStringT

    pop si
    pop ax
    ret



drawSteeringWheel:
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    mov al, [steer_angle]       ; look up sin / cos of the current angle
    cbw
    mov bx, ax
    cmp bx, 0
    jge sw_abs
    neg bx
sw_abs:
    shl bx, 1
    mov dx, [cos_table+bx]
    mov [wheel_cos], dx
    mov dx, [sin_table+bx]
    cmp byte [steer_angle], 0
    jge sw_sin
    neg dx
sw_sin:
    mov [wheel_sin], dx

    mov si, 137                 ; y = top row of the wheel
w_row:
    mov ax, si
    sub ax, 180                 ; centre y = 180
    mov [wheel_dy], ax
    imul ax
    mov [wheel_dy2], ax

    mov cx, 257                 ; x = left side of the wheel
w_col:
    mov ax, cx
    sub ax, 300                 ; centre x = 300
    mov [wheel_dx], ax
    imul ax
    add ax, [wheel_dy2]         ; AX = distance squared from centre

    mov bl, 0                   ; default colour: black
    cmp ax, 1849                ; outside the wheel (43 squared)?
    ja w_next
    cmp ax, 144                 ; inside the hub (12 squared)?
    jbe w_hub
    mov [wheel_d2], ax

    mov ax, [wheel_dy]          ; v = (dy*cos - dx*sin) / 64
    imul word [wheel_cos]
    mov [wheel_t], ax
    mov ax, [wheel_dx]
    imul word [wheel_sin]
    sub [wheel_t], ax
    mov ax, [wheel_t]
    sar ax, 6
    mov [wheel_v], ax

    mov ax, [wheel_dx]          ; u = (dx*cos + dy*sin) / 64
    imul word [wheel_cos]
    mov [wheel_t], ax
    mov ax, [wheel_dy]
    imul word [wheel_sin]
    add ax, [wheel_t]
    sar ax, 6
    mov [wheel_u], ax

    mov ax, [wheel_v]           ; spoke: close to the wheel's own horizontal axis
    imul ax
    cmp ax, 9
    jbe w_draw
    cmp word [wheel_d2], 1225   ; inside the hole (35 squared)?
    jb w_next
    cmp word [wheel_v], 0       ; rim: gold marker at the top of the wheel
    jge w_draw
    mov ax, [wheel_u]
    imul ax
    cmp ax, 9
    ja w_draw
    mov bl, 26
    jmp w_draw
w_hub:
    mov bl, 7                   ; grey hub

w_draw:
    mov ax, si
    mov dx, 320
    mul dx
    add ax, cx
    mov di, ax
    mov [es:di], bl             ; put the pixel

w_next:
    inc cx
    cmp cx, 320
    jb w_col

    inc si
    cmp si, 200
    jb w_row

    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret


drawBuildings:
    push ax
    push bx
    push dx
    push si

    mov si, building_table
bld_next:
    cmp word [si], 0FFFFh
    jne bld_draw
    jmp bld_done
bld_draw:
    mov ax, [si]                ; building body
    mov [rect_x], ax
    mov ax, [si+2]
    mov [rect_y], ax
    mov ax, [si+4]
    mov [rect_w], ax
    mov ax, [si+6]
    mov [rect_h], ax
    mov ax, [si+8]
    mov [rect_c], al
    call drawRect

    mov word [rect_w], 4        ; windows: 4 x 6 pixels
    mov word [rect_h], 6
    mov byte [rect_c], 30
    mov dx, [si+2]
    add dx, 6                   ; DX = y of the first window row
bld_win_row:
    mov ax, [si+2]
    add ax, [si+6]
    sub ax, 12                  ; stop before the bottom of the building
    cmp dx, ax
    jae bld_win_done
    mov [rect_y], dx
    mov bx, [si]
    add bx, 5                   ; BX = x of the first window
bld_win_col:
    mov ax, [si]
    add ax, [si+4]
    sub ax, 9                   ; stop before the right side
    cmp bx, ax
    ja bld_next_row
    mov [rect_x], bx
    call drawRect
    add bx, 10                  ; next window to the right
    jmp bld_win_col
bld_next_row:
    add dx, 14                  ; next row of windows
    jmp bld_win_row
bld_win_done:
    add si, 10                  ; next building (5 words)
    jmp bld_next
bld_done:
    pop si
    pop dx
    pop bx
    pop ax
    ret

drawGear:
    push ax
    push si

    mov word [rect_x], 4        ; white border
    mov word [rect_y], 180
    mov word [rect_w], 16
    mov word [rect_h], 16
    mov byte [rect_c], 15
    call drawRect

    mov word [rect_x], 5        ; dark inside
    mov word [rect_y], 181
    mov word [rect_w], 14
    mov word [rect_h], 14
    mov byte [rect_c], 22
    call drawRect

    mov byte [text_row], 23     ; the letter D in green
    mov byte [text_col], 1
    mov byte [text_colour], 23
    mov si, gear_text
    call printStringT

    pop si
    pop ax
    ret

drawLaneArrows:
    push ax
    push bx
    push cx
    push dx

    mov word [rect_x], 210      ; orange border of the panel
    mov word [rect_y], 4
    mov word [rect_w], 30
    mov word [rect_h], 24
    mov byte [rect_c], 19
    call drawRect

    mov word [rect_x], 211      ; dark inside
    mov word [rect_y], 5
    mov word [rect_w], 28
    mov word [rect_h], 22
    mov byte [rect_c], 22
    call drawRect

    mov bx, 0                   ; lane number: 0, 1, 2
arrow_next:
    mov ax, bx
    mov dl, 9
    mul dl                      ; AX = lane * 9
    add ax, 215
    mov [arrow_x], ax           ; centre x of this arrow

    mov byte [rect_c], 7        ; grey arrow
    cmp bl, [current_lane]
    jne arrow_colour_ok
    mov byte [rect_c], 26       ; gold arrow = the lane the car is in
arrow_colour_ok:

    mov cx, 4                   ; the arrow head has 4 rows
    mov word [rect_y], 7
    mov word [rect_w], 1
    mov word [rect_h], 1
    mov dx, [arrow_x]
head_loop:
    mov [rect_x], dx
    call drawRect
    dec dx                      ; next row starts 1 pixel more left
    add word [rect_w], 2        ; and is 2 pixels wider
    inc word [rect_y]           ; and 1 row lower
    loop head_loop

    mov ax, [arrow_x]           ; the arrow stem
    dec ax
    mov [rect_x], ax
    mov word [rect_y], 11
    mov word [rect_w], 3
    mov word [rect_h], 10
    call drawRect

    inc bx                      ; next lane
    cmp bx, 3
    jb arrow_next

    pop dx
    pop cx
    pop bx
    pop ax
    ret

    ; drawRows: SI = table, rect_c = colour
drawRows:
    push ax
    push si
    mov word [rect_h], 1
rows_next:
    cmp word [si], 0FFFFh
    je rows_done
    mov ax, [si]
    mov [rect_x], ax
    mov ax, [si+2]
    mov [rect_y], ax
    mov ax, [si+4]
    mov [rect_w], ax
    call drawRect
    add si, 6                   ; next line of the table
    jmp rows_next
rows_done:
    pop si
    pop ax
    ret

drawIndicators:
    push ax
    push si

    mov byte [rect_c], 8        ; dark grey = off
    cmp byte [indicator_left], 0
    je left_is_off
    mov byte [rect_c], 23       ; green = on
left_is_off:
    mov si, left_arrow_rows
    call drawRows

    mov byte [rect_c], 8
    cmp byte [indicator_right], 0
    je right_is_off
    mov byte [rect_c], 23
right_is_off:
    mov si, right_arrow_rows
    call drawRows

    mov byte [rect_c], 4        ; red hazard triangle
    mov si, hazard_rows
    call drawRows

    pop si
    pop ax
    ret

font_off: dw 0
font_seg: dw 0

; printStringT: like printString, but only the letter pixels are drawn
; SI = text ending in 0, uses text_row, text_col, text_colour
printStringT:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push bp
    push es

    mov ax, 1130h
    mov bh, 3                   ; ask the BIOS where the 8x8 font is
    int 10h                     ; ES:BP = font
    mov [font_off], bp
    mov [font_seg], es
    pop es                      ; ES = video memory again
    push es

    mov cl, 3                   ; shift amount (x8)
    mov al, [text_row]
    mov ah, 0
    shl ax, cl                  ; y = row * 8
    mov bx, 320
    mul bx
    mov di, ax
    mov al, [text_col]
    mov ah, 0
    shl ax, cl                  ; x = col * 8
    add di, ax                  ; DI = top-left pixel of the first letter

tt_char:
    lodsb
    cmp al, 0
    je tt_done
    mov ah, 0
    shl ax, cl
    mov bx, ax
    add bx, [font_off]          ; BX = this letter's 8 font bytes
    push di                     ; remember the letter's start
    mov dx, 8                   ; 8 rows
tt_row:
    push es
    mov es, [font_seg]
    mov al, [es:bx]             ; one row of the letter
    pop es
    push di                     ; remember the row's start
    mov cx, 8
tt_bit:
    test al, 80h
    jz tt_skip
    mov ah, [text_colour]
    mov [es:di], ah             ; only set pixels are drawn
tt_skip:
    shl al, 1
    inc di
    loop tt_bit
    pop di
    add di, 320                 ; next row
    inc bx
    dec dx
    jnz tt_row
    pop di
    add di, 8                   ; next letter
    mov cl, 3                   ; LOOP used CX, so reset the shift amount
    jmp tt_char

tt_done:
    pop es
    pop bp
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; updateSteering: wheel turns towards the active indicator, back to centre when off
updateSteering:
    push ax
    mov al, 0                   ; target = straight
    cmp byte [indicator_right], 0
    je us2_left
    mov al, STEER_MAX
us2_left:
    cmp byte [indicator_left], 0
    je us2_go
    mov al, -STEER_MAX
us2_go:
    mov ah, [steer_angle]
    cmp ah, al
    je us2_done
    jl us2_up                   ; signed compare
    dec ah
    jmp us2_store
us2_up:
    inc ah
us2_store:
    mov [steer_angle], ah
us2_done:
    pop ax
    ret


; ======================================================================
;  PHASE 2 - PARTNER B
;  moving traffic, collisions, time / fuel, distance / score, end of level
; ======================================================================

; ---- state shared with Partner A ----
speed:          dw 0            ; km/h, 0..120. Partner A changes it, Partner B reads it
game_state:     db 0            ; 0 playing, 1 level complete, 2 time up, 3 out of fuel, 4 quit

; ---- Partner B state ----
distance_m:     dw 0            ; metres driven (0..1000)
dist_frac:      dw 0            ; leftover speed that has not made a whole metre yet
score_val:      dw 0
time_ticks:     dw TIME_TOTAL   ; game ticks left (18.2 per second)
fuel_level:     db FUEL_MAX     ; 0..40 = width of the green bar in pixels
fuel_acc:      dw 0
crash_timer:    db 0            ; ticks the CRASH message stays on screen
road_scroll:    db 0            ; moves the white road dashes
lane_idx:       db 0            ; next entry of lane_pattern
last_tick:      dw 0

; ---- traffic: three cars, same order as the structs (blue, teal, gold) ----
car_lane:       db 0, 2, 1                  ; lane of each car (0 left, 1 middle, 2 right)
car_posy:       dw 118, 104, 96             ; top row of each car
car_ptr:        dw blue_car_x, teal_car_x, gold_car_x   ; each struct = x, y, w, h
lane_pattern:   db 1,0,2,2,0,1,2,1,0,0,2,1  ; repeating pattern for new cars

SAFE_Y         equ 112          ; a car above this row is too close to the spawn point (row 90)
lane_bit:      db 1, 2, 4       ; bit for lane 0, 1, 2

crash_text:     db 'CRASH! -50', 0
msg_win:        db 'LEVEL COMPLETE!', 0
msg_time:       db '  TIME IS UP!  ', 0
msg_fuel:       db ' OUT OF FUEL!  ', 0
msg_key:        db 'PRESS ANY KEY', 0


; numToText: AX = number, DI = first digit in memory, CX = number of digits
; (leading zeros). Writes ASCII digits from the right.
numToText:
    push ax
    push bx
    push cx
    push dx
    push di
    add di, cx
    dec di                      ; DI = last digit
    mov bx, 10
ntt_loop:
    xor dx, dx
    div bx                      ; AX = AX / 10, DX = digit
    add dl, '0'
    mov [di], dl
    dec di
    loop ntt_loop
    pop di
    pop dx
    pop cx
    pop bx
    pop ax
    ret

respawnCar:
    push ax
    push cx
    push dx
    push si
    push di
    mov si, bx
    shl si, 1
    mov word [car_posy+si], CAR_START_Y

    mov al, [lane_idx]          ; take the next lane from the pattern
    mov ah, 0
    mov si, ax
    mov cl, [lane_pattern+si]   ; CL = proposed lane
    inc al
    cmp al, PATTERN_LEN
    jb rc_idx
    mov al, 0
rc_idx:
    mov [lane_idx], al

    xor dx, dx                  ; DL = lanes with a car too close to the spawn (overlap)
    xor di, di                  ; DH = lanes with any car that is still far away
rc_scan:
    cmp di, bx
    je rc_skip                  ; ignore the car being respawned
    mov si, di
    shl si, 1
    mov si, [car_posy+si]       ; SI = row of the other car
    cmp si, 125
    jae rc_skip                 ; already close to the player
    mov al, [car_lane+di]
    xor ah, ah
    xchg si, ax                 ; SI = its lane, AX = its row
    mov ch, [lane_bit+si]
    or dh, ch                   ; this lane has a far car
    cmp ax, SAFE_Y
    jae rc_skip
    or dl, ch                   ; and it is too close to spawn there
rc_skip:
    inc di
    cmp di, 3
    jb rc_scan

    xor di, di                  ; DI = 0: strict pass, 1: relaxed pass
rc_pass:
    mov ch, 3                   ; try at most 3 lanes
rc_try:
    mov al, cl
    xor ah, ah
    mov si, ax
    mov al, [lane_bit+si]       ; AL = bit of this lane
    test dl, al
    jnz rc_no                   ; a car is too close there: would overlap
    test di, di
    jnz rc_found                ; relaxed pass: no overlap is enough
    mov ah, dh
    or ah, al
    cmp ah, 7
    jne rc_found                ; strict pass: also keeps one lane free
rc_no:
    inc cl                      ; try the next lane
    cmp cl, 3
    jb rc_next
    xor cl, cl
rc_next:
    dec ch
    jnz rc_try
    inc di                      ; strict pass failed: relax the rule
    jmp rc_pass
rc_found:
    mov [car_lane+bx], cl

    pop di
    pop si
    pop dx
    pop cx
    pop ax
    ret

; moveTraffic: every car comes closer. Near cars move faster (perspective)
; and the player's speed makes them come faster still.
moveTraffic:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    mov bx, 0
mt_next:
    mov si, bx
    shl si, 1
    mov ax, [car_posy+si]
    mov dx, ax
    sub dx, 88                  ; rows below the horizon
    mov cl, 5
    shr dx, cl                  ; / 32
    inc dx                      ; DX = at least 1 row per tick
    mov di, [speed]
    mov cl, 6
    shr di, cl                  ; speed / 64
    add dx, di
    add ax, dx
    mov [car_posy+si], ax
    cmp ax, CAR_GONE_Y
    jb mt_ok
    call respawnCar             ; passed the player: start again far away
mt_ok:
    inc bx
    cmp bx, 3
    jb mt_next
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret


; placeCars: turns car_lane + car_posy into x, y, w, h for each car struct
; so that drawBlueCar / drawTealCar / drawGoldCar work unchanged.
placeCars:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    mov bx, 0[org 0x0100]
jmp start

; ---- Phase 2 constants (Partner B) ----
BUF_SEG        equ 5000h        ; hidden screen buffer (segment), copied to A000h each frame
TIME_DIV       equ 11           ; ticks per pixel of the time bar
TIME_TOTAL     equ 1276         ; 116 pixels * 11 ticks = about 70 seconds
FUEL_MAX       equ 40           ; width of the fuel bar in pixels
FUEL_DIV       equ 3000      ; speed units that use up 1 pixel of fuel
FUEL_IDLE      equ 30           ; fuel use per tick even when stopped
FUEL_LOW       equ 8            ; bar turns red at or below this
GOAL_M         equ 1000         ; level length in metres
CRASH_PENALTY  equ 50           ; points lost per collision
CAR_START_Y    equ 90           ; row where a new car appears (horizon is 88)
CAR_GONE_Y     equ 150          ; row where a car has passed the player
HIT_Y          equ 150          ; car bottom at this row = touching the bonnet
PATTERN_LEN    equ 12           ; entries in lane_pattern

; ---- Phase 3 Parking constants (Partner B) ----
HORIZON        equ 88           ; row of the horizon
REF_F          equ 62           ; scale: at 62 rows below the horizon 1 world unit = 1 pixel
LANE_W         equ 50           ; world units between two lanes
CAR_HW         equ 30           ; half width of the player's car (world units)
SIDE_NEAR      equ 24           ; the sensor also looks this far to the side
CAR_BACK       equ 167          ; row of the back of the player's car
CLIP_BOTTOM    equ 168          ; nothing is drawn below this row (dashboard starts here)
PARK_MIN       equ -10          ; how far the lot can slide away when reversing
PARK_MAX       equ 90           ; how far it can slide towards us (end of the bay)
PARK_SCORE     equ 1200         ; score at the start of the Parking level
HIT_BACK       equ 8            ; rows the lot slides back after a hit
BAY_L          equ 12           ; bay: left edge  (world x)
BAY_R          equ 88           ;      right edge (world x)
BAY_BASE       equ 118          ;      near edge (bottom row) at the start
BAY_DEPTH      equ 30           ;      depth (world units)
road_shift: dw 0                ; sideways shift of the road on the current row
sky_blue: db 16, 33, 51, 59
grass_green: db 17, 30, 42, 25
road_grey: db 18, 22, 22, 25
bonnet_orange: db 19, 57, 30,  7
bonnet_light: db 27
dashboard_colour: db 20, 12, 12, 14
car_colour: db 0
window_colour: db 22
light_colour: db 21
blue_car_colour: db 24
teal_car_colour: db 25
gold_car_colour: db 26
score_colour: db 26
distance_colour: db 15
time_left_colour: db 21
time_bar_empty_colour: db 22
time_text_colour: db 15
text_colour: db 0


palette_table:
    db 16, 33, 51, 59           ; sky blue
    db 17, 30, 42, 25           ; grass green
    db 18, 22, 22, 25           ; road grey
    db 19, 57, 30,  7           ; bonnet orange
    db 20, 12, 12, 14           ; dashboard
    db 21, 58, 17, 10           ; red
    db 22,  3,  3,  5           ; almost black
    db 23, 15, 50, 22           ; fuel green
    db 24, 10, 21, 50           ; car blue
    db 25,  8, 40, 37           ; car teal
    db 26, 63, 50, 10           ; gold
    db 27, 61, 40, 14           ; light orange
     db 28, 52, 40, 28           ; building tan
    db 29, 30, 36, 50           ; building blue-grey
    db 30, 63, 58, 30           ; window yellow
    db 27, 61, 40, 14           ; light orange   (already there)
    db 28, 52, 40, 28           ; building tan   <- new
    db 29, 30, 36, 50           ; building blue-grey   <- new
    db 30, 63, 58, 30           ; window yellow  <- new
    db 0FFh

    ; each line = x, y, width (every row is 1 pixel tall)
left_arrow_rows:
    dw 174, 178, 1
    dw 172, 179, 3
    dw 170, 180, 5
    dw 172, 181, 3
    dw 174, 182, 1
    dw 175, 179, 3              ; stem
    dw 175, 180, 3
    dw 175, 181, 3
    dw 0FFFFh

right_arrow_rows:
    dw 193, 178, 1
    dw 193, 179, 3
    dw 193, 180, 5
    dw 193, 181, 3
    dw 193, 182, 1
    dw 190, 179, 3              ; stem
    dw 190, 180, 3
    dw 190, 181, 3
    dw 0FFFFh

hazard_rows:
    dw 185, 177, 1
    dw 184, 178, 3
    dw 183, 179, 5
    dw 182, 180, 7
    dw 181, 181, 9
    dw 0FFFFh

building_table:
    dw 106, 62, 30,  36, 28     ; left side, far
    dw  70, 48, 36,  64, 29
    dw  20, 30, 50, 100, 28
    dw   0, 30, 20, 120, 29
    dw 184, 62, 30,  36, 29     ; right side, far
    dw 214, 48, 36,  64, 28
    dw 250, 30, 50, 100, 29
    dw 300, 30, 20, 120, 28
    dw 0FFFFh                   ; end of the list


; ---- shared by the rectangle routine ----
rect_x: dw 0
rect_y: dw 0
rect_w: dw 0
rect_h: dw 0
rect_c: db 0

; ---- shared by the traffic car routine ----
car_x: dw 0
car_y: dw 0
car_w: dw 0
car_h: dw 0

; ---- the three traffic cars ----
blue_car_x: dw 120
blue_car_y: dw 118
blue_car_w: dw 18
blue_car_h: dw 14

teal_car_x: dw 174
teal_car_y: dw 104
teal_car_w: dw 11
teal_car_h: dw 9

gold_car_x: dw 155
gold_car_y: dw 96
gold_car_w: dw 10
gold_car_h: dw 7

; ---- shared by the text routine ----
text_row: db 0
text_col: db 0

; ---- time ----
time_text: db 'Time', 0
time_row: db 2
time_col: db 0
time_bar_x: dw 8
time_bar_y: dw 26
time_bar_w: dw 8
time_bar_h: dw 116
time_left_y: dw 80
time_left_h: dw 62

; ---- distance ----
distance_text: db 'DIST 0000 / 1000 m', 0
distance_row: db 1
distance_col: db 5

; ---- score ----
score_text: db 'SCORE  0000', 0
score_row: db 2
score_col: db 5

; ---- fuel bar ----
fuel_text: db 'FUEL', 0
fuel_empty_text: db 'E', 0
fuel_full_text: db 'F', 0

; ---- speed display ----
speed_text: db '078', 0
speed_unit_text: db 'km/h', 0
;----steering wheel:
wheel_dy2: dw 0
;---- steering animation ----
STEER_MAX      equ 4            ; max wheel angle step (4 * 12 degrees = 48 degrees)
steer_angle:   db 0             ; signed: negative = left, positive = right
sin_table:     dw 0, 13, 26, 38, 48     ; sin(k*12 deg) * 64
cos_table:     dw 64, 63, 58, 52, 43    ; cos(k*12 deg) * 64
wheel_dx:      dw 0
wheel_dy:      dw 0
wheel_d2:      dw 0
wheel_sin:     dw 0
wheel_cos:     dw 0
wheel_t:       dw 0
wheel_u:       dw 0
wheel_v:       dw 0

;===gear
gear_text: db 'D', 0            ; change to 'R' later when reversing

;--lane guide
current_lane: db 1              ; 0 = left, 1 = middle, 2 = right
arrow_x: dw 0                   ; centre x of the arrow being drawn

;---indicator---
indicator_left:  db 0           ; 1 = left arrow lit
indicator_right: db 0           ; 1 = right arrow lit


; set_colour: BX = colour number, DH = red, CH = green, CL = blue (0..63)
set_palette:
    mov si, palette_table
palette_loop:
    cmp byte [si], 0FFh
    je palette_done
    mov bl, [si]
    mov bh, 0
    mov dh, [si+1]              ; red
    mov ch, [si+2]              ; green
    mov cl, [si+3]              ; blue
    mov ax, 1010h               ; BIOS: set one palette colour
    int 10h
    add si, 4                   ; next table line
    jmp palette_loop
palette_done:
    ret



drawSky:
    push ax
    push cx
    push di

    mov cx, 28160
    mov di, 0
    mov al, [sky_blue]
    rep stosb

    pop di
    pop cx
    pop ax
    ret



drawGrass:
    push ax
    push cx
    push di

    mov cx, 35840
    mov di, 28160               ; row 88, column 0
    mov al, [grass_green]
    rep stosb

    pop di
    pop cx
    pop ax
    ret


drawRoad:
    push ax
    push bx
    push cx
    push dx
    push si
    push di

     mov di, 28290               ; row 88, x = 130  (88 * 320 + 130)
    mov cx, 60                  ; width of the first row (was 28)
    mov dx, 80                  ; rows 88 to 167
    mov al, [road_grey]
road_row:
    push ax                     ; work out the shift for this row
    push bx
    push dx
    mov ax, cx
    xor dx, dx
    mov bx, 3
    div bx                      ; AX = lane spacing on this row (width / 3)
    mov bl, [current_lane]
    xor bh, bh
    neg bx
    inc bx                      ; BX = 1 - lane  (+1, 0 or -1)
    imul bx                     ; AX = spacing * (1 - lane)
    mov [road_shift], ax
    pop dx
    pop bx
    pop ax
    add di, [road_shift]        ; slide this row sideways

    push cx                     ; save the width (rep stosb makes CX = 0)
    push di                     ; save where this row started
    rep stosb                   ; draw one row of grey
    pop di                      ; DI = start of the row again
    pop cx                      ; CX = width again

    mov byte [es:di], 15        ; left edge, 2 white pixels
    mov byte [es:di+1], 15
    mov bx, di
    add bx, cx                  ; BX = just after the last pixel of the row
    mov byte [es:bx-1], 15      ; right edge, 2 white pixels
    mov byte [es:bx-2], 15

    push ax
    mov al, dl
    add al, [road_scroll]       ; dashes slide down the road
    test al, 8                  ; dashes: 8 rows on, 8 rows off
    pop ax
    jz skip_dashes
    push ax                     ; keep the grey colour in AL safe
    mov ax, cx
    mov bl, 6
    div bl                      ; AL = width / 6 = lane line distance
    mov ah, 0
    mov si, ax                  ; SI = distance from the centre
    pop ax                      ; grey colour back in AL

    mov bx, cx
    shr bx, 1                   ; BX = half the width
    add bx, di                  ; BX = address of the centre pixel of this row
    mov byte [es:bx+si], 15     ; right lane line, 2 white pixels
    mov byte [es:bx+si+1], 15
    sub bx, si
    mov byte [es:bx-1], 15      ; left lane line, 2 white pixels
    mov byte [es:bx-2], 15
skip_dashes:
    sub di, [road_shift]        ; undo the shift before moving to the next row
    test dl, 3                  ; 3 rows out of 4 grow, 1 stays flat
    jz road_flat
    add di, 319                 ; every second row: one pixel left
    add cx, 2                   ; and 1 pixel wider on each side
    jmp road_next
road_flat:
    add di, 320                 ; other rows: straight down, same width
road_next:
    dec dx
    jnz road_row

    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret




drawDashboard:
    push ax
    push cx
    push di
    mov cx, 10240               ; 32 rows * 320 pixels (rows 168 to 199)
    mov di, 53760               ; row 168, column 0  (168 * 320)
    mov al, [dashboard_colour]
    rep stosb
    pop di
    pop cx
    pop ax
    ret



drawCar:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    mov bx, 0                   ; BX = current column x (0..319)
car_column:
    mov ax, bx
    cmp ax, 160
    jb car_left_side
    sub ax, 160                 ; right side: u = x - 160
    jmp car_have_u
car_left_side:
    mov dx, 160                 ; left side: u = 160 - x
    sub dx, ax
    mov ax, dx
car_have_u:
    mul ax                      ; AX = u * u
    mov si, 1700
    div si                      ; AX = u * u / 1700
    add ax, 152                 ; AX = top row of this column
    mov cx, 168
    sub cx, ax                  ; CX = height of this column
    mov dx, 320
    mul dx                      ; AX = top * 320
    add ax, bx                  ; AX = top * 320 + x
    mov di, ax                  ; DI = first pixel of the column
    mov al, [bonnet_light]
    mov byte [es:di], al        ; light orange pixel on top
    add di, 320                 ; one row down
    dec cx
    jcxz car_next_column        ; column was only 1 pixel tall
    mov al, [bonnet_orange]
car_strip:
    mov byte [es:di], al        ; normal orange for the rest of the column
    add di, 320
    loop car_strip
car_next_column:
    inc bx
    cmp bx, 320
    jb car_column
    call drawDashboard          ; draw the dashboard under the bonnet
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret


; drawRect: draws one rectangle from rect_x, rect_y, rect_w, rect_h, rect_c
drawRect:
    push ax
    push bx
    push cx
    push dx
    push di

    mov ax, [rect_y]
    mov bx, 320
    mul bx                      ; AX = y * 320
    add ax, [rect_x]
    mov bx, ax                  ; BX = start of the current row
    mov dx, [rect_h]            ; DX = rows left to draw
    test dx, dx
    jz rect_done                ; height 0 = draw nothing
    mov al, [rect_c]
rect_row:
    mov di, bx
    mov cx, [rect_w]
    rep stosb
    add bx, 320                 ; next row
    dec dx
    jnz rect_row
rect_done:

    pop di
    pop dx
    pop cx
    pop bx
    pop ax
    ret


; printString: SI = text ending in 0, uses text_row, text_col, text_colour
printString:
    push ax
    push bx
    push dx
    push si

    mov dh, [text_row]
    mov dl, [text_col]
    mov ah, 02h                 ; BIOS: put the cursor there
    mov bh, 0
    int 10h
print_loop:
    lodsb                       ; AL = next letter
    cmp al, 0
    je print_done
    mov ah, 0Eh                 ; BIOS: print the letter in AL
    mov bh, 0
    mov bl, [text_colour]
    int 10h
    jmp print_loop
print_done:
    pop si
    pop dx
    pop bx
    pop ax
    ret


; drawTrafficCar: box car from car_x, car_y, car_w, car_h, car_colour
drawTrafficCar:
    push ax
    push bx

    mov ax, [car_x]             ; body
    mov [rect_x], ax
    mov ax, [car_y]
    mov [rect_y], ax
    mov ax, [car_w]
    mov [rect_w], ax
    mov ax, [car_h]
    mov [rect_h], ax
    mov al, [car_colour]
    mov [rect_c], al
    call drawRect

    mov ax, [car_x]             ; rear window: x+2, y+2, w-4, h/3
    add ax, 2
    mov [rect_x], ax
    mov ax, [car_y]
    add ax, 2
    mov [rect_y], ax
    mov ax, [car_w]
    sub ax, 4
    mov [rect_w], ax
    mov ax, [car_h]
    mov bl, 3
    div bl                      ; AL = h / 3
    mov ah, 0
    mov [rect_h], ax
    mov al, [window_colour]
    mov [rect_c], al
    call drawRect

    mov word [rect_w], 3        ; tail lights, 3 x 3 pixels
    mov word [rect_h], 3
    mov ax, [car_y]
    add ax, [car_h]
    sub ax, 4
    mov [rect_y], ax
    mov al, [light_colour]
    mov [rect_c], al

    mov ax, [car_x]             ; left light
    inc ax
    mov [rect_x], ax
    call drawRect

    mov ax, [car_x]             ; right light
    add ax, [car_w]
    sub ax, 4
    mov [rect_x], ax
    call drawRect

    pop bx
    pop ax
    ret



drawBlueCar:
    push ax
    mov ax, [blue_car_x]
    mov [car_x], ax
    mov ax, [blue_car_y]
    mov [car_y], ax
    mov ax, [blue_car_w]
    mov [car_w], ax
    mov ax, [blue_car_h]
    mov [car_h], ax
    mov al, [blue_car_colour]
    mov [car_colour], al
    call drawTrafficCar
    pop ax
    ret


drawTealCar:
    push ax
    mov ax, [teal_car_x]
    mov [car_x], ax
    mov ax, [teal_car_y]
    mov [car_y], ax
    mov ax, [teal_car_w]
    mov [car_w], ax
    mov ax, [teal_car_h]
    mov [car_h], ax
    mov al, [teal_car_colour]
    mov [car_colour], al
    call drawTrafficCar
    pop ax
    ret


drawGoldCar:
    push ax
    mov ax, [gold_car_x]
    mov [car_x], ax
    mov ax, [gold_car_y]
    mov [car_y], ax
    mov ax, [gold_car_w]
    mov [car_w], ax
    mov ax, [gold_car_h]
    mov [car_h], ax
    mov al, [gold_car_colour]
    mov [car_colour], al
    call drawTrafficCar
    pop ax
    ret


drawTraffic:                    ; farthest car first
    call drawGoldCar
    call drawTealCar
    call drawBlueCar
    ret


drawTime:                       ; "Time" label and the time bar
    push ax
    push si

    mov al, [time_row]
    mov [text_row], al
    mov al, [time_col]
    mov [text_col], al
    mov al, [time_text_colour]
    mov [text_colour], al
    mov si, time_text
    call printStringT

    mov ax, [time_bar_x]        ; empty part of the bar
    mov [rect_x], ax
    mov ax, [time_bar_y]
    mov [rect_y], ax
    mov ax, [time_bar_w]
    mov [rect_w], ax
    mov ax, [time_bar_h]
    mov [rect_h], ax
    mov al, [time_bar_empty_colour]
    mov [rect_c], al
    call drawRect

    mov ax, [time_left_y]       ; red part = time left
    mov [rect_y], ax
    mov ax, [time_left_h]
    mov [rect_h], ax
    mov al, [time_left_colour]
    mov [rect_c], al
    call drawRect

    pop si
    pop ax
    ret


drawDistance:
    push ax
    push si
    mov al, [distance_row]
    mov [text_row], al
    mov al, [distance_col]
    mov [text_col], al
    mov al, [distance_colour]
    mov [text_colour], al
    mov si, distance_text
    call printStringT
    pop si
    pop ax
    ret


drawScore:
    push ax
    push si
    mov al, [score_row]
    mov [text_row], al
    mov al, [score_col]
    mov [text_col], al
    mov al, [score_colour]
    mov [text_colour], al
    mov si, score_text
    call printStringT
    pop si
    pop ax
    ret


drawFuel:
    push ax
    push si

    ; Print FUEL label
    mov byte [text_row], 22
    mov byte [text_col], 25
    mov byte [text_colour], 15
    mov si, fuel_text
    call printStringT

    ; Draw the outer white border
    mov word [rect_x], 204
    mov word [rect_y], 184
    mov word [rect_w], 42
    mov word [rect_h], 8
    mov byte [rect_c], 15
    call drawRect

    ; Thin white border: dark inner area
    mov word [rect_x], 205
    mov word [rect_y], 185
    mov word [rect_w], 40
    mov word [rect_h], 6
    mov byte [rect_c], 22
    call drawRect

    ; Fuel left: width = fuel_level, red when low
    mov word [rect_x], 205
    mov word [rect_y], 185
    mov al, [fuel_level]
    mov ah, 0
    mov [rect_w], ax
    mov word [rect_h], 6
    mov byte [rect_c], 23
    cmp al, FUEL_LOW
    ja fuel_colour_ok
    mov byte [rect_c], 21       ; low fuel = red
fuel_colour_ok:
    call drawRect

    ; Print E below the bar
    mov byte [text_row], 24
    mov byte [text_col], 25
    mov byte [text_colour], 15
    mov si, fuel_empty_text
    call printStringT

    ; Print F below the bar
    mov byte [text_row], 24
    mov byte [text_col], 30
    mov byte [text_colour], 15
    mov si, fuel_full_text
    call printStringT

    pop si
    pop ax
    ret


drawSpeed:
    push ax
    push si

    ; Draw the outer white border
    mov word [rect_x], 104
    mov word [rect_y], 176
    mov word [rect_w], 64
    mov word [rect_h], 22
    mov byte [rect_c], 15
    call drawRect

    ; Draw the dark inner box
    mov word [rect_x], 105
    mov word [rect_y], 177
    mov word [rect_w], 62
    mov word [rect_h], 20
    mov byte [rect_c], 22
    call drawRect

    ; Print the speed in gold
    mov byte [text_row], 22
    mov byte [text_col], 15
    mov byte [text_colour], 26
    mov si, speed_text
    call printStringT

    ; Print km/h below the speed
    mov byte [text_row], 23
    mov byte [text_col], 15
    mov byte [text_colour], 15
    mov si, speed_unit_text
    call printStringT

    pop si
    pop ax
    ret



drawSteeringWheel:
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    mov al, [steer_angle]       ; look up sin / cos of the current angle
    cbw
    mov bx, ax
    cmp bx, 0
    jge sw_abs
    neg bx
sw_abs:
    shl bx, 1
    mov dx, [cos_table+bx]
    mov [wheel_cos], dx
    mov dx, [sin_table+bx]
    cmp byte [steer_angle], 0
    jge sw_sin
    neg dx
sw_sin:
    mov [wheel_sin], dx

    mov si, 137                 ; y = top row of the wheel
w_row:
    mov ax, si
    sub ax, 180                 ; centre y = 180
    mov [wheel_dy], ax
    imul ax
    mov [wheel_dy2], ax

    mov cx, 257                 ; x = left side of the wheel
w_col:
    mov ax, cx
    sub ax, 300                 ; centre x = 300
    mov [wheel_dx], ax
    imul ax
    add ax, [wheel_dy2]         ; AX = distance squared from centre

    mov bl, 0                   ; default colour: black
    cmp ax, 1849                ; outside the wheel (43 squared)?
    ja w_next
    cmp ax, 144                 ; inside the hub (12 squared)?
    jbe w_hub
    mov [wheel_d2], ax

    mov ax, [wheel_dy]          ; v = (dy*cos - dx*sin) / 64
    imul word [wheel_cos]
    mov [wheel_t], ax
    mov ax, [wheel_dx]
    imul word [wheel_sin]
    sub [wheel_t], ax
    mov ax, [wheel_t]
    sar ax, 6
    mov [wheel_v], ax

    mov ax, [wheel_dx]          ; u = (dx*cos + dy*sin) / 64
    imul word [wheel_cos]
    mov [wheel_t], ax
    mov ax, [wheel_dy]
    imul word [wheel_sin]
    add ax, [wheel_t]
    sar ax, 6
    mov [wheel_u], ax

    mov ax, [wheel_v]           ; spoke: close to the wheel's own horizontal axis
    imul ax
    cmp ax, 9
    jbe w_draw
    cmp word [wheel_d2], 1225   ; inside the hole (35 squared)?
    jb w_next
    cmp word [wheel_v], 0       ; rim: gold marker at the top of the wheel
    jge w_draw
    mov ax, [wheel_u]
    imul ax
    cmp ax, 9
    ja w_draw
    mov bl, 26
    jmp w_draw
w_hub:
    mov bl, 7                   ; grey hub

w_draw:
    mov ax, si
    mov dx, 320
    mul dx
    add ax, cx
    mov di, ax
    mov [es:di], bl             ; put the pixel

w_next:
    inc cx
    cmp cx, 320
    jb w_col

    inc si
    cmp si, 200
    jb w_row

    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret


drawBuildings:
    push ax
    push bx
    push dx
    push si

    mov si, building_table
bld_next:
    cmp word [si], 0FFFFh
    jne bld_draw
    jmp bld_done
bld_draw:
    mov ax, [si]                ; building body
    mov [rect_x], ax
    mov ax, [si+2]
    mov [rect_y], ax
    mov ax, [si+4]
    mov [rect_w], ax
    mov ax, [si+6]
    mov [rect_h], ax
    mov ax, [si+8]
    mov [rect_c], al
    call drawRect

    mov word [rect_w], 4        ; windows: 4 x 6 pixels
    mov word [rect_h], 6
    mov byte [rect_c], 30
    mov dx, [si+2]
    add dx, 6                   ; DX = y of the first window row
bld_win_row:
    mov ax, [si+2]
    add ax, [si+6]
    sub ax, 12                  ; stop before the bottom of the building
    cmp dx, ax
    jae bld_win_done
    mov [rect_y], dx
    mov bx, [si]
    add bx, 5                   ; BX = x of the first window
bld_win_col:
    mov ax, [si]
    add ax, [si+4]
    sub ax, 9                   ; stop before the right side
    cmp bx, ax
    ja bld_next_row
    mov [rect_x], bx
    call drawRect
    add bx, 10                  ; next window to the right
    jmp bld_win_col
bld_next_row:
    add dx, 14                  ; next row of windows
    jmp bld_win_row
bld_win_done:
    add si, 10                  ; next building (5 words)
    jmp bld_next
bld_done:
    pop si
    pop dx
    pop bx
    pop ax
    ret

drawGear:
    push ax
    push si

    mov word [rect_x], 4        ; white border
    mov word [rect_y], 180
    mov word [rect_w], 16
    mov word [rect_h], 16
    mov byte [rect_c], 15
    call drawRect

    mov word [rect_x], 5        ; dark inside
    mov word [rect_y], 181
    mov word [rect_w], 14
    mov word [rect_h], 14
    mov byte [rect_c], 22
    call drawRect

    mov byte [text_row], 23     ; the letter D in green
    mov byte [text_col], 1
    mov byte [text_colour], 23
    mov si, gear_text
    call printStringT

    pop si
    pop ax
    ret

drawLaneArrows:
    push ax
    push bx
    push cx
    push dx

    mov word [rect_x], 210      ; orange border of the panel
    mov word [rect_y], 4
    mov word [rect_w], 30
    mov word [rect_h], 24
    mov byte [rect_c], 19
    call drawRect

    mov word [rect_x], 211      ; dark inside
    mov word [rect_y], 5
    mov word [rect_w], 28
    mov word [rect_h], 22
    mov byte [rect_c], 22
    call drawRect

    mov bx, 0                   ; lane number: 0, 1, 2
arrow_next:
    mov ax, bx
    mov dl, 9
    mul dl                      ; AX = lane * 9
    add ax, 215
    mov [arrow_x], ax           ; centre x of this arrow

    mov byte [rect_c], 7        ; grey arrow
    cmp bl, [current_lane]
    jne arrow_colour_ok
    mov byte [rect_c], 26       ; gold arrow = the lane the car is in
arrow_colour_ok:

    mov cx, 4                   ; the arrow head has 4 rows
    mov word [rect_y], 7
    mov word [rect_w], 1
    mov word [rect_h], 1
    mov dx, [arrow_x]
head_loop:
    mov [rect_x], dx
    call drawRect
    dec dx                      ; next row starts 1 pixel more left
    add word [rect_w], 2        ; and is 2 pixels wider
    inc word [rect_y]           ; and 1 row lower
    loop head_loop

    mov ax, [arrow_x]           ; the arrow stem
    dec ax
    mov [rect_x], ax
    mov word [rect_y], 11
    mov word [rect_w], 3
    mov word [rect_h], 10
    call drawRect

    inc bx                      ; next lane
    cmp bx, 3
    jb arrow_next

    pop dx
    pop cx
    pop bx
    pop ax
    ret

    ; drawRows: SI = table, rect_c = colour
drawRows:
    push ax
    push si
    mov word [rect_h], 1
rows_next:
    cmp word [si], 0FFFFh
    je rows_done
    mov ax, [si]
    mov [rect_x], ax
    mov ax, [si+2]
    mov [rect_y], ax
    mov ax, [si+4]
    mov [rect_w], ax
    call drawRect
    add si, 6                   ; next line of the table
    jmp rows_next
rows_done:
    pop si
    pop ax
    ret

drawIndicators:
    push ax
    push si

    mov byte [rect_c], 8        ; dark grey = off
    cmp byte [indicator_left], 0
    je left_is_off
    mov byte [rect_c], 23       ; green = on
left_is_off:
    mov si, left_arrow_rows
    call drawRows

    mov byte [rect_c], 8
    cmp byte [indicator_right], 0
    je right_is_off
    mov byte [rect_c], 23
right_is_off:
    mov si, right_arrow_rows
    call drawRows

    mov byte [rect_c], 4        ; red hazard triangle
    mov si, hazard_rows
    call drawRows

    pop si
    pop ax
    ret

font_off: dw 0
font_seg: dw 0

; printStringT: like printString, but only the letter pixels are drawn
; SI = text ending in 0, uses text_row, text_col, text_colour
printStringT:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push bp
    push es

    mov ax, 1130h
    mov bh, 3                   ; ask the BIOS where the 8x8 font is
    int 10h                     ; ES:BP = font
    mov [font_off], bp
    mov [font_seg], es
    pop es                      ; ES = video memory again
    push es

    mov cl, 3                   ; shift amount (x8)
    mov al, [text_row]
    mov ah, 0
    shl ax, cl                  ; y = row * 8
    mov bx, 320
    mul bx
    mov di, ax
    mov al, [text_col]
    mov ah, 0
    shl ax, cl                  ; x = col * 8
    add di, ax                  ; DI = top-left pixel of the first letter

tt_char:
    lodsb
    cmp al, 0
    je tt_done
    mov ah, 0
    shl ax, cl
    mov bx, ax
    add bx, [font_off]          ; BX = this letter's 8 font bytes
    push di                     ; remember the letter's start
    mov dx, 8                   ; 8 rows
tt_row:
    push es
    mov es, [font_seg]
    mov al, [es:bx]             ; one row of the letter
    pop es
    push di                     ; remember the row's start
    mov cx, 8
tt_bit:
    test al, 80h
    jz tt_skip
    mov ah, [text_colour]
    mov [es:di], ah             ; only set pixels are drawn
tt_skip:
    shl al, 1
    inc di
    loop tt_bit
    pop di
    add di, 320                 ; next row
    inc bx
    dec dx
    jnz tt_row
    pop di
    add di, 8                   ; next letter
    mov cl, 3                   ; LOOP used CX, so reset the shift amount
    jmp tt_char

tt_done:
    pop es
    pop bp
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; updateSteering: wheel turns towards the active indicator, back to centre when off
updateSteering:
    push ax
    mov al, 0                   ; target = straight
    cmp byte [indicator_right], 0
    je us2_left
    mov al, STEER_MAX
us2_left:
    cmp byte [indicator_left], 0
    je us2_go
    mov al, -STEER_MAX
us2_go:
    mov ah, [steer_angle]
    cmp ah, al
    je us2_done
    jl us2_up                   ; signed compare
    dec ah
    jmp us2_store
us2_up:
    inc ah
us2_store:
    mov [steer_angle], ah
us2_done:
    pop ax
    ret


; ======================================================================
;  PHASE 2 - PARTNER B
;  moving traffic, collisions, time / fuel, distance / score, end of level
; ======================================================================

; ---- state shared with Partner A ----
speed:          dw 0            ; km/h, 0..120. Partner A changes it, Partner B reads it
game_state:     db 0            ; 0 playing, 1 level complete, 2 time up, 3 out of fuel, 4 quit

; ---- Partner B state ----
distance_m:     dw 0            ; metres driven (0..1000)
dist_frac:      dw 0            ; leftover speed that has not made a whole metre yet
score_val:      dw 0
time_ticks:     dw TIME_TOTAL   ; game ticks left (18.2 per second)
fuel_level:     db FUEL_MAX     ; 0..40 = width of the green bar in pixels
fuel_acc:      dw 0
crash_timer:    db 0            ; ticks the CRASH message stays on screen
road_scroll:    db 0            ; moves the white road dashes
lane_idx:       db 0            ; next entry of lane_pattern
last_tick:      dw 0

; ---- traffic: three cars, same order as the structs (blue, teal, gold) ----
car_lane:       db 0, 2, 1                  ; lane of each car (0 left, 1 middle, 2 right)
car_posy:       dw 118, 104, 96             ; top row of each car
car_ptr:        dw blue_car_x, teal_car_x, gold_car_x   ; each struct = x, y, w, h
lane_pattern:   db 1,0,2,2,0,1,2,1,0,0,2,1  ; repeating pattern for new cars

SAFE_Y         equ 112          ; a car above this row is too close to the spawn point (row 90)
lane_bit:      db 1, 2, 4       ; bit for lane 0, 1, 2

crash_text:     db 'CRASH! -50', 0
msg_win:        db 'LEVEL COMPLETE!', 0
msg_time:       db '  TIME IS UP!  ', 0
msg_fuel:       db ' OUT OF FUEL!  ', 0
msg_key:        db 'PRESS ANY KEY', 0


; numToText: AX = number, DI = first digit in memory, CX = number of digits
; (leading zeros). Writes ASCII digits from the right.
numToText:
    push ax
    push bx
    push cx
    push dx
    push di
    add di, cx
    dec di                      ; DI = last digit
    mov bx, 10
ntt_loop:
    xor dx, dx
    div bx                      ; AX = AX / 10, DX = digit
    add dl, '0'
    mov [di], dl
    dec di
    loop ntt_loop
    pop di
    pop dx
    pop cx
    pop bx
    pop ax
    ret

respawnCar:
    push ax
    push cx
    push dx
    push si
    push di
    mov si, bx
    shl si, 1
    mov word [car_posy+si], CAR_START_Y

    mov al, [lane_idx]          ; take the next lane from the pattern
    mov ah, 0
    mov si, ax
    mov cl, [lane_pattern+si]   ; CL = proposed lane
    inc al
    cmp al, PATTERN_LEN
    jb rc_idx
    mov al, 0
rc_idx:
    mov [lane_idx], al

    xor dx, dx                  ; DL = lanes with a car too close to the spawn (overlap)
    xor di, di                  ; DH = lanes with any car that is still far away
rc_scan:
    cmp di, bx
    je rc_skip                  ; ignore the car being respawned
    mov si, di
    shl si, 1
    mov si, [car_posy+si]       ; SI = row of the other car
    cmp si, 125
    jae rc_skip                 ; already close to the player
    mov al, [car_lane+di]
    xor ah, ah
    xchg si, ax                 ; SI = its lane, AX = its row
    mov ch, [lane_bit+si]
    or dh, ch                   ; this lane has a far car
    cmp ax, SAFE_Y
    jae rc_skip
    or dl, ch                   ; and it is too close to spawn there
rc_skip:
    inc di
    cmp di, 3
    jb rc_scan

    xor di, di                  ; DI = 0: strict pass, 1: relaxed pass
rc_pass:
    mov ch, 3                   ; try at most 3 lanes
rc_try:
    mov al, cl
    xor ah, ah
    mov si, ax
    mov al, [lane_bit+si]       ; AL = bit of this lane
    test dl, al
    jnz rc_no                   ; a car is too close there: would overlap
    test di, di
    jnz rc_found                ; relaxed pass: no overlap is enough
    mov ah, dh
    or ah, al
    cmp ah, 7
    jne rc_found                ; strict pass: also keeps one lane free
rc_no:
    inc cl                      ; try the next lane
    cmp cl, 3
    jb rc_next
    xor cl, cl
rc_next:
    dec ch
    jnz rc_try
    inc di                      ; strict pass failed: relax the rule
    jmp rc_pass
rc_found:
    mov [car_lane+bx], cl

    pop di
    pop si
    pop dx
    pop cx
    pop ax
    ret

; moveTraffic: every car comes closer. Near cars move faster (perspective)
; and the player's speed makes them come faster still.
moveTraffic:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    mov bx, 0
mt_next:
    mov si, bx
    shl si, 1
    mov ax, [car_posy+si]
    mov dx, ax
    sub dx, 88                  ; rows below the horizon
    mov cl, 5
    shr dx, cl                  ; / 32
    inc dx                      ; DX = at least 1 row per tick
    mov di, [speed]
    mov cl, 6
    shr di, cl                  ; speed / 64
    add dx, di
    add ax, dx
    mov [car_posy+si], ax
    cmp ax, CAR_GONE_Y
    jb mt_ok
    call respawnCar             ; passed the player: start again far away
mt_ok:
    inc bx
    cmp bx, 3
    jb mt_next
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret


; placeCars: turns car_lane + car_posy into x, y, w, h for each car struct
; so that drawBlueCar / drawTealCar / drawGoldCar work unchanged.
placeCars:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    mov bx, 0
pc_next:
    mov si, bx
    shl si, 1
    mov di, [car_ptr+si]        ; DI -> x, y, w, h of this car
    mov ax, [car_posy+si]
    mov [di+2], ax              ; y
    mov dx, ax
    shl ax, 1
    add ax, dx
    shr ax, 1                   ; AX = 1.5 * y
    sub ax, 72                  ; AX = road width on this row (1.5y - 72)
    mov cx, ax                  ; CX = road width
    xor dx, dx
    mov si, 5
    div si                      ; AX = car width = road / 5
    mov [di+4], ax              ; w
    mov dx, ax
    shl ax, 1
    add ax, dx                  ; AX = 3w
    shr ax, 1
    shr ax, 1                   ; AX = 3w / 4
    mov [di+6], ax              ; h
    mov ax, cx
    xor dx, dx
    mov si, 3
    div si                      ; AX = distance from the road centre to a side lane
    mov dx, [di+4]
    shr dx, 1                   ; DX = half the car width
     mov cx, 160                 ; centre of the screen = the player's lane
    push ax
    mov al, [car_lane+bx]
    sub al, [current_lane]      ; -2..+2 lanes away from the player
    cbw
    mov si, ax
    pop ax                      ; AX = lane distance in pixels
    push dx
    imul si                     ; AX = distance * lanes away
    pop dx                      ; DX = half the car width again
    add cx, ax
pc_set:
    sub cx, dx
    mov [di], cx                ; x
    inc bx
    cmp bx, 3
    jae pc_done
    jmp pc_next
pc_done:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret


; crashHit: BX = car that was hit. Stops the car, takes points away.
crashHit:
    push ax
    mov word [speed], 0
    mov ax, [score_val]
    sub ax, CRASH_PENALTY
    jnc ch_store
    mov ax, 0                   ; score never goes below 0
ch_store:
    mov [score_val], ax
    mov byte [crash_timer], 12
    call respawnCar             ; the car we hit disappears
    pop ax
    ret


; checkCollision: a car in the player's lane that reaches the bonnet is a hit
checkCollision:
    push ax
    push bx
    push si
    push di
    mov bx, 0
cc_next:
    mov al, [car_lane+bx]
    cmp al, [current_lane]
    jne cc_skip
    mov si, bx
    shl si, 1
    mov di, [car_ptr+si]
    mov ax, [di+2]              ; y
    add ax, [di+6]              ; + height = bottom of the car
    cmp ax, HIT_Y
    jb cc_skip
    call crashHit
cc_skip:
    inc bx
    cmp bx, 3
    jb cc_next
    pop di
    pop si
    pop bx
    pop ax
    ret


; updateRoadScroll: white dashes move faster when the car is faster
updateRoadScroll:
    push ax
    push cx
    mov ax, [speed]
    add ax, 31
    mov cl, 5
    shr ax, cl                  ; 0 when stopped, 1..4 when moving
    add byte [road_scroll], al
    pop cx
    pop ax
    ret


; updateDistance: 64 speed units = 1 metre. Every metre gives 1 point.
updateDistance:
    push ax
    mov ax, [speed]
    add [dist_frac], ax
ud_loop:
    cmp word [dist_frac], 64
    jb ud_done
    sub word [dist_frac], 64
    inc word [distance_m]
    inc word [score_val]
    cmp word [score_val], 9999
    jbe ud_loop
    mov word [score_val], 9999
    jmp ud_loop
ud_done:
    pop ax
    ret


; updateFuel: fuel goes down with the speed (and a little when idling)
updateFuel:
    push ax
    mov ax, [speed]
    add ax, FUEL_IDLE
    add [fuel_acc], ax
    cmp word [fuel_acc], FUEL_DIV
    jb uf_done
    sub word [fuel_acc], FUEL_DIV
    cmp byte [fuel_level], 0
    je uf_done
    dec byte [fuel_level]
uf_done:
    pop ax
    ret


updateTime:
    cmp word [time_ticks], 0
    je ut_done
    dec word [time_ticks]
ut_done:
    ret


; updateHud: refreshes the texts and the time bar from the game values
updateHud:
    push ax
    push bx
    push cx
    push dx
    push di

    mov ax, [speed]             ; speed box: 3 digits
    mov di, speed_text
    mov cx, 3
    call numToText

    mov ax, [distance_m]        ; DIST 0420 / 1000 m
    mov di, distance_text+5
    mov cx, 4
    call numToText

    mov ax, [score_val]         ; SCORE  4793
    mov di, score_text+7
    mov cx, 4
    call numToText

    mov ax, [time_ticks]        ; time bar: red part shrinks from the top
    xor dx, dx
    mov bx, TIME_DIV
    div bx                      ; AX = pixels of time left
    cmp ax, [time_bar_h]
    jbe uh_time_ok
    mov ax, [time_bar_h]
uh_time_ok:
    mov [time_left_h], ax
    mov bx, [time_bar_y]
    add bx, [time_bar_h]        ; BX = bottom of the bar
    sub bx, ax
    mov [time_left_y], bx

    pop di
    pop dx
    pop cx
    pop bx
    pop ax
    ret


; checkEnd: level complete at 1000 m, over when time or fuel is 0
checkEnd:
    cmp word [distance_m], GOAL_M
    jb ce_time
    mov word [distance_m], GOAL_M
    mov byte [game_state], 1
    ret
ce_time:
    cmp word [time_ticks], 0
    jne ce_fuel
    mov byte [game_state], 2
    ret
ce_fuel:
    cmp byte [fuel_level], 0
    jne ce_done
    mov byte [game_state], 3
ce_done:
    ret


; updateGame: everything Partner B does once per tick
updateGame:
    call moveTraffic
    call placeCars
    call checkCollision
    call updateRoadScroll
    call updateDistance
    call updateFuel
    call updateTime
    call updateHud
    call checkEnd
    cmp byte [crash_timer], 0
    je ug_done
    dec byte [crash_timer]
ug_done:
    ret


; drawCrashText: small CRASH box while crash_timer is running
drawCrashText:
    push si
    cmp byte [crash_timer], 0
    je dct_done
    mov word [rect_x], 116
    mov word [rect_y], 44
    mov word [rect_w], 88
    mov word [rect_h], 16
    mov byte [rect_c], 22
    call drawRect
    mov byte [text_row], 6
    mov byte [text_col], 15
    mov byte [text_colour], 21
    mov si, crash_text
    call printStringT
dct_done:
    pop si
    ret


; showEndMessage: box in the middle of the screen, text depends on game_state
showEndMessage:
    push ax
    push si
    push es
    mov ax, BUF_SEG
    mov es, ax

    mov word [rect_x], 68
    mov word [rect_y], 64
    mov word [rect_w], 176
    mov word [rect_h], 48
    mov byte [rect_c], 15
    call drawRect
    mov word [rect_x], 69
    mov word [rect_y], 65
    mov word [rect_w], 174
    mov word [rect_h], 46
    mov byte [rect_c], 22
    call drawRect

    mov si, msg_win
    mov byte [text_colour], 26  ; gold for a win
    cmp byte [game_state], 1
    je em_print
    mov si, msg_park            ; Parking: car parked
    cmp byte [game_state], 5
    je em_print
    mov byte [text_colour], 21  ; red for a loss
    mov si, msg_time
    cmp byte [game_state], 2
    je em_print
    mov si, msg_fuel
em_print:
    mov byte [text_row], 9
    mov byte [text_col], 12
    call printStringT

    mov byte [text_row], 11
    mov byte [text_col], 13
    mov byte [text_colour], 15
    mov si, msg_key
    call printStringT

    call flipScreen
    pop es
    pop si
    pop ax
    ret


; ---- frame handling: everything is drawn in a hidden buffer, then copied ----
drawScene:
    call drawSky
    call drawGrass
    call drawBuildings
    call drawRoad
    call drawTraffic            ; cars go after the road, before the bonnet
    call drawCar                ; bonnet + dashboard
    call drawTime
    call drawDistance
    call drawScore
    call drawFuel
    call drawSpeed
    call drawSteeringWheel
    call drawGear
    call drawLaneArrows
    call drawIndicators
    call drawCrashText
    ret


flipScreen:
    push ax
    push cx
    push dx
    push si
    push di
    push ds
    push es
    mov dx, 3DAh                ; wait for the vertical retrace (less flicker)
fl_w1:
    in al, dx
    test al, 8
    jnz fl_w1
fl_w2:
    in al, dx
    test al, 8
    jz fl_w2
    mov ax, BUF_SEG
    mov ds, ax
    mov ax, 0A000h
    mov es, ax
    xor si, si
    xor di, di
    mov cx, 32000
    cld
    rep movsw                   ; copy the whole 320 x 200 screen
    pop es
    pop ds
    pop di
    pop si
    pop dx
    pop cx
    pop ax
    ret


drawFrame:
    push ax
    push es
    mov ax, BUF_SEG
    mov es, ax
    call drawScene
    call flipScreen
    pop es
    pop ax
    ret


; waitTick: one game step per BIOS timer tick (18.2 per second)
waitTick:
    push ax
    push cx
    push dx
wt_again:
    mov ah, 0
    int 1Ah                     ; CX:DX = tick counter
    cmp dx, [last_tick]
    je wt_again
    mov [last_tick], dx
    pop dx
    pop cx
    pop ax
    ret


flushKeys:
    push ax
fk_loop:
    mov ah, 1
    int 16h
    jz fk_done
    mov ah, 0
    int 16h
    jmp fk_loop
fk_done:
    pop ax
    ret


; ----------------------------------------------------------------------
; handleInput - Partner A: keyboard, acceleration, braking, lane switching
; Changes [speed], [current_lane] and the indicator flags.
; ----------------------------------------------------------------------
indicator_timer: db 0           ; ticks left before the indicator turns off

handleInput:
    push ax
    mov byte [reversing], 0     ; Phase 3: 1 only on ticks where Down is pressed at speed 0

    cmp byte [indicator_timer], 0   ; count the indicator down once per tick
    je hi_next
    dec byte [indicator_timer]
    jnz hi_next
    mov byte [indicator_left], 0
    mov byte [indicator_right], 0

hi_next:
    mov ah, 1
    int 16h
    jnz hi_key
    jmp hi_done
hi_key:
    mov ah, 0
    int 16h                     ; AH = scan code
    cmp ah, 01h                 ; Esc = quit
    jne hi_up
    mov byte [game_state], 4
    jmp hi_done

hi_up:
    cmp ah, 48h                 ; Up Arrow
    jne hi_space
    mov byte [gear_text], 'D'   ; driving forward again
    add word [speed], 4
    cmp word [speed], 120
    jbe hi_next
    mov word [speed], 120
    jmp hi_next

hi_space:
    cmp ah, 39h                 ; Space
    jne hi_left
    cmp word [speed], 8
    jae hi_brake
    mov word [speed], 8         ; so it never goes below 0
hi_brake:
    sub word [speed], 8
    jmp hi_next

hi_left:
    cmp ah, 4Bh                 ; Left Arrow
    jne hi_right
    cmp byte [current_lane], 0  ; edge lane: do nothing
    je hi_next
    dec byte [current_lane]
    mov byte [indicator_left], 1
    mov byte [indicator_right], 0
    mov byte [indicator_timer], 15
    jmp hi_next

hi_right:
    cmp ah, 4Dh                 ; Right Arrow
    jne hi_down
    cmp byte [current_lane], 2
    jae hi_next
    inc byte [current_lane]
    mov byte [indicator_right], 1
    mov byte [indicator_left], 0
    mov byte [indicator_timer], 15
    jmp hi_next

hi_down:
    cmp ah, 50h                 ; Down Arrow
    jne hi_next
    cmp word [speed], 0         ; reverse only when stopped
    jne hi_next                 ; moving: ignore it, Down never brakes
    mov byte [gear_text], 'R'
    mov byte [reversing], 1     ; Phase 3: tells updateParkMove to back up
    jmp hi_next

hi_done:
    pop ax
    ret


; ======================================================================
;  PHASE 3 - PARTNER A  (reverse, parking sensor, input reset)
;  If your teammate's real code is already in the file after git pull,
;  keep THEIR version and delete this whole block (up to the END marker).
; ======================================================================
CAR_FRONT      equ 150          ; row of the front of the player's car
SENSOR_Y       equ 22           ; top row of the sensor bar (under the banner)
SENSOR_FAR     equ 150          ; sensor_dist when nothing is near

reversing:     db 0             ; 1 on ticks where Down is pressed at speed 0
move_dy:       dw 0             ; + driving forward, - reversing
sensor_dist:   dw SENSOR_FAR    ; distance to the nearest object, 0 = touching
; sensor_objs is defined with the Parking data below

updateParkMove:
    mov word [move_dy], 0
    cmp byte [reversing], 0
    je upm_forward
    mov word [move_dy], -2      ; reversing: objects move away
    ret
upm_forward:
    push ax
    mov ax, [speed]
    add ax, 31
    shr ax, 5                   ; 0 when stopped, 1..4 when moving
    mov [move_dy], ax
    pop ax
    ret

updateSensor:                   ; sensor_dist = nearest (CAR_FRONT - row)
    push ax
    push dx
    push si
    mov ax, SENSOR_FAR
    mov si, sensor_objs
us_next:
    mov dx, [si]
    cmp dx, 0FFFFh
    je us_done
    cmp dx, CAR_FRONT
    jae us_touch
    neg dx
    add dx, CAR_FRONT           ; DX = CAR_FRONT - row
    jmp us_cmp
us_touch:
    xor dx, dx                  ; at or past the front = touching
us_cmp:
    cmp dx, ax
    jae us_skip
    mov ax, dx
us_skip:
    add si, 2
    jmp us_next
us_done:
    mov [sensor_dist], ax
    pop si
    pop dx
    pop ax
    ret

drawSensor:                     ; 3 blocks: green / yellow / red
    push ax
    push bx
    mov word [rect_y], SENSOR_Y
    mov word [rect_w], 16
    mov word [rect_h], 8
    mov bl, 1                   ; step 1 = green
    mov bh, 23
    mov ax, [sensor_dist]
    cmp ax, 24
    jae dsn_draw
    mov bl, 2                   ; step 2 = yellow
    mov bh, 26
    cmp ax, 10
    jae dsn_draw
    mov bl, 3                   ; step 3 = red
    mov bh, 21
dsn_draw:
    mov word [rect_x], 130      ; block 1 is always lit
    mov [rect_c], bh
    call drawRect
    mov word [rect_x], 150      ; block 2 from step 2
    mov [rect_c], bh
    cmp bl, 2
    jae dsn_b2
    mov byte [rect_c], 8
dsn_b2:
    call drawRect
    mov word [rect_x], 170      ; block 3 at step 3
    mov [rect_c], bh
    cmp bl, 3
    jae dsn_b3
    mov byte [rect_c], 8
dsn_b3:
    call drawRect
    pop bx
    pop ax
    ret

resetInput:
    mov word [speed], 0
    mov byte [current_lane], 1
    mov byte [steer_angle], 0
    mov byte [gear_text], 'D'
    mov byte [reversing], 0
    mov word [move_dy], 0
    mov word [sensor_dist], SENSOR_FAR
    mov byte [indicator_left], 0
    mov byte [indicator_right], 0
    mov byte [indicator_timer], 0
    ret
; ===== END OF PARTNER A BLOCK =====

; ======================================================================
;  PHASE 3 - PARTNER B
; ======================================================================

; resetHighway: every value of a Highway run goes back to its start
resetHighway:
    mov word [distance_m], 0
    mov word [dist_frac], 0
    mov word [score_val], 0
    mov word [time_ticks], TIME_TOTAL
    mov byte [fuel_level], FUEL_MAX
    mov word [fuel_acc], 0
    mov byte [crash_timer], 0
    mov byte [road_scroll], 0
    mov byte [lane_idx], 0
    mov byte [game_state], 0
    mov byte [car_lane], 0      ; same start as Phase 2: blue, teal, gold car
    mov byte [car_lane+1], 2
    mov byte [car_lane+2], 1
    mov word [car_posy], 118
    mov word [car_posy+2], 104
    mov word [car_posy+4], 96
    call resetInput             ; speed, lane, gear, reversing, sensor, indicators
    ret


; runHighway: one Highway level (exactly the Phase 2 loop)
runHighway:
    call resetHighway
    call flushKeys
rh_loop:
    call waitTick
    call handleInput            ; Partner A
    call updateSteering
    call updateGame             ; Partner B
    call drawFrame
    cmp byte [game_state], 0
    je rh_loop

    cmp byte [game_state], 4    ; Esc: leave without a message
    je rh_leave
    call showEndMessage
    call flushKeys
    mov ah, 0                   ; wait for a key
    int 16h
rh_leave:
    call flushKeys              ; nothing left over for the menu
    ret


; ---- menu ----
menu_title:  db 'DR. DRIVING', 0
menu_sub:    db 'CHOOSE A LEVEL', 0
menu_opt1:   db '1  HIGHWAY', 0
menu_opt2:   db '2  PARKING', 0
menu_esc:    db 'ESC  QUIT', 0

; drawMenu: start screen, drawn in the hidden buffer and then shown
drawMenu:
    push ax
    push si
    push es
    mov ax, BUF_SEG
    mov es, ax
    call drawSky
    call drawGrass

    mov word [rect_x], 70       ; orange border of the panel
    mov word [rect_y], 24
    mov word [rect_w], 180
    mov word [rect_h], 150
    mov byte [rect_c], 19
    call drawRect
    mov word [rect_x], 72       ; dark inside
    mov word [rect_y], 26
    mov word [rect_w], 176
    mov word [rect_h], 146
    mov byte [rect_c], 22
    call drawRect
    mov word [rect_x], 90       ; orange line under the title
    mov word [rect_y], 56
    mov word [rect_w], 140
    mov word [rect_h], 2
    mov byte [rect_c], 19
    call drawRect

    mov byte [text_row], 5
    mov byte [text_col], 14
    mov byte [text_colour], 26  ; gold title
    mov si, menu_title
    call printStringT

    mov byte [text_row], 8
    mov byte [text_col], 13
    mov byte [text_colour], 15
    mov si, menu_sub
    call printStringT

    mov byte [text_row], 11
    mov byte [text_col], 14
    mov byte [text_colour], 23  ; green options
    mov si, menu_opt1
    call printStringT

    mov byte [text_row], 13
    mov byte [text_col], 14
    mov si, menu_opt2
    call printStringT

    mov byte [text_row], 17
    mov byte [text_col], 15
    mov byte [text_colour], 21  ; red quit line
    mov si, menu_esc
    call printStringT

    call flipScreen
    pop es
    pop si
    pop ax
    ret

; ---- Parking level data (Partner B) ----
park_off:      dw 0             ; how far the whole lot has slid towards the player (signed)
prev_lane:     db 1             ; lane at the start of the tick (to undo a lane change into an object)
park_banner:   db 'PARKING - LEVEL 2', 0

; shared by the projection routines
p_f:           dw 0             ; rows below the horizon of the object's bottom
p_bot:         dw 0             ; bottom row of the object
p_top:         dw 0             ; top row of the object
p_x:           dw 0             ; left x on screen (can be negative)
p_w:           dw 0             ; width on screen
p_h:           dw 0             ; height on screen
p_L:           dw 0             ; left edge in world units, already shifted by the lane

; one record per object (6 words):
;   type (0 car, 1 cone), world x of the centre, width, height, bottom row at the start, colour
park_objs:
    dw 0, -110, 36, 27, 106, 25     ; teal car, far left
    dw 0, -12, 40, 30, 118, 15      ; white car, left of the bay
    dw 0, 112, 40, 30, 118, 21      ; red car, right of the bay
    dw 1, 6, 12, 16, 124, 19        ; cone at the left corner of the bay
    dw 1, 94, 12, 16, 124, 19       ; cone at the right corner of the bay
    dw 0FFFFh

; sensor_objs: one word per object = its bottom row if it is in the way, else 0
sensor_objs:   times 8 dw 0
               dw 0FFFFh

; extra variables for the bay
b_top:         dw 0
b_bot:         dw 0
b_x:           dw 0
b_w:           dw 0
b_c:           dw 0
b_px:          dw 0
b_py:          dw 0
msg_park:      db '  CAR PARKED!  ', 0

; getLateral: AX = how far the lot is shifted sideways by the player's lane
; (lane 0 = +LANE_W, lane 1 = 0, lane 2 = -LANE_W), signed
getLateral:
    push cx
    push dx
    mov al, [current_lane]
    xor ah, ah
    neg ax
    inc ax                      ; 1 - lane
    mov cx, LANE_W
    imul cx
    pop dx
    pop cx
    ret


; clipRectAt: AX = x (signed), BX = y (signed), CX = width, DX = height, rect_c = colour
clipRectAt:
    mov [rect_x], ax
    mov [rect_y], bx
    mov [rect_w], cx
    mov [rect_h], dx
    call drawRectClip
    ret


; drawRectClip: like drawRect, but x and y may be negative and anything
; outside the screen / below CLIP_BOTTOM is cut off. rect_x..rect_h are kept.
drawRectClip:
    push ax
    push bx
    push cx
    push dx
    push word [rect_x]
    push word [rect_y]
    push word [rect_w]
    push word [rect_h]
    mov ax, [rect_x]
    mov bx, [rect_w]
    cmp ax, 0
    jge rcl_x1
    add bx, ax                  ; part of the left side is off screen
    xor ax, ax
rcl_x1:
    mov cx, 320
    sub cx, ax
    cmp bx, cx
    jle rcl_x2
    mov bx, cx                  ; cut off at the right edge
rcl_x2:
    cmp bx, 1
    jl rcl_skip
    mov [rect_x], ax
    mov [rect_w], bx
    mov ax, [rect_y]
    mov bx, [rect_h]
    cmp ax, 0
    jge rcl_y1
    add bx, ax
    xor ax, ax
rcl_y1:
    mov cx, CLIP_BOTTOM
    sub cx, ax
    cmp bx, cx
    jle rcl_y2
    mov bx, cx                  ; cut off above the dashboard
rcl_y2:
    cmp bx, 1
    jl rcl_skip
    mov [rect_y], ax
    mov [rect_h], bx
    call drawRect
rcl_skip:
    pop word [rect_h]
    pop word [rect_w]
    pop word [rect_y]
    pop word [rect_x]
    pop dx
    pop cx
    pop bx
    pop ax
    ret


; projectObj: SI = object record. Fills p_f, p_bot, p_x, p_w, p_h, p_L
; (perspective: everything scales with the rows below the horizon)
projectObj:
    push ax
    push bx
    push dx
    mov ax, [si+8]              ; bottom row at the start
    add ax, [park_off]          ; + how far the lot has slid
    mov [p_bot], ax
    sub ax, HORIZON
    mov [p_f], ax
    mov bx, REF_F
    mov ax, [si+4]              ; width on screen = width * f / REF_F
    mul word [p_f]
    div bx
    mov [p_w], ax
    mov ax, [si+6]              ; height on screen
    mul word [p_f]
    div bx
    mov [p_h], ax
    call getLateral             ; left edge in world units
    add ax, [si+2]
    mov bx, [si+4]
    shr bx, 1
    sub ax, bx
    mov [p_L], ax
    imul word [p_f]             ; screen x = 160 + L * f / REF_F
    mov bx, REF_F
    idiv bx
    add ax, 160
    mov [p_x], ax
    pop dx
    pop bx
    pop ax
    ret


; drawParkedCar: SI = object record
drawParkedCar:
    push ax
    push bx
    push cx
    push dx
    call projectObj
    mov ax, [p_bot]
    sub ax, [p_h]
    mov [p_top], ax

    mov al, [si+10]             ; body
    mov [rect_c], al
    mov ax, [p_x]
    mov bx, [p_top]
    mov cx, [p_w]
    mov dx, [p_h]
    call clipRectAt

    mov cx, [p_w]               ; rear window: x + w/8, y + h/8 + 1, w - w/4, h/3
    shr cx, 3
    mov ax, [p_x]
    add ax, cx
    mov bx, [p_h]
    shr bx, 3
    inc bx
    add bx, [p_top]
    shl cx, 1
    mov dx, [p_w]
    sub dx, cx
    mov cx, dx                  ; CX = window width
    push ax
    push bx
    mov ax, [p_h]
    xor dx, dx
    mov bx, 3
    div bx
    mov dx, ax                  ; DX = window height
    pop bx
    pop ax
    cmp dx, 1
    jae dpc_win
    mov dx, 1
dpc_win:
    mov byte [rect_c], 22
    call clipRectAt

    mov ax, [p_w]               ; tail lights: w/6 wide, h/5 high
    xor dx, dx
    mov bx, 6
    div bx
    cmp ax, 2
    jae dpc_lw
    mov ax, 2
dpc_lw:
    mov cx, ax                  ; CX = light width
    mov ax, [p_h]
    xor dx, dx
    mov bx, 5
    div bx
    cmp ax, 1
    jae dpc_lh
    mov ax, 1
dpc_lh:
    mov dx, ax                  ; DX = light height
    mov bx, [p_bot]
    sub bx, dx
    dec bx                      ; BX = y of the lights
    mov byte [rect_c], 21
    mov ax, [p_x]
    inc ax
    call clipRectAt             ; left light
    mov ax, [p_x]
    add ax, [p_w]
    sub ax, cx
    dec ax
    call clipRectAt             ; right light
    pop dx
    pop cx
    pop bx
    pop ax
    ret


; moveParkWorld: slide the whole lot by move_dy (every car and cone moves with it)
moveParkWorld:
    push ax
    mov ax, [park_off]
    add ax, [move_dy]
    cmp ax, PARK_MIN
    jge mpw_1
    mov ax, PARK_MIN
mpw_1:
    cmp ax, PARK_MAX
    jle mpw_2
    mov ax, PARK_MAX
mpw_2:
    mov [park_off], ax
    call feedSensor
    pop ax
    ret


drawBanner:                     ; "PARKING - LEVEL 2" at the top
    push si
    mov word [rect_x], 59
    mov word [rect_y], 3
    mov word [rect_w], 146
    mov word [rect_h], 13
    mov byte [rect_c], 19
    call drawRect
    mov word [rect_x], 60
    mov word [rect_y], 4
    mov word [rect_w], 144
    mov word [rect_h], 11
    mov byte [rect_c], 22
    call drawRect
    mov byte [text_row], 1
    mov byte [text_col], 8
    mov byte [text_colour], 15
    mov si, park_banner
    call printStringT
    pop si
    ret


drawParkObjects:                ; far objects first
    push si
    mov si, park_objs
dpo_next:
    cmp word [si], 0FFFFh
    je dpo_done
    cmp word [si], 0
    jne dpo_cone
    call drawParkedCar
    jmp dpo_step
dpo_cone:
    call drawCone
dpo_step:
    add si, 12
    jmp dpo_next
dpo_done:
    pop si
    ret


drawParkScene:
    call drawSky
    mov word [rect_x], 0        ; grass strip behind the lot
    mov word [rect_y], 66
    mov word [rect_w], 320
    mov word [rect_h], 22
    mov byte [rect_c], 17
    call drawRect
    mov word [rect_y], 88       ; the lot
    mov word [rect_h], 80
    mov byte [rect_c], 18
    call drawRect
    call drawBay
    call drawParkObjects
    call drawCar                ; bonnet + dashboard
    call drawTime
    call drawScore
    call drawFuel
    call drawSpeed
    call drawSteeringWheel
    call drawGear
    call drawLaneArrows
    call drawIndicators
    call drawBanner
    call drawSensor
    call drawCrashText
    ret


drawParkingFrame:
    push ax
    push es
    mov ax, BUF_SEG
    mov es, ax
    call drawParkScene
    call flipScreen
    pop es
    pop ax
    ret


; feedSensor: fills sensor_objs from park_objs for the current lane and slide.
; An object straight ahead gives its bottom row (at most CAR_FRONT = touching).
; An object just beside the car gives at most CAR_FRONT - 1 (close, not touching).
; Anything else, or an object completely behind the car, gives 0 (ignored).
feedSensor:
    push ax
    push bx
    push dx
    push si
    push di
    mov si, park_objs
    mov di, sensor_objs
fs_next:
    cmp word [si], 0FFFFh
    je fs_done
    call projectObj
    xor dx, dx                  ; DX = entry, 0 = ignore
    mov ax, [p_bot]
    sub ax, [p_h]               ; top row of the object
    cmp ax, CAR_BACK
    jg fs_store                 ; completely behind the car
    mov ax, [p_L]               ; AX = left edge, BX = right edge
    mov bx, ax
    add bx, [si+4]
    cmp bx, -CAR_HW
    jle fs_near
    cmp ax, CAR_HW
    jge fs_near
    mov dx, [p_bot]             ; straight ahead: can touch
    cmp dx, CAR_FRONT
    jbe fs_store
    mov dx, CAR_FRONT
    jmp fs_store
fs_near:
    cmp bx, -(CAR_HW+SIDE_NEAR)
    jle fs_store
    cmp ax, CAR_HW+SIDE_NEAR
    jge fs_store
    mov dx, [p_bot]             ; beside the car: close but not touching
    cmp dx, CAR_FRONT-1
    jbe fs_store
    mov dx, CAR_FRONT-1
fs_store:
    mov [di], dx
    add di, 2
    add si, 12
    jmp fs_next
fs_done:
    pop di
    pop si
    pop dx
    pop bx
    pop ax
    ret


refreshSensor:                  ; rebuild the table and the sensor reading
    call feedSensor
    call updateSensor
    ret



; drawCone: SI = object record. Orange triangle with a white stripe.
drawCone:
    push ax
    push bx
    push cx
    push dx
    push di
    call projectObj
    cmp word [p_h], 0
    je dc_done
    xor di, di                  ; DI = row of the cone, 0 = top
dc_row:
    cmp di, [p_h]
    jae dc_done
    mov byte [rect_c], 19
    mov ax, di
    mov bx, 5
    mul bx                      ; 5 * row
    mov bx, [p_h]
    shl bx, 1                   ; 2 * height
    cmp ax, bx
    jb dc_col
    add bx, [p_h]               ; 3 * height
    cmp ax, bx
    jae dc_col
    mov byte [rect_c], 15       ; white stripe in the middle
dc_col:
    mov ax, [p_w]               ; width of this row = w * (row + 1) / h
    mov bx, di
    inc bx
    mul bx
    div word [p_h]
    cmp ax, 1
    jae dc_w
    mov ax, 1
dc_w:
    mov cx, ax                  ; CX = width of this row
    mov bx, [p_w]
    sub bx, cx
    shr bx, 1
    add bx, [p_x]
    mov ax, bx                  ; AX = x
    mov bx, [p_bot]
    sub bx, [p_h]
    add bx, di                  ; BX = y
    mov dx, 1
    call clipRectAt
    inc di
    jmp dc_row
dc_done:
    pop di
    pop dx
    pop cx
    pop bx
    pop ax
    ret


; bayRows: AX = top row, DX = bottom row of the bay (it slides with the lot)
bayRows:
    push bx
    push cx
    mov cx, BAY_BASE
    add cx, [park_off]          ; CX = bottom row
    mov ax, cx
    sub ax, HORIZON             ; rows below the horizon
    mov bx, BAY_DEPTH
    mul bx
    mov bx, REF_F
    div bx                      ; AX = height on screen
    mov bx, cx
    sub bx, ax
    mov ax, bx                  ; AX = top row
    mov dx, cx                  ; DX = bottom row
    pop cx
    pop bx
    ret


; drawBay: green bay with a white outline (open at the near side) and a P
drawBay:
    push ax
    push bx
    push cx
    push dx
    call bayRows
    mov [b_top], ax
    mov [b_bot], dx
    mov ax, dx
    sub ax, HORIZON
    mov [p_f], ax
    call getLateral
    mov cx, ax                  ; CX = lane shift
    mov ax, cx
    add ax, BAY_L
    imul word [p_f]
    mov bx, REF_F
    idiv bx
    add ax, 160
    mov [b_x], ax               ; left edge on screen
    mov ax, cx
    add ax, BAY_R
    imul word [p_f]
    idiv bx
    add ax, 160
    sub ax, [b_x]
    mov [b_w], ax               ; width on screen

    mov byte [rect_c], 15       ; white outline
    mov ax, [b_x]
    mov bx, [b_top]
    mov cx, [b_w]
    mov dx, [b_bot]
    sub dx, bx
    call clipRectAt
    mov byte [rect_c], 17       ; green inside, near side open
    mov ax, [b_x]
    add ax, 2
    mov bx, [b_top]
    add bx, 2
    mov cx, [b_w]
    sub cx, 4
    mov dx, [b_bot]
    sub dx, [b_top]
    sub dx, 2
    call clipRectAt

    mov ax, [b_bot]             ; letter P: cell size c = height / 12, between 1 and 2
    sub ax, [b_top]
    xor dx, dx
    mov bx, 12
    div bx
    cmp ax, 1
    jae db_c1
    mov ax, 1
db_c1:
    cmp ax, 2
    jbe db_c2
    mov ax, 2
db_c2:
    mov [b_c], ax
    mov bx, ax
    add ax, ax
    add ax, bx                  ; AX = 3c = width of the P
    mov cx, [b_w]
    sub cx, ax
    sar cx, 1
    add cx, [b_x]
    mov [b_px], cx
    mov ax, [b_top]
    add ax, 4
    mov [b_py], ax

    mov byte [rect_c], 15
    mov ax, [b_px]              ; stem
    mov bx, [b_py]
    mov cx, [b_c]
    mov dx, cx
    shl dx, 3
    sub dx, cx                  ; 7c
    call clipRectAt
    mov ax, [b_px]              ; top bar
    add ax, [b_c]
    mov bx, [b_py]
    mov cx, [b_c]
    shl cx, 1
    mov dx, [b_c]
    call clipRectAt
    mov ax, [b_px]              ; middle bar
    add ax, [b_c]
    mov bx, [b_c]
    shl bx, 1
    add bx, [b_c]
    add bx, [b_py]              ; y + 3c
    mov cx, [b_c]
    shl cx, 1
    mov dx, [b_c]
    call clipRectAt
    mov ax, [b_px]              ; right side of the bowl
    mov cx, [b_c]
    shl cx, 1
    add ax, cx
    mov bx, [b_py]
    mov cx, [b_c]
    mov dx, cx
    shl dx, 2                   ; 4c
    call clipRectAt
    pop dx
    pop cx
    pop bx
    pop ax
    ret


; checkParkHit: sensor_dist = 0 means we touch a car or cone
checkParkHit:
    push ax
    cmp word [sensor_dist], 0
    jne cph_done
    cmp byte [crash_timer], 0
    jne cph_stop
    mov ax, [score_val]         ; -50 points, once per hit
    sub ax, CRASH_PENALTY
    jnc cph_score
    xor ax, ax
cph_score:
    mov [score_val], ax
    mov byte [crash_timer], 12
cph_stop:
    mov word [speed], 0
    mov al, [current_lane]
    cmp al, [prev_lane]
    je cph_bounce
    mov al, [prev_lane]         ; we steered into it: undo the lane change
    mov [current_lane], al
    mov byte [indicator_left], 0
    mov byte [indicator_right], 0
    call refreshSensor
    cmp word [sensor_dist], 0
    jne cph_done
cph_bounce:
    sub word [park_off], HIT_BACK   ; we drove into it: the lot slides back a little
    cmp word [park_off], PARK_MIN
    jge cph_ref
    mov word [park_off], PARK_MIN
cph_ref:
    call refreshSensor
cph_done:
    pop ax
    ret


; checkParkDone: stopped, fully inside the bay and touching nothing = success
checkParkDone:
    push ax
    push bx
    push cx
    push dx
    cmp word [speed], 0
    jne cpd_no
    cmp byte [reversing], 0
    jne cpd_no
    cmp word [sensor_dist], 0
    je cpd_no
    call bayRows                ; AX = top, DX = bottom
    cmp dx, CAR_BACK
    jl cpd_no                   ; the back of the car is still outside
    cmp ax, CAR_FRONT
    jg cpd_no                   ; the front of the car is past the end of the bay
    call getLateral
    mov cx, ax
    add ax, BAY_L
    cmp ax, -CAR_HW
    jg cpd_no                   ; sticks out on the left
    mov ax, cx
    add ax, BAY_R
    cmp ax, CAR_HW
    jl cpd_no                   ; sticks out on the right
    mov byte [game_state], 5    ; parked!
cpd_no:
    pop dx
    pop cx
    pop bx
    pop ax
    ret


; checkParkTime: the time bar runs out in Parking too
checkParkTime:
    cmp byte [game_state], 0
    jne cpt_done
    cmp word [time_ticks], 0
    jne cpt_done
    mov byte [game_state], 2
cpt_done:
    ret


; resetParking: start values of a Parking run
resetParking:
    mov word [park_off], 0
    mov word [score_val], PARK_SCORE
    mov word [time_ticks], TIME_TOTAL
    mov byte [fuel_level], FUEL_MAX
    mov byte [crash_timer], 0
    mov byte [game_state], 0
    call resetInput
    mov al, [current_lane]
    mov [prev_lane], al
    call refreshSensor
    ret


; runParking: one Parking level
runParking:
    call resetParking
    call flushKeys
rp_loop:
    call waitTick
    mov al, [current_lane]
    mov [prev_lane], al
    call handleInput            ; Partner A
    call updateSteering
    call updateParkMove         ; Partner A: move_dy
    call moveParkWorld          ; every car and cone moves by move_dy
    call updateSensor           ; Partner A
    call checkParkHit           ; touching a car or cone: -50, stop
    cmp byte [crash_timer], 0
    je rp_time
    dec byte [crash_timer]
rp_time:
    call updateTime
    call updateHud
    call checkParkDone          ; stopped inside the bay: success
    call checkParkTime
    call drawParkingFrame
    cmp byte [game_state], 0
    je rp_loop

    cmp byte [game_state], 4    ; Esc: back to the menu without a message
    je rp_leave
    call showEndMessage         ; PARKED or TIME IS UP
    call flushKeys
    mov ah, 0                   ; wait for a key
    int 16h
rp_leave:
    call flushKeys              ; nothing left over for the menu
    ret


start:
    mov ax, 0013h
    int 10h
    cld
    call set_palette

main_menu:
    call drawMenu
    call flushKeys
menu_key:
    mov ah, 0                   ; wait for a key
    int 16h
    cmp al, '1'
    je menu_highway
    cmp al, '2'
    je menu_parking
    cmp ah, 01h                 ; Esc leaves the game
    je terminate
    jmp menu_key
menu_highway:
    call runHighway
    jmp main_menu
menu_parking:
    call runParking
    jmp main_menu

terminate:
    mov ax, 0003h               ; back to text mode
    int 10h
    mov ax, 4C00h
    int 21h
pc_next:
    mov si, bx
    shl si, 1
    mov di, [car_ptr+si]        ; DI -> x, y, w, h of this car
    mov ax, [car_posy+si]
    mov [di+2], ax              ; y
    mov dx, ax
    shl ax, 1
    add ax, dx
    shr ax, 1                   ; AX = 1.5 * y
    sub ax, 72                  ; AX = road width on this row (1.5y - 72)
    mov cx, ax                  ; CX = road width
    xor dx, dx
    mov si, 5
    div si                      ; AX = car width = road / 5
    mov [di+4], ax              ; w
    mov dx, ax
    shl ax, 1
    add ax, dx                  ; AX = 3w
    shr ax, 1
    shr ax, 1                   ; AX = 3w / 4
    mov [di+6], ax              ; h
    mov ax, cx
    xor dx, dx
    mov si, 3
    div si                      ; AX = distance from the road centre to a side lane
    mov dx, [di+4]
    shr dx, 1                   ; DX = half the car width
     mov cx, 160                 ; centre of the screen = the player's lane
    push ax
    mov al, [car_lane+bx]
    sub al, [current_lane]      ; -2..+2 lanes away from the player
    cbw
    mov si, ax
    pop ax                      ; AX = lane distance in pixels
    push dx
    imul si                     ; AX = distance * lanes away
    pop dx                      ; DX = half the car width again
    add cx, ax
pc_set:
    sub cx, dx
    mov [di], cx                ; x
    inc bx
    cmp bx, 3
    jae pc_done
    jmp pc_next
pc_done:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret


; crashHit: BX = car that was hit. Stops the car, takes points away.
crashHit:
    push ax
    mov word [speed], 0
    mov ax, [score_val]
    sub ax, CRASH_PENALTY
    jnc ch_store
    mov ax, 0                   ; score never goes below 0
ch_store:
    mov [score_val], ax
    mov byte [crash_timer], 12
    call respawnCar             ; the car we hit disappears
    pop ax
    ret


; checkCollision: a car in the player's lane that reaches the bonnet is a hit
checkCollision:
    push ax
    push bx
    push si
    push di
    mov bx, 0
cc_next:
    mov al, [car_lane+bx]
    cmp al, [current_lane]
    jne cc_skip
    mov si, bx
    shl si, 1
    mov di, [car_ptr+si]
    mov ax, [di+2]              ; y
    add ax, [di+6]              ; + height = bottom of the car
    cmp ax, HIT_Y
    jb cc_skip
    call crashHit
cc_skip:
    inc bx
    cmp bx, 3
    jb cc_next
    pop di
    pop si
    pop bx
    pop ax
    ret


; updateRoadScroll: white dashes move faster when the car is faster
updateRoadScroll:
    push ax
    push cx
    mov ax, [speed]
    add ax, 31
    mov cl, 5
    shr ax, cl                  ; 0 when stopped, 1..4 when moving
    add byte [road_scroll], al
    pop cx
    pop ax
    ret


; updateDistance: 64 speed units = 1 metre. Every metre gives 1 point.
updateDistance:
    push ax
    mov ax, [speed]
    add [dist_frac], ax
ud_loop:
    cmp word [dist_frac], 64
    jb ud_done
    sub word [dist_frac], 64
    inc word [distance_m]
    inc word [score_val]
    cmp word [score_val], 9999
    jbe ud_loop
    mov word [score_val], 9999
    jmp ud_loop
ud_done:
    pop ax
    ret


; updateFuel: fuel goes down with the speed (and a little when idling)
updateFuel:
    push ax
    mov ax, [speed]
    add ax, FUEL_IDLE
    add [fuel_acc], ax
    cmp word [fuel_acc], FUEL_DIV
    jb uf_done
    sub word [fuel_acc], FUEL_DIV
    cmp byte [fuel_level], 0
    je uf_done
    dec byte [fuel_level]
uf_done:
    pop ax
    ret


updateTime:
    cmp word [time_ticks], 0
    je ut_done
    dec word [time_ticks]
ut_done:
    ret


; updateHud: refreshes the texts and the time bar from the game values
updateHud:
    push ax
    push bx
    push cx
    push dx
    push di

    mov ax, [speed]             ; speed box: 3 digits
    mov di, speed_text
    mov cx, 3
    call numToText

    mov ax, [distance_m]        ; DIST 0420 / 1000 m
    mov di, distance_text+5
    mov cx, 4
    call numToText

    mov ax, [score_val]         ; SCORE  4793
    mov di, score_text+7
    mov cx, 4
    call numToText

    mov ax, [time_ticks]        ; time bar: red part shrinks from the top
    xor dx, dx
    mov bx, TIME_DIV
    div bx                      ; AX = pixels of time left
    cmp ax, [time_bar_h]
    jbe uh_time_ok
    mov ax, [time_bar_h]
uh_time_ok:
    mov [time_left_h], ax
    mov bx, [time_bar_y]
    add bx, [time_bar_h]        ; BX = bottom of the bar
    sub bx, ax
    mov [time_left_y], bx

    pop di
    pop dx
    pop cx
    pop bx
    pop ax
    ret


; checkEnd: level complete at 1000 m, over when time or fuel is 0
checkEnd:
    cmp word [distance_m], GOAL_M
    jb ce_time
    mov word [distance_m], GOAL_M
    mov byte [game_state], 1
    ret
ce_time:
    cmp word [time_ticks], 0
    jne ce_fuel
    mov byte [game_state], 2
    ret
ce_fuel:
    cmp byte [fuel_level], 0
    jne ce_done
    mov byte [game_state], 3
ce_done:
    ret


; updateGame: everything Partner B does once per tick
updateGame:
    call moveTraffic
    call placeCars
    call checkCollision
    call updateRoadScroll
    call updateDistance
    call updateFuel
    call updateTime
    call updateHud
    call checkEnd
    cmp byte [crash_timer], 0
    je ug_done
    dec byte [crash_timer]
ug_done:
    ret


; drawCrashText: small CRASH box while crash_timer is running
drawCrashText:
    push si
    cmp byte [crash_timer], 0
    je dct_done
    mov word [rect_x], 116
    mov word [rect_y], 44
    mov word [rect_w], 88
    mov word [rect_h], 16
    mov byte [rect_c], 22
    call drawRect
    mov byte [text_row], 6
    mov byte [text_col], 15
    mov byte [text_colour], 21
    mov si, crash_text
    call printStringT
dct_done:
    pop si
    ret


; showEndMessage: box in the middle of the screen, text depends on game_state
showEndMessage:
    push ax
    push si
    push es
    mov ax, BUF_SEG
    mov es, ax

    mov word [rect_x], 68
    mov word [rect_y], 64
    mov word [rect_w], 176
    mov word [rect_h], 48
    mov byte [rect_c], 15
    call drawRect
    mov word [rect_x], 69
    mov word [rect_y], 65
    mov word [rect_w], 174
    mov word [rect_h], 46
    mov byte [rect_c], 22
    call drawRect

    mov si, msg_win
    mov byte [text_colour], 26  ; gold for a win
    cmp byte [game_state], 1
    je em_print
    mov si, msg_park            ; Parking: car parked
    cmp byte [game_state], 5
    je em_print
    mov byte [text_colour], 21  ; red for a loss
    mov si, msg_time
    cmp byte [game_state], 2
    je em_print
    mov si, msg_fuel
em_print:
    mov byte [text_row], 9
    mov byte [text_col], 12
    call printStringT

    mov byte [text_row], 11
    mov byte [text_col], 13
    mov byte [text_colour], 15
    mov si, msg_key
    call printStringT

    call flipScreen
    pop es
    pop si
    pop ax
    ret


; ---- frame handling: everything is drawn in a hidden buffer, then copied ----
drawScene:
    call drawSky
    call drawGrass
    call drawBuildings
    call drawRoad
    call drawTraffic            ; cars go after the road, before the bonnet
    call drawCar                ; bonnet + dashboard
    call drawTime
    call drawDistance
    call drawScore
    call drawFuel
    call drawSpeed
    call drawSteeringWheel
    call drawGear
    call drawLaneArrows
    call drawIndicators
    call drawCrashText
    ret


flipScreen:
    push ax
    push cx
    push dx
    push si
    push di
    push ds
    push es
    mov dx, 3DAh                ; wait for the vertical retrace (less flicker)
fl_w1:
    in al, dx
    test al, 8
    jnz fl_w1
fl_w2:
    in al, dx
    test al, 8
    jz fl_w2
    mov ax, BUF_SEG
    mov ds, ax
    mov ax, 0A000h
    mov es, ax
    xor si, si
    xor di, di
    mov cx, 32000
    cld
    rep movsw                   ; copy the whole 320 x 200 screen
    pop es
    pop ds
    pop di
    pop si
    pop dx
    pop cx
    pop ax
    ret


drawFrame:
    push ax
    push es
    mov ax, BUF_SEG
    mov es, ax
    call drawScene
    call flipScreen
    pop es
    pop ax
    ret


; waitTick: one game step per BIOS timer tick (18.2 per second)
waitTick:
    push ax
    push cx
    push dx
wt_again:
    mov ah, 0
    int 1Ah                     ; CX:DX = tick counter
    cmp dx, [last_tick]
    je wt_again
    mov [last_tick], dx
    pop dx
    pop cx
    pop ax
    ret


flushKeys:
    push ax
fk_loop:
    mov ah, 1
    int 16h
    jz fk_done
    mov ah, 0
    int 16h
    jmp fk_loop
fk_done:
    pop ax
    ret


; ----------------------------------------------------------------------
; handleInput - Partner A: keyboard, acceleration, braking, lane switching
; Changes [speed], [current_lane] and the indicator flags.
; ----------------------------------------------------------------------
indicator_timer: db 0           ; ticks left before the indicator turns off

handleInput:
    push ax
    mov byte [reversing], 0     ; Phase 3: 1 only on ticks where Down is pressed at speed 0

    cmp byte [indicator_timer], 0   ; count the indicator down once per tick
    je hi_next
    dec byte [indicator_timer]
    jnz hi_next
    mov byte [indicator_left], 0
    mov byte [indicator_right], 0

hi_next:
    mov ah, 1
    int 16h
    jnz hi_key
    jmp hi_done
hi_key:
    mov ah, 0
    int 16h                     ; AH = scan code
    cmp ah, 01h                 ; Esc = quit
    jne hi_up
    mov byte [game_state], 4
    jmp hi_done

hi_up:
    cmp ah, 48h                 ; Up Arrow
    jne hi_space
    mov byte [gear_text], 'D'   ; driving forward again
    add word [speed], 4
    cmp word [speed], 120
    jbe hi_next
    mov word [speed], 120
    jmp hi_next

hi_space:
    cmp ah, 39h                 ; Space
    jne hi_left
    cmp word [speed], 8
    jae hi_brake
    mov word [speed], 8         ; so it never goes below 0
hi_brake:
    sub word [speed], 8
    jmp hi_next

hi_left:
    cmp ah, 4Bh                 ; Left Arrow
    jne hi_right
    cmp byte [current_lane], 0  ; edge lane: do nothing
    je hi_next
    dec byte [current_lane]
    mov byte [indicator_left], 1
    mov byte [indicator_right], 0
    mov byte [indicator_timer], 15
    jmp hi_next

hi_right:
    cmp ah, 4Dh                 ; Right Arrow
    jne hi_down
    cmp byte [current_lane], 2
    jae hi_next
    inc byte [current_lane]
    mov byte [indicator_right], 1
    mov byte [indicator_left], 0
    mov byte [indicator_timer], 15
    jmp hi_next

hi_down:
    cmp ah, 50h                 ; Down Arrow
    jne hi_next
    cmp word [speed], 0         ; reverse only when stopped
    jne hi_next                 ; moving: ignore it, Down never brakes
    mov byte [gear_text], 'R'
    mov byte [reversing], 1     ; Phase 3: tells updateParkMove to back up
    jmp hi_next

hi_done:
    pop ax
    ret


; ======================================================================
;  PHASE 3 - PARTNER A  (reverse, parking sensor, input reset)
;  If your teammate's real code is already in the file after git pull,
;  keep THEIR version and delete this whole block (up to the END marker).
; ======================================================================
CAR_FRONT      equ 150          ; row of the front of the player's car
SENSOR_Y       equ 22           ; top row of the sensor bar (under the banner)
SENSOR_FAR     equ 150          ; sensor_dist when nothing is near

reversing:     db 0             ; 1 on ticks where Down is pressed at speed 0
move_dy:       dw 0             ; + driving forward, - reversing
sensor_dist:   dw SENSOR_FAR    ; distance to the nearest object, 0 = touching
; sensor_objs is defined with the Parking data below

updateParkMove:
    mov word [move_dy], 0
    cmp byte [reversing], 0
    je upm_forward
    mov word [move_dy], -2      ; reversing: objects move away
    ret
upm_forward:
    push ax
    mov ax, [speed]
    add ax, 31
    shr ax, 5                   ; 0 when stopped, 1..4 when moving
    mov [move_dy], ax
    pop ax
    ret

updateSensor:                   ; sensor_dist = nearest (CAR_FRONT - row)
    push ax
    push dx
    push si
    mov ax, SENSOR_FAR
    mov si, sensor_objs
us_next:
    mov dx, [si]
    cmp dx, 0FFFFh
    je us_done
    cmp dx, CAR_FRONT
    jae us_touch
    neg dx
    add dx, CAR_FRONT           ; DX = CAR_FRONT - row
    jmp us_cmp
us_touch:
    xor dx, dx                  ; at or past the front = touching
us_cmp:
    cmp dx, ax
    jae us_skip
    mov ax, dx
us_skip:
    add si, 2
    jmp us_next
us_done:
    mov [sensor_dist], ax
    pop si
    pop dx
    pop ax
    ret

drawSensor:                     ; 3 blocks: green / yellow / red
    push ax
    push bx
    mov word [rect_y], SENSOR_Y
    mov word [rect_w], 16
    mov word [rect_h], 8
    mov bl, 1                   ; step 1 = green
    mov bh, 23
    mov ax, [sensor_dist]
    cmp ax, 24
    jae dsn_draw
    mov bl, 2                   ; step 2 = yellow
    mov bh, 26
    cmp ax, 10
    jae dsn_draw
    mov bl, 3                   ; step 3 = red
    mov bh, 21
dsn_draw:
    mov word [rect_x], 130      ; block 1 is always lit
    mov [rect_c], bh
    call drawRect
    mov word [rect_x], 150      ; block 2 from step 2
    mov [rect_c], bh
    cmp bl, 2
    jae dsn_b2
    mov byte [rect_c], 8
dsn_b2:
    call drawRect
    mov word [rect_x], 170      ; block 3 at step 3
    mov [rect_c], bh
    cmp bl, 3
    jae dsn_b3
    mov byte [rect_c], 8
dsn_b3:
    call drawRect
    pop bx
    pop ax
    ret

resetInput:
    mov word [speed], 0
    mov byte [current_lane], 1
    mov byte [steer_angle], 0
    mov byte [gear_text], 'D'
    mov byte [reversing], 0
    mov word [move_dy], 0
    mov word [sensor_dist], SENSOR_FAR
    mov byte [indicator_left], 0
    mov byte [indicator_right], 0
    mov byte [indicator_timer], 0
    ret
; ===== END OF PARTNER A BLOCK =====

; ======================================================================
;  PHASE 3 - PARTNER B
; ======================================================================

; resetHighway: every value of a Highway run goes back to its start
resetHighway:
    mov word [distance_m], 0
    mov word [dist_frac], 0
    mov word [score_val], 0
    mov word [time_ticks], TIME_TOTAL
    mov byte [fuel_level], FUEL_MAX
    mov word [fuel_acc], 0
    mov byte [crash_timer], 0
    mov byte [road_scroll], 0
    mov byte [lane_idx], 0
    mov byte [game_state], 0
    mov byte [car_lane], 0      ; same start as Phase 2: blue, teal, gold car
    mov byte [car_lane+1], 2
    mov byte [car_lane+2], 1
    mov word [car_posy], 118
    mov word [car_posy+2], 104
    mov word [car_posy+4], 96
    call resetInput             ; speed, lane, gear, reversing, sensor, indicators
    ret


; runHighway: one Highway level (exactly the Phase 2 loop)
runHighway:
    call resetHighway
    call flushKeys
rh_loop:
    call waitTick
    call handleInput            ; Partner A
    call updateSteering
    call updateGame             ; Partner B
    call drawFrame
    cmp byte [game_state], 0
    je rh_loop

    cmp byte [game_state], 4    ; Esc: leave without a message
    je rh_leave
    call showEndMessage
    call flushKeys
    mov ah, 0                   ; wait for a key
    int 16h
rh_leave:
    call flushKeys              ; nothing left over for the menu
    ret


; ---- menu ----
menu_title:  db 'DR. DRIVING', 0
menu_sub:    db 'CHOOSE A LEVEL', 0
menu_opt1:   db '1  HIGHWAY', 0
menu_opt2:   db '2  PARKING', 0
menu_esc:    db 'ESC  QUIT', 0

; drawMenu: start screen, drawn in the hidden buffer and then shown
drawMenu:
    push ax
    push si
    push es
    mov ax, BUF_SEG
    mov es, ax
    call drawSky
    call drawGrass

    mov word [rect_x], 70       ; orange border of the panel
    mov word [rect_y], 24
    mov word [rect_w], 180
    mov word [rect_h], 150
    mov byte [rect_c], 19
    call drawRect
    mov word [rect_x], 72       ; dark inside
    mov word [rect_y], 26
    mov word [rect_w], 176
    mov word [rect_h], 146
    mov byte [rect_c], 22
    call drawRect
    mov word [rect_x], 90       ; orange line under the title
    mov word [rect_y], 56
    mov word [rect_w], 140
    mov word [rect_h], 2
    mov byte [rect_c], 19
    call drawRect

    mov byte [text_row], 5
    mov byte [text_col], 14
    mov byte [text_colour], 26  ; gold title
    mov si, menu_title
    call printStringT

    mov byte [text_row], 8
    mov byte [text_col], 13
    mov byte [text_colour], 15
    mov si, menu_sub
    call printStringT

    mov byte [text_row], 11
    mov byte [text_col], 14
    mov byte [text_colour], 23  ; green options
    mov si, menu_opt1
    call printStringT

    mov byte [text_row], 13
    mov byte [text_col], 14
    mov si, menu_opt2
    call printStringT

    mov byte [text_row], 17
    mov byte [text_col], 15
    mov byte [text_colour], 21  ; red quit line
    mov si, menu_esc
    call printStringT

    call flipScreen
    pop es
    pop si
    pop ax
    ret

; ---- Parking level data (Partner B) ----
park_off:      dw 0             ; how far the whole lot has slid towards the player (signed)
prev_lane:     db 1             ; lane at the start of the tick (to undo a lane change into an object)
park_banner:   db 'PARKING - LEVEL 2', 0

; shared by the projection routines
p_f:           dw 0             ; rows below the horizon of the object's bottom
p_bot:         dw 0             ; bottom row of the object
p_top:         dw 0             ; top row of the object
p_x:           dw 0             ; left x on screen (can be negative)
p_w:           dw 0             ; width on screen
p_h:           dw 0             ; height on screen
p_L:           dw 0             ; left edge in world units, already shifted by the lane

; one record per object (6 words):
;   type (0 car, 1 cone), world x of the centre, width, height, bottom row at the start, colour
park_objs:
    dw 0, -110, 36, 27, 106, 25     ; teal car, far left
    dw 0, -12, 40, 30, 118, 15      ; white car, left of the bay
    dw 0, 112, 40, 30, 118, 21      ; red car, right of the bay
    dw 1, 6, 12, 16, 124, 19        ; cone at the left corner of the bay
    dw 1, 94, 12, 16, 124, 19       ; cone at the right corner of the bay
    dw 0FFFFh

; sensor_objs: one word per object = its bottom row if it is in the way, else 0
sensor_objs:   times 8 dw 0
               dw 0FFFFh

; extra variables for the bay
b_top:         dw 0
b_bot:         dw 0
b_x:           dw 0
b_w:           dw 0
b_c:           dw 0
b_px:          dw 0
b_py:          dw 0
msg_park:      db '  CAR PARKED!  ', 0

; getLateral: AX = how far the lot is shifted sideways by the player's lane
; (lane 0 = +LANE_W, lane 1 = 0, lane 2 = -LANE_W), signed
getLateral:
    push cx
    push dx
    mov al, [current_lane]
    xor ah, ah
    neg ax
    inc ax                      ; 1 - lane
    mov cx, LANE_W
    imul cx
    pop dx
    pop cx
    ret


; clipRectAt: AX = x (signed), BX = y (signed), CX = width, DX = height, rect_c = colour
clipRectAt:
    mov [rect_x], ax
    mov [rect_y], bx
    mov [rect_w], cx
    mov [rect_h], dx
    call drawRectClip
    ret


; drawRectClip: like drawRect, but x and y may be negative and anything
; outside the screen / below CLIP_BOTTOM is cut off. rect_x..rect_h are kept.
drawRectClip:
    push ax
    push bx
    push cx
    push dx
    push word [rect_x]
    push word [rect_y]
    push word [rect_w]
    push word [rect_h]
    mov ax, [rect_x]
    mov bx, [rect_w]
    cmp ax, 0
    jge rcl_x1
    add bx, ax                  ; part of the left side is off screen
    xor ax, ax
rcl_x1:
    mov cx, 320
    sub cx, ax
    cmp bx, cx
    jle rcl_x2
    mov bx, cx                  ; cut off at the right edge
rcl_x2:
    cmp bx, 1
    jl rcl_skip
    mov [rect_x], ax
    mov [rect_w], bx
    mov ax, [rect_y]
    mov bx, [rect_h]
    cmp ax, 0
    jge rcl_y1
    add bx, ax
    xor ax, ax
rcl_y1:
    mov cx, CLIP_BOTTOM
    sub cx, ax
    cmp bx, cx
    jle rcl_y2
    mov bx, cx                  ; cut off above the dashboard
rcl_y2:
    cmp bx, 1
    jl rcl_skip
    mov [rect_y], ax
    mov [rect_h], bx
    call drawRect
rcl_skip:
    pop word [rect_h]
    pop word [rect_w]
    pop word [rect_y]
    pop word [rect_x]
    pop dx
    pop cx
    pop bx
    pop ax
    ret


; projectObj: SI = object record. Fills p_f, p_bot, p_x, p_w, p_h, p_L
; (perspective: everything scales with the rows below the horizon)
projectObj:
    push ax
    push bx
    push dx
    mov ax, [si+8]              ; bottom row at the start
    add ax, [park_off]          ; + how far the lot has slid
    mov [p_bot], ax
    sub ax, HORIZON
    mov [p_f], ax
    mov bx, REF_F
    mov ax, [si+4]              ; width on screen = width * f / REF_F
    mul word [p_f]
    div bx
    mov [p_w], ax
    mov ax, [si+6]              ; height on screen
    mul word [p_f]
    div bx
    mov [p_h], ax
    call getLateral             ; left edge in world units
    add ax, [si+2]
    mov bx, [si+4]
    shr bx, 1
    sub ax, bx
    mov [p_L], ax
    imul word [p_f]             ; screen x = 160 + L * f / REF_F
    mov bx, REF_F
    idiv bx
    add ax, 160
    mov [p_x], ax
    pop dx
    pop bx
    pop ax
    ret


; drawParkedCar: SI = object record
drawParkedCar:
    push ax
    push bx
    push cx
    push dx
    call projectObj
    mov ax, [p_bot]
    sub ax, [p_h]
    mov [p_top], ax

    mov al, [si+10]             ; body
    mov [rect_c], al
    mov ax, [p_x]
    mov bx, [p_top]
    mov cx, [p_w]
    mov dx, [p_h]
    call clipRectAt

    mov cx, [p_w]               ; rear window: x + w/8, y + h/8 + 1, w - w/4, h/3
    shr cx, 3
    mov ax, [p_x]
    add ax, cx
    mov bx, [p_h]
    shr bx, 3
    inc bx
    add bx, [p_top]
    shl cx, 1
    mov dx, [p_w]
    sub dx, cx
    mov cx, dx                  ; CX = window width
    push ax
    push bx
    mov ax, [p_h]
    xor dx, dx
    mov bx, 3
    div bx
    mov dx, ax                  ; DX = window height
    pop bx
    pop ax
    cmp dx, 1
    jae dpc_win
    mov dx, 1
dpc_win:
    mov byte [rect_c], 22
    call clipRectAt

    mov ax, [p_w]               ; tail lights: w/6 wide, h/5 high
    xor dx, dx
    mov bx, 6
    div bx
    cmp ax, 2
    jae dpc_lw
    mov ax, 2
dpc_lw:
    mov cx, ax                  ; CX = light width
    mov ax, [p_h]
    xor dx, dx
    mov bx, 5
    div bx
    cmp ax, 1
    jae dpc_lh
    mov ax, 1
dpc_lh:
    mov dx, ax                  ; DX = light height
    mov bx, [p_bot]
    sub bx, dx
    dec bx                      ; BX = y of the lights
    mov byte [rect_c], 21
    mov ax, [p_x]
    inc ax
    call clipRectAt             ; left light
    mov ax, [p_x]
    add ax, [p_w]
    sub ax, cx
    dec ax
    call clipRectAt             ; right light
    pop dx
    pop cx
    pop bx
    pop ax
    ret


; moveParkWorld: slide the whole lot by move_dy (every car and cone moves with it)
moveParkWorld:
    push ax
    mov ax, [park_off]
    add ax, [move_dy]
    cmp ax, PARK_MIN
    jge mpw_1
    mov ax, PARK_MIN
mpw_1:
    cmp ax, PARK_MAX
    jle mpw_2
    mov ax, PARK_MAX
mpw_2:
    mov [park_off], ax
    call feedSensor
    pop ax
    ret


drawBanner:                     ; "PARKING - LEVEL 2" at the top
    push si
    mov word [rect_x], 59
    mov word [rect_y], 3
    mov word [rect_w], 146
    mov word [rect_h], 13
    mov byte [rect_c], 19
    call drawRect
    mov word [rect_x], 60
    mov word [rect_y], 4
    mov word [rect_w], 144
    mov word [rect_h], 11
    mov byte [rect_c], 22
    call drawRect
    mov byte [text_row], 1
    mov byte [text_col], 8
    mov byte [text_colour], 15
    mov si, park_banner
    call printStringT
    pop si
    ret


drawParkObjects:                ; far objects first
    push si
    mov si, park_objs
dpo_next:
    cmp word [si], 0FFFFh
    je dpo_done
    cmp word [si], 0
    jne dpo_cone
    call drawParkedCar
    jmp dpo_step
dpo_cone:
    call drawCone
dpo_step:
    add si, 12
    jmp dpo_next
dpo_done:
    pop si
    ret


drawParkScene:
    call drawSky
    mov word [rect_x], 0        ; grass strip behind the lot
    mov word [rect_y], 66
    mov word [rect_w], 320
    mov word [rect_h], 22
    mov byte [rect_c], 17
    call drawRect
    mov word [rect_y], 88       ; the lot
    mov word [rect_h], 80
    mov byte [rect_c], 18
    call drawRect
    call drawBay
    call drawParkObjects
    call drawCar                ; bonnet + dashboard
    call drawTime
    call drawScore
    call drawFuel
    call drawSpeed
    call drawSteeringWheel
    call drawGear
    call drawLaneArrows
    call drawIndicators
    call drawBanner
    call drawSensor
    call drawCrashText
    ret


drawParkingFrame:
    push ax
    push es
    mov ax, BUF_SEG
    mov es, ax
    call drawParkScene
    call flipScreen
    pop es
    pop ax
    ret


; feedSensor: fills sensor_objs from park_objs for the current lane and slide.
; An object straight ahead gives its bottom row (at most CAR_FRONT = touching).
; An object just beside the car gives at most CAR_FRONT - 1 (close, not touching).
; Anything else, or an object completely behind the car, gives 0 (ignored).
feedSensor:
    push ax
    push bx
    push dx
    push si
    push di
    mov si, park_objs
    mov di, sensor_objs
fs_next:
    cmp word [si], 0FFFFh
    je fs_done
    call projectObj
    xor dx, dx                  ; DX = entry, 0 = ignore
    mov ax, [p_bot]
    sub ax, [p_h]               ; top row of the object
    cmp ax, CAR_BACK
    jg fs_store                 ; completely behind the car
    mov ax, [p_L]               ; AX = left edge, BX = right edge
    mov bx, ax
    add bx, [si+4]
    cmp bx, -CAR_HW
    jle fs_near
    cmp ax, CAR_HW
    jge fs_near
    mov dx, [p_bot]             ; straight ahead: can touch
    cmp dx, CAR_FRONT
    jbe fs_store
    mov dx, CAR_FRONT
    jmp fs_store
fs_near:
    cmp bx, -(CAR_HW+SIDE_NEAR)
    jle fs_store
    cmp ax, CAR_HW+SIDE_NEAR
    jge fs_store
    mov dx, [p_bot]             ; beside the car: close but not touching
    cmp dx, CAR_FRONT-1
    jbe fs_store
    mov dx, CAR_FRONT-1
fs_store:
    mov [di], dx
    add di, 2
    add si, 12
    jmp fs_next
fs_done:
    pop di
    pop si
    pop dx
    pop bx
    pop ax
    ret


refreshSensor:                  ; rebuild the table and the sensor reading
    call feedSensor
    call updateSensor
    ret



; drawCone: SI = object record. Orange triangle with a white stripe.
drawCone:
    push ax
    push bx
    push cx
    push dx
    push di
    call projectObj
    cmp word [p_h], 0
    je dc_done
    xor di, di                  ; DI = row of the cone, 0 = top
dc_row:
    cmp di, [p_h]
    jae dc_done
    mov byte [rect_c], 19
    mov ax, di
    mov bx, 5
    mul bx                      ; 5 * row
    mov bx, [p_h]
    shl bx, 1                   ; 2 * height
    cmp ax, bx
    jb dc_col
    add bx, [p_h]               ; 3 * height
    cmp ax, bx
    jae dc_col
    mov byte [rect_c], 15       ; white stripe in the middle
dc_col:
    mov ax, [p_w]               ; width of this row = w * (row + 1) / h
    mov bx, di
    inc bx
    mul bx
    div word [p_h]
    cmp ax, 1
    jae dc_w
    mov ax, 1
dc_w:
    mov cx, ax                  ; CX = width of this row
    mov bx, [p_w]
    sub bx, cx
    shr bx, 1
    add bx, [p_x]
    mov ax, bx                  ; AX = x
    mov bx, [p_bot]
    sub bx, [p_h]
    add bx, di                  ; BX = y
    mov dx, 1
    call clipRectAt
    inc di
    jmp dc_row
dc_done:
    pop di
    pop dx
    pop cx
    pop bx
    pop ax
    ret


; bayRows: AX = top row, DX = bottom row of the bay (it slides with the lot)
bayRows:
    push bx
    push cx
    mov cx, BAY_BASE
    add cx, [park_off]          ; CX = bottom row
    mov ax, cx
    sub ax, HORIZON             ; rows below the horizon
    mov bx, BAY_DEPTH
    mul bx
    mov bx, REF_F
    div bx                      ; AX = height on screen
    mov bx, cx
    sub bx, ax
    mov ax, bx                  ; AX = top row
    mov dx, cx                  ; DX = bottom row
    pop cx
    pop bx
    ret


; drawBay: green bay with a white outline (open at the near side) and a P
drawBay:
    push ax
    push bx
    push cx
    push dx
    call bayRows
    mov [b_top], ax
    mov [b_bot], dx
    mov ax, dx
    sub ax, HORIZON
    mov [p_f], ax
    call getLateral
    mov cx, ax                  ; CX = lane shift
    mov ax, cx
    add ax, BAY_L
    imul word [p_f]
    mov bx, REF_F
    idiv bx
    add ax, 160
    mov [b_x], ax               ; left edge on screen
    mov ax, cx
    add ax, BAY_R
    imul word [p_f]
    idiv bx
    add ax, 160
    sub ax, [b_x]
    mov [b_w], ax               ; width on screen

    mov byte [rect_c], 15       ; white outline
    mov ax, [b_x]
    mov bx, [b_top]
    mov cx, [b_w]
    mov dx, [b_bot]
    sub dx, bx
    call clipRectAt
    mov byte [rect_c], 17       ; green inside, near side open
    mov ax, [b_x]
    add ax, 2
    mov bx, [b_top]
    add bx, 2
    mov cx, [b_w]
    sub cx, 4
    mov dx, [b_bot]
    sub dx, [b_top]
    sub dx, 2
    call clipRectAt

    mov ax, [b_bot]             ; letter P: cell size c = height / 12, between 1 and 2
    sub ax, [b_top]
    xor dx, dx
    mov bx, 12
    div bx
    cmp ax, 1
    jae db_c1
    mov ax, 1
db_c1:
    cmp ax, 2
    jbe db_c2
    mov ax, 2
db_c2:
    mov [b_c], ax
    mov bx, ax
    add ax, ax
    add ax, bx                  ; AX = 3c = width of the P
    mov cx, [b_w]
    sub cx, ax
    sar cx, 1
    add cx, [b_x]
    mov [b_px], cx
    mov ax, [b_top]
    add ax, 4
    mov [b_py], ax

    mov byte [rect_c], 15
    mov ax, [b_px]              ; stem
    mov bx, [b_py]
    mov cx, [b_c]
    mov dx, cx
    shl dx, 3
    sub dx, cx                  ; 7c
    call clipRectAt
    mov ax, [b_px]              ; top bar
    add ax, [b_c]
    mov bx, [b_py]
    mov cx, [b_c]
    shl cx, 1
    mov dx, [b_c]
    call clipRectAt
    mov ax, [b_px]              ; middle bar
    add ax, [b_c]
    mov bx, [b_c]
    shl bx, 1
    add bx, [b_c]
    add bx, [b_py]              ; y + 3c
    mov cx, [b_c]
    shl cx, 1
    mov dx, [b_c]
    call clipRectAt
    mov ax, [b_px]              ; right side of the bowl
    mov cx, [b_c]
    shl cx, 1
    add ax, cx
    mov bx, [b_py]
    mov cx, [b_c]
    mov dx, cx
    shl dx, 2                   ; 4c
    call clipRectAt
    pop dx
    pop cx
    pop bx
    pop ax
    ret


; checkParkHit: sensor_dist = 0 means we touch a car or cone
checkParkHit:
    push ax
    cmp word [sensor_dist], 0
    jne cph_done
    cmp byte [crash_timer], 0
    jne cph_stop
    mov ax, [score_val]         ; -50 points, once per hit
    sub ax, CRASH_PENALTY
    jnc cph_score
    xor ax, ax
cph_score:
    mov [score_val], ax
    mov byte [crash_timer], 12
cph_stop:
    mov word [speed], 0
    mov al, [current_lane]
    cmp al, [prev_lane]
    je cph_bounce
    mov al, [prev_lane]         ; we steered into it: undo the lane change
    mov [current_lane], al
    mov byte [indicator_left], 0
    mov byte [indicator_right], 0
    call refreshSensor
    cmp word [sensor_dist], 0
    jne cph_done
cph_bounce:
    sub word [park_off], HIT_BACK   ; we drove into it: the lot slides back a little
    cmp word [park_off], PARK_MIN
    jge cph_ref
    mov word [park_off], PARK_MIN
cph_ref:
    call refreshSensor
cph_done:
    pop ax
    ret


; checkParkDone: stopped, fully inside the bay and touching nothing = success
checkParkDone:
    push ax
    push bx
    push cx
    push dx
    cmp word [speed], 0
    jne cpd_no
    cmp byte [reversing], 0
    jne cpd_no
    cmp word [sensor_dist], 0
    je cpd_no
    call bayRows                ; AX = top, DX = bottom
    cmp dx, CAR_BACK
    jl cpd_no                   ; the back of the car is still outside
    cmp ax, CAR_FRONT
    jg cpd_no                   ; the front of the car is past the end of the bay
    call getLateral
    mov cx, ax
    add ax, BAY_L
    cmp ax, -CAR_HW
    jg cpd_no                   ; sticks out on the left
    mov ax, cx
    add ax, BAY_R
    cmp ax, CAR_HW
    jl cpd_no                   ; sticks out on the right
    mov byte [game_state], 5    ; parked!
cpd_no:
    pop dx
    pop cx
    pop bx
    pop ax
    ret


; checkParkTime: the time bar runs out in Parking too
checkParkTime:
    cmp byte [game_state], 0
    jne cpt_done
    cmp word [time_ticks], 0
    jne cpt_done
    mov byte [game_state], 2
cpt_done:
    ret


; resetParking: start values of a Parking run
resetParking:
    mov word [park_off], 0
    mov word [score_val], PARK_SCORE
    mov word [time_ticks], TIME_TOTAL
    mov byte [fuel_level], FUEL_MAX
    mov byte [crash_timer], 0
    mov byte [game_state], 0
    call resetInput
    mov al, [current_lane]
    mov [prev_lane], al
    call refreshSensor
    ret


; runParking: one Parking level
runParking:
    call resetParking
    call flushKeys
rp_loop:
    call waitTick
    mov al, [current_lane]
    mov [prev_lane], al
    call handleInput            ; Partner A
    call updateSteering
    call updateParkMove         ; Partner A: move_dy
    call moveParkWorld          ; every car and cone moves by move_dy
    call updateSensor           ; Partner A
    call checkParkHit           ; touching a car or cone: -50, stop
    cmp byte [crash_timer], 0
    je rp_time
    dec byte [crash_timer]
rp_time:
    call updateTime
    call updateHud
    call checkParkDone          ; stopped inside the bay: success
    call checkParkTime
    call drawParkingFrame
    cmp byte [game_state], 0
    je rp_loop

    cmp byte [game_state], 4    ; Esc: back to the menu without a message
    je rp_leave
    call showEndMessage         ; PARKED or TIME IS UP
    call flushKeys
    mov ah, 0                   ; wait for a key
    int 16h
rp_leave:
    call flushKeys              ; nothing left over for the menu
    ret


start:
    mov ax, 0013h
    int 10h
    cld
    call set_palette

main_menu:
    call drawMenu
    call flushKeys
menu_key:
    mov ah, 0                   ; wait for a key
    int 16h
    cmp al, '1'
    je menu_highway
    cmp al, '2'
    je menu_parking
    cmp ah, 01h                 ; Esc leaves the game
    je terminate
    jmp menu_key
menu_highway:
    call runHighway
    jmp main_menu
menu_parking:
    call runParking
    jmp main_menu

terminate:
    mov ax, 0003h               ; back to text mode
    int 10h
    mov ax, 4C00h
    int 21h