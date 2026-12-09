import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:x3vpn/core/localization/l10n.dart';
import 'package:x3vpn/data/models/api_models.dart';
import 'package:x3vpn/pages/vpn/models/vpn_location.dart';
import 'package:x3vpn/pages/vpn/widgets/server_picker/modern_server_picker.dart';
import 'package:x3vpn/routes/app_routes.dart';

void main() {
  setUp(() => Get.testMode = true);
  tearDown(Get.reset);

  testWidgets('country can be opened again after returning from server list',
      (tester) async {
    const singapore = VpnLocation(
      country: Country(
        idCountry: '199',
        name: 'Singapore',
        flag: '🇸🇬',
        iso2: 'SG',
      ),
      totalServer: 1,
    );

    await tester.pumpWidget(
      GetMaterialApp(
        localizationsDelegates: L10n.localizationsDelegates,
        supportedLocales: L10n.supportedLocales,
        getPages: [
          GetPage(
            name: AppRoutes.serverSelection,
            page: () => Scaffold(
              body: Builder(
                builder: (context) => Center(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Back from servers'),
                  ),
                ),
              ),
            ),
          ),
        ],
        home: Scaffold(
          body: ModernServerPicker(
            locations: const [singapore],
            selectedLocation: VpnLocation.initial(),
            onRandomServerChange: () async {},
            onServerChange: (_) async {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Singapore'));
    await tester.pumpAndSettle();
    expect(find.text('Back from servers'), findsOneWidget);

    await tester.tap(find.text('Back from servers'));
    await tester.pumpAndSettle();
    expect(find.text('Singapore'), findsOneWidget);

    await tester.tap(find.text('Singapore'));
    await tester.pumpAndSettle();
    expect(find.text('Back from servers'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
