#!/bin/sh
set -eu
cd "$(dirname "$0")"
export MACOSX_DEPLOYMENT_TARGET=14.0
APP=KeepMyMacAwake.app/Contents
mkdir -p "$APP/MacOS" "$APP/Resources" .build
cp Info.plist "$APP/"
cp Assets/AppIcon.icns "$APP/Resources/"
cp -R Assets/*.lproj "$APP/Resources/"
clang -Wall -Wextra -Werror -O2 -c Service/Link.c -o .build/Link.o
clang -Wall -Wextra -Werror -O2 Service/Daemon.c .build/Link.o -framework IOKit -framework CoreFoundation -o "$APP/Resources/SleepService"
HASH=$(shasum -a 256 "$APP/Resources/SleepService" | cut -d ' ' -f 1)
echo "let SERVICE_HASH = \"$HASH\"" > .build/Hash.swift
swiftc -O -module-cache-path .build/modules -import-objc-header Service/Link.h App/*.swift .build/Hash.swift .build/Link.o -framework IOKit -o "$APP/MacOS/KeepMyMacAwake"
codesign --force --sign - KeepMyMacAwake.app
codesign --verify --strict KeepMyMacAwake.app
touch KeepMyMacAwake.app
