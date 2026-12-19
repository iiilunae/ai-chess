; ============================================================================
; CHESS PRO (c2.asm) - Superior 16-bit DOS x86 Assembly Chess
; Assembler: TASM (Turbo Assembler) + TLINK
; Video: VGA Mode 13h (320x200, 256 colors)
; Rules: Full FIDE rules - En Passant, Castling (O-O / O-O-O),
;        Promotion Choice (Q/R/B/N), Check, Checkmate, Stalemate,
;        50-Move Rule, Threefold Repetition, Insufficient Material
; Features: Legal move dots, Last move highlight, Outlined pieces,
;           Board coordinates (A-H, 1-8), Captured pieces & material diff,
;           Move notation, Undo (U), Sound toggle (S), 2-ply Alpha-Beta AI
; ============================================================================
.model small
jumps
.stack 400h

.data
; ----------------------------------------------------------------------------
; Piece Bitmaps (16x16, 1 word per row)
; ----------------------------------------------------------------------------
piece_bmp label word
; ---- Pawn (1)
dw 0000000000000000b
dw 0000000000000000b
dw 0000001111000000b
dw 0000011111100000b
dw 0000011111100000b
dw 0000011111100000b
dw 0000001111000000b
dw 0000000110000000b
dw 0000001111000000b
dw 0000011111100000b
dw 0000011111100000b
dw 0000001111000000b
dw 0000011111100000b
dw 0000111111110000b
dw 0000111111110000b
dw 0000000000000000b
; ---- Knight (2)
dw 0000000000000000b
dw 0000011000000000b
dw 0000111110000000b
dw 0001111111000000b
dw 0011111111100000b
dw 0111111111110000b
dw 0111101111110000b
dw 0111000111111000b
dw 0110000011111000b
dw 0000000111111000b
dw 0000001111111000b
dw 0000011111111000b
dw 0000111111111100b
dw 0001111111111110b
dw 0011111111111110b
dw 0000000000000000b
; ---- Bishop (3)
dw 0000000110000000b
dw 0000001111000000b
dw 0000011111100000b
dw 0000011111100000b
dw 0000111111110000b
dw 0000111111110000b
dw 0000011111100000b
dw 0000001111000000b
dw 0000000110000000b
dw 0000001111000000b
dw 0000011111100000b
dw 0000001111000000b
dw 0000011111100000b
dw 0000111111110000b
dw 0001111111111000b
dw 0000000000000000b
; ---- Rook (4)
dw 0000000000000000b
dw 0011001111001100b
dw 0011111111111100b
dw 0011111111111100b
dw 0001111111111000b
dw 0000111111110000b
dw 0000111111110000b
dw 0000111111110000b
dw 0000111111110000b
dw 0000111111110000b
dw 0001111111111000b
dw 0011111111111100b
dw 0011111111111100b
dw 0111111111111110b
dw 0111111111111110b
dw 0000000000000000b
; ---- Queen (5)
dw 0100001001000010b
dw 0110011111100110b
dw 0111011111101110b
dw 0011111111111100b
dw 0011111111111100b
dw 0001111111111000b
dw 0000111111110000b
dw 0000111111110000b
dw 0000011111100000b
dw 0000011111100000b
dw 0000111111110000b
dw 0001111111111000b
dw 0011111111111100b
dw 0111111111111110b
dw 0111111111111110b
dw 0000000000000000b
; ---- King (6)
dw 0000000110000000b
dw 0000011111100000b
dw 0000000110000000b
dw 0000001111000000b
dw 0001111111111000b
dw 0011111111111100b
dw 0011111111111100b
dw 0001111111111000b
dw 0000111111110000b
dw 0000011111100000b
dw 0000111111110000b
dw 0001111111111000b
dw 0011111111111100b
dw 0111111111111110b
dw 0111111111111110b
dw 0000000000000000b

; Tiny 5x7 font for coordinates A..H and 1..8 (7 bytes per char, high 5 bits used)
coord_bmp label byte
; A..H
db 01110000b,10001000b,10001000b,11111000b,10001000b,10001000b,10001000b ; A
db 11110000b,10001000b,10001000b,11110000b,10001000b,10001000b,11110000b ; B
db 01110000b,10001000b,10000000b,10000000b,10000000b,10001000b,01110000b ; C
db 11100000b,10010000b,10001000b,10001000b,10001000b,10010000b,11100000b ; D
db 11111000b,10000000b,10000000b,11110000b,10000000b,10000000b,11111000b ; E
db 11111000b,10000000b,10000000b,11110000b,10000000b,10000000b,10000000b ; F
db 01110000b,10001000b,10000000b,10111000b,10001000b,10001000b,01110000b ; G
db 10001000b,10001000b,10001000b,11111000b,10001000b,10001000b,10001000b ; H
; 1..8
db 00100000b,01100000b,00100000b,00100000b,00100000b,00100000b,01110000b ; 1
db 01110000b,10001000b,00001000b,00110000b,01000000b,10000000b,11111000b ; 2
db 11110000b,00001000b,00001000b,01110000b,00001000b,00001000b,11110000b ; 3
db 10010000b,10010000b,10010000b,11111000b,00010000b,00010000b,00010000b ; 4
db 11111000b,10000000b,11110000b,00001000b,00001000b,10001000b,01110000b ; 5
db 01110000b,10000000b,11110000b,10001000b,10001000b,10001000b,01110000b ; 6
db 11111000b,00001000b,00010000b,00100000b,01000000b,01000000b,01000000b ; 7
db 01110000b,10001000b,10001000b,01110000b,10001000b,10001000b,01110000b ; 8

; ----------------------------------------------------------------------------
; Board & Game State
; ----------------------------------------------------------------------------
; 0 = empty, 1..6 = white (P N B R Q K), 9..14 = black (P N B R Q K)
board db 64 dup(0)
legal_map db 64 dup(0)    ; 0=none, 1=quiet, 2=capture/ep, 3=castle

init_row0 db 12,10,11,13,14,11,10,12    ; black back rank
init_row7 db 4,2,3,5,6,3,2,4            ; white back rank

sel_x   db 0FFh
sel_y   db 0FFh
turn    db 0              ; 0 = white, 1 = black

; En passant target square (the skipped square, FFh = none)
ep_x    db 0FFh
ep_y    db 0FFh

; Castling rights bitmask:
; bit 0 (1): WK (h1), bit 1 (2): WQ (a1), bit 2 (4): BK (h8), bit 3 (8): BQ (a8)
castle_flags db 0Fh

halfmove_clk db 0         ; 50-move rule counter (draw at 100)
fullmove_num dw 1

; Last move highlight
last_sx db 0FFh
last_sy db 0FFh
last_dx db 0FFh
last_dy db 0FFh
last_note db '        $'  ; 8-char move notation

; Captured pieces
cap_w     db 16 dup(0)
cap_w_cnt db 0
cap_b     db 16 dup(0)
cap_b_cnt db 0

; Layout constants (8 * 22 = 176 px)
SQ      equ 22
BOARD_X equ 72            ; left panel 0..71, board 72..247, right panel 248..319
BOARD_Y equ 6             ; board 6..181, coords 184..191

col_light equ 7           ; light gray
col_dark  equ 2           ; green
col_sel   equ 14          ; yellow
col_last  equ 3           ; cyan border for last move
col_chk   equ 4           ; red for king in check

tmp_x dw ?
tmp_y dw ?
tmp_c db ?
tmp_o db ?                ; outline color

; ---- move validation
mv_sx    db ?
mv_sy    db ?
mv_dx    db ?
mv_dy    db ?
mv_t     db ?
mv_q     db ?
mv_color db ?
adx      db ?
ady      db ?
sgx      db ?
sgy      db ?

; ---- game status
; 0=normal, 1=check, 2=checkmate, 3=stalemate, 4=50-move, 5=insuff, 6=3-fold
status    db 0
game_over db 0
chk_x     db 0FFh
chk_y     db 0FFh
txt_c     db 15
us_chk    db ?
us_mv     db ?
ic_color  db ?
hl_col    db ?

; ---- legal_move temporaries
lm_sx     db ?
lm_sy     db ?
lm_dx     db ?
lm_dy     db ?
lm_p1     db ?
lm_p2     db ?
lm_col    db ?
lm_res    db ?
lm_ep_rem db ?            ; 1 if EP pawn removed during test
lm_ep_idx dw ?
lm_ep_pc  db ?

; ---- promotion state
promo_pending db 0
promo_sx      db ?
promo_sy      db ?
promo_dx      db ?
promo_dy      db ?

; ---- undo stack (128 plies * 12 bytes = 1536 bytes)
UNDO_MAX  equ 128
UNDO_SIZE equ 12
undo_buf  db UNDO_MAX * UNDO_SIZE dup(0)
undo_sp   dw 0

; ---- threefold repetition hash history
HASH_MAX  equ 256
hash_hist dw HASH_MAX dup(0)
hash_cnt  dw 0

; ---- sound
sound_on  db 1

; ---- AI
ai_mode   db 0            ; 0 = PvP, 1 = PvAI (AI Black), 2 = PvAI (AI White)
ai_color  db 1
seed      dw 1234h
pval      dw 0,100,320,330,500,900,0

; Piece-square bonus table (0..63, symmetric) - encourages center & development
pst_center db 0, 1, 2, 3, 3, 2, 1, 0
           db 1, 2, 4, 5, 5, 4, 2, 1
           db 2, 4, 6, 8, 8, 6, 4, 2
           db 3, 5, 8,10,10, 8, 5, 3
           db 3, 5, 8,10,10, 8, 5, 3
           db 2, 4, 6, 8, 8, 6, 4, 2
           db 1, 2, 4, 5, 5, 4, 2, 1
           db 0, 1, 2, 3, 3, 2, 1, 0

; Root move list for AI (max 128 moves * 4 bytes)
ai_moves  db 512 dup(0)
ai_mcnt   dw 0
ai_bsx    db ?
ai_bsy    db ?
ai_bdx    db ?
ai_bdy    db ?
ai_found  db ?
ai_alpha  dw ?
ai_best   dw ?

; Temp save for 2-ply search (level 1 & level 2)
s1_p1     db ?
s1_p2     db ?
s1_epx    db ?
s1_epy    db ?
s1_cas    db ?
s1_si     dw ?
s1_di     dw ?
s1_flags  db ?
s1_r_si   dw ?
s1_r_di   dw ?
s1_ep_si  dw ?
s1_ep_pc  db ?

s2_p1     db ?
s2_p2     db ?
s2_epx    db ?
s2_epy    db ?
s2_cas    db ?
s2_si     dw ?
s2_di     dw ?
s2_flags  db ?
s2_r_si   dw ?
s2_r_di   dw ?
s2_ep_si  dw ?
s2_ep_pc  db ?

ai_opp_best dw ?
ai_opp_cnt  dw ?
ai_opp_col  db ?

; ---- EXTRA HELL MODE PRO MAX 3000 (5-ply Negamax + Alpha-Beta + MVV-LVA)
HELL_DEPTH  equ 5
MAX_HMOVES  equ 100
hell_mode   db 0          ; 0 = Normal (2-ply), 1 = Extra Hell Mode Pro Max 3000 (5-ply)

; Unsigned Piece-Square Tables (0..50, mirrored for Black via index XOR 56)
pst_pawn db 50,50,50,50,50,50,50,50
         db 35,35,35,40,40,35,35,35
         db 15,15,20,28,28,20,15,15
         db 10,10,15,24,24,15,10,10
         db  5, 8,12,22,22,12, 8, 5
         db  5, 6, 8, 8, 8, 8, 6, 5
         db  8, 8, 8, 0, 0, 8, 8, 8
         db  0, 0, 0, 0, 0, 0, 0, 0

pst_minor db  0, 2, 4, 4, 4, 4, 2, 0
          db  2, 6, 8, 8, 8, 8, 6, 2
          db  4, 8,14,16,16,14, 8, 4
          db  4,10,16,20,20,16,10, 4
          db  4,10,16,20,20,16,10, 4
          db  4, 8,14,16,16,14, 8, 4
          db  2, 6, 8, 8, 8, 8, 6, 2
          db  0, 2, 4, 4, 4, 4, 2, 0

pst_king db  0, 0, 0, 0, 0, 0, 0, 0
         db  0, 0, 0, 0, 0, 0, 0, 0
         db  0, 0, 0, 0, 0, 0, 0, 0
         db  0, 0, 0, 0, 0, 0, 0, 0
         db  0, 0, 0, 0, 0, 0, 0, 0
         db  2, 2, 0, 0, 0, 0, 2, 2
         db 10,10, 5, 0, 0, 5,10,10
         db 15,25,25,10,10,10,25,20

; Per-ply move storage (5 plies * 100 moves * 4 bytes = 2000 bytes)
hell_moves  db HELL_DEPTH * MAX_HMOVES * 4 dup(0)
hell_mscore db HELL_DEPTH * MAX_HMOVES dup(0)
hell_mcnt   dw HELL_DEPTH dup(0)

; Per-ply undo state (5 plies)
h_si     dw HELL_DEPTH dup(0)
h_di     dw HELL_DEPTH dup(0)
h_p1     db HELL_DEPTH dup(0)
h_p2     db HELL_DEPTH dup(0)
h_epx    db HELL_DEPTH dup(0)
h_epy    db HELL_DEPTH dup(0)
h_cas    db HELL_DEPTH dup(0)
h_flg    db HELL_DEPTH dup(0)
h_r_si   dw HELL_DEPTH dup(0)
h_r_di   dw HELL_DEPTH dup(0)
h_ep_si  dw HELL_DEPTH dup(0)
h_ep_pc  db HELL_DEPTH dup(0)

s_hell   db 'META..$'

; Fast move-gen direction tables
kn_dx  db -2,-2,-1,-1, 1, 1, 2, 2
kn_dy  db -1, 1,-2, 2,-2, 2,-1, 1
dir_dx db  1,-1, 0, 0, 1, 1,-1,-1
dir_dy db  0, 0, 1,-1, 1,-1, 1,-1
hell_sbase dw 0
hell_cap_only db 0
hell_cur_ply  db 0

; ---- strings
s_turn   db 'TURN:$'
s_white  db 'WHITE$'
s_black  db 'BLACK$'
s_check  db 'CHECK!$'
s_mate   db 'MATE!$'
s_wins   db 'WINS!$'
s_draw   db 'DRAW!$'
s_nomv   db 'STALE$'
s_50mv   db '50-MOV$'
s_insuf  db 'INSUFF$'
s_3fold  db '3-FOLD$'
s_promo  db 'PROMOTE$'
s_prkey  db 'Q R B N$'
s_cap    db 'CAPT:$'
s_last   db 'LAST:$'
s_mvnum  db 'MV:$'
s_new    db 'R:NEW$'
s_undo   db 'U:UNDO$'
s_snd_on db 'S:SND*$ '
s_snd_of db 'S:SND.$'
s_menu_k db 'M:MENU$'
s_exit   db 'ESC:QT$'
s_think  db 'THINK.$'
s_num    db '000$',0

