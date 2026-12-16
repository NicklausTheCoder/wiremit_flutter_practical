import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_app/domain/models.dart';
import 'package:wiremit_app/features/wallet/add_to_wallet_screen.dart';
import 'package:wiremit_app/features/wallet/wallet_result_screens.dart';

import '../helpers.dart';

Future<void> _enterCodeAndSubmit(WidgetTester tester, String code) async {
  await tester.enterText(find.byType(TextField), code);
  await tester.pump();
  await tester.tap(find.text('Verify and add card'));
  await tester.pump();
  await tester.pump();
}

void main() {
  const screen = AddToWalletScreen(provider: WalletProvider.google);

  testWidgets('verify button stays disabled until terms are accepted', (
    tester,
  ) async {
    await tester.pumpWidget(testApp(screen, wallet: FakeWalletRepository()));
    await tester.pump();

    await tester.enterText(find.byType(TextField), '123456');
    await tester.pump();
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a rejected code shows an error with attempts left', (
    tester,
  ) async {
    final wallet = FakeWalletRepository();
    await tester.pumpWidget(testApp(screen, wallet: wallet));
    await tester.pump();

    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    await _enterCodeAndSubmit(tester, '000000');

    expect(
      find.text('That code didn\'t work. 2 attempts left.'),
      findsOneWidget,
    );
    expect(wallet.verifyCalls, 1);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('three wrong codes end the flow', (tester) async {
    await tester.pumpWidget(testApp(screen, wallet: FakeWalletRepository()));
    await tester.pump();
    await tester.tap(find.byType(Checkbox));
    await tester.pump();

    for (var i = 0; i < 3; i++) {
      await _enterCodeAndSubmit(tester, '000000');
    }
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(WalletFailedScreen), findsOneWidget);
    expect(find.text('Too many incorrect codes'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a card that is not eligible goes to the failure screen', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(screen, wallet: FakeWalletRepository(notEligible: true)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('This card can\'t be added yet'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });
}
