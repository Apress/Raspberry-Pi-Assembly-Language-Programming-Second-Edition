// Various functions to access the GPIO pins
// on the Raspberry Pi.
//
// X19 - file descriptor.
//

#include <asm/unistd.h>
.equ	O_WRONLY, 1

.global nanoSleep, GPIOOpenAndConfig, GPIOClose, GPIOSetPins

// Function nanoSleep to sleep .1 second
// Calls Linux nanosleep entry point.
// Pass a reference to a timespec in both X0 and X1
// First is input time to sleep in seconds and nanoseconds.
// Second is time left to sleep if interrupted (which we ignore)
nanoSleep:
        ldr         X0, =timespecsec
        ldr         X1, =timespecsec
        mov         x8, #__NR_nanosleep
        svc         0
        ret

// Function GPIOOpenAndConfig opens and configures
// the three GPIO pins being used. The data for the
// structures is defined in the data section below.
GPIOOpenAndConfig:
        str         LR, [SP, #-16]!	// Save LR
        ldr         X0, =gpiodevfile	// GPIO device file
        mov         X1, O_WRONLY	// Only using for output

        bl          openFile		// Open the device
        mov         X19, X0      	// save the file descriptor

// Call ioctl(fd, GPIO_V2_GET_LINE_IOCTL, &linereq)
        ldr         X1, =GPIO_V2_GET_LINE_IOCTL
        ldr         X1, [X1]
        ldr         X2, =linereq
        bl          ioctlFile 
        
// Call ioctl(linereqFd, GPIO_V2_LINE_SET_CONFIG_IOCTL, &linecfg)
        ldr         X0, =linereqFd
        ldr         X0, [X0]
        ldr         X1, =GPIO_V2_LINE_SET_CONFIG_IOCTL
        ldr         X1, [X1]
        ldr         X2, =linecfg
        bl          ioctlFile         
        
        ldr         LR, [SP], #16	// Restore LR
        ret

GPIOClose:
        str         LR, [SP, #-16]!
        mov         X0, X19
        bl          flushClose
        ldr         LR, [SP], #16
        ret

// Function GPIOSetPins to set all three pins at once
// Parameters:
//	X0: Bits for values of each output line configured
//
GPIOSetPins:  // (value)
        str         LR, [SP, #-16]!	// Push LR

// Call ioctl(linereqFd, GPIO_V2_LINE_SET_VALUES_IOCTL, linevals)
        ldr         X2, =linevalsBits
        str         X0, [X2]		// Save the valued passed in X0
        ldr         X0, =linereqFd
        ldr         X0, [X0]
        ldr         X1, =GPIO_V2_LINE_SET_VALUES_IOCTL
        ldr         X1, [X1]        
        bl          ioctlFile
        ldr         LR, [SP], #16        // Pop LR
        ret

.data
timespecsec:    .dword   0
timespecnano:   .dword   100000000
gpiodevfile:    .asciz   "/dev/gpiochip0"
        	.align   4
linereq:        // structuure from gpio.h
linereqOffsets:  .word  17, 27, 22	// Pins needed
                 .fill   61, 4, 0
linereqCconsumer: .fill  32, 1,  0
linereqConfig:   .fill   272, 1, 0
linereqNumLines: .word  3		// 3 Pins requested
linereqEventBufSize:  .fill 1, 4, 0
linereqPadding:  .fill   5, 4, 0
linereqFd:       .fill   1, 4, 0	// Returned file desciptor

linecfg:
linecfgFlags:   .quad   8
                .fill   264, 1,  0
linevals:
linevalsBits:   .quad   1
linevalMask:    .quad   7
.fill   16, 1, 0
GPIO_V2_GET_LINE_IOCTL: .quad          0xc250b407
GPIO_V2_LINE_SET_CONFIG_IOCTL:  .quad   0xc110b40d
GPIO_V2_LINE_SET_VALUES_IOCTL:  .quad   0xc010b40f