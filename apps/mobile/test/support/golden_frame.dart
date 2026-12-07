import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neopbx/design/design.dart';
import 'package:neopbx/features/dialpad/dial_contacts.dart';
import 'package:neopbx/features/dialpad/dial_controller.dart';
import 'package:neopbx/l10n/l10n.dart';

import 'harness.dart';

/// The three looks every golden test draws.
enum Look {
  light(false, 1),
  dark(true, 1),
  large(false, 2);

  const Look(this.isDark, this.textScale);

  final bool isDark;
  final double textScale;
}

const goldenKey = ValueKey('golden');

/// Pumps [child] in the app's theme for [look] at [width], [height] tall
/// (null: as tall as the child) and returns the finder to compare.
Future<Finder> pumpLook(
  WidgetTester tester,
  Widget child, {
  required Look look,
  double width = 390,
  double? height,
  Locale locale = const Locale('en'),
  EdgeInsets padding = const EdgeInsets.all(NeoSpace.s4),
}) async {
  tester.view
    ..physicalSize = Size(width, height ?? 2400)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final colors = look.isDark ? neoDark : neoLight;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [dialContactsProvider.overrideWithValue(const FakeDialContacts())],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: neoTheme(colors),
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(look.textScale), disableAnimations: true),
            child: Scaffold(
              backgroundColor: colors.canvas,
              body: height == null
                  ? SingleChildScrollView(
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: RepaintBoundary(
                          key: goldenKey,
                          child: Container(color: colors.bg, width: width, padding: padding, child: child),
                        ),
                      ),
                    )
                  : RepaintBoundary(
                      key: goldenKey,
                      child: Container(color: colors.bg, width: width, height: height, padding: padding, child: child),
                    ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await settleImages(tester);
  expect(tester.takeException(), isNull, reason: 'nothing may overflow in $look');
  return find.byKey(goldenKey);
}
