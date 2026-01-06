import 'package:eaticket_kitchen_app/screen/layout_scaffold.dart';
import 'package:eaticket_kitchen_app/theme/custom_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_config/flutter_config.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'dart:io' show Platform;

String getApiEndpoint() {
  // For local development, use:
  // if (Platform.isAndroid) {
  //   return 'http://10.0.2.2:5000/';
  // } else {
  //   return 'http://127.0.0.1:5000/';
  // }
  return 'https://your-api-server.com/';
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterConfig.loadValueForTesting({'API_URL': getApiEndpoint()});
  // await FlutterConfig.loadEnvVariables();
  initializeDateFormatting('fr_FR', null)
      .then((_) => runApp(const ProviderScope(child: MyApp())));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Eaticket Kitchen App',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      home: const LayoutScaffold(),
    );
  }
}
