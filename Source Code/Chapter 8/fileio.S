// Various functions to perform file I/O

#include <asm/unistd.h>

.equ	O_RDONLY, 0
.equ	O_WRONLY, 1
.equ	O_RDWR,   2
.equ	O_CREAT,  0100
.equ    O_DSYNC,00010000
.equ    __O_SYNC,04000000
.equ    O_SYNC,__O_SYNC|O_DSYNC
.equ	S_RDWR,   0666
.equ	AT_FDCWD, -100

.global openFile, ioctlFile, writeFile, flushClose

// Open a file
// Parameters:
//	X0 = pointer to null terminated file name
//	X1 = open flags
// Return code from open service in X0
openFile:   // (fileName, flags)
        mov         X2, X1		// Shift flag parameter to match open
        mov         X1, X0		// Shift file name parameter
	mov         X0, #AT_FDCWD       // First open service parameter
	mov	    X3, #S_RDWR		// RW access rights
        mov	    X8, #__NR_openat	// Linux file open service
        svc         0
        ret

// Call file's IOCTL routine
// Parameters match the Linux service IOCTL call.
ioctlFile:   // (fd, command, buffer)
        mov         X8, #__NR_ioctl
        svc         0
        ret

writeFile:      // (fd, buffer, length)
        mov     X8, #__NR_write
        svc     0
        ret
        
// Sync (flush) and close the file        
flushClose:  // (fd)
//fsync syscall      
        mov         X8, #__NR_fsync
        svc         0

//close syscall
        mov         X8, #__NR_close
        svc         0
        ret
