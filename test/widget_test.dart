import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:vendorsync/core/constants/app_constants.dart';
import 'package:vendorsync/main.dart';
import 'package:vendorsync/providers/auth_provider.dart';
import 'package:vendorsync/services/local_storage_service.dart';

void main() {
  testWidgets('VendorSync splash shows app name', (WidgetTester tester) async {
    final storage = LocalStorageService();
    await storage.init();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<LocalStorageService>.value(value: storage),
          ChangeNotifierProvider(
            create: (_) => AuthProvider(storage),
          ),
        ],
        child: const VendorSyncApp(),
      ),
    );

    await tester.pump();
    expect(find.text(AppConstants.appName), findsOneWidget);
  });
}
