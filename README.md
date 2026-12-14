# مساعد

A small Flutter chat app built on the design tokens extracted from
`com.deepseek.chat` (`design-spec.json`): background `#0F0F0F`, surface
`#18181B`, accent `#426EFE`, type 16/12/8 sp, gaps 20/2 dp, motion 75/150/200/300 ms,
and the `fragment_open_enter` page transition (300 ms fade plus a slight slide
from the right, `easeOutCubic`).

Screens: splash, chat list, conversation with typing indicator, model sheet.

## Build

    flutter pub get
    flutter build apk --release

The release key is not in this repo. CI writes `android/key.properties` and the
keystore from the `KEYSTORE_B64` and `KEY_PROPERTIES` secrets; with neither set
the build falls back to debug signing.

## Frames

`test/shots_test.dart` renders the screens and the frame-by-frame video with
`flutter test test/shots_test.dart --update-goldens`. It loads Roboto, Noto Sans
Arabic and the Material icon font from the local Flutter SDK and the system font
directory, because the test sandbox has no fonts of its own.
