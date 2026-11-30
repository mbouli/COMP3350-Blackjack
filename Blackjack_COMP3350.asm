# ============================================================
# BLACKJACK - COMP3350
# Project Group 4 - Brooke Pittson, Isabella Civello, Mason Boulier, Sarah Jones, Sophia Holder
#
# BITMAP DISPLAY SETTINGS:
# Unit width: 1, Unit height: 1
# Display width: 512, Display height: 256
# Base address: 0x10010000 (static data)
#
# HOW TO RUN: connect the Bitmap Display to MIPS first, then run.
# Type a letter in the Run I/O tab and press ENTER:
# H = Hit, S = Stand, R = Replay, Q = Quit
# Turn your volume up for the sound effects!
# ============================================================

# Color constants
.eqv FELT_EDGE   0x000e3b22
.eqv FELT_MID    0x0016502f
.eqv FELT        0x001d6b3e
.eqv FELT_CENTER 0x00217845
.eqv BAR         0x000d2418
.eqv GOLD        0x00e6bc5c
.eqv GOLD_DARK   0x008a6a2a
.eqv WHITE       0x00f4f4ee
.eqv TEXT_SHADOW 0x00061209
.eqv CARD_FACE   0x00fffaf0
.eqv CARD_EDGE   0x00202020
.eqv CARD_SHADOW 0x000a2a17
.eqv CARD_RED    0x00c8102e
.eqv CARD_BLACK  0x00181818
.eqv BACK_BLUE   0x001f4e9c
.eqv BACK_LIGHT  0x005a86d6
.eqv CHIP_BG     0x00081a10
.eqv BTN_BG      0x00143425
.eqv WIN_BG      0x00f3c74a
.eqv LOSE_BG     0x00b3261e
.eqv PUSH_BG     0x00566573

.data
displaybuffer: .space 524288
framebuffer: .space 131072
.align 2
# Cards are stored as IDs 0-51. rank = ID % 13, suit = ID / 13
deck:        .space 208
playerhand:  .space 64                   # storage for the player's cards - max 16 cards (4 bytes each)
dealerhand: .space 64
p_count:     .word 0                    # how many cards each hand has
d_count:     .word 0
finished:    .word 0                    # Finished = 1 once the round is over
result:      .word 0                    # Game state - 0 = still playing, 1 = win, 2 = loss, 3 = tie

# Songs for the end of a round.
tune_win:    .word 72,90, 76,90, 79,90, 84,320, 0 
tune_lose:   .word 67,230, 66,230, 65,230, 64,600, 0
tune_push:   .word 72,140, 72,260, 0

# Font for letters and numbers.
font:
.byte 14,17,17,31,17,17,17    # A
.byte 30,17,17,30,17,17,30    # B
.byte 14,17,16,16,16,17,14    # C
.byte 28,18,17,17,17,18,28    # D
.byte 31,16,16,30,16,16,31    # E
.byte 31,16,16,30,16,16,16    # F
.byte 14,17,16,23,17,17,15    # G
.byte 17,17,17,31,17,17,17    # H
.byte 14, 4, 4, 4, 4, 4,14    # I
.byte  7, 2, 2, 2, 2,18,12    # J
.byte 17,18,20,24,20,18,17    # K
.byte 16,16,16,16,16,16,31    # L
.byte 17,27,21,21,17,17,17    # M
.byte 17,17,25,21,19,17,17    # N
.byte 14,17,17,17,17,17,14    # O
.byte 30,17,17,30,16,16,16    # P
.byte 14,17,17,17,21,18,13    # Q
.byte 30,17,17,30,20,18,17    # R
.byte 15,16,16,14, 1, 1,30    # S
.byte 31, 4, 4, 4, 4, 4, 4    # T
.byte 17,17,17,17,17,17,14    # U
.byte 17,17,17,17,17,10, 4    # V
.byte 17,17,17,21,21,21,10    # W
.byte 17,17,10, 4,10,17,17    # X
.byte 17,17,10, 4, 4, 4, 4    # Y
.byte 31, 1, 2, 4, 8,16,31    # Z
.byte 14,17,19,21,25,17,14    # 0
.byte  4,12, 4, 4, 4, 4,14    # 1
.byte 14,17, 1, 2, 4, 8,31    # 2
.byte 31, 2, 4, 2, 1,17,14    # 3
.byte  2, 6,10,18,31, 2, 2    # 4
.byte 31,16,30, 1, 1,17,14    # 5
.byte  6, 8,16,30,17,17,14    # 6
.byte 31, 1, 2, 4, 8, 8, 8    # 7
.byte 14,17,17,14,17,17,14    # 8
.byte 14,17,17,15, 1, 2,12    # 9
.byte 23,21,21,21,21,21,23    # 10

# Which font character to use for each rank (A, 2-10, J, Q, K)
rankglyph:   .byte 0, 28, 29, 30, 31, 32, 33, 34, 35, 36, 9, 16, 10
# Which font character to use for each suit (hearts, diamonds, clubs, spades)
suitglyph:   .byte 0, 1, 2, 3

