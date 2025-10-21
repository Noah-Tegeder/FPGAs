# Lab 6 Report
**Noah Tegeder**
**EELE 467**

## System Architecture
**Basic System Diagram**
![Block diagram](assets/Lab6_BlockDiagram.png)

This lab built off of the hardware designed in lab 4. The patterns for the FPGA board LEDs were still running, but the project was altered slightly. The goal was to work towards being able to control the hardware using software. The quartus project was changed to include a hard processor system (HPS), and a new led_patterns component was created called, led_patterns_avalon that instantiates the preexisting led_patterns component. Registers were created (yellow blocks in the diagram) in this avalon component which will be used to access and control the hardware on the FPGA via software. An IP core was created and added to the project, and it was verified to still function on the FPGA as in lab 4.


## Register Map
Three registers were created: led_reg, base_period_reg, and led_control_reg. The bottom 8 bits of led_reg are the only ones of import so far, and are mapped to the led_reg signal in the led_patterns component, which will be used to control the board LEDs depending on led_control_reg. The bottom bit of led_control_reg determines whether the board LEDs are controlled by the hardware state machine or the led_reg register. The bottom 8 bits of the base_period_reg register will be used to alter the base transition speed of the board LEDs. 

**led_reg**
![State machine](assets/LEDreg.png)
**base_period_reg**
![State machine](assets/BaseperiodReg.png)
**led_control_reg**
![State machine](assets/LEDcontrolReg.png)

**Register Addresses**
| Address | Register        |
|---------|-----------------|
| 00      | led_control_reg |
| 01      | led_reg         |
|10       | base_period_reg |



## Platform Designer
These registers were connected to the ARM CPU using a memory-mapped bus. We used the FPGA-HPS lightweight bridge, with the Avalon protocol.
The base address of the avalon component in platform designer is 0x0000_0000.