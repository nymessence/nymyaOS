#include <stdio.h>

// Simple NymyaOS syscall example
int nymya_syscall_example(int param) {
    printf("Nymya syscall called with param: %d\n", param);
    return param * 2;
}