s_menu  db 13,10
        db '   ========================================',13,10
        db '              CHESS PRO  (x86 ASM)         ',13,10
        db '   ========================================',13,10,13,10
        db '   1 - Player vs Player',13,10
        db '   2 - Normal AI  (You play White)',13,10
        db '   3 - Normal AI  (You play Black)',13,10
        db '   4 - MATRIX OF ETERNALLY TRANSCENDENT ALGORITHMS (White)',13,10
        db '   5 - MATRIX OF ETERNALLY TRANSCENDENT ALGORITHMS (Black)',13,10,13,10
        db '   Rules: Castling, En Passant, Promotion,',13,10
        db '          50-Move, 3-Fold Rep, Insuff. Mat.',13,10,13,10
        db '   Controls: Mouse = select / move',13,10
        db '             U = Undo move   S = Sound on/off',13,10
        db '             R = New game    M = Main menu',13,10
        db '             ESC = Exit',13,10,'$'

.code
main proc
    mov ax, @data
    mov ds, ax
    mov ax, 0A000h
    mov es, ax

show_menu:
    mov ax, 3
    int 10h
    mov dx, offset s_menu
    mov ah, 9
    int 21h
menu_key:
    mov ah, 0
    int 16h
    cmp al, '1'
    je pick_pvp
    cmp al, '2'
    je pick_ai_w
    cmp al, '3'
    je pick_ai_b
    cmp al, '4'
    je pick_hell_w
    cmp al, '5'
    je pick_hell_b
    cmp al, 27
    je exit_game
    jmp menu_key
pick_pvp:
    mov ai_mode, 0
    mov hell_mode, 0
    jmp start_game
pick_ai_w:
    mov ai_mode, 1
    mov ai_color, 1
    mov hell_mode, 0
    jmp start_game
pick_ai_b:
    mov ai_mode, 2
    mov ai_color, 0
    mov hell_mode, 0
    jmp start_game
pick_hell_w:
    mov ai_mode, 1
    mov ai_color, 1
    mov hell_mode, 1
    jmp start_game
pick_hell_b:
    mov ai_mode, 2
    mov ai_color, 0
    mov hell_mode, 1

start_game:
    mov ax, 13h
    int 10h
    mov ax, 0
    int 33h
    mov ax, 1
    int 33h

    call new_game

    ; If AI plays White, make first move immediately
    cmp ai_mode, 2
    jne game_loop
    call ai_move

game_loop:
    mov ah, 1
    int 16h
    jz check_mouse
    mov ah, 0
    int 16h

    ; If promotion picker is active, handle Q/R/B/N/1-4
    cmp promo_pending, 0
    je normal_keys
    call handle_promo_key
    jmp check_mouse

normal_keys:
    cmp al, 27
    je exit_game
    cmp al, 'r'
    je do_restart
    cmp al, 'R'
    je do_restart
    cmp al, 'm'
    je show_menu
    cmp al, 'M'
    je show_menu
    cmp al, 'u'
    je do_undo
    cmp al, 'U'
    je do_undo
    cmp al, 's'
    je do_sound
    cmp al, 'S'
    je do_sound
    jmp check_mouse

do_restart:
    call new_game
    cmp ai_mode, 2
    jne check_mouse
    call ai_move
    jmp check_mouse

do_undo:
    call undo_action
    jmp check_mouse

do_sound:
    xor sound_on, 1
    mov ax, 2
    int 33h
    call draw_status
    mov ax, 1
    int 33h
    jmp check_mouse

check_mouse:
    mov ax, 3
    int 33h                 ; BX=buttons, CX=x (0..639), DX=y (0..199)
    test bx, 1
    jz game_loop

    add seed, cx
    add seed, dx
    shr cx, 1               ; CX = 0..319

    ; If promotion picker is open, check clicks on left panel promo boxes
    cmp promo_pending, 0
    je chk_board_click
    call handle_promo_click
    jmp wait_release

chk_board_click:
    sub cx, BOARD_X
    jl wait_release
    sub dx, BOARD_Y
    jl wait_release
    mov ax, cx
    mov bl, SQ
    div bl
    cmp al, 8
    jae wait_release
    mov cl, al
    mov ax, dx
    div bl
    cmp al, 8
    jae wait_release
    mov ch, al              ; CL=col, CH=row

    call handle_click

wait_release:
    mov ax, 3
    int 33h
    test bx, 1
    jnz wait_release
    jmp game_loop

exit_game:
    mov ax, 3
    int 10h
    mov ax, 4C00h
    int 21h
main endp

; ============================================================================
; Sound Effects (PC Speaker)
; ============================================================================
; AX = frequency divisor (1193180 / Hz), CX = duration loop count
play_tone proc
    cmp sound_on, 0
    je pt_ret
    push ax
    push bx
    push cx
    mov bx, ax
    mov al, 0B6h
    out 43h, al
    mov ax, bx
    out 42h, al
    mov al, ah
    out 42h, al
    in al, 61h
    or al, 3
    out 61h, al
pt_wait:
    push cx
    mov cx, 600
pt_in:
    loop pt_in
    pop cx
    loop pt_wait
    in al, 61h
    and al, 0FCh
    out 61h, al
    pop cx
    pop bx
    pop ax
pt_ret:
    ret
play_tone endp

snd_move proc
    mov ax, 1500
    mov cx, 4
    call play_tone
    ret
snd_move endp

snd_capture proc
    mov ax, 900
    mov cx, 6
    call play_tone
    ret
snd_capture endp

snd_check proc
    mov ax, 650
    mov cx, 8
    call play_tone
    mov ax, 500
    mov cx, 8
    call play_tone
    ret
snd_check endp

snd_mate proc
    mov ax, 800
    mov cx, 10
    call play_tone
    mov ax, 1000
    mov cx, 10
    call play_tone
    mov ax, 1300
    mov cx, 15
    call play_tone
    ret
snd_mate endp

; ============================================================================
; Board Initialization & New Game
; ============================================================================
init_board proc
    push ax
    push cx
    push si
    push di
    push es

    push ds
    pop es
    cld

    mov si, offset init_row0
    mov di, offset board
    mov cx, 8
    rep movsb
    mov cx, 8
    mov al, 9
    rep stosb
    add di, 32
    mov cx, 8
    mov al, 1
    rep stosb
    mov si, offset init_row7
    mov cx, 8
    rep movsb

    pop es
    pop di
    pop si
    pop cx
    pop ax
    ret
init_board endp

clear_legal_map proc
    push ax
    push cx
    push di
    push es
    push ds
    pop es
    cld
    mov di, offset legal_map
    mov cx, 64
    xor al, al
    rep stosb
    pop es
    pop di
    pop cx
    pop ax
    ret
clear_legal_map endp

new_game proc
    push ax
    push cx
    push di
    push es

    push ds
    pop es
    cld
    mov di, offset board
    mov cx, 64
    xor al, al
    rep stosb
    pop es

    call init_board
    call clear_legal_map
    mov sel_x, 0FFh
    mov sel_y, 0FFh
    mov turn, 0
    mov ep_x, 0FFh
    mov ep_y, 0FFh
    mov castle_flags, 0Fh
    mov halfmove_clk, 0
    mov fullmove_num, 1
    mov last_sx, 0FFh
    mov last_sy, 0FFh
    mov last_dx, 0FFh
    mov last_dy, 0FFh
    mov cap_w_cnt, 0
    mov cap_b_cnt, 0
    mov status, 0
    mov game_over, 0
    mov chk_x, 0FFh
    mov chk_y, 0FFh
    mov promo_pending, 0
    mov undo_sp, 0
    mov hash_cnt, 0

    ; Clear last_note
    mov di, offset last_note
    mov cx, 8
ng_clr_note:
    mov byte ptr [di], ' '
    inc di
    loop ng_clr_note

    ; Record initial position hash
    call record_hash
    call draw_all

    pop di
    pop cx
    pop ax
    ret
new_game endp

; ============================================================================
; Hash & Threefold Repetition
; ============================================================================
compute_hash proc
    push bx
    push cx
    push si
    mov ax, 5A3Ch
    xor si, si
ch_loop:
    mov bl, board[si]
    xor bh, bh
    add ax, bx
    rol ax, 1
    rol ax, 1
    rol ax, 1
    xor ax, si
    inc si
    cmp si, 64
    jb ch_loop
    mov bl, turn
    xor bh, bh
    xor ax, bx
    rol ax, 1
    mov bl, castle_flags
    xor ax, bx
    rol ax, 1
    mov bl, ep_x
    xor ax, bx
    pop si
    pop cx
    pop bx
    ret
compute_hash endp

record_hash proc
    push ax
    push bx
    push si
    mov si, hash_cnt
    cmp si, HASH_MAX
    jae rh_done
    call compute_hash
    shl si, 1
    mov hash_hist[si], ax
    inc hash_cnt
rh_done:
    pop si
    pop bx
    pop ax
    ret
record_hash endp

; -> AL = 1 if current position occurred >= 3 times
check_threefold proc
    push bx
    push cx
    push si
    call compute_hash
    mov bx, ax
    xor cx, cx              ; match count
    xor si, si
c3_loop:
    cmp si, hash_cnt
    jae c3_done
    push si
    shl si, 1
    cmp hash_hist[si], bx
    pop si
    jne c3_next
    inc cx
c3_next:
    inc si
    jmp c3_loop
c3_done:
    mov al, 0
    cmp cx, 3
    jb c3_ret
    mov al, 1
c3_ret:
    pop si
    pop cx
    pop bx
    ret
check_threefold endp

; ============================================================================
; Insufficient Material Check -> AL = 1 if draw
; ============================================================================
check_insuff proc
    push bx
    push cx
    push dx
    push si

    xor bx, bx              ; BL = minor count (B/N), BH = bishop square color bitmask
    xor cx, cx              ; CL = any heavy/pawn?
    xor si, si
ci_loop:
    mov al, board[si]
    cmp al, 0
    je ci_next
    and al, 7
    cmp al, 6               ; King
    je ci_next
    cmp al, 1               ; Pawn
    je ci_has_mat
    cmp al, 4               ; Rook
    je ci_has_mat
    cmp al, 5               ; Queen
    je ci_has_mat
    ; Minor piece (2=Knight, 3=Bishop)
    inc bl
    cmp al, 3
    jne ci_next
    ; Bishop square color: ((row + col) & 1) -> bit 0 or bit 1 in BH
    mov ax, si
    and al, 7
    mov dx, si
    shr dl, 1
    shr dl, 1
    shr dl, 1
    add al, dl
    test al, 1
    jz ci_b_light
    or bh, 2
    jmp ci_next
ci_b_light:
    or bh, 1
    jmp ci_next
ci_has_mat:
    mov cl, 1
    jmp ci_no
ci_next:
    inc si
    cmp si, 64
    jb ci_loop

    cmp cl, 0
    jne ci_no
    cmp bl, 1
    jbe ci_yes              ; K vs K, K+N vs K, K+B vs K
    ; K+B vs K+B on same color? (no knights, and BH != 3)
    ; Check if any knight exists? If bl == 2 and only bishops on same color:
    ; Simpler: if bl == 2 and bh != 3 and bh != 0 -> could be B+N, so check if 2 bishops!
    jmp ci_no
ci_yes:
    mov al, 1
    jmp ci_end
ci_no:
    mov al, 0
ci_end:
    pop si
    pop dx
    pop cx
    pop bx
    ret
check_insuff endp

; ============================================================================
; Legal Move Map for Selected Piece
; ============================================================================
compute_legal_map proc
    push ax
    push bx
    push cx
    push si

    call clear_legal_map
    cmp sel_x, 0FFh
    je clm_done

    xor si, si
clm_loop:
    mov al, sel_x
    mov mv_sx, al
    mov al, sel_y
    mov mv_sy, al
    mov ax, si
    and al, 7
    mov mv_dx, al
    mov ax, si
    mov cl, 3
    shr ax, cl
    mov mv_dy, al

    call legal_move
    cmp al, 0
    je clm_next

    ; Determine highlight type: 1=quiet, 2=capture/ep, 3=castle
    mov bl, mv_sx
    mov bh, mv_sy
    call board_at
    and al, 7
    cmp al, 6               ; King?
    jne clm_chk_ep
    mov al, mv_dx
    sub al, mv_sx
    cmp al, 2
    je clm_castle
    cmp al, 0FEh            ; -2
    je clm_castle
clm_chk_ep:
    mov bl, mv_dx
    mov bh, mv_dy
    call board_at
    cmp al, 0
    jne clm_cap
    ; Check if pawn diagonal (en passant)
    mov bl, mv_sx
    mov bh, mv_sy
    call board_at
    and al, 7
    cmp al, 1
    jne clm_quiet
    mov al, mv_dx
    cmp al, mv_sx
    jne clm_cap
clm_quiet:
    mov legal_map[si], 1
    jmp clm_next
clm_cap:
    mov legal_map[si], 2
    jmp clm_next
clm_castle:
    mov legal_map[si], 3
clm_next:
    inc si
    cmp si, 64
    jb clm_loop
clm_done:
    pop si
    pop cx
    pop bx
    pop ax
    ret
compute_legal_map endp

; ============================================================================
; Click & Promotion Handlers
; ============================================================================
; CL = col, CH = row
handle_click proc
    push ax
    push bx
    push si

    cmp game_over, 0
    jne hc_done
    cmp promo_pending, 0
    jne hc_done

    mov al, ch
    mov bl, 8
    mul bl
    add al, cl
    xor ah, ah
    mov si, ax

    cmp sel_x, 0FFh
    jne do_move

    mov al, board[si]
    call is_own
    cmp al, 0
    je hc_done
do_select:
    mov sel_x, cl
    mov sel_y, ch
    call compute_legal_map
    call draw_all
    jmp hc_done

do_move:
    cmp cl, sel_x
    jne mv_chk
    cmp ch, sel_y
    jne mv_chk
    mov sel_x, 0FFh
    call clear_legal_map
    call draw_all
    jmp hc_done

mv_chk:
    mov al, board[si]
    call is_own
    cmp al, 0
    jne do_select

    mov al, sel_x
    mov mv_sx, al
    mov al, sel_y
    mov mv_sy, al
    mov mv_dx, cl
    mov mv_dy, ch
    call legal_move
    cmp al, 0
    je hc_done

    ; Check if this move is a pawn promotion
    mov bl, sel_x
    mov bh, sel_y
    call board_at
    cmp al, 1
    jne hc_chk_bp
    cmp ch, 0
    je hc_need_promo
    jmp hc_exec
hc_chk_bp:
    cmp al, 9
    jne hc_exec
    cmp ch, 7
    jne hc_exec

hc_need_promo:
    mov al, sel_x
    mov promo_sx, al
    mov al, sel_y
    mov promo_sy, al
    mov promo_dx, cl
    mov promo_dy, ch
    mov promo_pending, 1
    mov sel_x, 0FFh
    call clear_legal_map
    call draw_all
    jmp hc_done

