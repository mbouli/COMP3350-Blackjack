# Project Overview

This project is a Blackjack game developed in MIPS Assembly. It recreates the classic Blackjack experience with a custom graphical interface, randomized card dealing, player and dealer turns, score tracking, and sound effects.

## Game Features

- Randomized Deck: Uses a standard 52-card deck and the Fisher-Yates shuffle algorithm.
- Player Controls: Supports Hit, Stand, Replay, and Quit commands.
- Score Calculation: Automatically calculates hand totals and adjusts Ace values between 1 and 11.
- Dealer Logic: The dealer automatically draws cards until reaching a total of at least 17.
- Game Outcomes: Detects wins, losses, ties, and natural Blackjack.
- Score Tracking: Maintains cumulative win, loss, and tie counters.
- Custom Graphics: Includes a custom Blackjack table, card sprites, score displays, and game controls.
- Sound Effects: Plays sounds when cards are dealt and when a round ends.

## Game Logic

Each round begins by resetting the hands and initializing and shuffling the deck. Two cards are then dealt to both the player and dealer.

The player can choose to Hit or Stand:
- Hit: Draws another card. If the player's total exceeds 21, the player loses. Reaching exactly 21 automatically ends the player's turn.
- Stand: Ends the player's turn and allows the dealer to draw until reaching at least 17.

Once the dealer finishes, the game compares the totals to determine the winner. The result is displayed on the screen, and the appropriate win, loss, or tie counter is updated.
