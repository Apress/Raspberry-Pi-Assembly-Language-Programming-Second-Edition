//
// Assembler program to flash three LEDs connnected to the
// Raspberry Pi GPIO port using direct memory access.
//
// W6 - loop variable to flash lights 10 times
//

#include <asm/unistd.h>

.global _start, _end	            // Provide program starting address
_start:
        str     LR, [SP, #-16]!	// Push LR
        bl      mapMem
        bl      nanoSleep

        mov     X0, #17
        bl      GPIODirectionOut
        mov     X0, #27
        bl      GPIODirectionOut
        mov     X0, #22
        bl      GPIODirectionOut
        // setup a loop counter for 10 iterations
        mov         W6, #10

loop:   mov          X0, #17
        bl           GPIOTurnOn
        bl           nanoSleep
        mov          X0, #17
        bl           GPIOTurnOff
        mov          X0, #27
        bl           GPIOTurnOn
        bl            nanoSleep
        mov          X0, #27
        bl           GPIOTurnOff
        mov          X0, #22
        bl           GPIOTurnOn
        bl           nanoSleep
        mov          X0, #22
        bl           GPIOTurnOff
        //decrement loop counter and see if we loop
        subs    W6, W6, #1      // Subtract 1 from loop register setting status register
        b.ne     loop        // If we haven't counted down to 0 then loop

_end:   ldr         LR, [SP], #16	// Pop LR
        mov     X0, #0      // Use 0 return code
        mov     X8, #__NR_exit
        svc     0           // Linus command to terminate program