# Suit pictures
small_suits:
.byte 5,6, 10,31,31,14,4,0      # heart
.byte 5,6, 4,14,31,14,4,0       # diamond
.byte 5,6, 14,14,31,31,4,14     # club
.byte 5,6, 4,14,31,31,4,14      # spade
big_suits:
.byte 7,8, 54,127,127,127,62,28,8,0     # heart
.byte 7,8, 8,28,62,127,62,28,8,0        # diamond
.byte 7,8, 28,28,107,127,127,107,8,28   # club
.byte 7,8, 8,28,62,127,127,54,8,28      # spade

# Text that gets drawn on the bitmap display
str_title:   .asciiz "BLACKJACK"
str_dealer:  .asciiz "DEALER"
str_player:  .asciiz "PLAYER"
str_w:       .asciiz "W"
str_l:       .asciiz "L"
str_t:       .asciiz "T"
str_hit:     .asciiz "H HIT"
str_stand:   .asciiz "S STAND"
str_quit:    .asciiz "Q QUIT"
str_replay:  .asciiz "R REPLAY"
str_turn:    .asciiz "HIT OR STAND"
str_win:     .asciiz "YOU WIN"
str_lose:    .asciiz "YOU LOSE"
str_push:    .asciiz "PUSH"

# RUN I/O Text 
console_help: .asciiz "\nBLACKJACK CONTROLS\nUse the Run I/O tab at the bottom of MARS. Type a letter and press ENTER.\nH = HIT, S = STAND, R = REPLAY, Q = QUIT."
command_prompt: .asciiz "\nCommand (H/S/R/Q), then ENTER: "

.text
.globl main
# MAIN - Resets the win/loss/tie counters, prints the controls, deals the first round, then loops for reading the input.
main:
    li $s5, 0                    # wins
    li $s6, 0                    # losses
    li $s7, 0                    # ties
    li $v0, 4
    la $a0, console_help
    syscall
    jal new_round

# Main loop reads a key, makes it lowercase, then jumps to that command.
# H and S are ignored once the round is over.
input_loop:
    jal wait_key
    move $t0, $v0
    li $t1, 65
    blt $t0, $t1, test_input
    li $t1, 90
    bgt $t0, $t1, test_input
    addiu $t0, $t0, 32
 test_input:
    li $t1, 113                 # q
    beq $t0, $t1, exit_game
    li $t1, 114                 # r
    beq $t0, $t1, start_over
    lw $t1, finished
    bnez $t1, input_loop
    li $t1, 104                 # h
    beq $t0, $t1, do_hit
    li $t1, 115                 # s
    beq $t0, $t1, do_stand
    j input_loop

start_over:
    jal new_round
    j input_loop

# HIT - deal the player a card. Over 21 is a bust, 21 auto stands.
do_hit:
    jal draw_card
    move $a0, $v0
    jal add_player
    li $t0, 21
    bgt $s0, $t0, lose_round
    beq $s0, $t0, do_stand
    jal render_screen
    j input_loop

# STAND - dealer hits until 17 or more, then compare totals.
do_stand:
 dealer_play:
    li $t0, 17
    bge $s1, $t0, compare_scores
    jal draw_card
    move $a0, $v0
    jal add_dealer
    j dealer_play
compare_scores:
    li $t0, 21
    bgt $s1, $t0, win_round     # dealer busted
    bgt $s0, $s1, win_round
    blt $s0, $s1, lose_round
    j tie_round

# End of round - update the score, save the result, then redraw and play the sound.
win_round:
    addiu $s5, $s5, 1
    li $t0, 1
    sw $t0, result
    sw $t0, finished
    j round_over
lose_round:
    addiu $s6, $s6, 1
    li $t0, 2
    sw $t0, result
    li $t0, 1
    sw $t0, finished
    j round_over
tie_round:
    addiu $s7, $s7, 1
    li $t0, 3
    sw $t0, result
    li $t0, 1
    sw $t0, finished
round_over:
    jal render_screen
    jal play_result_sound
    j input_loop

exit_game:
    li $v0, 10
    syscall

# NEW ROUND: clears the hands, shuffles, and deals 2 cards each.
# $s0 = player total, $s1 = dealer total
# $s2 / $s3 = aces counted as 11 (player / dealer)
# $s4 = next card in the deck
# $s5 / $s6 / $s7 = wins / losses / ties
new_round:
    addiu $sp, $sp, -4
    sw $ra, 0($sp)
    move $s0, $zero
    move $s1, $zero
    move $s2, $zero
    move $s3, $zero
    sw $zero, p_count
    sw $zero, d_count
    sw $zero, finished
    sw $zero, result
    jal initialize_deck
    jal shuffle_deck
    # deal player, dealer, player, dealer
    jal draw_card
    move $a0, $v0
    jal add_player
    jal draw_card
    move $a0, $v0
    jal add_dealer
    jal draw_card
    move $a0, $v0
    jal add_player
    jal draw_card
    move $a0, $v0
    jal add_dealer
    # blackjack on the first 2 cards ends the round
    li $t0, 21
    beq $s0, $t0, natural_result
    beq $s1, $t0, natural_result
    jal render_screen
    j new_round_return
natural_result:
    beq $s0, $s1, natural_tie
    li $t0, 21
    beq $s0, $t0, natural_win
    addiu $s6, $s6, 1
    li $t1, 2
    j natural_store
