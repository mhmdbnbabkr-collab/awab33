import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_messenger/main.dart';

void main() {
  testWidgets('welcome screen is Arabic and RTL', (tester) async {
    await tester.pumpWidget(const NexusApp());

    expect(find.text('NEXUS'), findsOneWidget);
    expect(find.text('أهلاً بيك 👋'), findsOneWidget);
    expect(find.text('إنشاء الحساب'), findsOneWidget);
    expect(find.text('رقم الهاتف'), findsOneWidget);
    expect(find.text('كلمة المرور (8 أحرف على الأقل)'), findsOneWidget);
    expect(Directionality.of(tester.element(find.text('أهلاً بيك 👋'))),
        TextDirection.rtl);
  });

  testWidgets('registration form requires valid credentials', (tester) async {
    await tester.pumpWidget(const NexusApp());
    await tester.tap(find.text('إنشاء الحساب'));
    await tester.pump();
    expect(find.text('أدخل البيانات المطلوبة، وكلمة مرور من 8 أحرف على الأقل'),
        findsOneWidget);
    expect(find.text('أهلاً بيك 👋'), findsOneWidget);
  });
}
