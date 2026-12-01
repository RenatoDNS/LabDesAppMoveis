import 'package:carteira_vacinas_pet/models/vacina.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('converte a vacina para Map e de volta', () {
    final vacina = Vacina(
      id: 1,
      nomePet: 'Rex',
      especie: 'Cão',
      vacina: 'V10',
      veterinario: 'Dra. Ana',
      dataAplicacao: DateTime(2026, 12, 1),
      proximaDose: DateTime(2027, 12, 1),
      reforcoFeito: true,
    );

    final mapa = vacina.toMap();
    expect(mapa['reforco_feito'], 1);
    expect(mapa['data_aplicacao'], '2026-12-01T00:00:00.000');

    final copia = Vacina.fromMap(mapa);
    expect(copia.nomePet, 'Rex');
    expect(copia.proximaDose, DateTime(2027, 12, 1));
    expect(copia.reforcoFeito, true);
  });
}
