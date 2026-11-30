import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart' show Intl;

import 'app/bindings/initial_binding.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'app/theme/app_theme.dart';
import 'core/services/storage_service.dart';
import 'data/repositories/finance_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Tampilkan pesan error di layar (bukan kotak abu-abu) supaya mudah dilacak.
  ErrorWidget.builder = (FlutterErrorDetails details) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Material(
        color: Colors.white,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Text(
            '${details.exceptionAsString()}\n\n${details.stack}',
            style: const TextStyle(color: Colors.red, fontSize: 11),
          ),
        ),
      ),
    );
  };

  try {
    await initializeDateFormatting('id_ID');
    Intl.defaultLocale = 'id_ID';

    final storage = await StorageService().init();
    final repository = await FinanceRepository(storage).init();

    runApp(DompetRencanaApp(storage: storage, repository: repository));
  } catch (error, stack) {
    debugPrint('Init error: $error\n$stack');
    runApp(_InitErrorApp(message: '$error\n\n$stack'));
  }
}

/// Ditampilkan jika inisialisasi gagal, supaya tidak layar putih kosong.
class _InitErrorApp extends StatelessWidget {
  final String message;

  const _InitErrorApp({Key? key, required this.message}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(title: const Text('Gagal memulai aplikasi')),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: SelectableText(message),
          ),
        ),
      ),
    );
  }
}

class DompetRencanaApp extends StatelessWidget {
  final StorageService storage;
  final FinanceRepository repository;

  const DompetRencanaApp({
    Key? key,
    required this.storage,
    required this.repository,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Dompet Rencana 2027',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialBinding: InitialBinding(storage, repository),
      initialRoute: AppRoutes.home,
      getPages: AppPages.pages,
    );
  }
}