natural_win:
    addiu $s5, $s5, 1
    li $t1, 1
    j natural_store
natural_tie:
    addiu $s7, $s7, 1
    li $t1, 3
natural_store:
    sw $t1, result
    li $t0, 1
    sw $t0, finished
    jal render_screen
    jal play_result_sound
new_round_return:
    lw $ra, 0($sp)
    addiu $sp, $sp, 4
    jr $ra

# Fills the deck with cards 0-51.
initialize_deck:
    la $t0, deck
    move $t1, $zero
init_loop:
    li $t2, 52
    bge $t1, $t2, init_done
    sw $t1, 0($t0)
    addiu $t0, $t0, 4
    addiu $t1, $t1, 1
    j init_loop
init_done:
    jr $ra

# Fisher-Yates shuffle: swap each card with a random card at or before it.
# syscall 42 gives a random number from 0 to $a1 - 1
shuffle_deck:
    li $t7, 51
shuffle_loop:
    blez $t7, shuffle_done
    li $v0, 42
    li $a0, 0
    addiu $a1, $t7, 1
    syscall
    la $t2, deck
    sll $t3, $t7, 2
    addu $t3, $t3, $t2        # address of deck[i]
    sll $t4, $a0, 2
    addu $t4, $t4, $t2        # address of deck[random]
    lw $t5, 0($t3)
    lw $t6, 0($t4)
    sw $t6, 0($t3)
    sw $t5, 0($t4)
    addiu $t7, $t7, -1
    j shuffle_loop
shuffle_done:
    move $s4, $zero           # start at the top of the deck
    jr $ra

# Returns the next card in $v0 and plays a tick sound.
draw_card:
    li $v0, 33
    li $a0, 84                # pitch
    li $a1, 60                # length in ms
    li $a2, 115               # instrument 115 = wood block
    li $a3, 110               # volume (0-127)
    syscall
    la $t0, deck
    sll $t1, $s4, 2
    addu $t0, $t0, $t1
    lw $v0, 0($t0)
    addiu $s4, $s4, 1
    jr $ra

# ADD PLAYER: adds card $a0 to the player's hand and updates $s0.
# Aces start as 11 and turn into 1 if the total goes over 21.
add_player:
    lw $t0, p_count
    la $t1, playerhand
    sll $t2, $t0, 2
    addu $t1, $t1, $t2
    sw $a0, 0($t1)
    addiu $t0, $t0, 1
    sw $t0, p_count
    li $t1, 13
    divu $a0, $t1
    mfhi $t2                  # rank: 0 = ace, 1 = two, ... 12 = king
    beqz $t2, player_ace
    addiu $t2, $t2, 1
    li $t1, 10
    ble $t2, $t1, player_value
    li $t2, 10                # J/Q/K = 10
player_value:
    addu $s0, $s0, $t2
    j player_adjust
player_ace:
    addiu $s0, $s0, 11
    addiu $s2, $s2, 1
player_adjust:
    li $t0, 21
    ble $s0, $t0, player_added
    beqz $s2, player_added
    addiu $s0, $s0, -10
    addiu $s2, $s2, -1
    j player_adjust
player_added:
    jr $ra

# ADD DEALER - same as add_player but for the dealer.
add_dealer:
    lw $t0, d_count
    la $t1, dealerhand
    sll $t2, $t0, 2
    addu $t1, $t1, $t2
    sw $a0, 0($t1)
    addiu $t0, $t0, 1
    sw $t0, d_count
    li $t1, 13
    divu $a0, $t1
    mfhi $t2
    beqz $t2, dealer_ace
    addiu $t2, $t2, 1
    li $t1, 10
    ble $t2, $t1, dealer_value
    li $t2, 10
dealer_value:
    addu $s1, $s1, $t2
    j dealer_adjust
dealer_ace:
    addiu $s1, $s1, 11
    addiu $s3, $s3, 1
dealer_adjust:
    li $t0, 21
    ble $s1, $t0, dealer_added
    beqz $s3, dealer_added
    addiu $s1, $s1, -10
    addiu $s3, $s3, -1
    j dealer_adjust
dealer_added:
    jr $ra

# Prints the prompt and reads one character from Run I/O.
# MMIO keyboard was unreliable so we used syscall 12 instead
wait_key:
    li $v0, 4
    la $a0, command_prompt
    syscall
    li $v0, 12
    syscall
    jr $ra

# SOUND: syscall 33 plays a note and waits for it to finish.
# $a0 = pitch, $a1 = length (ms), $a2 = instrument, $a3 = volume

# Picks the song for the result. Jumps to play_tune so it returns to our caller.
play_result_sound:
    lw $t0, result
    la $a0, tune_win
    li $a1, 9                 # glockenspiel
    li $t1, 1
    beq $t0, $t1, play_tune
    la $a0, tune_lose
    li $a1, 57                # trombone
    li $t1, 2
    beq $t0, $t1, play_tune
    la $a0, tune_push
    li $a1, 11                # vibraphone
    j play_tune

# Plays the song at $a0 with instrument $a1 until it hits the 0 at the end.
play_tune:
    move $t0, $a0
    move $a2, $a1
    li $a3, 100
