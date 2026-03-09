FPGA Battleship Game - Advanced Edition

Overview
This is an advanced Battleship game project we developed for FPGA boards using Verilog. Instead of just a single round, we designed a Best of 3 match system. The system keeps track of the scores and resets the board for the next round until one player wins two rounds. we made this to improve our hardware design and state machine skills.

File Structure

battleship.v : This is the core logic of the game. It contains the Finite State Machine (FSM) that handles ship placements, checks for hits, and manages the match scores.

top.v : This is the top-level module. It connects the core logic to the physical pins of the FPGA, like the switches, buttons, and the seven-segment display. Note: we used some standard helper modules like clock dividers and debouncers here, but I only uploaded the main logic files to keep the repository clean.

How It Works
Player A and Player B use the FPGA switches to enter their ship coordinates and push buttons to confirm. The seven-segment display shows the current state, like whose turn it is, the scores, and error messages if a player tries to select an invalid coordinate. When a player hits a ship, the LEDs provide visual feedback.

State Machine Logic
We planned the entire game logic on paper using an ASM chart before writing the Verilog code. You can see the digital flow of our state machine below.

```mermaid
flowchart TD
    IDLE[IDLE: Wait for Start]
    SHOW_A[SHOW_A: Display A]
    A_IN[A_IN: Player A Enters Inputs]
    ERR_A[ERROR_A: Display Erro]
    CHK_A_VAL{Valid and Unique?}
    CHK_A_NUM{Inputs == 4?}

    SHOW_B[SHOW_B: Display b]
    B_IN[B_IN: Player B Enters Inputs]
    ERR_B[ERROR_B: Display Erro]
    CHK_B_VAL{Valid and Unique?}
    CHK_B_NUM{Inputs == 4?}

    SHOW_SCORE[SHOW_SCORE: Display 0-0]

    A_SHOOT[A_SHOOT: Player A Shoots]
    A_HIT{A Hits B?}
    A_SINK[A_SINK: Update Score A]
    A_SCORE_CHK{Score A == 4?}
    SHOW_A_WINS[SHOW_A_WINS: Win Point A += 1]
    A_MATCH_CHK{Win Points A == 2?}
    A_WIN(((A WON MATCH)))

    B_SHOOT[B_SHOOT: Player B Shoots]
    B_HIT{B Hits A?}
    B_SINK[B_SINK: Update Score B]
    B_SCORE_CHK{Score B == 4?}
    SHOW_B_WINS[SHOW_B_WINS: Win Point B += 1]
    B_MATCH_CHK{Win Points B == 2?}
    B_WIN(((B WON MATCH)))

    RESET[Reset Map and Scores for Next Round]

    IDLE -->|Start BTN| SHOW_A
    SHOW_A --> A_IN
    A_IN --> CHK_A_VAL
    CHK_A_VAL -->|No| ERR_A
    ERR_A --> A_IN
    CHK_A_VAL -->|Yes| CHK_A_NUM
    CHK_A_NUM -->|No| A_IN
    CHK_A_NUM -->|Yes| SHOW_B

    SHOW_B --> B_IN
    B_IN --> CHK_B_VAL
    CHK_B_VAL -->|No| ERR_B
    ERR_B --> B_IN
    CHK_B_VAL -->|Yes| CHK_B_NUM
    CHK_B_NUM -->|No| B_IN
    CHK_B_NUM -->|Yes| SHOW_SCORE

    SHOW_SCORE --> A_SHOOT

    A_SHOOT --> A_HIT
    A_HIT -->|No| B_SHOOT
    A_HIT -->|Yes| A_SINK
    A_SINK --> A_SCORE_CHK
    A_SCORE_CHK -->|No| B_SHOOT
    A_SCORE_CHK -->|Yes| SHOW_A_WINS

    SHOW_A_WINS --> A_MATCH_CHK
    A_MATCH_CHK -->|Yes| A_WIN
    A_MATCH_CHK -->|No| RESET

    B_SHOOT --> B_HIT
    B_HIT -->|No| A_SHOOT
    B_HIT -->|Yes| B_SINK
    B_SINK --> B_SCORE_CHK
    B_SCORE_CHK -->|No| A_SHOOT
    B_SCORE_CHK -->|Yes| SHOW_B_WINS

    SHOW_B_WINS --> B_MATCH_CHK
    B_MATCH_CHK -->|Yes| B_WIN
    B_MATCH_CHK -->|No| RESET

    RESET --> SHOW_A
```
