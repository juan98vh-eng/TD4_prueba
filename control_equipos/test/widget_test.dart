import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:control_equipos/main.dart';

void main() {
  testWidgets('App carga correctamente', (WidgetTester tester) async {
    await tester.pumpWidget(const ControlEquiposApp());
    await tester.pump();

    // Verifica que el MaterialApp se construyó sin errores.
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}