tune_loop:
    lw $a0, 0($t0)
    beqz $a0, tune_done
    lw $a1, 4($t0)
    li $v0, 33
    syscall
    addiu $t0, $t0, 8         # next note
    j tune_loop
tune_done:
    jr $ra

# RENDER SCREEN: draws everything to the framebuffer, then upscales it.
# Layout (y on the 256x128 canvas):
#   0-15    title and score
#   18-56   dealer
#   59-98   player
#   99-110  status message
#   111-127 controls
render_screen:
    addiu $sp, $sp, -4
    sw $ra, 0($sp)
    # felt background, lighter toward the middle
    li $a0, 0
    li $a1, 0
    li $a2, 256
    li $a3, 128
    li $v1, FELT_EDGE
    jal rect
    li $a0, 2
    li $a1, 16
    li $a2, 252
    li $a3, 95
    li $v1, FELT_MID
    jal rect
    li $a0, 5
    li $a1, 18
    li $a2, 246
    li $a3, 91
    li $v1, FELT
    jal rect
    li $a0, 10
    li $a1, 21
    li $a2, 236
    li $a3, 85
    li $v1, FELT_CENTER
    jal rect
    # top and bottom bars with gold trim
    li $a0, 0
    li $a1, 0
    li $a2, 256
    li $a3, 14
    li $v1, BAR
    jal rect
    li $a0, 0
    li $a1, 14
    li $a2, 256
    li $a3, 1
    li $v1, GOLD
    jal rect
    li $a0, 0
    li $a1, 15
    li $a2, 256
    li $a3, 1
    li $v1, GOLD_DARK
    jal rect
    li $a0, 0
    li $a1, 111
    li $a2, 256
    li $a3, 1
    li $v1, GOLD_DARK
    jal rect
    li $a0, 0
    li $a1, 112
    li $a2, 256
    li $a3, 1
    li $v1, GOLD
    jal rect
    li $a0, 0
    li $a1, 113
    li $a2, 256
    li $a3, 15
    li $v1, BAR
    jal rect

    # spade logo and title
    la $a0, big_suits
    addiu $a0, $a0, 30        # spade = 4th big suit (3 * 10 bytes)
    li $a1, 6
    li $a2, 3
    li $a3, GOLD
    jal sprite
    la $a0, str_title
    li $a1, 17
    li $a2, 4
    li $a3, GOLD
    jal text_shadow

    # W/L/T score in the top right
    la $a0, str_w
    li $a1, 166
    li $a2, 4
    li $a3, 0x0070e080
    jal text
    move $a0, $s5
    li $a1, 174
    li $a2, 4
    li $a3, WHITE
    jal number2
    la $a0, str_l
    li $a1, 196
    li $a2, 4
    li $a3, 0x00ff7a7a
    jal text
    move $a0, $s6
    li $a1, 204
    li $a2, 4
    li $a3, WHITE
    jal number2
    la $a0, str_t
    li $a1, 226
    li $a2, 4
    li $a3, 0x00b8c4cc
    jal text
    move $a0, $s7
    li $a1, 234
    li $a2, 4
    li $a3, WHITE
    jal number2

    # DEALER and PLAYER labels + player total
    la $a0, str_dealer
    li $a1, 8
    li $a2, 18
    li $a3, WHITE
    jal text_shadow
    la $a0, str_player
    li $a1, 8
    li $a2, 59
    li $a3, WHITE
    jal text_shadow
    move $a0, $s0
    li $a1, 47
    li $a2, 59
    jal chip

    # only show the dealer total once the round is over (hides the face down card)
    lw $t0, finished
    beqz $t0, hide_total
    move $a0, $s1
    li $a1, 47
    li $a2, 18
    jal chip
hide_total:
    jal render_hands

    # HIT OR STAND while playing, result banner after
    lw $t0, result
    li $t1, 1
    beq $t0, $t1, status_win
    li $t1, 2
    beq $t0, $t1, status_lose
    li $t1, 3
    beq $t0, $t1, status_push
    la $a0, str_turn
    li $a2, 101
    li $a3, GOLD
    jal text_center
    j render_buttons
status_win:
    la $a0, str_win
    li $a3, CARD_BLACK
    li $v1, WIN_BG
    jal banner
    j render_buttons
status_lose:
    la $a0, str_lose
    li $a3, WHITE
    li $v1, LOSE_BG
    jal banner
    j render_buttons
status_push:
    la $a0, str_push
    li $a3, WHITE
    li $v1, PUSH_BG
    jal banner

# Buttons - HIT/STAND during the round, REPLAY after, QUIT always.
render_buttons:
    lw $t0, finished
    bnez $t0, buttons_done
    la $a0, str_hit
    li $a1, 8
    li $a3, 0x0084ff9a
    jal button
    la $a0, str_stand
    li $a1, 49
    li $a3, 0x00ffcf68
    jal button
    j draw_quit
buttons_done:
    la $a0, str_replay
    li $a1, 8
    li $a3, 0x0084ff9a
    jal button
draw_quit:
    la $a0, str_quit
    li $a1, 207               # 256 - 8 - 41 (button width)
    li $a3, 0x00ff9090
    jal button
    # copy to the display
    jal upscale_to_display
    lw $ra, 0($sp)
    addiu $sp, $sp, 4
    jr $ra

