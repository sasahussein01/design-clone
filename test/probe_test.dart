import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('probe', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: ColoredBox(
          color: Color(0xFF000000),
          child: Column(
            children: <Widget>[
              Icon(Icons.add_rounded, size: 40, color: Color(0xFFFFFFFF)),
              Text(
                'Latin Abc 123',
                style: TextStyle(color: Color(0xFFFFFFFF), fontSize: 20),
              ),
              Text(
                'عربي',
                style: TextStyle(color: Color(0xFFFFFFFF), fontSize: 20),
              ),
            ],
          ),
        ),
      ),
    );
    await expectLater(
      find.byType(Column),
      matchesGoldenFile('goldens/probe.png'),
    );
  });
}
