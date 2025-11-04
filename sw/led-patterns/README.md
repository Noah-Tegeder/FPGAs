usage: led-patterns [-h] [-v] [-p VALUE,TIME ...] [-f FILE]
options:
-h            Show this help message and exit
-v            Verbose output (show pattern/time info)
-p VALUE,TIME Display VALUE (hex) on LEDs for TIME (ms); can repeat
-f FILE       Read pattern/time pairs from FILE

Examples: 
```
./led-patterns -v -f test.txt
./led-patterns -p 0x55,100 -p 0xff,500
```

compilation:
arm-linux-gnueabihf-gcc -o led-patterns -Wall led-patterns.c