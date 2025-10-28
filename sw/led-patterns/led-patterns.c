#include <stdio.h>
#include <unistd.h>
#include <signal.h>
#include <stdlib.h>
#include <stdint.h>

static volatile int keepRunning = 1;
int hflag = 0;
int vflag = 0;
int pflag = 0;
int fflag = 0;
char *patterns[1000]; 
int time[1000];
char *filename;


void intHandler(int dummy) {
    keepRunning = 0;
}

parse_args(int argc, char *argv[])
{
    int opt;
    while((opt = getopt(argc, argv, “:if:lrx”)) != -1) 
    { 
        switch(opt) 
        { 
            case ‘h’: 
                hflag = 1; 
                break; 
            case ‘v’: 
                vflag = 1;
                break; 
            case ‘p’: 
                pflag++;
                
                break; 
            case ‘f’: 
                fflag = 1;
                break; 
        } 
    } 
}


int main(int argc, char **argv)
{
    signal(SIGINT, intHandler);
    while(keepRunning)
    {

    }

}