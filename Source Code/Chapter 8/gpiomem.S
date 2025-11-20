// Various macros to access the GPIO pins
// on the Raspberry Pi.
//
// X19 - memory map address.
//

#include <asm/unistd.h>

.equ	pagelen, 64 * 1024 * 1024
.equ	setregoffset, 28
.equ    clrregoffset, 40
.equ	PROT_READ, 1
.equ	PROT_WRITE, 2
.equ	MAP_SHARED, 1
.equ	O_RDWR,   2

.global	mapMem, nanoSleep, GPIODirectionOut, GPIOTurnOn, GPIOTurnOff

// Function to map memory for GPIO Registers
mapMem:
    str     LR, [SP, #-16]!  // Push LR
    ldr     X0, =devmem	     // GPIO device file
    mov     X1, O_RDWR	     // read/write
    bl      openFile	     // Open the device    
	
    ADDS    X4, XZR, X0	     // fd for memmap
    // check for error and print error msg if necessary
    B.PL    done1            // pos number file opened ok
    MOV	    X0, #1           // stdout
    LDR	    X1, =memOpnErr
    LDR	    X2, =memOpnsz    // Error msg
    LDR	    W2, [X2]
    BL	    writeFile
    mov     X0, #0           // Use 0 return code
    mov     X8, #__NR_exit
    svc     0                // Linux command to terminate program

// Setup can call the mmap2 Linux service
done1: ldr  X5, =gpioaddr    // address we want / 4096
    ldr	    X5, [X5]	     // load the address
    mov	    X1, #pagelen     // size of mem we want
    mov	    X2, #(PROT_READ + PROT_WRITE) // mem protection options
    mov	    X3, #MAP_SHARED  // mem share options
    mov	    X0, #0	     // let linux choose a virtual address
    mov	    X8, #__NR_mmap   // mmap service num
    svc	    0		     // call service
    ADDS    X19, XZR, X0     // keep the returned virtual address
    // check for error and print error msg if necessary
    B.PL    done2            // pos number file opened ok
    MOV	    X0, #1           // stdout
    LDR	    X1, =memMapErr
    LDR	    X2, =memMapsz    // Error msg
    LDR	    W2, [X2]
    BL	    writeFile
    mov     X0, #0           // Use 0 return code
    mov     X8, #__NR_exit
    svc     0                // Linux command to terminate program

done2:
    ldr    LR, [SP], #16     // Pop LR
    ret

// Function nanoSleep to sleep .1 second
// Calls Linux nanosleep entry point.
// Pass a reference to a timespec in both X0 and X1
// First is input time to sleep in seconds and nanoseconds.
// Second is time left to sleep if interrupted (which we ignore)
nanoSleep:
     ldr     X0, =timespecsec
     ldr     X1, =timespecsec
     mov     x8, #__NR_nanosleep
     svc     0
     ret
        
GPIODirectionOut:
    mov      X2, X0	        // pin number
    mov      W4, #3		// must shift by register
    lsl      X2, X2, X4		// Multiply by 8
    add      X2, X2, #4		// Want control register
    add      X2, X2, #0xD0000   // GPIO status and ctrl regs
    add      X2, X2, X19        // Virtual address
    mov      X3, #5		// Value to write
    str      W3, [X2]	        // Write the control reg
	
// Enable pad register for pin
    mov	     X2, X0		// pin number
    mov	     w4, #2		// must shift by register
    lsl	     X2, X2, X4		// Multiply by 4
    add	     X2, X2, #4		// Skip voltage select
    add      X2, X2, #0xf0000   // Pad regs 
    add      X2, X2, X19	// virtual address
    mov      X3, #0x10		// Value to write
    str	     W3, [X2]	        // Write the control reg
	
// Set RIO Output enable for pin
    mov      X3, X0		// pin number
    mov      X2, X19
    add      X2, X2, #0xe0000   // RIO 	
    add      X2, X2, #0x2000    // for  RIOSet
    add      X2, X2, #4         // For OE register
    mov      X3, #1
    lsl      X3, X3, X0         // Shift by pin number
    str      W3, [X2]           // do the rioSet
    ret
	
GPIOTurnOn:
// Set RIO Output for pin
    mov	X2, #0xe0000            // RIO 	
    add X2, X2, #0x2000         // for  RIOSet (out register is first)
    add	X2, X2, X19
    mov X3, #1
    lsl	X3, X3, X0		// Shift by pin number
    str	W3, [X2]	
    ret
	
GPIOTurnOff:  
// Clear RIO Output for pin
    mov	X2, X19
    add	X2, X2, #0xe0000       // RIO 	
    add X2, X2, #0x3000        // for  RIOClear
    mov X3, #1
    lsl	X3, X3, X0             // Shift by pin number
    str	W3, [X2]	
    ret

.data
timespecsec:   .dword   0
timespecnano:  .dword   100000000
devmem:	       .asciz  "/dev/mem"
memOpnErr:     .asciz  "Failed to open /dev/mem\n"
memOpnsz:      .word  .-memOpnErr 
memMapErr:     .asciz  "Failed to map memory\n"
memMapsz:      .word  .-memMapErr 
	       .align  4 // relign after strings
gpioaddr:      .dword   0x1f00000000	// mem address of gpio registers


.text
