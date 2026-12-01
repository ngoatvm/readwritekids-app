import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_theme.dart';
import '../features/auth/application/auth_controller.dart';
import '../features/sync/application/sync_controller.dart';
import 'router.dart';

class ReadWriteKidsApp extends ConsumerStatefulWidget {
  const ReadWriteKidsApp({super.key});

  @override
  ConsumerState<ReadWriteKidsApp> createState() => _ReadWriteKidsAppState();
}

class _ReadWriteKidsAppState extends ConsumerState<ReadWriteKidsApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Upload any waiting results when the app comes back to the foreground.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) ref.read(syncControllerProvider.notifier).syncSoon();
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    // Upload any waiting results as soon as a session is confirmed (launch, sign-in).
    ref.listen(authControllerProvider.select((s) => s.status), (_, status) {
      if (status == AuthStatus.authenticated) ref.read(syncControllerProvider.notifier).syncSoon();
    });
    return MaterialApp.router(
      title: 'ReadWrite Kids',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.light,
      // The child palette is designed for light mode only.
      themeMode: ThemeMode.light,
      routerConfig: router,
    );
  }
}
