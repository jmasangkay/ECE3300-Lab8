# ECE 3300 - Lab 8: Parking Lot Occupancy Counter

## Objective

The objective of this lab is to design and implement a parking lot occupancy counter using a finite state machine (FSM), an up/down counter, debounced pushbuttons, and a seven-segment display on the Nexys A7-100T FPGA board.

The system determines whether a car is entering or exiting the parking lot based on the sequence of two sensor inputs. Pedestrians and invalid sensor sequences are ignored.

## Hardware and Software

- Nexys A7-100T FPGA Board
- Vivado 2022.2
- Verilog HDL
- 100 MHz System Clock

## System Operation

Two pushbuttons simulate the sensors located at the parking lot entrance and exit. The FSM monitors the order in which the sensors are activated and generates a one-clock-cycle pulse when a valid sequence is detected.

| Operation | Sensor Sequence |
|---|---|
| Car Entering | 00 → 10 → 11 → 01 → 00 |
| Car Exiting | 00 → 01 → 11 → 10 → 00 |
| Pedestrian A | 00 → 10 → 00 |
| Pedestrian B | 00 → 01 → 00 |

The occupancy counter increases by one when a car enters and decreases by one when a car exits. The counter has a range of 0 to 255 and includes overflow and underflow protection.

## FPGA Board Controls

| Button | Function |
|---|---|
| Left Button (BTNL) | Sensor A |
| Right Button (BTNR) | Sensor B |
| Center Button (BTNC) | Reset |

The current parking lot occupancy is displayed on the three rightmost digits of the seven-segment display.

## Design Modules

| Module | Description |
|---|---|
| parking_fsm.v | Detects cars entering and exiting based on sensor sequences. |
| occupancy_counter.v | Increases or decreases the occupancy count. |
| parking_system.v | Connects the FSM and occupancy counter. |
| debouncer.v | Removes unwanted transitions from the pushbuttons. |
| seven_segment.v | Converts the counter value into decimal digits and displays them. |
| top_parking.v | Integrates all modules into the complete FPGA system. |

## FSM State Diagram

![FSM State Diagram]([Images/fsm_state_diagram.png](https://github.com/jmasangkay/ECE3300-Lab8/blob/main/images/Lab%208%20-%20Diagram%202.png))

The FSM consists of eight states:

- IDLE
- ENTER_A
- ENTER_AB
- ENTER_B
- EXIT_B
- EXIT_AB
- EXIT_A
- INVALID

These states allow the system to distinguish between cars entering, cars exiting, pedestrians, and invalid sensor sequences.

## Simulation Results

(Screenshot 2026-12-08 202443.png) (Screenshot 2026-12-08 202503.png)
(Screenshot 2026-12-08 202940.png) (Screenshot 2026-12-08 203000.png)
(Screenshot 2026-12-08 203257.png) (Screenshot 2026-12-08 203311.png)
(Screenshot 2026-12-08 203611.png) (Screenshot 2026-12-08 203627.png)
(Screenshot 2026-12-08 203940.png) (Screenshot 2026-12-08 203956.png)
(Screenshot 2026-12-08 204319.png) (Screenshot 2026-12-08 204332.png)

### Parking FSM Testbench

Verifies valid entering and exiting sequences, pedestrian detection, invalid sequences, and single-clock-cycle output pulses.

![Parking FSM Testbench](Images/parking_fsm_tb.png)

### Occupancy Counter Testbench

Verifies incrementing, decrementing, resetting, overflow protection, and underflow protection.

![Occupancy Counter Testbench](Images/occupancy_counter_tb.png)

### Parking System Testbench

Verifies the integration of the FSM and occupancy counter.

![Parking System Testbench](Images/parking_system_tb.png)

### Debouncer Testbench

Verifies that unwanted pushbutton transitions are filtered out.

![Debouncer Testbench](Images/debouncer_tb.png)

### Seven-Segment Display Testbench

Verifies decimal conversion, digit selection, and seven-segment display outputs.

![Seven Segment Testbench](Images/seven_segment_tb.png)

### Top-Level Testbench

Verifies the operation of the complete parking lot occupancy system.

![Top Level Testbench](Images/top_parking_tb.png)

## FPGA Implementation

The complete system was synthesized, implemented, and programmed onto the Nexys A7-100T FPGA board using the modified XDC constraints file.

The left and right pushbuttons were used to simulate sensor activity, while the center button was used to reset the occupancy counter.

## Physical Board Testing

| Test | Expected Result | Status |
|---|---|---|
| Initial Reset | 000 | Passed |
| Car Entering | 000 → 001 | Passed |
| Car Exiting | 001 → 000 | Passed |
| Left Sensor Pedestrian | No change | Passed |
| Right Sensor Pedestrian | No change | Passed |
| Multiple Cars Entering | 001 → 002 → 003 | Passed |
| Multiple Cars Exiting | 003 → 002 → 001 → 000 | Passed |
| Underflow Protection | Remains at 000 | Passed |
| Reset from Nonzero Count | 001 → 000 | Passed |

All nine physical FPGA board tests passed successfully.

## FPGA Demonstration Video

[Click here to watch the Lab 8 FPGA demonstration on Google Drive](https://drive.google.com/file/d/1eQO5_CFkktKKALfGr4kUnnUDZevQrtvH/view?usp=drivesdk)

## Conclusion

In this lab, I successfully designed and implemented a parking lot occupancy counter using Verilog and the Nexys A7-100T FPGA board. The finite state machine correctly detected cars entering and exiting the parking lot while ignoring pedestrian activity and invalid sequences.

The occupancy counter maintained the total number of cars, and the seven-segment display successfully displayed the current occupancy. The debouncers ensured reliable pushbutton operation.

Through this lab, I gained a better understanding of finite state machines, sequential logic, up/down counters, debouncing, display multiplexing, and FPGA system integration. All nine physical board tests passed successfully.