hc_exec:
    mov al, sel_x
    mov mv_sx, al
    mov al, sel_y
    mov mv_sy, al
    mov mv_dx, cl
    mov mv_dy, ch
    mov al, 0               ; no promotion override
    call execute_move

    ; AI response if PvAI and game not over
    cmp ai_mode, 0
    je hc_done
    cmp game_over, 0
    jne hc_done
    mov al, turn
    cmp al, ai_color
    jne hc_done
    call ai_move

hc_done:
    pop si
    pop bx
    pop ax
    ret
handle_click endp

; AL = key pressed during promo_pending
handle_promo_key proc
    push bx
    mov bl, 0
    cmp al, 'q'
    je hpk_q
    cmp al, 'Q'
    je hpk_q
    cmp al, '1'
    je hpk_q
    cmp al, 'r'
    je hpk_r
    cmp al, 'R'
    je hpk_r
    cmp al, '2'
    je hpk_r
    cmp al, 'b'
    je hpk_b
    cmp al, 'B'
    je hpk_b
    cmp al, '3'
    je hpk_b
    cmp al, 'n'
    je hpk_n
    cmp al, 'N'
    je hpk_n
    cmp al, '4'
    je hpk_n
    jmp hpk_done
hpk_q:
    mov bl, 5
    jmp hpk_apply
hpk_r:
    mov bl, 4
    jmp hpk_apply
hpk_b:
    mov bl, 3
    jmp hpk_apply
hpk_n:
    mov bl, 2
hpk_apply:
    mov promo_pending, 0
    mov al, promo_sx
    mov mv_sx, al
    mov al, promo_sy
    mov mv_sy, al
    mov al, promo_dx
    mov mv_dx, al
    mov al, promo_dy
    mov mv_dy, al
    mov al, bl
    call execute_move

    cmp ai_mode, 0
    je hpk_done
    cmp game_over, 0
    jne hpk_done
    mov al, turn
    cmp al, ai_color
    jne hpk_done
    call ai_move
hpk_done:
    pop bx
    ret
handle_promo_key endp

; CX = x (0..319), DX = y (0..199) during promo_pending
; Left panel promo boxes at:
; Q: x=8..29, y=96..117 | R: x=34..55, y=96..117
; B: x=8..29, y=120..141 | N: x=34..55, y=120..141
handle_promo_click proc
    push ax
    cmp cx, 8
    jb hpc_done
    cmp cx, 55
    ja hpc_done
    cmp dx, 96
    jb hpc_done
    cmp dx, 141
    ja hpc_done

    cmp dx, 118
    jb hpc_top
    cmp cx, 32
    jb hpc_b
    mov al, 'n'
    call handle_promo_key
    jmp hpc_done
hpc_b:
    mov al, 'b'
    call handle_promo_key
    jmp hpc_done
hpc_top:
    cmp cx, 32
    jb hpc_q
    mov al, 'r'
    call handle_promo_key
    jmp hpc_done
hpc_q:
    mov al, 'q'
    call handle_promo_key
hpc_done:
    pop ax
    ret
handle_promo_click endp

; ============================================================================
; Execute Move (Updates board, EP, Castling, Undo, Captures, Notation, Status)
; Inputs: mv_sx, mv_sy, mv_dx, mv_dy, AL = promo piece type (0 or 2..5)
; ============================================================================
execute_move proc
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    mov ah, al              ; AH = promo type (0 or 2..5)
    push ax                 ; save promo type

    ; Compute SI = src index, DI = dst index
    mov al, mv_sy
    shl al, 1
    shl al, 1
    shl al, 1
    add al, mv_sx
    xor ah, ah
    mov si, ax

    mov al, mv_dy
    shl al, 1
    shl al, 1
    shl al, 1
    add al, mv_dx
    xor ah, ah
    mov di, ax

    mov al, board[si]       ; moving piece
    mov bl, board[di]       ; dest piece
    xor bh, bh              ; BH = special flags (bit0=EP, bit1=CK, bit2=CQ, bit3=promo)

    ; Check En Passant capture
    mov cl, al
    and cl, 7
    cmp cl, 1               ; Pawn?
    jne em_chk_castle
    mov cl, mv_dx
    cmp cl, mv_sx
    je em_chk_castle
    cmp bl, 0               ; Diagonal to empty square -> EP!
    jne em_chk_castle
    or bh, 1                ; flag EP
    ; Captured pawn is at (mv_dx, mv_sy)
    push ax
    mov al, mv_sy
    shl al, 1
    shl al, 1
    shl al, 1
    add al, mv_dx
    xor ah, ah
    push si
    mov si, ax
    mov bl, board[si]       ; BL = captured pawn
    mov board[si], 0        ; remove EP pawn
    pop si
    pop ax
    jmp em_push_undo

em_chk_castle:
    cmp cl, 6               ; King?
    jne em_push_undo
    mov cl, mv_dx
    sub cl, mv_sx
    cmp cl, 2
    je em_ck
    cmp cl, 0FEh            ; -2
    je em_cq
    jmp em_push_undo
em_ck:
    or bh, 2                ; Kingside castle
    jmp em_push_undo
em_cq:
    or bh, 4                ; Queenside castle

em_push_undo:
    pop cx                  ; CH = promo type
    push cx
    cmp ch, 0
    je em_no_pr_flg
    or bh, 8                ; flag promo
em_no_pr_flg:
    ; Push onto undo stack if room
    mov dx, undo_sp
    cmp dx, UNDO_MAX
    jae em_skip_undo
    push ax
    push bx
    push si
    mov ax, dx
    mov cl, UNDO_SIZE
    mul cl
    mov si, ax
    mov cl, mv_sx
    mov undo_buf[si+0], cl
    mov cl, mv_sy
    mov undo_buf[si+1], cl
    mov cl, mv_dx
    mov undo_buf[si+2], cl
    mov cl, mv_dy
    mov undo_buf[si+3], cl
    pop dx                  ; DX = board src index
    pop bx                  ; BL = captured piece, BH = flags
    pop ax                  ; AL = moving piece
    mov undo_buf[si+4], al
    mov undo_buf[si+5], bl
    mov undo_buf[si+6], bh
    mov cl, ep_x
    mov undo_buf[si+7], cl
    mov cl, ep_y
    mov undo_buf[si+8], cl
    mov cl, castle_flags
    mov undo_buf[si+9], cl
    mov cl, halfmove_clk
    mov undo_buf[si+10], cl
    mov cl, last_sx
    mov undo_buf[si+11], cl
    inc undo_sp
    mov si, dx              ; restore SI = src index
em_skip_undo:

    ; Record captured piece for UI
    cmp bl, 0
    je em_no_cap_ui
    cmp bl, 9
    jae em_cap_blk
    ; White piece captured
    push si
    mov cl, cap_w_cnt
    xor ch, ch
    mov si, cx
    cmp si, 16
    jae em_cap_w_full
    mov cap_w[si], bl
    inc cap_w_cnt
em_cap_w_full:
    pop si
    jmp em_no_cap_ui
em_cap_blk:
    push si
    mov cl, cap_b_cnt
    xor ch, ch
    mov si, cx
    cmp si, 16
    jae em_cap_b_full
    mov cap_b[si], bl
    inc cap_b_cnt
em_cap_b_full:
    pop si
em_no_cap_ui:

    ; Halfmove clock: reset on pawn move or capture
    mov cl, al
    and cl, 7
    cmp cl, 1
    je em_reset_hm
    cmp bl, 0
    jne em_reset_hm
    inc halfmove_clk
    jmp em_hm_done
em_reset_hm:
    mov halfmove_clk, 0
em_hm_done:

    ; Clear old EP, set new EP if double pawn push
    mov ep_x, 0FFh
    mov ep_y, 0FFh
    cmp cl, 1               ; Pawn?
    jne em_update_cas
    mov cl, mv_dy
    sub cl, mv_sy
    cmp cl, 2
    je em_set_ep_b
    cmp cl, 0FEh            ; -2
    je em_set_ep_w
    jmp em_update_cas
em_set_ep_w:
    mov cl, mv_dx
    mov ep_x, cl
    mov cl, mv_sy
    dec cl
    mov ep_y, cl
    jmp em_update_cas
em_set_ep_b:
    mov cl, mv_dx
    mov ep_x, cl
    mov cl, mv_sy
    inc cl
    mov ep_y, cl

em_update_cas:
    ; Update castling flags based on src/dst squares
    ; White King (4,7) -> clear bits 0,1
    cmp mv_sy, 7
    jne em_cas_b
    cmp mv_sx, 4
    jne em_cas_wr1
    and castle_flags, 0FCh
em_cas_wr1:
    cmp mv_sx, 7
    jne em_cas_wr2
    and castle_flags, 0FEh
em_cas_wr2:
    cmp mv_sx, 0
    jne em_cas_b
    and castle_flags, 0FDh
em_cas_b:
    ; Black King (4,0) -> clear bits 2,3
    cmp mv_sy, 0
    jne em_cas_dst
    cmp mv_sx, 4
    jne em_cas_br1
    and castle_flags, 0F3h
em_cas_br1:
    cmp mv_sx, 7
    jne em_cas_br2
    and castle_flags, 0FBh
em_cas_br2:
    cmp mv_sx, 0
    jne em_cas_dst
    and castle_flags, 0F7h

em_cas_dst:
    ; Also if rook corner is captured
    cmp mv_dy, 7
    jne em_cas_dst_b
    cmp mv_dx, 7
    jne em_cas_dw2
    and castle_flags, 0FEh
em_cas_dw2:
    cmp mv_dx, 0
    jne em_cas_dst_b
    and castle_flags, 0FDh
em_cas_dst_b:
    cmp mv_dy, 0
    jne em_move_pieces
    cmp mv_dx, 7
    jne em_cas_db2
    and castle_flags, 0FBh
em_cas_db2:
    cmp mv_dx, 0
    jne em_move_pieces
    and castle_flags, 0F7h

em_move_pieces:
    ; Move piece from SI to DI
    mov board[si], 0
    pop cx                  ; CH = promo type
    cmp ch, 0
    je em_no_promo
    cmp al, 9
    jae em_promo_blk
    mov al, ch
    jmp em_place
em_promo_blk:
    mov al, ch
    add al, 8
    jmp em_place
em_no_promo:
em_place:
    mov board[di], al

    ; If castling, move the rook too
    test bh, 2
    jz em_chk_cq_mv
    ; Kingside: col 7 -> col 5 on mv_sy
    push ax
    mov al, mv_sy
    shl al, 1
    shl al, 1
    shl al, 1
    add al, 7
    xor ah, ah
    mov si, ax
    mov cl, board[si]
    mov board[si], 0
    sub si, 2               ; col 5
    mov board[si], cl
    pop ax
    jmp em_after_mv
em_chk_cq_mv:
    test bh, 4
    jz em_after_mv
    ; Queenside: col 0 -> col 3 on mv_sy
    push ax
    mov al, mv_sy
    shl al, 1
    shl al, 1
    shl al, 1
    xor ah, ah
    mov si, ax
    mov cl, board[si]
    mov board[si], 0
    add si, 3               ; col 3
    mov board[si], cl
    pop ax

em_after_mv:
    ; Update last move & notation
    mov al, mv_sx
    mov last_sx, al
    mov al, mv_sy
    mov last_sy, al
    mov al, mv_dx
    mov last_dx, al
    mov al, mv_dy
    mov last_dy, al
    call format_last_note

    ; Increment fullmove_num after Black moves
    cmp turn, 1
    jne em_sw_turn
    inc fullmove_num
em_sw_turn:
    mov sel_x, 0FFh
    call clear_legal_map
    xor turn, 1
    call record_hash
    call update_status
    call draw_all

    ; Play appropriate sound
    cmp status, 2
    je em_snd_m
    cmp status, 1
    je em_snd_c
    cmp bl, 0
    jne em_snd_cap
    call snd_move
    jmp em_done
em_snd_cap:
    call snd_capture
    jmp em_done
em_snd_c:
    call snd_check
    jmp em_done
em_snd_m:
    call snd_mate

em_done:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
execute_move endp

; Format last_note (e.g. 'E2-E4   ', 'O-O     ', 'E5XD6 EP')
; Uses mv_sx, mv_sy, mv_dx, mv_dy, BL=captured, BH=flags
format_last_note proc
    push ax
    push cx
    push si
    mov si, offset last_note
    mov cx, 8
fln_clr:
    mov byte ptr [si], ' '
    inc si
    loop fln_clr

    test bh, 2
    jz fln_chk_q
    mov last_note[0], 'O'
    mov last_note[1], '-'
    mov last_note[2], 'O'
    jmp fln_done
fln_chk_q:
    test bh, 4
    jz fln_norm
    mov last_note[0], 'O'
    mov last_note[1], '-'
    mov last_note[2], 'O'
    mov last_note[3], '-'
    mov last_note[4], 'O'
    jmp fln_done
fln_norm:
    mov al, mv_sx
    add al, 'A'
    mov last_note[0], al
    mov al, '8'
    sub al, mv_sy
    mov last_note[1], al
    mov last_note[2], '-'
    cmp bl, 0
    je fln_sep_ok
    mov last_note[2], 'X'
fln_sep_ok:
    mov al, mv_dx
    add al, 'A'
    mov last_note[3], al
    mov al, '8'
    sub al, mv_dy
    mov last_note[4], al
    test bh, 1
    jz fln_done
    mov last_note[6], 'E'
    mov last_note[7], 'P'
fln_done:
    pop si
    pop cx
    pop ax
    ret
format_last_note endp

; ============================================================================
; Undo Move (1 ply in PvP, 2 plies in PvAI when it's human's turn)
; ============================================================================
undo_one_ply proc
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    cmp undo_sp, 0
    je uop_done

    dec undo_sp
    mov ax, undo_sp
    mov cl, UNDO_SIZE
    mul cl
    mov si, ax

    mov cl, undo_buf[si+0]  ; sx
    mov ch, undo_buf[si+1]  ; sy
    mov dl, undo_buf[si+2]  ; dx
    mov dh, undo_buf[si+3]  ; dy
    mov al, undo_buf[si+4]  ; moved piece
    mov bl, undo_buf[si+5]  ; captured piece
    mov bh, undo_buf[si+6]  ; flags
    push ax
    mov al, undo_buf[si+7]
    mov ep_x, al
    mov al, undo_buf[si+8]
    mov ep_y, al
    mov al, undo_buf[si+9]
    mov castle_flags, al
    mov al, undo_buf[si+10]
    mov halfmove_clk, al
    pop ax

    ; Compute board indices
    push ax
    mov al, ch
    shl al, 1
    shl al, 1
    shl al, 1
    add al, cl
    xor ah, ah
    mov si, ax              ; SI = src
    mov al, dh
    shl al, 1
    shl al, 1
    shl al, 1
    add al, dl
    xor ah, ah
    mov di, ax              ; DI = dst
    pop ax

    mov board[si], al
    test bh, 1              ; Was EP?
    jz uop_norm_cap
    mov board[di], 0
    push ax
    mov al, ch
    shl al, 1
    shl al, 1
    shl al, 1
    add al, dl
    xor ah, ah
    mov si, ax
    mov board[si], bl
    pop ax
    jmp uop_chk_castle
