import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:taller3/providers/data_provider.dart';
import 'package:taller3/providers/post_provider.dart';
import 'package:taller3/providers/secret_provider.dart';
import 'package:taller3/screens/hub_screen.dart';

void main() {
  testWidgets('Hub muestra los tres módulos del proyecto', (tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => DataProvider()),
          ChangeNotifierProvider(create: (_) => PostProvider()),
          ChangeNotifierProvider(create: (_) => SecretProvider()),
        ],
        child: const MaterialApp(home: HubScreen()),
      ),
    );

    expect(find.text('MVP Flutter — Arquitectura Modular'), findsOneWidget);
    expect(find.text('Dual Persistence (SQLite / Hive)'), findsOneWidget);
    expect(find.text('Conectividad REST (JSONPlaceholder)'), findsOneWidget);
    expect(find.text('Almacenamiento Seguro Nativo'), findsOneWidget);
  });
}
