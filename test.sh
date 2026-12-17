#!/bin/sh
set -eu
cd "$(dirname "$0")"
mkdir -p .build
swiftc -module-cache-path .build/modules App/AppLanguage.swift App/Power.swift Tests/main.swift -o .build/tests
.build/tests
clang -Wall -Wextra -Werror Tests/Service.c -o .build/service-tests
cd .build
./service-tests
