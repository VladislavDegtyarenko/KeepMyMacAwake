#include "Link.h"
#include <fcntl.h>
#include <signal.h>
#include <stdlib.h>
#include <sys/socket.h>
#include <sys/stat.h>
#include <sys/un.h>
#include <sys/wait.h>
#include <unistd.h>

#ifndef SOCKET_PATH
#define SOCKET_PATH "/var/run/local.keepmymacawake.sock"
#define MARKER "/var/db/local.keepmymacawake.active"
#endif

#ifndef TESTING
/** Only run the two fixed power commands. Verify the resulting kernel property. */
static int setDisabled(int disabled) {
    pid_t child = fork();
    if (child == 0) {
        execl("/usr/bin/pmset", "pmset", "-a", "disablesleep", disabled ? "1" : "0", NULL);
        _exit(127);
    }

    int status;
    if (child < 0 || waitpid(child, &status, 0) != child || status != 0) {
        return 0;
    }

    for (int attempt = 0; attempt < 20; attempt++) {
        if (sleepDisabled() == disabled) {
            return 1;
        }

        usleep(50000);
    }

    return 0;
}
#endif

/** The marker survives service crashes and reboots. Only undo our own change. */
static int restore(void) {
    if (access(MARKER, F_OK) != 0) {
        return 1;
    }

    return setDisabled(0) && unlink(MARKER) == 0;
}

/** Hold the change only while the original client sends periodic heartbeats. */
static void serve(int fd) {
    struct timeval timeout = {.tv_sec = 15};
    if (setsockopt(fd, SOL_SOCKET, SO_RCVTIMEO, &timeout, sizeof(timeout)) != 0) {
        return;
    }

    char command;
    if (read(fd, &command, 1) != 1 || command != '1') {
        return;
    }

    int initial = sleepDisabled();
    if (initial != 0) {
        write(fd, initial == 1 ? "B" : "E", 1);
        return;
    }

    int marker = open(MARKER, O_WRONLY | O_CREAT | O_EXCL, 0600);
    if (marker < 0) {
        write(fd, "E", 1);
        return;
    }

    int saved = fsync(marker) == 0;
    close(marker);
    if (saved && setDisabled(1)) {
        while (sleepDisabled() == 1 && write(fd, "1", 1) == 1) {
            if (read(fd, &command, 1) != 1 || command != '1') {
                break;
            }
        }
    }

    int restored = restore();
    write(fd, restored && command == '0' ? "0" : "E", 1);
}

/** Accept one session at a time from the user who installed the service. */
int main(int argc, char **argv) {
    if (argc != 2 || !restore()) {
        return 1;
    }

    uid_t owner = (uid_t)strtoul(argv[1], NULL, 10);
    signal(SIGPIPE, SIG_IGN);
    struct sockaddr_un address = {.sun_family = AF_UNIX, .sun_path = SOCKET_PATH};
    int listener = socket(AF_UNIX, SOCK_STREAM, 0);
    unlink(SOCKET_PATH);
    if (bind(listener, (struct sockaddr *)&address, sizeof(address)) ||
        chown(SOCKET_PATH, owner, -1) || chmod(SOCKET_PATH, 0600) || listen(listener, 4)) {
        return 1;
    }

    for (;;) {
        int fd = accept(listener, NULL, NULL);
        uid_t uid;
        gid_t gid;
        if (fd < 0) {
            return 1;
        }

        if (getpeereid(fd, &uid, &gid) == 0 && uid == owner) {
            serve(fd);
        }

        close(fd);
        if (!restore()) {
            return 1;
        }
    }
}