# UPSCALE: copies each framebuffer pixel into a 2x2 block on the display.
# $t4 = top row of the block, $t5 = row below (one display row = 2048 bytes)
upscale_to_display:
    la $t0, framebuffer       # current source row
    la $t1, displaybuffer     # start of the current 2 output rows
    li $t2, 128               # rows left to copy
upscale_row:
    move $t3, $t0
    move $t4, $t1
    addiu $t5, $t1, 2048
    li $t8, 256               # pixels left in this row
upscale_pixel:
    lw $t9, 0($t3)
    sw $t9, 0($t4)
    sw $t9, 4($t4)
    sw $t9, 0($t5)
    sw $t9, 4($t5)
    addiu $t3, $t3, 4         # 1 pixel in = 2 pixels out
    addiu $t4, $t4, 8
    addiu $t5, $t5, 8
    addiu $t8, $t8, -1
    bnez $t8, upscale_pixel
    addiu $t0, $t0, 1024      # next source row (256 * 4)
    addiu $t1, $t1, 4096      # down 2 display rows
    addiu $t2, $t2, -1
    bnez $t2, upscale_row
    jr $ra

# RENDER HANDS: dealer cards on top, player cards below. x = 8 + 22*i
# i is kept on the stack since card_sprite uses the $t registers.
render_hands:
    addiu $sp, $sp, -8
    sw $ra, 4($sp)
    sw $zero, 0($sp)         # i = 0
rh_dealer_loop:
    lw $t0, 0($sp)
    lw $t1, d_count
    bge $t0, $t1, rh_player_start
    la $t2, dealerhand
    sll $t3, $t0, 2
    addu $t2, $t2, $t3
    lw $a0, 0($t2)
    li $t4, 22
    mul $a1, $t0, $t4        # x = 8 + 22*i
    addiu $a1, $a1, 8
    li $a2, 26
    li $a3, 0
    # dealer's 2nd card is face down until the round is over
    li $t4, 1
    bne $t0, $t4, rh_dealer_draw
    lw $t5, finished
    bnez $t5, rh_dealer_draw
    li $a3, 1
rh_dealer_draw:
    jal card_sprite
    lw $t0, 0($sp)
    addiu $t0, $t0, 1
    sw $t0, 0($sp)
    j rh_dealer_loop
rh_player_start:
    sw $zero, 0($sp)
rh_player_loop:
    lw $t0, 0($sp)
    lw $t1, p_count
    bge $t0, $t1, rh_done
    la $t2, playerhand
    sll $t3, $t0, 2
    addu $t2, $t2, $t3
    lw $a0, 0($t2)
    li $t4, 22
    mul $a1, $t0, $t4
    addiu $a1, $a1, 8
    li $a2, 68
    li $a3, 0
    jal card_sprite
    lw $t0, 0($sp)
    addiu $t0, $t0, 1
    sw $t0, 0($sp)
    j rh_player_loop
rh_done:
    lw $ra, 4($sp)
    addiu $sp, $sp, 8
    jr $ra

# CARD SPRITE $a0 = card ID, $a1 = x, $a2 = y, $a3 = 1 for face down
# Stack: 0 = ID (then rank), 4 = x, 8 = y, 12 = face down (then color), 16 = suit, 20 = $ra
card_sprite:
    addiu $sp, $sp, -24
    sw $ra, 20($sp)
    sw $a0, 0($sp)
    sw $a1, 4($sp)
    sw $a2, 8($sp)
    sw $a3, 12($sp)
    # shadow
    lw $a0, 4($sp)
    addiu $a0, $a0, 20
    lw $a1, 8($sp)
    addiu $a1, $a1, 2
    li $a2, 1
    li $a3, 28
    li $v1, CARD_SHADOW
    jal rect
    lw $a0, 4($sp)
    addiu $a0, $a0, 2
    lw $a1, 8($sp)
    addiu $a1, $a1, 30
    li $a2, 18
    li $a3, 1
    li $v1, CARD_SHADOW
    jal rect
    # outline 
    lw $a0, 4($sp)
    addiu $a0, $a0, 1
    lw $a1, 8($sp)
    li $a2, 18
    li $a3, 30
    li $v1, CARD_EDGE
    jal rect
    lw $a0, 4($sp)
    lw $a1, 8($sp)
    addiu $a1, $a1, 1
    li $a2, 20
    li $a3, 28
    li $v1, CARD_EDGE
    jal rect
    # inside of the card - white for face up, blue for face down
    li $t0, CARD_FACE
    lw $t1, 12($sp)
    beqz $t1, cs_pick_color
    li $t0, BACK_BLUE
cs_pick_color:
    move $v1, $t0
    lw $a0, 4($sp)
    addiu $a0, $a0, 2
    lw $a1, 8($sp)
    addiu $a1, $a1, 1
    li $a2, 16
    li $a3, 28
    jal rect
    lw $t1, 12($sp)
    li $v1, CARD_FACE
    beqz $t1, cs_face2
    li $v1, BACK_BLUE