uop_norm_cap:
    mov board[di], bl

uop_chk_castle:
    test bh, 2              ; Kingside castle?
    jz uop_chk_cq
    push ax
    mov al, ch
    shl al, 1
    shl al, 1
    shl al, 1
    add al, 5
    xor ah, ah
    mov si, ax
    mov al, board[si]
    mov board[si], 0
    add si, 2
    mov board[si], al
    pop ax
    jmp uop_cap_cnt
uop_chk_cq:
    test bh, 4              ; Queenside castle?
    jz uop_cap_cnt
    push ax
    mov al, ch
    shl al, 1
    shl al, 1
    shl al, 1
    add al, 3
    xor ah, ah
    mov si, ax
    mov al, board[si]
    mov board[si], 0
    sub si, 3
    mov board[si], al
    pop ax

uop_cap_cnt:
    cmp bl, 0
    je uop_turn
    cmp bl, 9
    jae uop_dec_b
    cmp cap_w_cnt, 0
    je uop_turn
    dec cap_w_cnt
    jmp uop_turn
uop_dec_b:
    cmp cap_b_cnt, 0
    je uop_turn
    dec cap_b_cnt

uop_turn:
    xor turn, 1
    cmp turn, 1
    jne uop_hash
    cmp fullmove_num, 1
    jbe uop_hash
    dec fullmove_num
uop_hash:
    cmp hash_cnt, 1
    jbe uop_done
    dec hash_cnt
uop_done:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
undo_one_ply endp

undo_action proc
    cmp undo_sp, 0
    je ua_done
    cmp ai_mode, 0
    je ua_pvp
    ; In PvAI, undo 2 plies if possible (so it's human's turn again)
    cmp undo_sp, 2
    jb ua_done
    call undo_one_ply
    call undo_one_ply
    jmp ua_refresh
ua_pvp:
    call undo_one_ply
ua_refresh:
    mov last_sx, 0FFh
    mov last_sy, 0FFh
    mov last_dx, 0FFh
    mov last_dy, 0FFh
    mov sel_x, 0FFh
    mov game_over, 0
    mov promo_pending, 0
    call clear_legal_map
    call update_status
    call draw_all
ua_done:
    ret
undo_action endp

; ============================================================================
; Drawing Routines (VGA Mode 13h: 320x200)
; ============================================================================
draw_all proc
    mov ax, 2
    int 33h                 ; hide mouse

    mov ch, 0
row_loop:
    mov cl, 0
col_loop:
    call draw_square
    inc cl
    cmp cl, 8
    jb col_loop
    inc ch
    cmp ch, 8
    jb row_loop

    call draw_coords
    call draw_status
    call draw_right_panel

    mov ax, 1
    int 33h                 ; show mouse
    ret
draw_all endp

; Draw A-H below board and 8-1 to the left of board
draw_coords proc
    push ax
    push bx
    push cx
    push dx
    push si

    ; Files A..H
    mov cl, 0
dc_files:
    xor ah, ah
    mov al, cl
    mov bl, SQ
    mul bl
    add ax, BOARD_X + 8
    mov tmp_x, ax
    mov tmp_y, BOARD_Y + 8*SQ + 4
    mov al, cl              ; index 0..7 in coord_bmp
    mov tmp_c, 7
    call draw_coord_char
    inc cl
    cmp cl, 8
    jb dc_files

    ; Ranks 8..1
    mov ch, 0
dc_ranks:
    mov tmp_x, BOARD_X - 7
    xor ah, ah
    mov al, ch
    mov bl, SQ
    mul bl
    add ax, BOARD_Y + 7
    mov tmp_y, ax
    mov al, 15
    sub al, ch              ; row 0 -> '8' (idx 15), row 7 -> '1' (idx 8)
    mov tmp_c, 7
    call draw_coord_char
    inc ch
    cmp ch, 8
    jb dc_ranks

    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
draw_coords endp

; AL = char index (0..15), tmp_x, tmp_y, tmp_c = color
draw_coord_char proc
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    xor ah, ah
    mov bl, 7
    mul bl
    add ax, offset coord_bmp
    mov si, ax

    mov ax, tmp_y
    mov bx, 320
    mul bx
    add ax, tmp_x
    mov di, ax

    mov dl, tmp_c
    mov cx, 7
dcc_row:
    push cx
    push di
    mov bl, [si]
    inc si
    mov cx, 5
dcc_pix:
    shl bl, 1
    jnc dcc_skip
    mov es:[di], dl
dcc_skip:
    inc di
    loop dcc_pix
    pop di
    add di, 320
    pop cx
    loop dcc_row

    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
draw_coord_char endp

; CL = col, CH = row : draws square + highlights + piece + legal dot
draw_square proc
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    mov al, cl
    add al, ch
    test al, 1
    jz sq_light
    mov bl, col_dark
    jmp sq_color
sq_light:
    mov bl, col_light
sq_color:
    ; king in check -> red
    cmp cl, chk_x
    jne sq_nochk
    cmp ch, chk_y
    jne sq_nochk
    mov bl, col_chk
sq_nochk:
    ; selected -> yellow
    cmp cl, sel_x
    jne sq_draw
    cmp ch, sel_y
    jne sq_draw
    mov bl, col_sel
sq_draw:
    mov tmp_c, bl

    xor ah, ah
    mov al, cl
    mov dl, SQ
    mul dl
    add ax, BOARD_X
    mov tmp_x, ax

    xor ah, ah
    mov al, ch
    mov dl, SQ
    mul dl
    add ax, BOARD_Y
    mov tmp_y, ax

    ; Fill SQ x SQ rectangle
    mov dx, SQ
fill_rows:
    mov ax, tmp_y
    add ax, SQ
    sub ax, dx
    mov bx, 320
    push dx
    mul bx
    pop dx
    add ax, tmp_x
    mov di, ax
    push cx
    mov cx, SQ
    mov al, tmp_c
    cld
    rep stosb
    pop cx
    dec dx
    jnz fill_rows

    ; Last move highlight border (1px cyan border)
    cmp cl, last_sx
    jne sq_chk_ld
    cmp ch, last_sy
    je sq_draw_border
sq_chk_ld:
    cmp cl, last_dx
    jne sq_no_border
    cmp ch, last_dy
    jne sq_no_border
sq_draw_border:
    call draw_sq_border
sq_no_border:

    ; Square index SI
    mov al, ch
    mov bl, 8
    mul bl
    add al, cl
    xor ah, ah
    mov si, ax

    ; Draw piece if present
    mov al, board[si]
    cmp al, 0
    je sq_chk_legal
    call draw_piece

sq_chk_legal:
    mov al, legal_map[si]
    cmp al, 0
    je sq_end
    call draw_legal_marker

sq_end:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
draw_square endp

; Draws a 1px col_last border inside tmp_x, tmp_y (SQ x SQ)
draw_sq_border proc
    push ax
    push bx
    push cx
    push dx
    push di

    mov ax, tmp_y
    mov bx, 320
    mul bx
    add ax, tmp_x
    mov di, ax
    mov al, col_last
    mov cx, SQ
    cld
    rep stosb               ; top edge

    mov ax, tmp_y
    add ax, SQ - 1
    mov bx, 320
    mul bx
    add ax, tmp_x
    mov di, ax
    mov al, col_last
    mov cx, SQ
    rep stosb               ; bottom edge

    mov ax, tmp_y
    mov bx, 320
    mul bx
    add ax, tmp_x
    mov di, ax
    mov cx, SQ
    mov al, col_last
dsb_sides:
    mov es:[di], al
    mov es:[di + SQ - 1], al
    add di, 320
    loop dsb_sides

    pop di
    pop dx
    pop cx
    pop bx
    pop ax
    ret
draw_sq_border endp

; AL = legal_map value (1=quiet, 2=capture, 3=castle), uses tmp_x, tmp_y
draw_legal_marker proc
    push ax
    push bx
    push cx
    push di

    mov bl, 10              ; bright green for quiet
    cmp al, 2
    jne dlm_chk_cas
    mov bl, 12              ; bright red for capture/EP
    jmp dlm_draw
dlm_chk_cas:
    cmp al, 3
    jne dlm_draw
    mov bl, 11              ; bright cyan for castle
dlm_draw:
    ; Draw a 4x4 dot at center (tmp_x + 9, tmp_y + 9)
    mov ax, tmp_y
    add ax, 9
    mov cx, 320
    mul cx
    add ax, tmp_x
    add ax, 9
    mov di, ax
    mov al, bl
    mov cx, 4
dlm_row:
    mov es:[di], al
    mov es:[di+1], al
    mov es:[di+2], al
    mov es:[di+3], al
    add di, 320
    loop dlm_row

    pop di
    pop cx
    pop bx
    pop ax
    ret
draw_legal_marker endp

; AL = piece code (1..6 white, 9..14 black)
; Draws at (tmp_x+3, tmp_y+3) with a 1px contrasting shadow/outline
draw_piece proc
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    cmp al, 9
    jae dp_black
    mov tmp_c, 15           ; white body
    mov tmp_o, 8            ; dark gray shadow
    jmp dp_col
dp_black:
    mov tmp_c, 0            ; black body
    mov tmp_o, 15           ; white highlight/shadow
dp_col:
    and al, 7
    cmp al, 0
    je dp_done
    cmp al, 6
    ja dp_done
    dec al
    xor ah, ah
    mov cl, 5
    shl ax, cl
    add ax, offset piece_bmp
    mov si, ax

    ; Pass 1: shadow at (+4, +4)
    push si
    mov ax, tmp_y
    add ax, 4
    mov bx, 320
    mul bx
    add ax, tmp_x
    add ax, 4
    mov di, ax
    mov dl, tmp_o
    mov cx, 16
dp_srow:
    push cx
    push di
    mov bx, [si]
    add si, 2
    mov cx, 16
dp_spix:
    shl bx, 1
    jnc dp_sskip
    mov es:[di], dl
dp_sskip:
    inc di
    loop dp_spix
    pop di
    add di, 320
    pop cx
    loop dp_srow
    pop si

    ; Pass 2: main piece at (+3, +3)
    mov ax, tmp_y
    add ax, 3
    mov bx, 320
    mul bx
    add ax, tmp_x
    add ax, 3
    mov di, ax
    mov dl, tmp_c
    mov cx, 16
dp_row:
    push cx
    push di
    mov bx, [si]
    add si, 2
    mov cx, 16
dp_pix:
    shl bx, 1
    jnc dp_skip
    mov es:[di], dl
dp_skip:
    inc di
    loop dp_pix
    pop di
    add di, 320
    pop cx
    loop dp_row

dp_done:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
draw_piece endp

; ============================================================================
; Status Panels (Left & Right)
; ============================================================================
; DH = row, DL = col (text cells), SI = '$'-terminated string, txt_c = color
print_str proc
    push ax
    push bx
    push dx
    push si
    mov ah, 2
    mov bh, 0
    int 10h
ps_loop:
    mov al, [si]
    cmp al, '$'
    je ps_end
    mov ah, 0Eh
    mov bh, 0
    mov bl, txt_c
    int 10h
    inc si
    jmp ps_loop
ps_end:
    pop si
    pop dx
    pop bx
    pop ax
    ret
print_str endp

; AX = number (0..999) -> formats into s_num
fmt_num proc
    push ax
    push bx
    push cx
    push dx
    mov bl, 100
    div bl
    add al, '0'
    mov s_num[0], al
    mov al, ah
    xor ah, ah
    mov bl, 10
    div bl
    add al, '0'
    mov s_num[1], al
    add ah, '0'
    mov s_num[2], ah
    pop dx
    pop cx
    pop bx
    pop ax
    ret
fmt_num endp

draw_status proc
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    ; Clear left panel (64 x 200)
    cld
    xor di, di
    mov dx, 200
cl_row:
    mov cx, 64
    xor al, al
    rep stosb
    add di, 256
    dec dx
    jnz cl_row

    mov dl, 0
    mov txt_c, 7
    mov dh, 1
    mov si, offset s_turn
    call print_str

    mov txt_c, 15
    mov dh, 2
    cmp turn, 0
    jne st_blk
    mov si, offset s_white
    jmp st_pr
st_blk:
    mov si, offset s_black
st_pr:
    call print_str

    ; Move number
    mov txt_c, 7
    mov dh, 4
    mov si, offset s_mvnum
    call print_str
    mov ax, fullmove_num
    call fmt_num
    mov dl, 3
    mov si, offset s_num
    call print_str
    mov dl, 0

    ; Promotion picker if pending
    cmp promo_pending, 0
    je st_chk_status
    mov txt_c, 14
    mov dh, 9
    mov si, offset s_promo
    call print_str
    mov dh, 10
    mov si, offset s_prkey
    call print_str
    call draw_promo_boxes
    jmp st_controls

st_chk_status:
    mov al, status
    cmp al, 0
    je st_controls
    cmp al, 1
    je st_check
    cmp al, 2
    je st_mate
    cmp al, 3
    je st_stale
    cmp al, 4
    je st_50
    cmp al, 5
    je st_insuf

    ; 3-fold
    mov txt_c, 14
    mov dh, 6
    mov si, offset s_draw
    call print_str
    mov dh, 7
    mov si, offset s_3fold
    call print_str
    jmp st_controls

st_insuf:
    mov txt_c, 14
    mov dh, 6
    mov si, offset s_draw
    call print_str
    mov dh, 7
    mov si, offset s_insuf
    call print_str
    jmp st_controls

st_50:
    mov txt_c, 14
    mov dh, 6
    mov si, offset s_draw
    call print_str
    mov dh, 7
    mov si, offset s_50mv
    call print_str
    jmp st_controls

st_stale:
    mov txt_c, 14
    mov dh, 6
    mov si, offset s_draw
    call print_str
    mov dh, 7
    mov si, offset s_nomv
    call print_str
    jmp st_controls

st_check:
    mov txt_c, 12
    mov dh, 6
    mov si, offset s_check
    call print_str
    jmp st_controls

st_mate:
    mov txt_c, 12
    mov dh, 6
    mov si, offset s_mate
    call print_str
    mov txt_c, 14
    mov dh, 8
    cmp turn, 0
    jne st_wwin
    mov si, offset s_black
    jmp st_wp
st_wwin:
    mov si, offset s_white
st_wp:
    call print_str
    mov dh, 9
    mov si, offset s_wins
    call print_str

st_controls:
    mov txt_c, 8
    mov dh, 19
    mov si, offset s_undo
    call print_str
    mov dh, 20
    cmp sound_on, 0
    je st_snd_off
    mov si, offset s_snd_on
    jmp st_snd_pr
