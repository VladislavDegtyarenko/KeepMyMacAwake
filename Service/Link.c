#include <CoreFoundation/CoreFoundation.h>
#include "Link.h"
#include <IOKit/IOKitLib.h>
#include <sys/socket.h>
#include <sys/un.h>
#include <unistd.h>

#ifndef SOCKET_PATH
#define SOCKET_PATH "/var/run/local.keepmymacawake.sock"
#endif

/** Read the live power setting. An unavailable value is distinct from Off. */
int sleepDisabled(void) {
    io_service_t domain = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("IOPMrootDomain"));
    if (!domain) {
        return -1;
    }

    CFTypeRef value = IORegistryEntryCreateCFProperty(domain, CFSTR("SleepDisabled"), NULL, 0);
    IOObjectRelease(domain);
    if (!value) {
        return -1;
    }

    int result = CFEqual(value, kCFBooleanTrue) ? 1 : CFEqual(value, kCFBooleanFalse) ? 0 : -1;
    CFRelease(value);
    return result;
}

/** Connect to the local service without allowing a broken pipe to terminate the app. */
int connectService(void) {
    struct sockaddr_un address = {.sun_family = AF_UNIX, .sun_path = SOCKET_PATH};
    int fd = socket(AF_UNIX, SOCK_STREAM, 0);
    int enabled = 1;
    struct timeval timeout = {.tv_sec = 3};
    setsockopt(fd, SOL_SOCKET, SO_NOSIGPIPE, &enabled, sizeof(enabled));
    setsockopt(fd, SOL_SOCKET, SO_RCVTIMEO, &timeout, sizeof(timeout));
    if (connect(fd, (struct sockaddr *)&address, sizeof(address)) != 0) {
        close(fd);
        return -1;
    }

    return fd;
}

/** Return the service acknowledgement, or an error on timeout or disconnect. */
int sendCommand(int fd, char command) {
    char reply = 0;
    if (write(fd, &command, 1) != 1 || read(fd, &reply, 1) != 1) {
        return -1;
    }

    return reply;
}
