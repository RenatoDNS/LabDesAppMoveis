// Classe de dados que representa uma vacina aplicada em um pet
class Vacina {
  // O id é gerado pelo SQLite, por isso fica nulo antes de salvar
  int? id;
  String nomePet;
  String especie;
  String vacina;
  String veterinario;
  DateTime dataAplicacao;
  DateTime proximaDose;
  bool reforcoFeito;

  Vacina({
    this.id,
    required this.nomePet,
    required this.especie,
    required this.vacina,
    required this.veterinario,
    required this.dataAplicacao,
    required this.proximaDose,
    this.reforcoFeito = false,
  });

  // Valores aceitos na coluna especie
  static const List<String> especies = ['Cão', 'Gato', 'Ave', 'Roedor', 'Outro'];

  // Converte o objeto em Map para gravar no banco.
  // As datas vão como texto ISO 8601 e o bool vira 0 ou 1
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome_pet': nomePet,
      'especie': especie,
      'vacina': vacina,
      'veterinario': veterinario,
      'data_aplicacao': dataAplicacao.toIso8601String(),
      'proxima_dose': proximaDose.toIso8601String(),
      'reforco_feito': reforcoFeito ? 1 : 0,
    };
  }

  // Cria o objeto a partir de uma linha lida do banco
  factory Vacina.fromMap(Map<String, dynamic> map) {
    return Vacina(
      id: map['id'],
      nomePet: map['nome_pet'],
      especie: map['especie'],
      vacina: map['vacina'],
      veterinario: map['veterinario'],
      dataAplicacao: DateTime.parse(map['data_aplicacao']),
      proximaDose: DateTime.parse(map['proxima_dose']),
      reforcoFeito: map['reforco_feito'] == 1,
    );
  }
}
