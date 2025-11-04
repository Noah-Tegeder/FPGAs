#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <stdbool.h>
#include <string.h>
#include <unistd.h>
#include <fcntl.h>
#include <sys/mman.h>
#include <signal.h>
#include <errno.h>
#include <getopt.h>
#include <time.h>

// Macro for verbose mode printing
#define HEX_TO_BINARY_VAL "%c%c%c%c%c%c%c%c"
#define HEX_TO_BINARY(byte)  \
  ((byte) & 0x80 ? '1' : '0'), \
  ((byte) & 0x40 ? '1' : '0'), \
  ((byte) & 0x20 ? '1' : '0'), \
  ((byte) & 0x10 ? '1' : '0'), \
  ((byte) & 0x08 ? '1' : '0'), \
  ((byte) & 0x04 ? '1' : '0'), \
  ((byte) & 0x02 ? '1' : '0'), \
  ((byte) & 0x01 ? '1' : '0')


#define LED_CTRL_ADDR  0xFF200000UL
#define LED_DATA_ADDR 0xFF200004UL 
#define PAGE_SIZE     0x1000UL      


static volatile uint32_t *led_ctrl = NULL;
static volatile uint32_t *led_data = NULL;
static void *virtual_base = NULL;
static int fd_mem = -1;
static bool verbose_mode = false;
static bool running = true;


// Useage
void print_usage(const char *progname)
{
    printf("usage: %s [-h] [-v] [-p VALUE,TIME ...] [-f FILE]\n\n", progname);
    printf("options:\n");
    printf("  -h            Show this help message and exit\n");
    printf("  -v            Verbose output (show pattern/time info)\n");
    printf("  -p VALUE,TIME Display VALUE (hex) on LEDs for TIME (ms); can repeat\n");
    printf("  -f FILE       Read pattern/time pairs from FILE\n\n");
}

/**
 * map_memory() - maps the memory addresses on the fpga to pointers
 * @No arguments
 *
 * Maps the LED_control and LED_data registers to pointers in software
 *
 * Return: returns 1 for error, 0 for success
 *
 */
int map_memory()
{

    int fd = open("/dev/mem", O_RDWR | O_SYNC);
    if (fd == -1)
    {
        fprintf(stderr, "failed to open /dev/mem.\n");
        return 1;
    }

    uint32_t page_aligned_addr = LED_CTRL_ADDR & ~(PAGE_SIZE - 1);
    uint32_t *page_virtual_addr = (uint32_t *)mmap(NULL, PAGE_SIZE,PROT_READ | PROT_WRITE, MAP_SHARED, fd, page_aligned_addr);
    if (page_virtual_addr == MAP_FAILED)
    {
        fprintf(stderr, "failed to map memory.\n");
        return 1;
    }
    // Compute virtual addresses
    // uintptr_t base_offset = LED_CTRL_ADDR & (PAGE_SIZE - 1);
    led_ctrl = (uint32_t *)(page_virtual_addr);
    led_data = (uint32_t *)(page_virtual_addr + 1);

    *led_ctrl = 1;

    return 0;
}


/**
 * Display pattern() - displays values on the FPGA LEDs
 * @value: The value to be displayed on the LEDSs
 * @time_ms: The time the value is displayed for
 *
 * Takes the value and time, assigning them to the pointers mapped to the 
 * memory in the FPGA. If the verbose mode was set, then the binary value 
 * of the LEDs and the time they are displayed is printed.
 *
 *
 * Return: none
 *
 */
void display_pattern(uint32_t value, unsigned int time_ms)
{
    *led_data = value; // Write pattern to LED register

    if (verbose_mode) {
        printf("LED pattern = 0b" HEX_TO_BINARY_VAL " Display time = %u msec\n", HEX_TO_BINARY(value), time_ms);
        fflush(stdout);
    }

    // Wait for time_ms
    struct timespec ts;
    ts.tv_sec = time_ms / 1000;
    ts.tv_nsec = (time_ms % 1000) * 1000000L;
    nanosleep(&ts, NULL);
}




