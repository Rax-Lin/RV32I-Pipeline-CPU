int main(void) {
    int errors = 0;
    volatile int a = -1000003, b = 97;
    volatile unsigned ua = 0xf1234567u, ub = 12345u;
    volatile unsigned char *bytes = (volatile unsigned char *)0x300;
    volatile unsigned short *half = (volatile unsigned short *)0x304;
    volatile unsigned *word = (volatile unsigned *)0x308;
    volatile unsigned *alias = (volatile unsigned *)0x400;
    int mulhsu, divzero, remzero, overflow;
    __asm__ volatile ("mulhsu %0,%1,%2" : "=r"(mulhsu) : "r"(a), "r"(ub));
    __asm__ volatile ("div %0,%1,%2" : "=r"(divzero) : "r"(a), "r"(0));
    __asm__ volatile ("rem %0,%1,%2" : "=r"(remzero) : "r"(a), "r"(0));
    __asm__ volatile ("div %0,%1,%2" : "=r"(overflow) : "r"(0x80000000), "r"(-1));
    if (mulhsu != -3 || divzero != -1 || remzero != a || overflow != (int)0x80000000u) errors++;

    if (a * b != -97000291) errors++;
    if (a / b != -10309 || a % b != -30) errors++;
    if (ua / ub != 327713u || ua % ub != 3598u) errors++;
    if (((long long)a * b >> 32) != -1) errors++;
    if (((unsigned long long)ua * ub >> 32) != 11628u) errors++;
    bytes[0] = 0x80; bytes[1] = 0x7f;
    half[0] = 0x8123; word[0] = 0xdeadbeef;
    if ((signed char)bytes[0] != -128 || bytes[1] != 127) errors++;
    if ((signed short)half[0] != -32477 || word[0] != 0xdeadbeef) errors++;
    *alias = 0x12345678;
    if (*word != 0xdeadbeef || *alias != 0x12345678) errors++;
    for (int i = 0; i < 9; i++) {
        if (i < 5) errors += 0;
        else if (i >= 5 && i != 8) errors += 0;
    }
    return errors;
}
