# Lab 11: Platform Device Driver
**Noah Tegeder**
**EELE 467**

## Overview
For this lab, I wrote a device driver in C, tested it a few different ways, and used it to control the FPGA LEDs. Then I used a different C file to control the LEDs as well, and wrote some code so that it would show the same custom pattern I implemented in lab 4. Then I updated the driver with new code to add some attributes that I could read and write to, controlling the LEDs in yet another way. This allowed me to access the registers from the putty terminal. Then I wrote a couple bash scripts to show patterns and change the base period.

## Questions
1. What is the purpose of the platform bus?
It connects to the hardware devices that are not discoverable, allowing the OS to be informed that they exist, as well as what resources are available to them.
2. Why is the device driver’s compatible property important?
It binds drivers to devices and allows the system to know what devices can be used.
3. What is the probe function’s purpose?
It verifies the device is correct and is viable and sets up the necessary data for it.
4. How does your driver know what memory addresses are associated with your device?
We set the addresses in the device that the driver is compatible with.
5. What are the two ways we can write to our device’s registers? In other words, what subsystems do we use to write to our registers?
We use the misc subsystem, with a character device or creating a device attribute for the registers and using sysfs to export them 
6. What is the purpose of our struct led_patterns_dev state container?
It contains the state of the device and has everything that needs to be associated with the device.

