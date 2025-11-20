//
// Assembler program to flash three LEDs connnected to the
// Raspberry Pi GPIO port.
//
// W6 - loop variable to flash lights 10 times
//

#include <asm/unistd.h>

.global _start	  // Provide program starting address to linker

_start: bl      GPIOOpenAndConfig
       
        // setup a loop counter for 10 iterations
        mov         W6, #10

loop:   mov     X0, #1		// 001 First LED on, others off
        bl      GPIOSetPins
        bl      nanoSleep
        mov     X0, #2		// 010 Second LED on
        bl      GPIOSetPins
        bl      nanoSleep
        mov     X0, #4		// 100 Third LED on
        bl      GPIOSetPins
        bl      nanoSleep
        //decrement loop counter and see if we loop
        subs    W6, W6, #1      // Subtract 1 from loop register setting status register
        b.ne     loop           // If we haven't counted down to 0 then loop

_end:   bl      GPIOClose
        mov     X0, #0      // Use 0 return code
        mov     X8, #__NR_exit
        svc     0           // Linus command to terminate program