cs_face2:
    lw $a0, 4($sp)
    addiu $a0, $a0, 1
    lw $a1, 8($sp)
    addiu $a1, $a1, 2
    li $a2, 18
    li $a3, 26
    jal rect
    lw $t0, 12($sp)
    beqz $t0, cs_front

    # back of card
    # frame
    lw $a0, 4($sp)
    addiu $a0, $a0, 3
    lw $a1, 8($sp)
    addiu $a1, $a1, 3
    li $a2, 14
    li $a3, 24
    li $v1, BACK_LIGHT
    jal rect
    lw $a0, 4($sp)
    addiu $a0, $a0, 4
    lw $a1, 8($sp)
    addiu $a1, $a1, 4
    li $a2, 12
    li $a3, 22
    li $v1, BACK_BLUE
    jal rect
    # crosshatch
    lw $a0, 4($sp)
    addiu $a0, $a0, 5
    lw $a1, 8($sp)
    addiu $a1, $a1, 5
    li $a2, 10
    li $a3, 20
    li $v1, BACK_LIGHT
    jal hatch
    # gold diamond in the middle
    lw $a0, 4($sp)
    addiu $a0, $a0, 6
    lw $a1, 8($sp)
    addiu $a1, $a1, 11
    li $a2, 9
    li $a3, 9
    li $v1, BACK_BLUE
    jal rect
    la $a0, big_suits
    addiu $a0, $a0, 10        # diamond = 2nd big suit
    lw $a1, 4($sp)
    addiu $a1, $a1, 7
    lw $a2, 8($sp)
    addiu $a2, $a2, 12
    li $a3, GOLD
    jal sprite
    j cs_done

cs_front:
    # front of card
    # rank = ID % 13, suit = ID / 13
    lw $t0, 0($sp)
    li $t1, 13
    divu $t0, $t1
    mfhi $t2
    mflo $t3
    sw $t2, 0($sp)           # save rank
    sw $t3, 16($sp)          # save suit
    # hearts and diamonds are red
    li $t4, CARD_BLACK
    slti $t5, $t3, 2
    beqz $t5, cs_save_color
    li $t4, CARD_RED
cs_save_color:
    sw $t4, 12($sp)
    # top left rank
    la $t0, rankglyph
    lw $t1, 0($sp)
    addu $t0, $t0, $t1
    lbu $a0, 0($t0)
    lw $a1, 4($sp)
    addiu $a1, $a1, 3
    lw $a2, 8($sp)
    addiu $a2, $a2, 3
    lw $a3, 12($sp)
    jal glyph
    # small suit under it (8 bytes each)
    lw $t0, 16($sp)
    sll $t0, $t0, 3
    la $a0, small_suits
    addu $a0, $a0, $t0
    lw $a1, 4($sp)
    addiu $a1, $a1, 3
    lw $a2, 8($sp)
    addiu $a2, $a2, 11
    lw $a3, 12($sp)
    jal sprite
    # big suit in the middle (10 bytes each)
    lw $t0, 16($sp)
    li $t1, 10
    mul $t0, $t0, $t1
    la $a0, big_suits
    addu $a0, $a0, $t0
    lw $a1, 4($sp)
    addiu $a1, $a1, 8
    lw $a2, 8($sp)
    addiu $a2, $a2, 12
    lw $a3, 12($sp)
    jal sprite
    # bottom right rank
    la $t0, rankglyph
    lw $t1, 0($sp)
    addu $t0, $t0, $t1
    lbu $a0, 0($t0)
    lw $a1, 4($sp)
    addiu $a1, $a1, 13
    lw $a2, 8($sp)
    addiu $a2, $a2, 21
    lw $a3, 12($sp)
    jal glyph
cs_done:
    lw $ra, 20($sp)
    addiu $sp, $sp, 24
    jr $ra

# CHIP: number in a small dark box, used for hand totals. $a0 = number, $a1 = x, $a2 = y
chip:
    addiu $sp, $sp, -16
    sw $ra, 12($sp)
    sw $a0, 0($sp)
    sw $a1, 4($sp)
    sw $a2, 8($sp)
    lw $a0, 4($sp)
    addiu $a0, $a0, 1
    lw $a1, 8($sp)
    addiu $a1, $a1, -2
    li $a2, 13
    li $a3, 11
    li $v1, CHIP_BG
    jal rect
    lw $a0, 4($sp)
    lw $a1, 8($sp)
    addiu $a1, $a1, -1
    li $a2, 15
    li $a3, 9
    li $v1, CHIP_BG
    jal rect
    lw $a0, 0($sp)
    lw $a1, 4($sp)
    addiu $a1, $a1, 2
    li $t0, 10
    bge $a0, $t0, chip_number
    addiu $a1, $a1, 3        # center single digits
chip_number:
    lw $a2, 8($sp)
    li $a3, WHITE
    jal number2
    lw $ra, 12($sp)
    addiu $sp, $sp, 16
    jr $ra

