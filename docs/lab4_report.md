# Lab 4 Report
**Noah Tegeder**
**EELE 467**

## Project Overview
For this lab, a custom hardware component called led_patterns was created to drive the FPGA board LEDs with five separate patterns. The final product needed to show the patterns on the LED array, with each pattern flashing through at different speeds. The switches and the buttons on the board were used to configure which pattern should be displayed. On a button press, the LEDs needed to display the value from the switches for one second, and then begin the pattern that the switches value was associated with. If there was no pattern associated with the value, the pattern that was occurring before the button press continued. The other button on the board needed to reset the system to display pattern 0. One LED on the board needed to flash at a base period to show the board is working as intended.
The five patterns had different transition speeds and different behaviors:
- Pattern 0: One LED shifting right at 1/2 the base period.
- Pattern 1: Two LEDs shifting left at 1/4 the base period.
- Pattern 2: Shows a 7-bit up counter, counting at 2 * base period.
- Pattern 3: Shows a 7-bit down counter, counting as 1/8 the base period.
- Pattern 4: User-defined pattern. Described in implementation details section.

## System Architecture

### Overall System
**Basic System Diagram**
![Block diagram](assets/Lab4_BlockDiagram.png)


Each pattern had to be drive at different transition rates, so a clock generator component was developed to create a different transition rate clock for each pattern, and a base transition rate clock. The clock generator took in the board's clock frequency to create the output clocks. Each pattern had its own pattern updater, and had a 7-bit output based on what the pattern should look like on the LEDs. Every cycle of the input clock to a pattern updater component caused the output pattern to be updated to its next state. Then, each output from the pattern generator was sent to a pattern selection state machine. The state machine defined a state for each pattern and a state for the second after a button press. It monitored the button and the switches to switch the pattern being displayed on the board's LEDs.

**LED State Machine Diagram**
![State machine](assets/Lab4_StateMachine.png)

Each pattern constantly updated, but only the pattern from the state machines current state was displayed on the LEDs. The value on the switches determined which state was entered after the display for one second state.



## Implementation Details
For the fifth pattern, pattern4, a custom pattern was implemented. The output was split into two vectors, one containing the three leftmost bits, and one containing the four rightmost bits. On the leftmost vector, one lit LED rotated right through at 1 * base_period. On the rightmost vector, one lit LED rotated left through at 1 * base_period. This 1 * base_period is different from all the other pattern transition speeds.