/**
 * parse_pattern_arg() - checks the formatting of -p arguments 
 * @arg: argument caught by optarg
 * @value: The value to be displayed
 * @time: The time the value is to be displayed for
 *
 * Checks to see if the format of the argument given with -p is in the correct/expected format
 *
 *
 * Return: True for correct format, false for incorrect format
 *
 */
bool parse_pattern_arg(const char *arg, uint32_t *value, unsigned int *time)
{
    char *comma = strchr(arg, ',');
    if (!comma)
        return false;

    *comma = '\0';
    char *endptr = NULL;
    *value = strtoul(arg, &endptr, 0);
    if (endptr == arg || *endptr != '\0')
        return false;

    *time = strtoul(comma + 1, &endptr, 0);
    if (endptr == comma + 1 || *endptr != '\0')
        return false;

    return true;
}

// catch ctrl+c (I don't really know how this one works, thanks stack overflow)
void handle_sigint(int sig)
{
    (void)sig;
    printf("\nExiting process, returning LEDs to hardware control\n");
    if (led_ctrl)
        *led_ctrl = 0;  // Disable software control
    if (virtual_base)
        munmap((void *)virtual_base, PAGE_SIZE);
    if (fd_mem != -1)
        close(fd_mem);
    exit(0);
}

/**
 * main() - checks the arguments given and performs the required actions 
 * @argc: argument character (-p,-f,-v,-h)
 * @argv[]: argument given with the character
 *
 * Uses getopt to read the arguments and set the modes depending on which argument characters
 * were given. If there are no arguments or for -h, print the usage. For -p display the argument values 
 * on the LEDs. For -f, display the values in the file given in the argument. For -v, print out the 
 * values and times as they are displayed.
 *
 *
 * Return: 1 or 0
 *
 */
int main(int argc, char *argv[])
{
    signal(SIGINT, handle_sigint);

    if (argc == 1) {
        print_usage(argv[0]);
        return 1;
    }

    bool p_mode = false;
    bool f_mode = false;
    char *filename = NULL;
    uint32_t patterns[32];
    unsigned int times[32];
    size_t count = 0;

    int opt;
    while ((opt = getopt(argc, argv, "hvp:f:")) != -1) {
        switch (opt) {
            case 'h':
                print_usage(argv[0]);
                return 0;
            case 'v':
                verbose_mode = true;
                break;
            case 'p':
                if (f_mode) {
                    fprintf(stderr, "Error: Cannot call both -p and -f.\n");
                    return 1;
                }
                p_mode = true;
                if (count >= 32) {
                    fprintf(stderr, "Error: too many -p options.\n");
                    return 1;
                }
                if (!parse_pattern_arg(optarg, &patterns[count], &times[count])) 
                {
                    fprintf(stderr, "Error: invalid format for -p: %s\n", optarg);
                    return 1;
                }
                count++;
                break;
            case 'f':
                if (p_mode) {
                    fprintf(stderr, "Error: Cannot call both -p and -f.\n");
                    return 1;
                }
                f_mode = true;
                filename = optarg;
                break;
            default:
                print_usage(argv[0]);
                return 1;
        }
    }


    if (map_memory() != 0)
        return 1;


    // ---------- File mode ----------
    if (f_mode) {
        FILE *fp = fopen(filename, "r");
        if (!fp) {
            fprintf(stderr, "Error: cannot open file '%s': %s\n", filename, strerror(errno));
            return 1;
        }

        uint32_t val;
        unsigned int t;
        while (fscanf(fp, "%x %u", &val, &t) == 2)
            display_pattern(val, t);

        fclose(fp);
        *led_ctrl = 0;
        munmap((void *)virtual_base, PAGE_SIZE);
        close(fd_mem);
        return 0;
    }

    // ---------- Pattern mode (loop indefinitely) ----------
    while (running) {
        fprintf(stderr, "displaying pattern\n");
        for (size_t i = 0; i < count; i++)
            display_pattern(patterns[i], times[i]);
    }

    *led_ctrl = 0;
    munmap((void *)virtual_base, PAGE_SIZE);
    fprintf(stderr, "after unmapping\n");
    close(fd_mem);
    return 0;
}