# BANNER: centered result text in a colored box. $a0 = string, $a3 = text color, $v1 = box color
# Stack: 0 = string, 4 = text color, 8 = box color, 12 = width, 16 = x, 24 = $ra
banner:
    addiu $sp, $sp, -28
    sw $ra, 24($sp)
    sw $a0, 0($sp)
    sw $a3, 4($sp)
    sw $v1, 8($sp)
    jal str_len
    li $t0, 6
    mul $t0, $v0, $t0
    addiu $t0, $t0, 11       # text width + 12 padding
    sw $t0, 12($sp)
    li $t1, 256
    subu $t1, $t1, $t0
    sra $t1, $t1, 1          # x = (256 - width) / 2
    sw $t1, 16($sp)
    # outline, then the box
    addiu $a0, $t1, -1
    li $a1, 99
    addiu $a2, $t0, 2
    li $a3, 12
    li $v1, CHIP_BG
    jal rect
    lw $a0, 16($sp)
    li $a1, 100
    lw $a2, 12($sp)
    li $a3, 10
    lw $v1, 8($sp)
    jal rect
    lw $a0, 0($sp)
    lw $a1, 16($sp)
    addiu $a1, $a1, 6
    li $a2, 101
    lw $a3, 4($sp)
    jal text
    lw $ra, 24($sp)
    addiu $sp, $sp, 28
    jr $ra

# BUTTON: boxed label in the bottom bar. $a0 = label, $a1 = x, $a3 = color
# The key letter is white, the rest is the button color.
# Stack: 0 = string, 4 = x, 8 = color, 12 = width, 20 = $ra
button:
    addiu $sp, $sp, -24
    sw $ra, 20($sp)
    sw $a0, 0($sp)
    sw $a1, 4($sp)
    sw $a3, 8($sp)
    jal str_len
    li $t0, 6
    mul $t0, $v0, $t0
    addiu $t0, $t0, 5
    sw $t0, 12($sp)
    # border
    lw $a0, 4($sp)
    li $a1, 115
    lw $a2, 12($sp)
    li $a3, 11
    lw $v1, 8($sp)
    jal rect
    # inside
    lw $a0, 4($sp)
    addiu $a0, $a0, 1
    li $a1, 116
    lw $a2, 12($sp)
    addiu $a2, $a2, -2
    li $a3, 9
    li $v1, BTN_BG
    jal rect
    # key letter
    lw $t0, 0($sp)
    lbu $a0, 0($t0)
    lw $a1, 4($sp)
    addiu $a1, $a1, 3
    li $a2, 117
    li $a3, WHITE
    jal draw_char
    # rest of the label
    lw $a0, 0($sp)
    addiu $a0, $a0, 1
    lw $a1, 4($sp)
    addiu $a1, $a1, 9
    li $a2, 117
    lw $a3, 8($sp)
    jal text
    lw $ra, 20($sp)
    addiu $sp, $sp, 24
    jr $ra

# DRAWING HELPERS: everything draws into the 256x128 framebuffer.
# pixel address = framebuffer + (y*256 + x) * 4

# RECT - fills a rectangle. $a0 = x, $a1 = y, $a2 = width, $a3 = height, $v1 = color
rect:
    blez $a2, rect_done
    blez $a3, rect_done
    la $t0, framebuffer
    sll $t1, $a1, 8
    addu $t1, $t1, $a0
    sll $t1, $t1, 2
    addu $t0, $t0, $t1        # top left pixel
    sll $t2, $a2, 2           # row width in bytes
    move $t3, $a3             # rows left
rect_row:
    move $t4, $t0
    addu $t5, $t0, $t2        # end of this row
rect_col:
    sw $v1, 0($t4)
    addiu $t4, $t4, 4
    bne $t4, $t5, rect_col
    addiu $t0, $t0, 1024      # next row
    addiu $t3, $t3, -1
    bnez $t3, rect_row
rect_done:
    jr $ra

# HATCH: crosshatch for the card backs (same args as rect)
# colors a pixel when row+col or row-col is a multiple of 4
hatch:
    move $t0, $zero           # row
hatch_row:
    bge $t0, $a3, hatch_done
    move $t1, $zero           # column
hatch_col:
    bge $t1, $a2, hatch_next_row
    addu $t2, $t0, $t1
    andi $t2, $t2, 3
    beqz $t2, hatch_plot
    subu $t2, $t0, $t1
    andi $t2, $t2, 3
    bnez $t2, hatch_skip
hatch_plot:
    addu $t3, $a1, $t0
    sll $t3, $t3, 8
    addu $t3, $t3, $a0
    addu $t3, $t3, $t1
    sll $t3, $t3, 2
    la $t4, framebuffer
    addu $t3, $t3, $t4
    sw $v1, 0($t3)
hatch_skip:
    addiu $t1, $t1, 1
    j hatch_col
hatch_next_row:
    addiu $t0, $t0, 1
    j hatch_row
hatch_done:
    jr $ra

# BLIT: draws a 1-bit image. $a0 = row bytes, $a1 = x, $a2 = y, $a3 = color, $v0 = width, $v1 = height
# 1 bits get colored, 0 bits are skipped
blit:
    li $t0, 1
    addiu $t1, $v0, -1
    sllv $t0, $t0, $t1        # leftmost bit
    la $t2, framebuffer
    sll $t3, $a2, 8
    addu $t3, $t3, $a1
    sll $t3, $t3, 2
    addu $t2, $t2, $t3        # top left pixel
    move $t3, $zero           # row
