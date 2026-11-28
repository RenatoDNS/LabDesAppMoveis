import 'package:flutter_test/flutter_test.dart';

import 'package:notificacoes/main.dart';

void main() {
  testWidgets('mostra os botões de notificação', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Mostrar Notificação Simples'), findsOneWidget);
    expect(find.text('Agendar Notificação (5s)'), findsOneWidget);
    expect(find.text('Cancelar Todas as Notificações'), findsOneWidget);
  });
}
