import 'package:flutter_test/flutter_test.dart';
import 'package:geolocalizacao/main.dart';

void main() {
  testWidgets('abre a tela do mapa com o título', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Minha Localização'), findsOneWidget);
  });
}