blit_row:
    bge $t3, $v1, blit_done
    addu $t4, $a0, $t3
    lbu $t4, 0($t4)           # bits for this row
    move $t5, $t0
    move $t6, $t2
blit_col:
    beqz $t5, blit_next_row   # row done
    and $t7, $t4, $t5
    beqz $t7, blit_skip
    sw $a3, 0($t6)
blit_skip:
    srl $t5, $t5, 1
    addiu $t6, $t6, 4
    j blit_col
blit_next_row:
    addiu $t2, $t2, 1024
    addiu $t3, $t3, 1
    j blit_row
blit_done:
    jr $ra

# SPRITE: blit, but width and height are the first 2 bytes
sprite:
    lbu $v0, 0($a0)
    lbu $v1, 1($a0)
    addiu $a0, $a0, 2
    j blit

# GLYPH: draws font character $a0 at ($a1, $a2) in color $a3
glyph:
    li $t0, 7
    mul $a0, $a0, $t0
    la $t0, font
    addu $a0, $a0, $t0
    li $v0, 5
    li $v1, 7
    j blit

# DRAW_CHAR: glyph but takes an ASCII character.
draw_char:
    li $t0, 65
    blt $a0, $t0, dc_digit
    li $t0, 90
    bgt $a0, $t0, dc_skip
    addiu $a0, $a0, -65      # 'A' -> 0
    j glyph
dc_digit:
    li $t0, 48
    blt $a0, $t0, dc_skip
    li $t0, 57
    bgt $a0, $t0, dc_skip
    addiu $a0, $a0, -22      # '0' -> 26
    j glyph
dc_skip:
    jr $ra

# STR_LEN: returns the length of the string at $a0 in $v0
str_len:
    move $v0, $zero
    move $t0, $a0
len_loop:
    lbu $t1, 0($t0)
    beqz $t1, len_done
    addiu $v0, $v0, 1
    addiu $t0, $t0, 1
    j len_loop
len_done:
    jr $ra

# TEXT: draws a string. $a0 = string, $a1 = x, $a2 = y, $a3 = color
text:
    addiu $sp, $sp, -20
    sw $ra, 16($sp)
    sw $a0, 0($sp)
    sw $a1, 4($sp)
    sw $a2, 8($sp)
    sw $a3, 12($sp)
text_loop:
    lw $t0, 0($sp)
    lbu $a0, 0($t0)
    beqz $a0, text_done      # end of string
    lw $a1, 4($sp)
    lw $a2, 8($sp)
    lw $a3, 12($sp)
    jal draw_char
    lw $t0, 0($sp)
    addiu $t0, $t0, 1
    sw $t0, 0($sp)
    lw $t1, 4($sp)
    addiu $t1, $t1, 6
    sw $t1, 4($sp)
    j text_loop
text_done:
    lw $ra, 16($sp)
    addiu $sp, $sp, 20
    jr $ra

# TEXT_SHADOW draws a string with a shadow. $a0 = string, $a1 = x, $a2 = y, $a3 = color
text_shadow:    
    addiu $sp, $sp, -20
    sw $ra, 16($sp)
    sw $a0, 0($sp)
    sw $a1, 4($sp)
    sw $a2, 8($sp)
    sw $a3, 12($sp)
    addiu $a1, $a1, 1
    addiu $a2, $a2, 1
    li $a3, TEXT_SHADOW
    jal text
    lw $a0, 0($sp)
    lw $a1, 4($sp)
    lw $a2, 8($sp)
    lw $a3, 12($sp)
    jal text
    lw $ra, 16($sp)
    addiu $sp, $sp, 20
    jr $ra

# TEXT_CENTER: centers a string horizontally. $a0 = string, $a2 = y, $a3 = color
text_center:
    move $t0, $a0
    move $t1, $zero
tc_len:
    lbu $t2, 0($t0)
    beqz $t2, tc_got_len
    addiu $t1, $t1, 1
    addiu $t0, $t0, 1
    j tc_len
tc_got_len:
    li $t2, 6
    mul $t1, $t1, $t2
    addiu $t1, $t1, -1
    li $a1, 256
    subu $a1, $a1, $t1
    sra $a1, $a1, 1
    j text_shadow

# NUMBER2: draws a number 0-99. $a0 = number, $a1 = x, $a2 = y, $a3 = color
number2:
    addiu $sp, $sp, -20
    sw $ra, 16($sp)
    sw $a1, 4($sp)
    sw $a2, 8($sp)
    sw $a3, 12($sp)
    li $t0, 100
    divu $a0, $t0
    mfhi $t1                  # last 2 digits
    li $t0, 10
    divu $t1, $t0
    mflo $t2                  # tens
    mfhi $t3                  # ones
    sw $t3, 0($sp)
    beqz $t2, number_ones
    addiu $a0, $t2, 26
    jal glyph
    lw $t0, 4($sp)
    addiu $t0, $t0, 6
    sw $t0, 4($sp)
number_ones:
    lw $t0, 0($sp)
    addiu $a0, $t0, 26
    lw $a1, 4($sp)
    lw $a2, 8($sp)
    lw $a3, 12($sp)
    jal glyph
    lw $ra, 16($sp)
    addiu $sp, $sp, 20
    jr $ra
