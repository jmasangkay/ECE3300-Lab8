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

![FSM State Diagram](https://github.com/jmasangkay/ECE3300-Lab8/blob/main/images/Lab%208%20-%20Diagram%202.png)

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

### 1. Parking FSM Testbench

**File:** parking_fsm_tb.v

Verifies valid entering and exiting sequences, pedestrian detection, invalid sequences, incomplete sequences, and single-clock-cycle output pulses.

![Parking FSM Simulation 1](images/Simulation_Lab%208/Screenshot%202026-12-08%20202443.png)

![Parking FSM Simulation 2](images/Simulation_Lab%208/Screenshot%202026-12-08%20202503.png)

### 2. Occupancy Counter Testbench

**File:** occupancy_counter_tb.v

Verifies incrementing, decrementing, resetting, overflow protection, and underflow protection.

![Occupancy Counter Simulation 1](images/Simulation_Lab%208/Screenshot%202026-12-08%20202940.png)

![Occupancy Counter Simulation 2](images/Simulation_Lab%208/Screenshot%202026-12-08%20203000.png)

### 3. Parking System Testbench

**File:** parking_system_tb.v

Verifies the integration of the finite state machine and occupancy counter. The counter increases or decreases only after a valid sensor sequence is detected.

![Parking System Simulation 1](images/Simulation_Lab%208/Screenshot%202026-12-08%20203257.png)

![Parking System Simulation 2](images/Simulation_Lab%208/Screenshot%202026-12-08%20203311.png)

### 4. Debouncer Testbench

**File:** debouncer_tb.v

Verifies that unwanted pushbutton transitions are filtered out and that stable button presses and releases are detected correctly.

![Debouncer Simulation 1](images/Simulation_Lab%208/Screenshot%202026-12-08%20203611.png)

![Debouncer Simulation 2](images/Simulation_Lab%208/Screenshot%202026-12-08%20203627.png)

### 5. Seven-Segment Display Testbench

**File:** seven_segment_tb.v

Verifies decimal conversion, digit selection, display multiplexing, and seven-segment display outputs.

![Seven Segment Simulation 1](images/Simulation_Lab%208/Screenshot%202026-12-08%20203940.png)

![Seven Segment Simulation 2](images/Simulation_Lab%208/Screenshot%202026-12-08%20203956.png)

### 6. Top-Level Testbench

**File:** top_parking_tb.v

Verifies the operation of the complete parking lot occupancy system, including the debouncers, finite state machine, occupancy counter, and seven-segment display.

![Top Level Simulation 1](images/Simulation_Lab%208/Screenshot%202026-12-08%20204319.png)

![Top Level Simulation 2](images/Simulation_Lab%208/Screenshot%202026-12-08%20204332.png)

## FPGA Implementation

The complete system was synthesized, implemented, and programmed onto the Nexys A7-100T FPGA board using the modified XDC constraints file.

The left and right pushbuttons were used to simulate sensor activity, while the center button was used to reset the occupancy counter.

### XDC Constraints

The Nexys-A7-100T-Master.xdc file was modified to connect the following components to the top-level Verilog module:

- 100 MHz system clock
- Left pushbutton
- Right pushbutton
- Center pushbutton
- Seven-segment display segments
- Eight display anodes
- Decimal point

All unused switches, LEDs, and other board components were left disabled in the constraints file.

## Physical Board Testing

| Test | Expected Result | Status |
|---|---|---|
| Initial Reset | 000 | Passed |
| Car Entering | 000 → 001 | Passed |
| Car Exiting | 001 → 000 | Passed |
| Left Sensor Pedestrian | Remains at 001 | Passed |
| Right Sensor Pedestrian | Remains at 001 | Passed |
| Multiple Cars Entering | 001 → 002 → 003 | Passed |
| Multiple Cars Exiting | 003 → 002 → 001 → 000 | Passed |
| Underflow Protection | Remains at 000 | Passed |
| Reset from Nonzero Count | 001 → 000 | Passed |

All nine physical FPGA board tests passed successfully.

## FPGA Demonstration Video

The following video demonstrates the parking lot occupancy counter operating on the Nexys A7-100T FPGA board.

[Click here to watch the Lab 8 FPGA demonstration on Google Drive](https://drive.google.com/file/d/1eQO5_CFkktKKALfGr4kUnnUDZevQrtvH/view?usp=drivesdk)

## Conclusion

In this lab, I successfully designed and implemented a parking lot occupancy counter using Verilog and the Nexys A7-100T FPGA board. The finite state machine correctly detected cars entering and exiting while ignoring pedestrian activity and invalid sensor sequences.

The occupancy counter maintained the total number of cars, and the seven-segment display successfully displayed the current occupancy. The debouncers ensured reliable pushbutton operation by filtering unwanted transitions.

Through this lab, I gained a better understanding of finite state machines, sequential logic, up/down counters, debouncing, display multiplexing, and FPGA system integration. All nine physical board tests passed successfully.****
