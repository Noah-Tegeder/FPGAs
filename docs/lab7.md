# Lab 7
**Noah Tegeder**
**EELE 467**

## Overview
For this lab, I had use platform designer to add the JTAG to avalon bridge, allowing the system to be controlled by software. I added software control functionality to my led_patterns component, and then tested it with system console in quartus. Then I accessed the memory and registers using devmem, and then created my own devmem program using code from the lab handout. I demoed the lab, showing that I could switch the FPGA between hardware and software control modes, showed I could change the LEDs using the led_reg register, and showed I could change the base transition period of the LED patterns using the registers.

## Questions
1. What hex value did you write to base_period to have a 0.125 second base period?
I wrote 0x10 to base_period.
2. What hex value did you write to base_period to have a 0.5625 second base period?
I wrote 0b01001000 to base_period.
3. In your own words, summarize the devmem.c program given in this lab.
The devmem.c program defines functions that the user can use to read and write to registers with the FPGA board.
4. What was the most confusing part of devmem.c?
The most confusing part of the devmem.c file is understanding how the functions take inputs. Without the void function, it would be very difficult to see/know what format the devmem call needs to be in. It is also hard to understand the page and offset details.
