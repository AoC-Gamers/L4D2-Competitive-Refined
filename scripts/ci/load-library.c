/* Probe one x86 library per process, resolving all external symbols at load time. */
#include <dlfcn.h>
#include <stdio.h>
#include <unistd.h>

int main(int argc, char **argv)
{
    if (argc != 2)
        return 2;

    if (!dlopen(argv[1], RTLD_NOW | RTLD_LOCAL)) {
        fprintf(stderr, "%s: %s\n", argv[1], dlerror());
        return 1;
    }

    /* The game and SourceMod are absent. Skip their modules' shutdown callbacks. */
    _exit(0);
}
