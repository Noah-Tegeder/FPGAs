#!/bin/bash
SW_LED_CONTROL="/sys/devices/platform/ff200000.led_patterns/sw_led_control"
BASE_PERIOD="/sys/devices/platform/ff200000.led_patterns/base_period"
LED_REG="/sys/devices/platform/ff200000.led_patterns/led_reg"
# Enable hardware-control mode
echo 1 > $SW_LED_CONTROL
echo 4 > $BASE_PERIOD
echo 0 > $SW_LED_CONTROL