import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'package:akll_bte_tabikim/app/app_bootstrap.dart';
import 'package:akll_bte_tabikim/app/app_widget.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Intl.defaultLocale = 'tr_TR';
  await initializeDateFormatting('tr_TR');

  runApp(const AppBootstrap(child: AppWidget()));
}
