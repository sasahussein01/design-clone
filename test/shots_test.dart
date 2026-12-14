import 'dart:io';
import 'dart:typed_data';

import 'package:design_clone/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';

/// The test sandbox has no system fonts, so the frames load the same faces the
/// phone uses: Roboto for Latin, Noto Sans Arabic as the Arabic fallback, and
/// the Material icon font.
const List<String> _weights = <String>['Regular', 'Medium', 'SemiBold', 'Bold'];

Future<void> _loadFamily(String family, List<String> paths) async {
  final FontLoader loader = FontLoader(family);
  for (final String path in paths) {
    final File f = File(path);
    loader.addFont(
      f.readAsBytes().then((Uint8List b) => ByteData.view(b.buffer)),
    );
  }
  await loader.load();
}

Future<void> _loadFonts() async {
  const String sdk = '/tmp/flutter/bin/cache/artifacts/material_fonts';
  await _loadFamily(
    'Roboto',
    <String>[
      'Regular',
      'Medium',
      'Bold',
    ].map((String w) => '$sdk/Roboto-$w.ttf').toList(),
  );
  await _loadFamily(
    'NotoArabic',
    _weights
        .map(
          (String w) => '/usr/share/fonts/truetype/noto/NotoSansArabic-$w.ttf',
        )
        .toList(),
  );
  await _loadFamily('MaterialIcons', <String>[
    '$sdk/MaterialIcons-Regular.otf',
  ]);
}

Future<void> _phone(WidgetTester tester) async {
  tester.view.physicalSize = const Size(780, 1688);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
}

Widget _app(Widget home) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: Ds.bg,
      fontFamily: 'Roboto',
      fontFamilyFallback: const <String>['NotoArabic'],
      colorScheme: const ColorScheme.dark(
        primary: Ds.accent,
        surface: Ds.surface,
      ),
    ),
    builder: (BuildContext context, Widget? child) => Directionality(
      textDirection: TextDirection.rtl,
      child: child ?? const SizedBox.shrink(),
    ),
    home: home,
  );
}

Future<void> _shot(String name) async {
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
}

void main() {
  setUpAll(() async {
    await _loadFonts();
    CloneApp.fontFamily = 'Roboto';
    CloneApp.fontFamilyFallback = const <String>['NotoArabic'];
  });

  testWidgets('the splash wordmark', (WidgetTester tester) async {
    await _phone(tester);
    await tester.pumpWidget(const CloneApp());
    await tester.pump(const Duration(milliseconds: 400));
    await _shot('clone_splash');
  });

  testWidgets('the chat list', (WidgetTester tester) async {
    await _phone(tester);
    await tester.pumpWidget(_app(const ChatListPage()));
    await tester.pump(const Duration(milliseconds: 400));
    await _shot('clone_list');
  });

  testWidgets('a conversation', (WidgetTester tester) async {
    await _phone(tester);
    await tester.pumpWidget(
      _app(const ConversationPage(title: 'خطة مذاكرة الفيزياء')),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await _shot('clone_chat');
  });

  testWidgets('the assistant typing', (WidgetTester tester) async {
    await _phone(tester);
    await tester.pumpWidget(
      _app(
        const ConversationPage(title: 'خطة مذاكرة الفيزياء', autoPlay: true),
      ),
    );
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await _shot('clone_typing');
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await _shot('clone_reply');
  });

  testWidgets('the model sheet', (WidgetTester tester) async {
    await _phone(tester);
    await tester.pumpWidget(
      _app(const ConversationPage(title: 'خطة مذاكرة الفيزياء')),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('DeepSeek V3'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1000));
    await _shot('clone_models');
  });

  testWidgets('the app running, frame by frame', (WidgetTester tester) async {
    await _phone(tester);
    await tester.pumpWidget(_app(const ChatListPage(autoPlay: true)));
    await tester.pump(const Duration(milliseconds: 300));
    int n = 0;
    Future<void> grab() async {
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('video/f${n.toString().padLeft(3, '0')}.png'),
      );
      n++;
    }

    Future<void> run(int frames) async {
      for (int i = 0; i < frames; i++) {
        await tester.pump(const Duration(milliseconds: 33));
        await grab();
      }
    }

    // The list, then opening a conversation (fragment_open_enter).
    await run(4);
    await tester.tap(find.text('خطة مذاكرة الفيزياء'));
    await run(12);
    // The assistant typing, then its reply.
    await run(46);
    // The model sheet sliding up, then picking another model.
    await tester.tap(find.text('DeepSeek V3'));
    await run(12);
    await tester.tap(find.text('DeepSeek R1'));
    await run(16);
    // And back out to the list.
    await tester.tap(find.byIcon(Icons.arrow_forward_rounded));
    await run(12);
    expect(n, greaterThan(95));
  });
}
