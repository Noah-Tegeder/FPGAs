/**
 * led-patterns.c
 *
 * EELE 467 – Lab 8: C LED Patterns
 *
 * This program writes LED patterns to the led_patterns_avalon component
 * through memory-mapped I/O using /dev/mem.
 *
 * Usage examples:
 *   ./led-patterns -p 0x55,500 -p 0x0f,1500
 *   ./led-patterns -f patterns.txt -v
 *
 * Press Ctrl+C to exit gracefully; resets hardware control mode before exit.
 */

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

// ---------- Binary print helper macros ----------
#define BYTE_TO_BINARY_PATTERN "%c%c%c%c%c%c%c%c"
#define BYTE_TO_BINARY(byte)  \
  ((byte) & 0x80 ? '1' : '0'), \
  ((byte) & 0x40 ? '1' : '0'), \
  ((byte) & 0x20 ? '1' : '0'), \
  ((byte) & 0x10 ? '1' : '0'), \
  ((byte) & 0x08 ? '1' : '0'), \
  ((byte) & 0x04 ? '1' : '0'), \
  ((byte) & 0x02 ? '1' : '0'), \
  ((byte) & 0x01 ? '1' : '0')

// ---------- Memory map constants ----------
#define LED_CTRL_ADDR 0xFF200000  // Software control register (1 = SW control)
#define LED_DATA_ADDR 0xFF200008  // LED output register (lower 8 bits = LEDs)
#define MAP_SPAN      0x1000      // Map 4 KB (1 page)

// ---------- Globals ----------
static volatile uint32_t *led_ctrl = NULL;
static volatile uint32_t *led_data = NULL;
static void *virtual_base = NULL;
static int fd_mem = -1;
static bool verbose_mode = false;
static bool running = true;

// ---------- Signal handler ----------
void handle_sigint(int sig)
{
    (void)sig;
    printf("\nCaught Ctrl+C, returning LED control to hardware...\n");
    if (led_ctrl)
        *led_ctrl = 0;  // Disable software control
    if (virtual_base)
        munmap((void *)virtual_base, MAP_SPAN);
    if (fd_mem != -1)
        close(fd_mem);
    exit(0);
}

// ---------- Usage text ----------
void print_usage(const char *progname)
{
    printf("usage: %s [-h] [-v] [-p VALUE,TIME ...] [-f FILE]\n\n", progname);
    printf("options:\n");
    printf("  -h            Show this help message and exit\n");
    printf("  -v            Verbose output (show pattern/time info)\n");
    printf("  -p VALUE,TIME Display VALUE (hex) on LEDs for TIME (ms); can repeat\n");
    printf("  -f FILE       Read pattern/time pairs from FILE\n\n");
    printf("Examples:\n");
    printf("  %s -p 0x55,500 -p 0x0f,1500\n", progname);
    printf("  %s -f patterns.txt -v\n\n", progname);
}

// ---------- Memory mapping setup ----------
int map_led_registers()
{
    fd_mem = open("/dev/mem", O_RDWR | O_SYNC);
    if (fd_mem == -1) {
        perror("Error opening /dev/mem");
        return -1;
    }

    // Map one page that contains both registers (0xFF200000–0xFF200FFF)
    virtual_base = mmap(NULL, MAP_SPAN, PROT_READ | PROT_WRITE,
                        MAP_SHARED, fd_mem, LED_CTRL_ADDR & ~(MAP_SPAN - 1));
    if (virtual_base == MAP_FAILED) {
        perror("Error mapping /dev/mem");
        close(fd_mem);
        return -1;
    }

    // Compute virtual addresses
    uintptr_t base_offset = LED_CTRL_ADDR & (MAP_SPAN - 1);
    led_ctrl = (uint32_t *)((uint8_t *)virtual_base + base_offset);
    led_data = (uint32_t *)((uint8_t *)virtual_base + (LED_DATA_ADDR - LED_CTRL_ADDR));

    // Enable software control mode
    *led_ctrl = 1;

    return 0;
}

// ---------- Display helper ----------
void display_pattern(uint32_t value, unsigned int time_ms)
{
    *led_data = value; // Write pattern to LED register

    if (verbose_mode) {
        printf("LED pattern = 0b" BYTE_TO_BINARY_PATTERN " Display time = %u msec\n",
               BYTE_TO_BINARY(value), time_ms);
        fflush(stdout);
    }

    struct timespec ts;
    ts.tv_sec = time_ms / 1000;
    ts.tv_nsec = (time_ms % 1000) * 1000000L;
    nanosleep(&ts, NULL);
}

// ---------- Parse a single -p argument ----------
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

// ---------- Main ----------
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
    uint32_t patterns[64];
    unsigned int times[64];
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
                    fprintf(stderr, "Error: -p and -f are mutually exclusive.\n");
                    return 1;
                }
                p_mode = true;
                if (count >= 64) {
                    fprintf(stderr, "Error: too many -p options.\n");
                    return 1;
                }
                if (!parse_pattern_arg(optarg, &patterns[count], &times[count])) {
                    fprintf(stderr, "Error: invalid format for -p: %s\n", optarg);
                    return 1;
                }
                count++;
                break;
            case 'f':
                if (p_mode) {
                    fprintf(stderr, "Error: -p and -f are mutually exclusive.\n");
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

    if (!p_mode && !f_mode) {
        fprintf(stderr, "Error: must specify -p or -f.\n");
        print_usage(argv[0]);
        return 1;
    }

    if (map_led_registers() != 0)
        return 1;

    // ---------- File mode ----------
    if (f_mode) {
        FILE *fp = fopen(filename, "r");
        if (!fp) {
            fprintf(stderr, "Error: cannot open file '%s': %s\n",
                    filename, strerror(errno));
            return 1;
        }

        uint32_t val;
        unsigned int t;
        while (fscanf(fp, "%x %u", &val, &t) == 2)
            display_pattern(val, t);

        fclose(fp);
        *led_ctrl = 0;
        munmap((void *)virtual_base, MAP_SPAN);
        close(fd_mem);
        return 0;
    }

    // ---------- Pattern mode (loop indefinitely) ----------
    while (running) {
        for (size_t i = 0; i < count; i++)
            display_pattern(patterns[i], times[i]);
    }

    *led_ctrl = 0;
    munmap((void *)virtual_base, MAP_SPAN);
    close(fd_mem);
    return 0;
}
