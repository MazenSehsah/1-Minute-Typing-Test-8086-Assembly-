# ⌨️ 1-Minute Typing Test (8086 Assembly)

An interactive typing speed and accuracy test developed using **8086 Assembly Language**. The program challenges users to type predefined English sentences within 60 seconds, provides immediate color-coded feedback, and calculates typing speed and accuracy.

The project demonstrates low-level programming, register manipulation, memory addressing, interrupt handling, and modular programming.

------------------------------------------------------------------------

## 🛠️ Tools & Technologies

  --------------------------------------------------------------------------------------------
  Category                Tool / Technology             Purpose
  ----------------------- ----------------------------- --------------------------------------
  Programming Language    8086 Assembly                 Core program implementation

  Assembler               MASM/TASM-compatible syntax   Assembly and program building

  Execution Environment   DOS-compatible environment    Running the program

  BIOS Services           INT 10H                       Screen, cursor, and color management

  Keyboard Services       INT 16H                       Keyboard input handling

  DOS Services            INT 21H                       System time and text output

  Memory Model            SMALL                         Code and data segment organization
  --------------------------------------------------------------------------------------------

------------------------------------------------------------------------

## ✨ Key Features

-   60-second typing test.
-   Eight predefined English sentences.
-   Time-based starting sentence selection.
-   Automatic timer activation after the first printable character.
-   Live countdown.
-   Green feedback for correct characters.
-   Red feedback for incorrect characters.
-   Backspace support.
-   Automatic transition to the next sentence.
-   ESC key to exit.
-   Words Per Minute (WPM) and accuracy calculation.

------------------------------------------------------------------------

## 🏗️ Technical Architecture & Program Workflow

The program follows a modular, procedure-based architecture.

``` mermaid
flowchart TD
    A[Initialize Program] --> B[Select and Display Sentence]
    B --> C[Wait for Keyboard Input]
    C --> D{Time Expired?}
    D -- Yes --> J[Calculate and Display Results]
    D -- No --> E{Key Available?}
    E -- No --> C
    E -- Yes --> F{Key Type}
    F -- ESC --> K[Exit Program]
    F -- Backspace --> G[Delete Character]
    F -- Printable --> H[Start Timer if Needed and Compare Character]
    F -- Other --> C
    H --> I[Display Colored Character]
    I --> L{Sentence Completed?}
    L -- Yes --> M[Display Next Sentence]
    L -- No --> C
    M --> C
    G --> C
    J --> K
```

### 1. Program Initialization

The program initializes the display in text mode, displays the title, and selects a starting sentence using the current system time.

-   **Display Initialization:** BIOS interrupt `INT 10H`.
-   **Time Retrieval:** DOS interrupt `INT 21H`, function `2CH`.
-   **Sentence Selection:** The current seconds value is divided by the number of available sentences, and the remainder determines the starting sentence.

**Initial Program Screen:**

`<img src="Images/start-screen.png" alt="Initial typing test screen">`{=html}

### 2. Keyboard Input & Character Validation

The program continuously checks for keyboard input using BIOS interrupt `INT 16H`.

Each printable character is compared with the corresponding character in the displayed sentence.

-   Correct characters are displayed in green (`0AH`).
-   Incorrect characters are displayed in red (`0CH`).
-   Character attempts and correct characters are tracked separately.

**Correct and Incorrect Character Feedback:**

`<img src="Images/typing-feedback.png" alt="Green and red character feedback">`{=html}

### 3. Timer Management

The countdown starts when the user enters the first printable character.

-   The starting time is stored in `T0`.
-   The `NOW` procedure calculates seconds within the current hour.
-   The `TICK` procedure calculates elapsed time and updates the countdown.
-   Hour rollover is handled by adding 3600 seconds when necessary.
-   The test ends when 60 seconds have elapsed.

**Countdown During the Test:**

`<img src="Images/countdown.png" alt="Typing test countdown">`{=html}

### 4. Backspace Handling

The `BACKSPACE` procedure allows users to correct typing mistakes.

-   Moves the typing position backward.
-   Removes the previous character from the screen.
-   Decreases the correct-character counter if the deleted character was correct.
-   Preserves the total number of printable character attempts.

