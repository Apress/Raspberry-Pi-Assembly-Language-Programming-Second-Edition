#include <stdio.h>

#define BUFFERSIZE 250

char *tstStr = "This is a test!";
char outStr[BUFFERSIZE];

typedef unsigned char byte;

/* WARNING: Unknown calling convention */

int main(void)

{
  char cVar1;
  char *pcVar2;
  long lVar3;
 
  pcVar2 = tstStr;
  lVar3 = 0;
  do {
    cVar1 = pcVar2[lVar3];
    while ((byte)(cVar1 + 0x9fU) < 0x1a) {
      outStr[lVar3] = cVar1 + -0x20;
      lVar3 = lVar3 + 1;
      cVar1 = pcVar2[lVar3];
    }
    outStr[lVar3] = cVar1;
    lVar3 = lVar3 + 1;
  } while (cVar1 != '\0');
  printf("Input: %s\nOutput: %s\n", tstStr,outStr);
  return 0;
}

