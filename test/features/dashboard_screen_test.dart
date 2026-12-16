import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_app/domain/models.dart';
import 'package:wiremit_app/features/dashboard/dashboard_screen.dart';
import 'package:wm_ui/wm_ui.dart';

import '../helpers.dart';

void main() {
  testWidgets('shows skeletons, then the balance and card status', (
    tester,
  ) async {
    final repo = FakeDashboardRepository();
    await tester.pumpWidget(testApp(const DashboardScreen(), dashboard: repo));

    expect(find.byType(Skeleton), findsWidgets);

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('USD 1,240.50'), findsOneWidget);
    expect(find.text('Rudo'), findsOneWidget);
    expect(find.text('Not in wallet'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);
  });

  testWidgets('shows the error state and recovers on retry', (tester) async {
    final repo = FakeDashboardRepository(fail: true);
    await tester.pumpWidget(testApp(const DashboardScreen(), dashboard: repo));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('We couldn\'t load your account'), findsOneWidget);
    expect(find.text('USD 1,240.50'), findsNothing);

    repo.fail = false;
    await tester.tap(find.text('Try again'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('USD 1,240.50'), findsOneWidget);
    expect(repo.calls, 2);
  });

  testWidgets('hides and shows the balance', (tester) async {
    await tester.pumpWidget(testApp(const DashboardScreen()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    await tester.tap(find.byTooltip('Hide balance'));
    await tester.pump();

    expect(find.text('USD 1,240.50'), findsNothing);
    expect(find.text('USD ••••••'), findsOneWidget);
  });

  testWidgets('shows the wallet status once the card is added', (tester) async {
    final repo = FakeDashboardRepository(
      data: sampleDashboard(walletStatus: WalletStatus.inGoogleWallet),
    );
    await tester.pumpWidget(testApp(const DashboardScreen(), dashboard: repo));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('In Google Wallet'), findsOneWidget);
  });
}