**Backspace Demonstration:**

`<img src="Images/backspace.png" alt="Character correction using Backspace">`{=html}

### 5. Sentence Management

The program stores eight predefined sentences and their addresses in a lookup table.

When the user reaches the end of a sentence, the program automatically clears the relevant rows and displays the next sentence.

After the last sentence, the program returns to the first sentence.

**Automatic Sentence Transition:**

`<img src="Images/next-sentence.png" alt="Next sentence displayed automatically">`{=html}

------------------------------------------------------------------------

## 🧩 Main Procedures

  ---------------------------------------------------------------------------------------------
  Procedure                           Purpose
  ----------------------------------- ---------------------------------------------------------
  `MAIN`                              Initializes the program and manages the main loop

  `NOW`                               Retrieves the current time in seconds within the hour

  `TICK`                              Calculates elapsed time and updates the countdown

  `TYPECHAR`                          Validates and displays typed characters

  `BACKSPACE`                         Deletes the previous character and adjusts correct hits

  `SHOWSENT`                          Displays the current sentence

  `SHOWTIME`                          Displays the remaining time

  `CLEARROW`                          Clears a selected screen row

  `SETCUR`                            Sets the cursor position

  `PRINTNUM`                          Converts and prints a numeric value

  `PRINTCHAR`                         Prints a single character

  `PRINTSTR`                          Prints a dollar-terminated string
  ---------------------------------------------------------------------------------------------

------------------------------------------------------------------------

## 🗄️ Data & Memory Management

  Variable    Purpose
  ----------- -------------------------------------------------
  `SENTNO`    Current sentence index
  `SENTP`     Address of the current sentence
  `POS`       Current typing position
  `OKS`       Tracks whether each typed character is correct
  `KEYS`      Total printable character attempts
  `HITS`      Correct-character count, adjusted for deletions
  `T0`        Starting time
  `SECL`      Remaining test time
  `STARTED`   Indicates whether the timer has started
  `TAB`       Lookup table containing sentence addresses

------------------------------------------------------------------------

## 📊 Performance Metrics

### Words Per Minute (WPM)

Since the test lasts exactly one minute, the program calculates typing speed as:

``` text
WPM = HITS / 5
```

Five characters are treated as one standard typing word.

### Typing Accuracy

``` text
Accuracy (%) = (HITS × 100) / KEYS
```

Deleted printable attempts remain included in `KEYS`. Both calculations use integer division, so fractional results are truncated.

**Final Results Screen:**

`<img src="Images/results.png" alt="Final WPM and accuracy results">`{=html}

------------------------------------------------------------------------

## 🎮 How to Use

1.  Assemble and run `Final.asm` using a compatible assembler and DOS environment.
2.  Read the sentence displayed on the screen.
3.  Start typing to activate the timer.
4.  Use Backspace to correct mistakes.
5.  Continue typing until the countdown reaches zero.
6.  Review the final WPM and accuracy results.

Press `ESC` during the test to exit.

------------------------------------------------------------------------

## 📁 Project Structure

``` text
Typing-Test/
├── Final.asm
├── README.md
└── Images/
    ├── start-screen.png
    ├── typing-feedback.png
    ├── countdown.png
    ├── backspace.png
    ├── next-sentence.png
    └── results.png
```

------------------------------------------------------------------------

## 🎯 Learning Outcomes

-   Understanding 8086 registers and memory addressing.
-   Working with BIOS and DOS interrupts.
-   Implementing conditional jumps and loops.
-   Managing arrays, pointers, and lookup tables.
-   Implementing timer-based program logic.
-   Using procedures and the stack.
-   Performing integer arithmetic and displaying numeric results.

------------------------------------------------------------------------

## 📚 References

-   [Intel Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
-   [MASM Programmer's Guide](https://www.pcjs.org/documents/books/mspl13/masm/mpguide/)
-   [Ralf Brown's Interrupt List](https://www.ctyme.com/rbrown.htm)

------------------------------------------------------------------------

## 🏁 Conclusion

This project demonstrates how a functional and interactive typing test can be implemented using 8086 Assembly Language without external libraries or a graphical interface.

It combines keyboard handling, screen management, timing, character validation, and performance calculations into a modular low-level programming project.