st_snd_off:
    mov si, offset s_snd_of
st_snd_pr:
    call print_str
    mov dh, 21
    mov si, offset s_new
    call print_str
    mov dh, 22
    mov si, offset s_menu_k
    call print_str
    mov dh, 23
    mov si, offset s_exit
    call print_str

    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
draw_status endp

; Draw 4 clickable promotion boxes (Q, R, B, N) in left panel
draw_promo_boxes proc
    push ax
    push bx
    push cx
    push dx

    mov bl, 0
    cmp turn, 0
    je dpb_go
    mov bl, 8
dpb_go:
    ; Q at (8, 96)
    mov tmp_x, 8
    mov tmp_y, 96
    call draw_promo_bg
    mov al, 5
    add al, bl
    call draw_piece
    ; R at (34, 96)
    mov tmp_x, 34
    mov tmp_y, 96
    call draw_promo_bg
    mov al, 4
    add al, bl
    call draw_piece
    ; B at (8, 120)
    mov tmp_x, 8
    mov tmp_y, 120
    call draw_promo_bg
    mov al, 3
    add al, bl
    call draw_piece
    ; N at (34, 120)
    mov tmp_x, 34
    mov tmp_y, 120
    call draw_promo_bg
    mov al, 2
    add al, bl
    call draw_piece

    pop dx
    pop cx
    pop bx
    pop ax
    ret
draw_promo_boxes endp

draw_promo_bg proc
    push ax
    push bx
    push cx
    push dx
    push di
    mov dx, 22
dpbg_row:
    mov ax, tmp_y
    add ax, 22
    sub ax, dx
    mov bx, 320
    push dx
    mul bx
    pop dx
    add ax, tmp_x
    mov di, ax
    mov cx, 22
    mov al, 7
    cld
    rep stosb
    dec dx
    jnz dpbg_row
    pop di
    pop dx
    pop cx
    pop bx
    pop ax
    ret
draw_promo_bg endp

; Right panel (x = 248..319, 72px wide, text cols 32..39)
draw_right_panel proc
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    ; Clear right panel (x=248..319, 72px * 200)
    cld
    mov di, 248
    mov dx, 200
crp_row:
    mov cx, 72
    xor al, al
    rep stosb
    add di, 248
    dec dx
    jnz crp_row

    mov dl, 32
    mov txt_c, 7
    mov dh, 1
    mov si, offset s_last
    call print_str

    mov txt_c, 11
    mov dh, 2
    mov si, offset last_note
    call print_str

    mov txt_c, 7
    mov dh, 5
    mov si, offset s_cap
    call print_str

    ; Draw captured black pieces (rows y=52..100, 3 per row)
    xor si, si
drp_capb:
    mov al, cap_b_cnt
    xor ah, ah
    cmp si, ax
    jae drp_capw_start
    mov ax, si
    mov bl, 3
    div bl                  ; AL = row, AH = col
    push ax
    mov al, ah
    mov bl, 22
    mul bl
    add ax, 250
    mov tmp_x, ax
    pop ax
    xor ah, ah
    mov bl, 22
    mul bl
    add ax, 52
    mov tmp_y, ax
    mov al, cap_b[si]
    call draw_piece
    inc si
    jmp drp_capb

drp_capw_start:
    xor si, si
drp_capw:
    mov al, cap_w_cnt
    xor ah, ah
    cmp si, ax
    jae drp_done
    mov ax, si
    mov bl, 3
    div bl
    push ax
    mov al, ah
    mov bl, 22
    mul bl
    add ax, 250
    mov tmp_x, ax
    pop ax
    xor ah, ah
    mov bl, 22
    mul bl
    add ax, 128
    mov tmp_y, ax
    mov al, cap_w[si]
    call draw_piece
    inc si
    jmp drp_capw

drp_done:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
draw_right_panel endp

; ============================================================================
; Chess Rules & Move Validation
; ============================================================================
; AL = piece -> AL = 1 if it belongs to turn
is_own proc
    cmp al, 0
    je io_no
    cmp al, 9
    jae io_black
    cmp turn, 0
    je io_yes
    jmp io_no
io_black:
    cmp turn, 1
    je io_yes
io_no:
    mov al, 0
    ret
io_yes:
    mov al, 1
    ret
is_own endp

; BL = col, BH = row -> AL = piece on that square
board_at proc
    push bx
    push si
    mov al, bh
    shl al, 1
    shl al, 1
    shl al, 1
    add al, bl
    xor ah, ah
    mov si, ax
    mov al, board[si]
    pop si
    pop bx
    ret
board_at endp

; AL = signed diff -> AL = abs, AH = sign (-1, 0, 1)
sign_abs proc
    cmp al, 0
    jg sa_pos
    jl sa_neg
    mov ah, 0
    ret
sa_pos:
    mov ah, 1
    ret
sa_neg:
    mov ah, 0FFh
    neg al
    ret
sign_abs endp

; uses mv_sx, mv_sy, mv_dx, mv_dy -> AL = 1 if pseudo-legal move, else 0
check_move proc
    push bx
    push cx
    push dx

    mov bl, mv_sx
    mov bh, mv_sy
    call board_at
    cmp al, 0
    je cm_bad
    mov ah, al
    and al, 7
    mov mv_t, al
    mov mv_color, 0
    cmp ah, 9
    jb cm_col
    mov mv_color, 1
cm_col:
    mov bl, mv_dx
    mov bh, mv_dy
    call board_at
    mov mv_q, al
    cmp al, 0
    je cm_diff
    cmp al, 9
    jae cm_dblack
    cmp mv_color, 0
    je cm_bad
    jmp cm_diff
cm_dblack:
    cmp mv_color, 1
    je cm_bad

cm_diff:
    mov al, mv_dx
    sub al, mv_sx
    call sign_abs
    mov adx, al
    mov sgx, ah
    mov al, mv_dy
    sub al, mv_sy
    call sign_abs
    mov ady, al
    mov sgy, ah

    mov al, adx
    or al, ady
    jz cm_bad

    mov al, mv_t
    cmp al, 1
    je cm_pawn
    cmp al, 2
    je cm_knight
    cmp al, 3
    je cm_bishop
    cmp al, 4
    je cm_rook
    cmp al, 5
    je cm_queen
    jmp cm_king

; ---------- Pawn (with En Passant!) ----------
cm_pawn:
    cmp mv_color, 0
    jne pw_black
    mov cl, 0FFh
    mov ch, 6
    jmp pw_go
pw_black:
    mov cl, 1
    mov ch, 1
pw_go:
    cmp sgy, cl
    jne cm_bad
    cmp adx, 0
    jne pw_diag
    cmp mv_q, 0
    jne cm_bad
    cmp ady, 1
    je cm_ok
    cmp ady, 2
    jne cm_bad
    mov al, mv_sy
    cmp al, ch
    jne cm_bad
    mov bl, mv_sx
    mov bh, mv_sy
    add bh, cl
    call board_at
    cmp al, 0
    jne cm_bad
    jmp cm_ok
pw_diag:
    cmp adx, 1
    jne cm_bad
    cmp ady, 1
    jne cm_bad
    cmp mv_q, 0
    jne cm_ok               ; normal diagonal capture
    ; Check En Passant!
    mov al, mv_dx
    cmp al, ep_x
    jne cm_bad
    mov al, mv_dy
    cmp al, ep_y
    jne cm_bad
    ; Verify enemy pawn is at (ep_x, mv_sy)
    mov bl, ep_x
    mov bh, mv_sy
    call board_at
    cmp mv_color, 0
    jne pw_ep_blk
    cmp al, 9               ; black pawn
    je cm_ok
    jmp cm_bad
pw_ep_blk:
    cmp al, 1               ; white pawn
    je cm_ok
    jmp cm_bad

; ---------- Knight ----------
cm_knight:
    mov al, adx
    mov ah, ady
    cmp al, 1
    jne kn_2
    cmp ah, 2
    je cm_ok
    jmp cm_bad
kn_2:
    cmp al, 2
    jne cm_bad
    cmp ah, 1
    je cm_ok
    jmp cm_bad

; ---------- Bishop ----------
cm_bishop:
    mov al, adx
    cmp al, ady
    jne cm_bad
    jmp cm_path

; ---------- Rook ----------
cm_rook:
    cmp adx, 0
    je cm_path
    cmp ady, 0
    je cm_path
    jmp cm_bad

; ---------- Queen ----------
cm_queen:
    mov al, adx
    cmp al, ady
    je cm_bishop
    jmp cm_rook

; ---------- King (with Castling!) ----------
cm_king:
    cmp adx, 1
    ja cm_king_castle
    cmp ady, 1
    ja cm_bad
    jmp cm_ok

cm_king_castle:
    cmp ady, 0
    jne cm_bad
    cmp adx, 2
    jne cm_bad
    cmp mv_sx, 4
    jne cm_bad
    cmp mv_color, 0
    jne cm_cas_blk
    cmp mv_sy, 7
    jne cm_bad
    cmp mv_dx, 6
    je cm_cas_wk
    cmp mv_dx, 2
    je cm_cas_wq
    jmp cm_bad
cm_cas_wk:
    test castle_flags, 1
    jz cm_bad
    mov bl, 7
    mov bh, 7
    call board_at
    cmp al, 4
    jne cm_bad
    mov bl, 5
    call board_at
    cmp al, 0
    jne cm_bad
    mov bl, 6
    call board_at
    cmp al, 0
    jne cm_bad
    jmp cm_ok
cm_cas_wq:
    test castle_flags, 2
    jz cm_bad
    mov bl, 0
    mov bh, 7
    call board_at
    cmp al, 4
    jne cm_bad
    mov bl, 1
    call board_at
    cmp al, 0
    jne cm_bad
    mov bl, 2
    call board_at
    cmp al, 0
    jne cm_bad
    mov bl, 3
    call board_at
    cmp al, 0
    jne cm_bad
    jmp cm_ok

cm_cas_blk:
    cmp mv_sy, 0
    jne cm_bad
    cmp mv_dx, 6
    je cm_cas_bk
    cmp mv_dx, 2
    je cm_cas_bq
    jmp cm_bad
cm_cas_bk:
    test castle_flags, 4
    jz cm_bad
    mov bl, 7
    mov bh, 0
    call board_at
    cmp al, 12
    jne cm_bad
    mov bl, 5
    call board_at
    cmp al, 0
    jne cm_bad
    mov bl, 6
    call board_at
    cmp al, 0
    jne cm_bad
    jmp cm_ok
cm_cas_bq:
    test castle_flags, 8
    jz cm_bad
    mov bl, 0
    mov bh, 0
    call board_at
    cmp al, 12
    jne cm_bad
    mov bl, 1
    call board_at
    cmp al, 0
    jne cm_bad
    mov bl, 2
    call board_at
    cmp al, 0
    jne cm_bad
    mov bl, 3
    call board_at
    cmp al, 0
    jne cm_bad
    jmp cm_ok

; ---------- Path clear ----------
cm_path:
    mov bl, mv_sx
    mov bh, mv_sy
pth_loop:
    add bl, sgx
    add bh, sgy
    cmp bl, mv_dx
    jne pth_chk
    cmp bh, mv_dy
    je cm_ok
pth_chk:
    call board_at
    cmp al, 0
    jne cm_bad
    jmp pth_loop

cm_ok:
    mov al, 1
    jmp cm_end
cm_bad:
    mov al, 0
cm_end:
    pop dx
    pop cx
    pop bx
    ret
check_move endp

; AL = color -> BL=col, BH=row of king; AL=1 found
find_king proc
    push cx
    push si
    mov cl, 6
    cmp al, 0
    je fk_go
    mov cl, 14
fk_go:
    xor si, si
fk_loop:
    cmp board[si], cl
    je fk_found
    inc si
    cmp si, 64
    jb fk_loop
    mov al, 0
    jmp fk_end
fk_found:
    mov ax, si
    mov bl, al
    and bl, 7
    mov bh, al
    shr bh, 1
    shr bh, 1
    shr bh, 1
    mov al, 1
fk_end:
    pop si
    pop cx
    ret
find_king endp

; AL = color -> AL = 1 if that color's king is in check
in_check proc
    push bx
    push cx
    push dx
    push si

    mov ic_color, al
    call find_king
    cmp al, 0
    je ic_no
    mov mv_dx, bl
    mov mv_dy, bh

    xor si, si
ic_loop:
    mov al, board[si]
    cmp al, 0
    je ic_next
    cmp al, 9
    jae ic_blk
    cmp ic_color, 0
    je ic_next
    jmp ic_try
ic_blk:
    cmp ic_color, 1
    je ic_next
ic_try:
    mov ax, si
    and al, 7
    mov mv_sx, al
    mov ax, si
    mov cl, 3
    shr ax, cl
    mov mv_sy, al
    call check_move
    cmp al, 1
    je ic_yes
ic_next:
    inc si
    cmp si, 64
    jb ic_loop
ic_no:
    mov al, 0
    jmp ic_end
ic_yes:
    mov al, 1
ic_end:
    pop si
    pop dx
    pop cx
    pop bx
    ret
in_check endp

; uses mv_sx, mv_sy, mv_dx, mv_dy -> AL = 1 if fully legal
legal_move proc
    push bx
    push cx
    push dx
    push si
    push di

    mov al, mv_sx
    mov lm_sx, al
    mov al, mv_sy
    mov lm_sy, al
    mov al, mv_dx
    mov lm_dx, al
    mov al, mv_dy
    mov lm_dy, al

    call check_move
    cmp al, 0
    je lm_end

    mov al, mv_color
    mov lm_col, al

    mov al, lm_sy
    shl al, 1
    shl al, 1
    shl al, 1
    add al, lm_sx
    xor ah, ah
    mov si, ax

    mov al, lm_dy
    shl al, 1
    shl al, 1
    shl al, 1
    add al, lm_dx
    xor ah, ah
    mov di, ax

    mov al, board[si]
    mov lm_p1, al
    mov ah, board[di]
    mov lm_p2, ah
    mov lm_ep_rem, 0

    ; Castling: cannot castle out of check or through check!
    mov bl, al
    and bl, 7
    cmp bl, 6
    jne lm_chk_ep
    mov bl, lm_dx
    sub bl, lm_sx
    cmp bl, 2
    je lm_cas_chk
    cmp bl, 0FEh
    je lm_cas_chk
    jmp lm_try_mv

lm_cas_chk:
    ; 1. Currently in check?
    mov al, lm_col
    call in_check
    cmp al, 0
    jne lm_fail_restore_mv
    ; 2. Pass-through square in check?
    mov al, lm_sx
    add al, lm_dx
    shr al, 1               ; mid_x (5 or 3)
    mov bl, lm_sy
    shl bl, 1
    shl bl, 1
    shl bl, 1
    add bl, al
    xor bh, bh              ; BX = mid square index
    mov al, lm_p1
    mov board[bx], al
    mov board[si], 0
    mov al, lm_col
    call in_check
    mov cl, al
    mov al, lm_p1
    mov board[si], al
    mov board[bx], 0
    cmp cl, 0
    jne lm_fail_restore_mv
    jmp lm_try_mv

