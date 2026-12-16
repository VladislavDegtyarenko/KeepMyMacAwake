#include <string.h>
#include <assert.h>
#include <stdio.h>
#include <sys/socket.h>
#include <unistd.h>

#define TESTING
#define SOCKET_PATH "test.sock"
#define MARKER "test.marker"
#define main daemonMain

static int disabled;

/** Simulate the power property without touching macOS settings. */
int sleepDisabled(void) {
    return disabled;
}

/** Mirror setting changes in memory for the session tests. */
static int setDisabled(int value) {
    disabled = value;
    return 1;
}

#include "../Service/Daemon.c"
#undef main

/** Send a sequence followed by a disconnect and verify all replies. */
static void check(const char *commands, const char *expected) {
    int pair[2];
    assert(socketpair(AF_UNIX, SOCK_STREAM, 0, pair) == 0);
    assert(write(pair[0], commands, strlen(commands)) == (ssize_t)strlen(commands));
    shutdown(pair[0], SHUT_WR);
    serve(pair[1]);
    close(pair[1]);

    char replies[32] = {0};
    assert(read(pair[0], replies, sizeof(replies)) == (ssize_t)strlen(expected));
    assert(strcmp(replies, expected) == 0);
    assert(access(MARKER, F_OK) != 0);
    close(pair[0]);
}

int main(void) {
    check("1110", "1110");
    assert(disabled == 0);
    check("1", "1E");
    assert(disabled == 0);
    check("x", "");
    disabled = 1;
    check("1", "B");
    assert(disabled == 1);

    close(open(MARKER, O_CREAT | O_WRONLY, 0600));
    assert(restore() && disabled == 0);
    puts("Service lifecycle checks passed");
}
