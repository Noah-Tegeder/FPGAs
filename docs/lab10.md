# Lab 10: Device Trees
**Noah Tegeder**
**EELE 467**

## Overview
For this lab, I had to first read up on some general information about device trees. I created the led-patterns device tree, and then compiled the device tree and booted the FPGA using the new .dtb file that was created. I then explored using the HPS and some commands on putty to control the user LED on the FPGA board. I then configured the kernel to enable the heartbeat trigger on the led, and then changed the LED node in the device tree to be a green heartbeat LED. Now, the user LED pulses in twos with a short period.

## Questions
1. What is the purpose of a device tree?

A device tree is used to describe hardware. It is a data structure that describes many aspects of the hardware, and is passed to the OS at boot time. It can be used to abstract some specifics and saves one from hard coding every little detail about a device into the OS. It makes development much easier/ less time consuming.