lm_chk_ep:
    mov lm_ep_rem, 0
    cmp bl, 1               ; Pawn?
    jne lm_try_mv
    mov bl, lm_dx
    cmp bl, lm_sx
    je lm_try_mv
    cmp lm_p2, 0            ; Diagonal to empty -> EP!
    jne lm_try_mv
    mov lm_ep_rem, 1
    mov al, lm_sy
    shl al, 1
    shl al, 1
    shl al, 1
    add al, lm_dx
    xor ah, ah
    mov bx, ax
    mov lm_ep_idx, bx
    mov al, board[bx]
    mov lm_ep_pc, al
    mov board[bx], 0

lm_try_mv:
    mov al, lm_p1
    mov board[di], al
    mov board[si], 0

    mov al, lm_col
    call in_check
    mov lm_res, al

    ; Undo move
    mov al, lm_p1
    mov board[si], al
    mov al, lm_p2
    mov board[di], al
    cmp lm_ep_rem, 0
    je lm_rest_mv
    mov bx, lm_ep_idx
    mov al, lm_ep_pc
    mov board[bx], al

lm_rest_mv:
    mov al, lm_sx
    mov mv_sx, al
    mov al, lm_sy
    mov mv_sy, al
    mov al, lm_dx
    mov mv_dx, al
    mov al, lm_dy
    mov mv_dy, al

    mov al, 1
    cmp lm_res, 0
    je lm_end
    mov al, 0
    jmp lm_end

lm_fail_restore_mv:
    mov al, lm_sx
    mov mv_sx, al
    mov al, lm_sy
    mov mv_sy, al
    mov al, lm_dx
    mov mv_dx, al
    mov al, lm_dy
    mov mv_dy, al
    mov al, 0

lm_end:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    ret
legal_move endp

; AL = color -> AL = 1 if at least one legal move exists
has_legal_move proc
    push bx
    push cx
    push dx
    push si
    push di

    mov hl_col, al
    xor si, si
hl_src:
    mov al, board[si]
    cmp al, 0
    je hl_nextsrc
    cmp al, 9
    jae hl_isblk
    cmp hl_col, 0
    jne hl_nextsrc
    jmp hl_try
hl_isblk:
    cmp hl_col, 1
    jne hl_nextsrc
hl_try:
    mov ax, si
    and al, 7
    mov mv_sx, al
    mov ax, si
    mov cl, 3
    shr ax, cl
    mov mv_sy, al

    xor di, di
hl_dst:
    cmp di, si
    je hl_nextdst
    mov ax, di
    and al, 7
    mov mv_dx, al
    mov ax, di
    mov cl, 3
    shr ax, cl
    mov mv_dy, al
    call legal_move
    cmp al, 1
    je hl_yes
hl_nextdst:
    inc di
    cmp di, 64
    jb hl_dst
hl_nextsrc:
    inc si
    cmp si, 64
    jb hl_src
    mov al, 0
    jmp hl_end
hl_yes:
    mov al, 1
hl_end:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    ret
has_legal_move endp

; Update check / mate / stalemate / 50-move / insuff / 3-fold
update_status proc
    push ax
    push bx

    mov status, 0
    mov chk_x, 0FFh
    mov chk_y, 0FFh

    mov al, turn
    call in_check
    mov us_chk, al
    mov al, turn
    call has_legal_move
    mov us_mv, al

    cmp us_chk, 0
    je us_nochk
    mov al, turn
    call find_king
    mov chk_x, bl
    mov chk_y, bh
    mov status, 1
    cmp us_mv, 0
    jne us_end
    mov status, 2           ; checkmate
    mov game_over, 1
    jmp us_end

us_nochk:
    cmp us_mv, 0
    jne us_chk_draws
    mov status, 3           ; stalemate
    mov game_over, 1
    jmp us_end

us_chk_draws:
    cmp halfmove_clk, 100
    jb us_chk_insuf
    mov status, 4           ; 50-move
    mov game_over, 1
    jmp us_end

us_chk_insuf:
    call check_insuff
    cmp al, 0
    je us_chk_3fold
    mov status, 5           ; insufficient material
    mov game_over, 1
    jmp us_end

us_chk_3fold:
    call check_threefold
    cmp al, 0
    je us_end
    mov status, 6           ; threefold repetition
    mov game_over, 1

us_end:
    pop bx
    pop ax
    ret
update_status endp

; ============================================================================
; 2-Ply Alpha-Beta AI
; ============================================================================
rnd proc
    push bx
    push dx
    mov ax, seed
    mov bx, 25173
    mul bx
    add ax, 13849
    mov seed, ax
    mov al, ah
    xor ah, ah
    pop dx
    pop bx
    ret
rnd endp

; Static evaluation from ai_color's perspective -> AX = score
eval_board proc
    push bx
    push cx
    push dx
    push si

    xor dx, dx              ; DX = score accumulator
    xor si, si
eb_loop:
    mov al, board[si]
    cmp al, 0
    je eb_next
    mov bl, al
    and bl, 7
    xor bh, bh
    shl bx, 1
    mov cx, pval[bx]        ; CX = material value

    ; Add PST center bonus (small, 0..10, except King in opening)
    cmp bl, 6
    je eb_pst_done
    mov bl, pst_center[si]
    xor bh, bh
    add cx, bx
eb_pst_done:
    ; Is piece ours (ai_color) or opponent's?
    cmp al, 9
    jae eb_is_blk
    cmp ai_color, 0
    je eb_add
    jmp eb_sub
eb_is_blk:
    cmp ai_color, 1
    je eb_add
eb_sub:
    sub dx, cx
    jmp eb_next
eb_add:
    add dx, cx
eb_next:
    inc si
    cmp si, 64
    jb eb_loop

    mov ax, dx
    pop si
    pop dx
    pop cx
    pop bx
    ret
eval_board endp

; Temp move helpers for search (level 1 uses s1_*, level 2 uses s2_*)
; Inputs: mv_sx, mv_sy, mv_dx, mv_dy
make_temp_1 proc
    push ax
    push bx
    push cx
    push si
    push di

    mov al, ep_x
    mov s1_epx, al
    mov al, ep_y
    mov s1_epy, al
    mov al, castle_flags
    mov s1_cas, al

    mov al, mv_sy
    shl al, 1
    shl al, 1
    shl al, 1
    add al, mv_sx
    xor ah, ah
    mov si, ax
    mov s1_si, si

    mov al, mv_dy
    shl al, 1
    shl al, 1
    shl al, 1
    add al, mv_dx
    xor ah, ah
    mov di, ax
    mov s1_di, di

    mov al, board[si]
    mov s1_p1, al
    mov bl, board[di]
    mov s1_p2, bl
    mov s1_flags, 0

    ; EP?
    mov cl, al
    and cl, 7
    cmp cl, 1
    jne mt1_cas
    mov cl, mv_dx
    cmp cl, mv_sx
    je mt1_cas
    cmp bl, 0
    jne mt1_cas
    or s1_flags, 1
    mov al, mv_sy
    shl al, 1
    shl al, 1
    shl al, 1
    add al, mv_dx
    xor ah, ah
    mov bx, ax
    mov s1_ep_si, bx
    mov al, board[bx]
    mov s1_ep_pc, al
    mov board[bx], 0
    jmp mt1_place

mt1_cas:
    cmp cl, 6
    jne mt1_place
    mov cl, mv_dx
    sub cl, mv_sx
    cmp cl, 2
    je mt1_ck
    cmp cl, 0FEh
    je mt1_cq
    jmp mt1_place
mt1_ck:
    or s1_flags, 2
    mov al, mv_sy
    shl al, 1
    shl al, 1
    shl al, 1
    add al, 7
    xor ah, ah
    mov bx, ax
    mov s1_r_si, bx
    sub bx, 2
    mov s1_r_di, bx
    mov cl, board[bx+2]
    mov board[bx+2], 0
    mov board[bx], cl
    jmp mt1_place
mt1_cq:
    or s1_flags, 4
    mov al, mv_sy
    shl al, 1
    shl al, 1
    shl al, 1
    xor ah, ah
    mov bx, ax
    mov s1_r_si, bx
    add bx, 3
    mov s1_r_di, bx
    mov cl, board[bx-3]
    mov board[bx-3], 0
    mov board[bx], cl

mt1_place:
    mov al, s1_p1
    ; Auto-queen for search
    cmp al, 1
    jne mt1_pb
    cmp mv_dy, 0
    jne mt1_put
    mov al, 5
    jmp mt1_put
mt1_pb:
    cmp al, 9
    jne mt1_put
    cmp mv_dy, 7
    jne mt1_put
    mov al, 13
mt1_put:
    mov board[di], al
    mov board[si], 0

    ; Update EP
    mov ep_x, 0FFh
    mov ep_y, 0FFh
    mov al, s1_p1
    and al, 7
    cmp al, 1
    jne mt1_done
    mov al, mv_dy
    sub al, mv_sy
    cmp al, 2
    je mt1_epb
    cmp al, 0FEh
    jne mt1_done
    mov al, mv_dx
    mov ep_x, al
    mov al, mv_sy
    dec al
    mov ep_y, al
    jmp mt1_done
mt1_epb:
    mov al, mv_dx
    mov ep_x, al
    mov al, mv_sy
    inc al
    mov ep_y, al

mt1_done:
    pop di
    pop si
    pop cx
    pop bx
    pop ax
    ret
make_temp_1 endp

undo_temp_1 proc
    push ax
    push bx
    push si
    push di

    mov al, s1_epx
    mov ep_x, al
    mov al, s1_epy
    mov ep_y, al
    mov al, s1_cas
    mov castle_flags, al

    mov si, s1_si
    mov di, s1_di
    mov al, s1_p1
    mov board[si], al
    mov al, s1_p2
    mov board[di], al

    test s1_flags, 1
    jz ut1_cas
    mov bx, s1_ep_si
    mov al, s1_ep_pc
    mov board[bx], al
ut1_cas:
    test s1_flags, 6
    jz ut1_done
    mov si, s1_r_si
    mov di, s1_r_di
    mov al, board[di]
    mov board[si], al
    mov board[di], 0
ut1_done:
    pop di
    pop si
    pop bx
    pop ax
    ret
undo_temp_1 endp

make_temp_2 proc
    push ax
    push bx
    push cx
    push si
    push di

    mov al, mv_sy
    shl al, 1
    shl al, 1
    shl al, 1
    add al, mv_sx
    xor ah, ah
    mov si, ax
    mov s2_si, si

    mov al, mv_dy
    shl al, 1
    shl al, 1
    shl al, 1
    add al, mv_dx
    xor ah, ah
    mov di, ax
    mov s2_di, di

    mov al, board[si]
    mov s2_p1, al
    mov bl, board[di]
    mov s2_p2, bl
    mov s2_flags, 0

    mov cl, al
    and cl, 7
    cmp cl, 1
    jne mt2_place
    mov cl, mv_dx
    cmp cl, mv_sx
    je mt2_place
    cmp bl, 0
    jne mt2_place
    or s2_flags, 1
    mov al, mv_sy
    shl al, 1
    shl al, 1
    shl al, 1
    add al, mv_dx
    xor ah, ah
    mov bx, ax
    mov s2_ep_si, bx
    mov al, board[bx]
    mov s2_ep_pc, al
    mov board[bx], 0

mt2_place:
    mov al, s2_p1
    cmp al, 1
    jne mt2_pb
    cmp mv_dy, 0
    jne mt2_put
    mov al, 5
    jmp mt2_put
mt2_pb:
    cmp al, 9
    jne mt2_put
    cmp mv_dy, 7
    jne mt2_put
    mov al, 13
mt2_put:
    mov board[di], al
    mov board[si], 0

    pop di
    pop si
    pop cx
    pop bx
    pop ax
    ret
make_temp_2 endp

undo_temp_2 proc
    push ax
    push bx
    push si
    push di

    mov si, s2_si
    mov di, s2_di
    mov al, s2_p1
    mov board[si], al
    mov al, s2_p2
    mov board[di], al
    test s2_flags, 1
    jz ut2_done
    mov bx, s2_ep_si
    mov al, s2_ep_pc
    mov board[bx], al
ut2_done:
    pop di
    pop si
    pop bx
    pop ax
    ret
undo_temp_2 endp

; AI searches 2-ply with Alpha-Beta pruning and plays best move
ai_move proc
    cmp hell_mode, 0
    je am_normal_start
    call ai_move_hell
    ret
am_normal_start:
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    ; Show THINK. in left panel
    mov ax, 2
    int 33h
    mov dl, 0
    mov dh, 6
    mov txt_c, 14
    mov si, offset s_think
    call print_str
    mov ax, 1
    int 33h

    mov al, ai_color
    xor al, 1
    mov ai_opp_col, al

    ; 1. Generate all legal root moves (captures first for pruning!)
    mov ai_mcnt, 0
    mov ch, 0               ; pass 0 = captures, pass 1 = quiet
am_gen_pass:
    xor si, si
am_gsrc:
    mov al, board[si]
    cmp al, 0
    je am_gnsrc
    cmp al, 9
    jae am_gblk
    cmp ai_color, 0
    jne am_gnsrc
    jmp am_gtry
am_gblk:
    cmp ai_color, 1
    jne am_gnsrc
am_gtry:
    mov ax, si
    and al, 7
    mov mv_sx, al
    mov ax, si
    mov cl, 3
    shr ax, cl
    mov mv_sy, al

    xor di, di
am_gdst:
    cmp di, si
    je am_gndst
    mov al, board[di]
    cmp ch, 0
    jne am_gquiet
    cmp al, 0
    je am_gndst             ; pass 0 skips quiet
    jmp am_gcheck
am_gquiet:
    cmp al, 0
    jne am_gndst            ; pass 1 skips captures
am_gcheck:
    mov ax, di
    and al, 7
    mov mv_dx, al
    mov ax, di
    mov cl, 3
    shr ax, cl
    mov mv_dy, al
    call legal_move
    cmp al, 0
    je am_gndst

    ; Store move
    mov bx, ai_mcnt
    cmp bx, 128
    jae am_gen_done
    shl bx, 1
    shl bx, 1
    mov al, mv_sx
    mov ai_moves[bx+0], al
    mov al, mv_sy
    mov ai_moves[bx+1], al
    mov al, mv_dx
    mov ai_moves[bx+2], al
    mov al, mv_dy
    mov ai_moves[bx+3], al
    inc ai_mcnt

am_gndst:
    inc di
    cmp di, 64
    jb am_gdst
am_gnsrc:
    inc si
    cmp si, 64
    jb am_gsrc

    inc ch
    cmp ch, 2
    jb am_gen_pass

am_gen_done:
    cmp ai_mcnt, 0
    je am_end

    mov ai_found, 0
    mov ai_alpha, -30000

    xor bx, bx              ; BX = root move index
