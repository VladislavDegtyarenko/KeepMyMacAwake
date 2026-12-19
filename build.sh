#!/bin/sh
set -eu
cd "$(dirname "$0")"
export MACOSX_DEPLOYMENT_TARGET=14.0
APP=MyMacNeverSleeps.app/Contents
mkdir -p "$APP/MacOS" "$APP/Resources" .build
sh sparkle.sh
mkdir -p "$APP/Frameworks"
ditto .build/sparkle/Sparkle.framework "$APP/Frameworks/Sparkle.framework"
cp .build/sparkle/LICENSE "$APP/Resources/Sparkle-LICENSE"
cp Info.plist "$APP/"
if [ -n "${SPARKLE_PUBLIC_KEY:-}" ]; then
    plutil -insert SUPublicEDKey -string "$SPARKLE_PUBLIC_KEY" "$APP/Info.plist"
fi
cp Assets/AppIcon.icns "$APP/Resources/"
cp -R Assets/*.lproj "$APP/Resources/"
clang -Wall -Wextra -Werror -O2 -c Service/Link.c -o .build/Link.o
clang -Wall -Wextra -Werror -O2 Service/Daemon.c .build/Link.o -framework IOKit -framework CoreFoundation -o "$APP/Resources/SleepService"
HASH=$(shasum -a 256 "$APP/Resources/SleepService" | cut -d ' ' -f 1)
echo "let SERVICE_HASH = \"$HASH\"" > .build/Hash.swift
swiftc -O -F .build/sparkle -framework Sparkle -Xlinker -rpath -Xlinker @executable_path/../Frameworks -module-cache-path .build/modules -import-objc-header Service/Link.h App/*.swift .build/Hash.swift .build/Link.o -framework IOKit -o "$APP/MacOS/MyMacNeverSleeps"
codesign --force --sign - MyMacNeverSleeps.app
codesign --verify --strict MyMacNeverSleeps.app
touch MyMacNeverSleeps.app
