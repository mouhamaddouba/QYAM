import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:qyam_novers_mobile/app.dart';
import 'package:qyam_novers_mobile/app/core/network/mock/mock_database.dart';
import 'package:qyam_novers_mobile/app/core/storage/app_storage.dart';
import 'package:qyam_novers_mobile/app/core/utils/app_network_utils.dart';
import 'package:qyam_novers_mobile/app/features/auth/domain/entities/login_data.dart';
import 'package:qyam_novers_mobile/app/features/auth/core/utils/auth_user_utils.dart';
import 'package:qyam_novers_mobile/app/global_widgets/app_bottom_bar_widget.dart';

/// Runs the real app on the mock backend: splash -> dashboard, then visits
/// every tab, to catch layout or runtime errors in the new design.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final directory = await Directory.systemTemp.createTemp('qyam_test');

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (MethodCall call) async => directory.path,
    );

    await initializeDateFormatting();
    await GetStorage.init();
    AppNetworkUtilsImpl.init();
  });

  Future<void> loginAs(String phone) async {
    final response = MockDatabase.instance.handle(
      method: 'POST',
      uri: Uri.parse('http://x/api/MobAccounts/Login'),
      body: {
        'phoneNumber': phone,
        'password': MockDatabase.demoPassword,
      },
    );
    final data = response.body['data'] as Map<String, dynamic>;

    await AuthUserUtils.saveLoginData(
      loginData: LoginData.fromJson(data),
    );
    await AppStorage.write(AppStorage.isLoggedIn, true);
    await AppStorage.write(AppStorage.isStudent, data['isStudent']);
  }

  Future<void> visitAllTabs(WidgetTester tester) async {
    // Splash (2s) + depth transition + first data
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 2));

    expect(find.byType(AppBottomBarWidget), findsOneWidget);

    final bar = tester.widget<AppBottomBarWidget>(
      find.byType(AppBottomBarWidget),
    );

    for (var index = 0; index < bar.items.length; index++) {
      bar.onTap(index);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
    }
  }

  Widget app() => ScreenUtilInit(
        designSize: const Size(375, 812),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, widget) => const App(),
      );

  testWidgets('student dashboard renders every tab on mock data', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await loginAs(MockDatabase.studentPhone);
    await tester.pumpWidget(app());
    await visitAllTabs(tester);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    Get.reset();
    AppNetworkUtilsImpl.init();
  });

  testWidgets('teacher dashboard renders every tab on mock data', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await loginAs(MockDatabase.teacherPhone);
    await tester.pumpWidget(app());
    await visitAllTabs(tester);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });
}