am_root_loop:
    cmp bx, ai_mcnt
    jae am_play_best

    push bx
    shl bx, 1
    shl bx, 1
    mov al, ai_moves[bx+0]
    mov mv_sx, al
    mov al, ai_moves[bx+1]
    mov mv_sy, al
    mov al, ai_moves[bx+2]
    mov mv_dx, al
    mov al, ai_moves[bx+3]
    mov mv_dy, al
    pop bx

    call make_temp_1

    ; Search opponent's responses (minimizing AI score)
    mov ai_opp_best, 30000
    mov ai_opp_cnt, 0

    xor si, si
am_osrc:
    mov al, board[si]
    cmp al, 0
    je am_onsrc
    cmp al, 9
    jae am_oblk
    cmp ai_opp_col, 0
    jne am_onsrc
    jmp am_otry
am_oblk:
    cmp ai_opp_col, 1
    jne am_onsrc
am_otry:
    mov ax, si
    and al, 7
    mov mv_sx, al
    mov ax, si
    mov cl, 3
    shr ax, cl
    mov mv_sy, al

    xor di, di
am_odst:
    cmp di, si
    je am_ondst
    mov ax, di
    and al, 7
    mov mv_dx, al
    mov ax, di
    mov cl, 3
    shr ax, cl
    mov mv_dy, al
    call legal_move
    cmp al, 0
    je am_ondst

    inc ai_opp_cnt
    call make_temp_2
    call eval_board         ; AX = score
    call undo_temp_2

    cmp ax, ai_opp_best
    jge am_ondst
    mov ai_opp_best, ax
    ; Alpha-beta cutoff!
    cmp ax, ai_alpha
    jle am_cutoff

am_ondst:
    inc di
    cmp di, 64
    jb am_odst
am_onsrc:
    inc si
    cmp si, 64
    jb am_osrc

    ; If opponent had 0 legal moves -> checkmate or stalemate!
    cmp ai_opp_cnt, 0
    jne am_eval_done
    mov al, ai_opp_col
    call in_check
    cmp al, 0
    je am_stalemate_val
    mov ai_opp_best, 20000  ; Checkmate!
    jmp am_eval_done
am_stalemate_val:
    mov ai_opp_best, 0
    jmp am_eval_done

am_cutoff:
am_eval_done:
    call undo_temp_1

    ; Small random tie-breaker (0..3)
    call rnd
    and ax, 3
    add ax, ai_opp_best

    cmp ax, ai_alpha
    jle am_next_root
    mov ai_alpha, ax
    push bx
    shl bx, 1
    shl bx, 1
    mov al, ai_moves[bx+0]
    mov ai_bsx, al
    mov al, ai_moves[bx+1]
    mov ai_bsy, al
    mov al, ai_moves[bx+2]
    mov ai_bdx, al
    mov al, ai_moves[bx+3]
    mov ai_bdy, al
    pop bx
    mov ai_found, 1

am_next_root:
    inc bx
    jmp am_root_loop

am_play_best:
    cmp ai_found, 0
    je am_end
    mov al, ai_bsx
    mov mv_sx, al
    mov al, ai_bsy
    mov mv_sy, al
    mov al, ai_bdx
    mov mv_dx, al
    mov al, ai_bdy
    mov mv_dy, al

    ; Check if AI pawn promotes -> Queen (5)
    mov bl, mv_sx
    mov bh, mv_sy
    call board_at
    mov cl, 0
    cmp al, 1
    jne am_chk_bp
    cmp mv_dy, 0
    jne am_exec
    mov cl, 5
    jmp am_exec
am_chk_bp:
    cmp al, 9
    jne am_exec
    cmp mv_dy, 7
    jne am_exec
    mov cl, 5
am_exec:
    mov al, cl
    call execute_move

am_end:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
ai_move endp

; ============================================================================
; EXTRA HELL MODE PRO MAX 3000 (5-Ply Negamax + Alpha-Beta + MVV-LVA + PST)
; ============================================================================

; AL = color (0=White, 1=Black) -> AX = static weight score from AL's perspective
eval_negamax proc
    push bx
    push cx
    push dx
    push si
    push di

    mov dl, al              ; DL = perspective color (0 or 1)
    xor cx, cx              ; CX = score accumulator (signed)
    xor si, si
en_loop:
    mov al, board[si]
    cmp al, 0
    je en_next

    mov bl, al
    and bl, 7               ; BL = piece type 1..6
    xor bh, bh
    cmp bl, 6
    jne en_mat_tbl
    mov di, 15000           ; King value for pseudo-legal detection
    jmp en_pst_chk
en_mat_tbl:
    push bx
    shl bx, 1
    mov di, pval[bx]        ; DI = material weight
    pop bx
en_pst_chk:

    ; Add Piece-Square Table weight (mirrored via SI xor 56 for Black)
    push si
    cmp al, 9
    jb en_pst_idx
    xor si, 56
en_pst_idx:
    cmp bl, 1
    je en_pst_p
    cmp bl, 2
    je en_pst_m
    cmp bl, 3
    je en_pst_m
    cmp bl, 6
    je en_pst_k
    mov bl, pst_center[si]
    jmp en_pst_add
en_pst_p:
    mov bl, pst_pawn[si]
    jmp en_pst_add
en_pst_m:
    mov bl, pst_minor[si]
    jmp en_pst_add
en_pst_k:
    mov bl, pst_king[si]
en_pst_add:
    pop si
    xor bh, bh
    add di, bx              ; DI = material + positional weight

    ; Add if piece belongs to DL, subtract otherwise
    cmp al, 9
    jae en_is_blk
    cmp dl, 0
    je en_add
    jmp en_sub
en_is_blk:
    cmp dl, 1
    je en_add
en_sub:
    sub cx, di
    jmp en_next
en_add:
    add cx, di
en_next:
    inc si
    cmp si, 64
    jb en_loop

    mov ax, cx
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    ret
eval_negamax endp

; BL = ply (0..4), BH = color (0..1), AL = captures_only (0=all, 1=captures/promo only)
; Fast piece-specific move generator + MVV-LVA sort
; Uses full legal_move at ply 0, fast pseudo-legal at ply >= 1
gen_hell_moves proc
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    mov hell_cap_only, al
    mov hell_cur_ply, bl

    push bx                 ; save BL=ply, BH=color
    xor ah, ah
    mov al, bl
    mov cx, MAX_HMOVES * 4
    mul cx
    mov di, ax              ; DI = base offset in hell_moves
    push di

    xor ah, ah
    mov al, bl
    mov cx, MAX_HMOVES
    mul cx
    mov hell_sbase, ax
    push ax                 ; base offset in hell_mscore

    xor dx, dx              ; DX = move count

    xor si, si              ; SI = src 0..63
ghm_src:
    mov al, board[si]
    cmp al, 0
    je ghm_nsrc
    cmp al, 9
    jae ghm_sblk
    cmp bh, 0
    jne ghm_nsrc
    jmp ghm_stry
ghm_sblk:
    cmp bh, 1
    jne ghm_nsrc
ghm_stry:
    mov ah, al
    and ah, 7               ; AH = piece type 1..6
    push ax                 ; save AL=piece, AH=type
    mov ax, si
    and al, 7
    mov mv_sx, al
    mov ax, si
    mov cl, 3
    shr ax, cl
    mov mv_sy, al
    pop ax                  ; AH = piece type

    cmp ah, 1
    je ghm_pawn
    cmp ah, 2
    je ghm_knight
    cmp ah, 3
    je ghm_bishop
    cmp ah, 4
    je ghm_rook
    cmp ah, 5
    je ghm_queen
    jmp ghm_king

; --- Pawn ---
ghm_pawn:
    mov cl, 0FFh            ; dir = -1 (White)
    mov ch, 6               ; start row
    cmp bh, 0
    je ghm_pw_go
    mov cl, 1               ; dir = +1 (Black)
    mov ch, 1
ghm_pw_go:
    ; 1 forward (skip if captures_only and not promotion)
    mov al, mv_sx
    mov ah, mv_sy
    add ah, cl
    cmp ah, 8
    jae ghm_nsrc
    cmp hell_cap_only, 0
    je ghm_pw_1fwd
    cmp ah, 0
    je ghm_pw_1fwd
    cmp ah, 7
    je ghm_pw_1fwd
    jmp ghm_pw_caps
ghm_pw_1fwd:
    push ax
    call ghm_try_dst
    pop ax
    ; 2 forward if on start row and 1-step was empty
    cmp hell_cap_only, 0
    jne ghm_pw_caps
    cmp mv_sy, ch
    jne ghm_pw_caps
    push bx
    mov bl, al
    mov bh, ah
    call board_at
    pop bx
    cmp al, 0
    jne ghm_pw_caps
    mov al, mv_sx
    mov ah, mv_sy
    add ah, cl
    add ah, cl
    call ghm_try_dst
ghm_pw_caps:
    mov ah, mv_sy
    add ah, cl
    mov al, mv_sx
    dec al
    call ghm_try_dst
    mov ah, mv_sy
    add ah, cl
    mov al, mv_sx
    inc al
    call ghm_try_dst
    jmp ghm_nsrc

; --- Knight ---
ghm_knight:
    push cx
    xor cx, cx
ghm_kn_lp:
    push bx
    mov bx, cx
    mov al, mv_sx
    add al, kn_dx[bx]
    mov ah, mv_sy
    add ah, kn_dy[bx]
    pop bx
    call ghm_try_dst
    inc cx
    cmp cx, 8
    jb ghm_kn_lp
    pop cx
    jmp ghm_nsrc

; --- Bishop / Rook / Queen ---
ghm_bishop:
    mov al, 4
    mov ah, 8
    jmp ghm_slide
ghm_rook:
    mov al, 0
    mov ah, 4
    jmp ghm_slide
ghm_queen:
    mov al, 0
    mov ah, 8
ghm_slide:
    push cx
    mov cl, al              ; dir start
    mov ch, ah              ; dir end
ghm_sl_dir:
    mov al, mv_sx
    mov ah, mv_sy
ghm_sl_step:
    push bx
    xor bh, bh
    mov bl, cl
    add al, dir_dx[bx]
    add ah, dir_dy[bx]
    pop bx
    cmp al, 8
    jae ghm_sl_next
    cmp ah, 8
    jae ghm_sl_next
    push ax
    call ghm_try_dst
    pop ax
    ; Stop ray if square is occupied
    push bx
    push ax
    mov bl, al
    mov bh, ah
    call board_at
    cmp al, 0
    pop ax
    pop bx
    je ghm_sl_step_ok
    jmp ghm_sl_next
ghm_sl_step_ok:
    jmp ghm_sl_step
ghm_sl_next:
    inc cl
    cmp cl, ch
    jb ghm_sl_dir
    pop cx
    jmp ghm_nsrc

; --- King ---
ghm_king:
    push cx
    xor cx, cx
ghm_kg_lp:
    push bx
    mov bx, cx
    mov al, mv_sx
    add al, dir_dx[bx]
    mov ah, mv_sy
    add ah, dir_dy[bx]
    pop bx
    call ghm_try_dst
    inc cx
    cmp cx, 8
    jb ghm_kg_lp
    pop cx
    ; Castling candidates (only at ply 0)
    cmp hell_cur_ply, 0
    jne ghm_nsrc
    cmp mv_sx, 4
    jne ghm_nsrc
    mov al, 6
    mov ah, mv_sy
    call ghm_try_dst
    mov al, 2
    mov ah, mv_sy
    call ghm_try_dst

ghm_nsrc:
    inc si
    cmp si, 64
    jb ghm_src
    jmp ghm_gen_done

; Helper: AL = dst_x, AH = dst_y, BH = color, SI = src_idx, DX = cnt, DI = move_base
ghm_try_dst:
    cmp al, 8
    jae ghm_td_ret
    cmp ah, 8
    jae ghm_td_ret
    cmp dx, MAX_HMOVES
    jae ghm_td_ret

    push cx
    ; Compute dst index in CX
    push ax
    mov cl, ah
    shl cl, 1
    shl cl, 1
    shl cl, 1
    add cl, al
    xor ch, ch              ; CX = dst_idx
    pop ax

    ; Skip if own piece
    push si
    mov si, cx
    mov cl, board[si]
    pop si
    cmp cl, 0
    je ghm_td_chk
    cmp cl, 9
    jae ghm_td_blk
    cmp bh, 0
    je ghm_td_pop_ret
    jmp ghm_td_chk
ghm_td_blk:
    cmp bh, 1
    je ghm_td_pop_ret

ghm_td_chk:
    ; If captures_only, skip quiet non-EP non-promo moves
    cmp hell_cap_only, 0
    je ghm_td_chk_leg
    cmp cl, 0
    jne ghm_td_chk_leg      ; capture -> keep
    ; Check promotion
    push ax
    mov al, board[si]
    and al, 7
    cmp al, 1
    pop ax
    jne ghm_td_pop_ret      ; not pawn -> skip quiet
    cmp ah, 0
    je ghm_td_chk_leg
    cmp ah, 7
    je ghm_td_chk_leg
    ; Check En Passant
    cmp al, ep_x
    jne ghm_td_pop_ret
    cmp ah, ep_y
    jne ghm_td_pop_ret

ghm_td_chk_leg:
    mov mv_dx, al
    mov mv_dy, ah
    ; At ply 0, use full legal_move; at ply >= 1, pseudo-legal is already valid!
    cmp hell_cur_ply, 0
    jne ghm_td_pseudo_ok
    call legal_move
    cmp al, 0
    je ghm_td_pop_ret
    jmp ghm_td_store
ghm_td_pseudo_ok:
    ; For pawns at ply >= 1: straight push must land on empty; diag must be capture or EP
    mov al, board[si]
    and al, 7
    cmp al, 1
    jne ghm_td_store
    mov al, mv_dx
    cmp al, mv_sx
    je ghm_td_pw_str
    cmp cl, 0
    jne ghm_td_store        ; diag capture
    mov al, mv_dx
    cmp al, ep_x
    jne ghm_td_pop_ret
    mov al, mv_dy
    cmp al, ep_y
    jne ghm_td_pop_ret
    jmp ghm_td_store
ghm_td_pw_str:
    cmp cl, 0
    jne ghm_td_pop_ret      ; pawn cannot push straight onto piece
ghm_td_store:

    ; Recompute CX = dst_idx
    push ax
    mov al, mv_dy
    shl al, 1
    shl al, 1
    shl al, 1
    add al, mv_dx
    xor ah, ah
    mov cx, ax
    pop ax

    ; Store move at hell_moves[di + dx*4]
    push bx
    push si
    push di
    mov bx, dx
    shl bx, 1
    shl bx, 1
    add di, bx
    mov al, mv_sx
    mov hell_moves[di+0], al
    mov al, mv_sy
    mov hell_moves[di+1], al
    mov al, mv_dx
    mov hell_moves[di+2], al
    mov al, mv_dy
    mov hell_moves[di+3], al
    pop di

    ; MVV-LVA + promotion + PST ordering score
    push si
    mov si, cx
    mov al, board[si]       ; victim
    pop si
    cmp al, 0
    jne ghm_cap_sc
    mov al, board[si]
    and al, 7
    cmp al, 1
    jne ghm_quiet_sc
    mov al, mv_dx
    cmp al, mv_sx
    je ghm_quiet_sc
    mov al, 135
    jmp ghm_promo_sc
