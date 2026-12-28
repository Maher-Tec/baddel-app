import 'package:badeli/core/app_version.dart';
import 'package:badeli/core/update_checker.dart';
import 'package:badeli/widgets/dashboard/app_version_footer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> show(WidgetTester tester, UpdateInfo? update) =>
      tester.pumpWidget(
        MaterialApp(home: Scaffold(body: AppVersionFooter(update: update))),
      );

  testWidgets('shows only the installed version when up to date', (
    tester,
  ) async {
    await show(tester, null);
    expect(find.textContaining('v$appVersion'), findsOneWidget);
    expect(find.byType(TextButton), findsNothing);
  });

  testWidgets('offers the new version when there is one', (tester) async {
    await show(tester, const UpdateInfo(version: '9.9.9', url: ''));
    expect(find.text('Get Baddel 9.9.9'), findsOneWidget);
  });
}
