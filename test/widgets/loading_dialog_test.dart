import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:x3vpn/core/localization/l10n.dart';
import 'package:x3vpn/widgets/shared/loading_dialog.dart';

void main() {
  testWidgets('hide removes only its dialog, even below another route',
      (tester) async {
    late BuildContext pageContext;
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: L10n.localizationsDelegates,
      supportedLocales: L10n.supportedLocales,
      home: Builder(builder: (context) {
        pageContext = context;
        return const Scaffold(body: Text('home'));
      }),
    ));
    await tester.pumpAndSettle();
    LoadingDialog.show(pageContext, animationAsset: null);
    await tester.pump();
    Navigator.of(pageContext).push(MaterialPageRoute<void>(
      builder: (_) => const Scaffold(body: Text('login')),
    ));
    await tester.pump(const Duration(seconds: 1));
    LoadingDialog.hide(pageContext);
    await tester.pumpAndSettle();
    expect(find.text('login'), findsOneWidget);
    LoadingDialog.hide(pageContext);
    await tester.pumpAndSettle();
    expect(find.text('login'), findsOneWidget);
    Navigator.of(pageContext).pop();
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