ghm_quiet_sc:
    push si
    mov si, cx
    mov al, pst_center[si]
    pop si
    add al, 20
    sub al, pst_center[si]
    cmp al, 1
    jge ghm_promo_sc
    mov al, 1
    jmp ghm_promo_sc
ghm_cap_sc:
    and al, 7
    shl al, 1
    shl al, 1
    shl al, 1
    shl al, 1
    add al, 120
    mov ah, board[si]
    and ah, 7
    sub al, ah
ghm_promo_sc:
    mov ah, board[si]
    and ah, 7
    cmp ah, 1
    jne ghm_store_sc
    cmp mv_dy, 0
    je ghm_add_pr
    cmp mv_dy, 7
    jne ghm_store_sc
ghm_add_pr:
    add al, 50
    jnc ghm_store_sc
    mov al, 255
ghm_store_sc:
    ; Stack: [sp+0]=si, [sp+2]=bx, [sp+4]=cx, [sp+6]=ret_addr_try_dst, [sp+8]=score_base
    ; Wait: outer callers (ghm_knight, ghm_slide, ghm_king) also push cx!
    ; So instead of guessing SP offset, read score_base from hell_sbase!
    push bx
    mov bx, hell_sbase
    add bx, dx
    mov hell_mscore[bx], al
    pop bx
    pop si
    pop bx
    inc dx

ghm_td_pop_ret:
    pop cx
ghm_td_ret:
    ret

ghm_gen_done:
    pop ax                  ; score_base
    pop di                  ; move_base
    pop bx                  ; BL=ply, BH=color

    ; Save hell_mcnt[ply*2] = DX
    push bx
    mov bh, 0
    shl bx, 1
    mov hell_mcnt[bx], dx
    pop bx

    ; Selection sort moves descending by hell_mscore (if DX >= 2)
    cmp dx, 2
    jb ghm_ret

    mov cx, dx
    dec cx                  ; outer limit = cnt - 1
    xor si, si              ; i = 0
ghm_sort_i:
    cmp si, cx
    jae ghm_ret
    mov bx, si              ; best_j = i
    push si
    add si, ax
    mov dh, hell_mscore[si] ; best_score
    pop si

    push di
    mov di, si
    inc di                  ; j = i + 1
ghm_sort_j:
    push si
    mov si, di
    add si, ax
    mov dl, hell_mscore[si]
    pop si
    cmp dl, dh
    jbe ghm_sort_nj
    mov dh, dl
    mov bx, di
ghm_sort_nj:
    inc di
    cmp di, cx
    jbe ghm_sort_j          ; j <= cnt - 1
    pop di

    cmp bx, si
    je ghm_sort_ni

    ; Swap hell_mscore[ax+si] and hell_mscore[ax+bx]
    push ax
    push cx
    push si
    push bx
    add si, ax
    add bx, ax
    mov cl, hell_mscore[si]
    mov ch, hell_mscore[bx]
    mov hell_mscore[si], ch
    mov hell_mscore[bx], cl
    pop bx
    pop si

    ; Swap 4 bytes in hell_moves[di + si*4] and hell_moves[di + bx*4]
    push si
    push bx
    shl si, 1
    shl si, 1
    add si, di
    shl bx, 1
    shl bx, 1
    add bx, di
    mov cx, 4
ghm_swap4:
    mov al, hell_moves[si]
    mov ah, hell_moves[bx]
    mov hell_moves[si], ah
    mov hell_moves[bx], al
    inc si
    inc bx
    loop ghm_swap4
    pop bx
    pop si
    pop cx
    pop ax

ghm_sort_ni:
    inc si
    jmp ghm_sort_i

ghm_ret:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
gen_hell_moves endp

; BL = ply (0..4), AX = move index -> executes move on board and saves undo in h_*[ply]
make_hell_move proc
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    push bx                 ; save BL = ply
    push ax                 ; save move index

    xor ah, ah
    mov al, bl
    mov cx, MAX_HMOVES * 4
    mul cx
    pop cx                  ; move index
    shl cx, 1
    shl cx, 1
    add ax, cx
    mov si, ax
    mov al, hell_moves[si+0]
    mov mv_sx, al
    mov al, hell_moves[si+1]
    mov mv_sy, al
    mov al, hell_moves[si+2]
    mov mv_dx, al
    mov al, hell_moves[si+3]
    mov mv_dy, al

    pop bx                  ; BL = ply
    xor bh, bh              ; BX = ply (0..4)

    mov al, ep_x
    mov h_epx[bx], al
    mov al, ep_y
    mov h_epy[bx], al
    mov al, castle_flags
    mov h_cas[bx], al

    mov al, mv_sy
    shl al, 1
    shl al, 1
    shl al, 1
    add al, mv_sx
    xor ah, ah
    mov si, ax

    mov al, mv_dy
    shl al, 1
    shl al, 1
    shl al, 1
    add al, mv_dx
    xor ah, ah
    mov di, ax

    push bx
    shl bx, 1
    mov h_si[bx], si
    mov h_di[bx], di
    pop bx

    mov al, board[si]
    mov h_p1[bx], al
    mov dl, board[di]
    mov h_p2[bx], dl
    mov h_flg[bx], 0

    ; EP?
    mov cl, al
    and cl, 7
    cmp cl, 1
    jne mhm_cas
    mov cl, mv_dx
    cmp cl, mv_sx
    je mhm_cas
    cmp dl, 0
    jne mhm_cas
    or h_flg[bx], 1
    mov al, mv_sy
    shl al, 1
    shl al, 1
    shl al, 1
    add al, mv_dx
    xor ah, ah
    push si
    mov si, ax
    mov dl, board[si]
    mov h_ep_pc[bx], dl
    mov board[si], 0
    push bx
    shl bx, 1
    mov h_ep_si[bx], si
    pop bx
    pop si
    jmp mhm_place

mhm_cas:
    cmp cl, 6
    jne mhm_place
    mov cl, mv_dx
    sub cl, mv_sx
    cmp cl, 2
    je mhm_ck
    cmp cl, 0FEh
    je mhm_cq
    jmp mhm_place
mhm_ck:
    or h_flg[bx], 2
    mov al, mv_sy
    shl al, 1
    shl al, 1
    shl al, 1
    add al, 7
    xor ah, ah
    push si
    mov si, ax
    mov cl, board[si]
    mov board[si], 0
    mov board[si-2], cl
    push bx
    shl bx, 1
    mov h_r_si[bx], si
    sub si, 2
    mov h_r_di[bx], si
    pop bx
    pop si
    jmp mhm_place
mhm_cq:
    or h_flg[bx], 4
    mov al, mv_sy
    shl al, 1
    shl al, 1
    shl al, 1
    xor ah, ah
    push si
    mov si, ax
    mov cl, board[si]
    mov board[si], 0
    mov board[si+3], cl
    push bx
    shl bx, 1
    mov h_r_si[bx], si
    add si, 3
    mov h_r_di[bx], si
    pop bx
    pop si

mhm_place:
    mov al, h_p1[bx]
    cmp al, 1
    jne mhm_pb
    cmp mv_dy, 0
    jne mhm_put
    mov al, 5
    jmp mhm_put
mhm_pb:
    cmp al, 9
    jne mhm_put
    cmp mv_dy, 7
    jne mhm_put
    mov al, 13
mhm_put:
    mov board[di], al
    mov board[si], 0

    ; Update EP
    mov ep_x, 0FFh
    mov ep_y, 0FFh
    mov al, h_p1[bx]
    and al, 7
    cmp al, 1
    jne mhm_done
    mov al, mv_dy
    sub al, mv_sy
    cmp al, 2
    je mhm_epb
    cmp al, 0FEh
    jne mhm_done
    mov al, mv_dx
    mov ep_x, al
    mov al, mv_sy
    dec al
    mov ep_y, al
    jmp mhm_done
mhm_epb:
    mov al, mv_dx
    mov ep_x, al
    mov al, mv_sy
    inc al
    mov ep_y, al

mhm_done:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
make_hell_move endp

; BL = ply (0..4) -> restores board, ep, castle_flags
undo_hell_move proc
    push ax
    push bx
    push si
    push di

    xor bh, bh              ; BX = ply
    mov al, h_epx[bx]
    mov ep_x, al
    mov al, h_epy[bx]
    mov ep_y, al
    mov al, h_cas[bx]
    mov castle_flags, al

    push bx
    shl bx, 1
    mov si, h_si[bx]
    mov di, h_di[bx]
    pop bx

    mov al, h_p1[bx]
    mov board[si], al
    mov al, h_p2[bx]
    mov board[di], al

    test h_flg[bx], 1
    jz uhm_cas
    mov al, h_ep_pc[bx]
    push bx
    shl bx, 1
    mov si, h_ep_si[bx]
    pop bx
    mov board[si], al
uhm_cas:
    test h_flg[bx], 6
    jz uhm_done
    push bx
    shl bx, 1
    mov si, h_r_si[bx]
    mov di, h_r_di[bx]
    pop bx
    mov al, board[di]
    mov board[si], al
    mov board[di], 0
uhm_done:
    pop di
    pop si
    pop bx
    pop ax
    ret
undo_hell_move endp

; Recursive Negamax Alpha-Beta + Quiescence (plies 0..2 full, plies 3..4 captures)
; Inputs: BL = ply (0..HELL_DEPTH), BH = color (0/1), CX = alpha, DX = beta
; Output: AX = best score (and sets ai_bsx..ai_bdy, ai_found when BL == 0)
negamax_hell proc
    cmp bl, HELL_DEPTH
    jb nh_chk_q
    mov al, bh
    call eval_negamax
    ret

nh_chk_q:
    push bx
    push cx
    push dx
    push si
    push di
    push bp
    mov bp, sp
    sub sp, 4               ; [bp-2]=best, [bp-4]=cnt

    cmp bl, 3
    jb nh_full_gen

    ; Quiescence (plies 3..4): stand-pat evaluation first
    mov al, bh
    call eval_negamax
    mov [bp-2], ax          ; best = stand_pat
    cmp ax, dx
    jge nh_done             ; stand_pat >= beta -> cutoff!
    cmp ax, cx
    jle nh_q_gen
    mov cx, ax              ; alpha = stand_pat
nh_q_gen:
    mov al, 1               ; captures/promotions only
    call gen_hell_moves
    jmp nh_after_gen

nh_full_gen:
    mov al, 0               ; all moves
    call gen_hell_moves

nh_after_gen:
    push bx
    xor bh, bh
    shl bx, 1
    mov si, hell_mcnt[bx]
    pop bx
    mov [bp-4], si

    cmp si, 0
    jne nh_has_moves
    cmp bl, 3
    jae nh_q_ret_best       ; in quiescence, 0 captures -> return stand_pat
    ; Terminal: checkmate or stalemate
    mov al, bh
    call in_check
    cmp al, 0
    je nh_stale
    mov ax, -20000
    mov cl, HELL_DEPTH
    sub cl, bl
    xor ch, ch
    sub ax, cx              ; prefer faster mate
    jmp nh_done
nh_stale:
    xor ax, ax
    jmp nh_done
nh_q_ret_best:
    mov ax, [bp-2]
    jmp nh_done

nh_has_moves:
    cmp bl, 3
    jae nh_q_loop_start
    mov word ptr [bp-2], -31000
nh_q_loop_start:
    xor si, si              ; move index i = 0

nh_loop:
    push bx
    push cx
    push dx
    push si

    mov ax, si
    call make_hell_move     ; BL=ply, AX=i

    ; Instant win if captured enemy King
    push bx
    xor bh, bh
    mov al, h_p2[bx]
    pop bx
    and al, 7
    cmp al, 6
    jne nh_do_recurse
    mov ax, 20000
    mov cl, HELL_DEPTH
    sub cl, bl
    xor ch, ch
    add ax, cx
    jmp nh_got_score

nh_do_recurse:
    inc bl
    xor bh, 1
    mov ax, dx
    neg ax                  ; -beta
    mov dx, cx
    neg dx                  ; -alpha
    mov cx, ax              ; new alpha = -beta, new beta = -alpha
    call negamax_hell
    neg ax                  ; score = -child_score

nh_got_score:
    pop si
    pop dx
    pop cx
    pop bx

    call undo_hell_move     ; BL=ply

    cmp ax, [bp-2]
    jle nh_chk_alpha
    mov [bp-2], ax

    ; If root (ply == 0), record best move
    cmp bl, 0
    jne nh_chk_alpha
    push si
    shl si, 1
    shl si, 1
    mov al, hell_moves[si+0]
    mov ai_bsx, al
    mov al, hell_moves[si+1]
    mov ai_bsy, al
    mov al, hell_moves[si+2]
    mov ai_bdx, al
    mov al, hell_moves[si+3]
    mov ai_bdy, al
    mov ai_found, 1
    pop si

nh_chk_alpha:
    cmp ax, cx
    jle nh_next
    mov cx, ax              ; alpha = score
    cmp cx, dx
    jge nh_cutoff           ; alpha >= beta -> beta cutoff!

nh_next:
    inc si
    cmp si, [bp-4]
    jb nh_loop

nh_cutoff:
    mov ax, [bp-2]

nh_done:
    mov sp, bp
    pop bp
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    ret
negamax_hell endp

; Entry point for EXTRA HELL MODE PRO MAX 3000
ai_move_hell proc
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    ; Show HELL.. in left panel
    mov ax, 2
    int 33h
    mov dl, 0
    mov dh, 6
    mov txt_c, 12
    mov si, offset s_hell
    call print_str
    mov ax, 1
    int 33h

    mov ai_found, 0
    mov bl, 0               ; ply = 0
    mov bh, ai_color        ; color = ai_color
    mov cx, -30000          ; alpha = -30000
    mov dx, 30000           ; beta  = +30000
    call negamax_hell

    cmp ai_found, 0
    je amh_end

    mov al, ai_bsx
    mov mv_sx, al
    mov al, ai_bsy
    mov mv_sy, al
    mov al, ai_bdx
    mov mv_dx, al
    mov al, ai_bdy
    mov mv_dy, al

    ; Auto-promote AI pawn to Queen
    mov bl, mv_sx
    mov bh, mv_sy
    call board_at
    mov cl, 0
    cmp al, 1
    jne amh_chk_bp
    cmp mv_dy, 0
    jne amh_exec
    mov cl, 5
    jmp amh_exec
amh_chk_bp:
    cmp al, 9
    jne amh_exec
    cmp mv_dy, 7
    jne amh_exec
    mov cl, 5
amh_exec:
    mov al, cl
    call execute_move

amh_end:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
ai_move_hell endp

end main
