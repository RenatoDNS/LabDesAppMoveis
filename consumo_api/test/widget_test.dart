import 'package:consumo_api/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('mostra o campo do CEP e avisa quando o CEP é inválido',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Home()));

    expect(find.byType(TextField), findsOneWidget);
    expect(find.text("Buscar CEP"), findsOneWidget);

    // CEP com menos de 8 números não chega a chamar a API
    await tester.enterText(find.byType(TextField), "123");
    await tester.tap(find.text("Buscar CEP"));
    await tester.pump();

    expect(find.text("CEP inválido, digite 8 números"), findsOneWidget);
  });
}
