// #MODELO: classe IMUTÁVEL = campos final + construtor const + parâmetros nomeados required.
// TROCAR: renomeie a classe com F2 (ex.: Item -> Aluno) e troque os campos pelos da prova.
// Tipo do campo: texto -> String | número inteiro -> int | número com vírgula -> double
//                sim/não -> bool | data -> DateTime

class Item {
  final String nome;
  final String email;
  final String codigo; // dígitos guardados como String (pode começar com 0)
  final int quantidade; // int: converter com int.parse ANTES de criar o objeto

  const Item({
    required this.nome,
    required this.email,
    required this.codigo,
    required this.quantidade,
  });

  // #GETTERS: valor CALCULADO a partir dos campos. Uso: item.primeiraPalavra (sem parênteses)

  // Primeira palavra: "Caneta Azul Fina" -> "Caneta"
  String get primeiraPalavra => nome.split(' ').first;

  // Última palavra: "Caneta Azul Fina" -> "Fina"
  String get ultimaPalavra => nome.split(' ').last;

  // Formatar cortando a String com substring(inicio, fim) — fim NÃO entra:
  // "12345678" -> "1234-5678"
  String get codigoFormatado {
    if (codigo.length < 8) return codigo; // proteção: não quebra se vier curto
    final parte1 = codigo.substring(0, 4); // posições 0,1,2,3
    final parte2 = codigo.substring(4); // da posição 4 até o fim
    return '$parte1-$parte2';
  }

  // RECEITAS DE substring (s = a String):
  //   2 primeiros              -> s.substring(0, 2)
  //   4 últimos                -> s.substring(s.length - 4)
  //   miolo (sem 2 primeiros
  //   e sem 4 últimos)         -> s.substring(2, s.length - 4)
  //   Ex. telefone 10 ou 11:     '(${s.substring(0, 2)}) ${s.substring(2, s.length - 4)}-${s.substring(s.length - 4)}'
  //   Ex. CPF 11 dígitos:        '${s.substring(0, 3)}.${s.substring(3, 6)}.${s.substring(6, 9)}-${s.substring(9)}'
  //   Ex. CEP 8 dígitos:         '${s.substring(0, 5)}-${s.substring(5)}'

  // OUTROS GETTERS COMUNS:
  // String get iniciais => nome.split(' ').map((p) => p[0]).join();     // "Ana Souza" -> "AS"
  // String get nomeMaiusculo => nome.toUpperCase();
  // bool get emFalta => quantidade == 0;
  // String get quantidadeTexto => '$quantidade unidades';
  // String get precoTexto => 'R\$ ${preco.toStringAsFixed(2).replaceAll('.', ',')}'; // R$ 10,50
  // String get situacao => nota >= 6 ? 'Aprovado' : 'Reprovado';
}
