# Preparação para a prova: Flutter + SQLite (PetVac)

A prova pede um app com quatro partes: um **modelo** (a classe que representa um registro), um **banco SQLite** que grava e lista esses registros, uma **tela de cadastro** com formulário e uma **tela de listagem**. Se você entender o caminho de um dado de ponta a ponta, consegue montar qualquer variação (vacinas, livros, tarefas, consultas...).

O código completo de referência está em `carteira_vacinas_pet/lib`.

## Sumário

1. [Visão geral](#1-visão-geral)
2. [Questão 1a: a classe de dados](#2-questão-1a-a-classe-de-dados)
3. [Questão 1b: a classe do banco (sqflite)](#3-questão-1b-a-classe-do-banco-sqflite)
4. [Questão 2: tela de cadastro](#4-questão-2-tela-de-cadastro)
5. [Questão 3: tela de listagem](#5-questão-3-tela-de-listagem)
6. [Questão 4: datas com o pacote intl](#6-questão-4-datas-com-o-pacote-intl)
7. [Checklist e erros comuns](#7-checklist-e-erros-comuns)
8. [Passo a passo na prova: do zero ao zip](#8-passo-a-passo-na-prova-do-zero-ao-zip)
9. [Adaptando para outro tema](#9-adaptando-para-outro-tema)
10. [Exercício de treino: Biblioteca](#10-exercício-de-treino-biblioteca)

---

## 1. Visão geral

Separe em pastas dentro de `lib`. Não é obrigatório, mas deixa o código fácil de achar e de corrigir:

```
lib/
  main.dart                   -> só inicia o app e abre a ListaPage
  models/vacina.dart          -> classe de dados
  database/banco_vacinas.dart -> abre o banco, insere, lista, atualiza
  pages/lista_page.dart       -> tela inicial com a lista
  pages/cadastro_page.dart    -> formulário de cadastro
```

O caminho de um dado, do formulário até a lista:

1. O usuário digita nos campos da `CadastroPage` e toca em Salvar.
2. O formulário é validado; se algo estiver errado, nada é gravado.
3. Os textos viram um objeto `Vacina`, que vira um `Map` com `toMap()`.
4. `BancoVacinas.inserir()` grava o `Map` na tabela.
5. A tela fecha com `Navigator.pop(context, true)`.
6. A `ListaPage` recebe o `true`, chama `listar()` de novo e redesenha a tela.

Antes de tudo, as dependências vão no `pubspec.yaml`, abaixo de `flutter: sdk: flutter`, e depois rode `flutter pub get`:

```yaml
  sqflite: ^2.4.2
  path: ^1.9.0
  intl: ^0.20.2
```

No Windows, `flutter pub add sqflite:^2.4.2` pode falhar porque o terminal engole o `^`. Editar o `pubspec.yaml` direto evita o problema.

O `main.dart` fica bem curto:

```dart
import 'package:flutter/material.dart';
import 'pages/lista_page.dart';

void main() {
  runApp(const PetVacApp());
}

class PetVacApp extends StatelessWidget {
  const PetVacApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PetVac',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      home: const ListaPage(), // a tela inicial é a listagem
    );
  }
}
```

---

## 2. Questão 1a: a classe de dados

A classe de dados é o "molde" de um registro: um atributo para cada coluna da tabela. Ela também sabe se converter para `Map` (para gravar) e voltar de `Map` (para ler), porque o sqflite só entende `Map`.

```dart
class Vacina {
  int? id; // nulo até o SQLite gerar o id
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

  static const List<String> especies = ['Cão', 'Gato', 'Ave', 'Roedor', 'Outro'];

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
```

O que cada detalhe faz:

- **`int? id`**: o `?` permite nulo. Um registro novo ainda não tem id; quem cria é o `AUTOINCREMENT` do banco.
- **`required`**: obriga a passar o valor ao criar o objeto. O que tem valor padrão (`reforcoFeito = false`) não precisa.
- **Chaves do `Map`**: precisam ser **idênticas** aos nomes das colunas (`nome_pet`, não `nomePet`). No Dart usamos camelCase; no banco, o nome que o enunciado der.
- **`bool` vira 0/1**: o SQLite não tem tipo booleano, por isso a coluna é `INTEGER`. Na ida `reforcoFeito ? 1 : 0`, na volta `map['reforco_feito'] == 1`.
- **`DateTime` vira texto**: o SQLite não tem tipo data. `toIso8601String()` gera `2026-12-01T00:00:00.000` (o formato ISO 8601 que o enunciado pede) e `DateTime.parse()` faz o caminho inverso.
- **`factory`**: um construtor que pode ter código antes de criar o objeto. Aqui ele lê o `Map` e monta a `Vacina`.
- **`static const especies`**: a lista de valores aceitos fica na própria classe, e o formulário usa ela para validar.

Dica: guarde as datas como `DateTime` na classe e só converta para texto ao gravar ou mostrar. Assim você consegue comparar datas (`isBefore`) sem gambiarra.

---

## 3. Questão 1b: a classe do banco (sqflite)

A classe do banco concentra todo o SQL num lugar só: as telas nunca falam com o SQLite direto, só chamam `inserir()`, `listar()` e `atualizarReforco()`.

```dart
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/vacina.dart';

class BancoVacinas {
  static Database? _db;

  Future<Database> get db async {
    _db ??= await _abrirBanco();
    return _db!;
  }

  Future<Database> _abrirBanco() async {
    final caminho = join(await getDatabasesPath(), 'vacinas.db');
    return openDatabase(
      caminho,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE vacinas (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nome_pet TEXT NOT NULL,
            especie TEXT NOT NULL,
            vacina TEXT NOT NULL,
            veterinario TEXT NOT NULL,
            data_aplicacao TEXT NOT NULL,
            proxima_dose TEXT NOT NULL,
            reforco_feito INTEGER NOT NULL DEFAULT 0
          )
        ''');
      },
    );
  }

  Future<int> inserir(Vacina vacina) async {
    final banco = await db;
    final dados = vacina.toMap();
    dados.remove('id'); // o AUTOINCREMENT gera o id
    return banco.insert('vacinas', dados);
  }

  Future<List<Vacina>> listar() async {
    final banco = await db;
    final linhas = await banco.query('vacinas', orderBy: 'proxima_dose');
    return linhas.map((linha) => Vacina.fromMap(linha)).toList();
  }

  Future<void> atualizarReforco(int id, bool feito) async {
    final banco = await db;
    await banco.update(
      'vacinas',
      {'reforco_feito': feito ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
```

### Abrindo o banco (a conexão)

- `getDatabasesPath()` devolve a pasta onde o Android/iOS guarda bancos. `join()` (do pacote `path`) cola a pasta com o nome do arquivo, `vacinas.db`.
- `openDatabase()` abre o arquivo. Se ele **não existe**, cria e roda o `onCreate`. Por isso o `CREATE TABLE` fica ali: só executa na primeira vez.
- `static Database? _db` + `??=` fazem o banco ser aberto **uma vez só**. `a ??= b` significa "se `a` for nulo, recebe `b`".
- Como o arquivo fica no aparelho, os dados continuam lá depois que o app é fechado.

### Os três comandos que caem na prova

| Operação  | Método do sqflite                                            | SQL equivalente                          |
| --------- | ------------------------------------------------------------ | ---------------------------------------- |
| Cadastrar | `insert('vacinas', mapa)`                                    | `INSERT INTO vacinas (...) VALUES (...)` |
| Listar    | `query('vacinas', orderBy: ...)`                             | `SELECT * FROM vacinas ORDER BY ...`     |
| Atualizar | `update('vacinas', mapa, where: 'id = ?', whereArgs: [id])`  | `UPDATE vacinas SET ... WHERE id = ?`    |

- No `inserir`, tiramos o `id` do mapa para o `AUTOINCREMENT` gerar o número. O `insert` devolve o id criado.
- O `query` devolve uma `List<Map>`; o `.map(...).toList()` transforma cada linha em objeto.
- No `update`, **nunca** esqueça o `where`: sem ele, todas as linhas são alteradas. O `?` é preenchido pelo `whereArgs`, o que evita montar SQL concatenando texto.
- Se cair "excluir": `banco.delete('vacinas', where: 'id = ?', whereArgs: [id])`.

**Por que tudo é `async`/`await`?** Ler e gravar em disco demora. Um método `async` devolve um `Future` (uma "promessa" de valor) e o `await` espera ele ficar pronto sem travar a tela.

**Atenção:** o `onCreate` só roda quando o arquivo é criado. Se você mudar a tabela depois de já ter rodado o app, desinstale o app (ou limpe os dados) para o banco ser recriado.

---

## 4. Questão 2: tela de cadastro

A tela de cadastro é um `StatefulWidget` com um `Form`. Cada campo é um `TextFormField` com um **controller** (guarda o texto) e um **validator** (diz se o texto é válido).

### As peças do formulário

- **`GlobalKey<FormState>`**: uma "alça" para o formulário. Com ela você chama `_formKey.currentState!.validate()`, que roda o validator de todos os campos e devolve `true` se todos passaram.
- **`TextEditingController`**: lê (`.text`) e escreve no campo. Deve ser liberado no `dispose()`.
- **`validator`**: função que recebe o texto. Devolve `null` se está tudo certo, ou uma `String` com a mensagem de erro (que aparece em vermelho embaixo do campo).
- **`initState()`**: roda uma vez quando a tela abre. É onde colocamos o valor inicial da data.

### O código (resumido)

```dart
class _CadastroPageState extends State<CadastroPage> {
  final _formKey = GlobalKey<FormState>();
  final DateFormat _formatoData = DateFormat('dd/MM/yyyy');

  final _nomePetController = TextEditingController();
  final _dataAplicacaoController = TextEditingController();
  // ... um controller para cada campo

  @override
  void initState() {
    super.initState();
    // Data da vacina começa com a data de hoje
    _dataAplicacaoController.text = _formatoData.format(DateTime.now());
  }

  @override
  void dispose() {
    _nomePetController.dispose();
    _dataAplicacaoController.dispose();
    super.dispose();
  }

  String? _validarTexto(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Campo obrigatório';
    }
    return null; // null = válido
  }

  String? _validarEspecie(String? valor) {
    if (!Vacina.especies.contains(valor?.trim())) {
      return 'Use: ${Vacina.especies.join(', ')}';
    }
    return null;
  }

  // Converte "05/12/2026" em DateTime; devolve null se for inválida
  DateTime? _lerData(String texto) {
    try {
      return _formatoData.parseStrict(texto.trim());
    } catch (e) {
      return null;
    }
  }

  String? _validarData(String? valor) {
    if (valor == null || _lerData(valor) == null) {
      return 'Data inválida, use dd/mm/aaaa';
    }
    return null;
  }

  Future<void> _salvar() async {
    // Só grava se o formulário for válido
    if (!_formKey.currentState!.validate()) return;

    final vacina = Vacina(
      nomePet: _nomePetController.text.trim(),
      // ... demais campos
      dataAplicacao: _lerData(_dataAplicacaoController.text)!,
      proximaDose: _lerData(_proximaDoseController.text)!,
    );

    await BancoVacinas().inserir(vacina);

    if (!mounted) return;
    Navigator.pop(context, true); // volta para a lista avisando que salvou
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nova vacina')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nomePetController,
                decoration: const InputDecoration(labelText: 'Nome do pet'),
                validator: _validarTexto,
              ),
              TextFormField(
                controller: _dataAplicacaoController,
                keyboardType: TextInputType.datetime,
                decoration: const InputDecoration(labelText: 'Data da vacina'),
                validator: _validarData,
              ),
              // ... demais campos
              ElevatedButton(onPressed: _salvar, child: const Text('Salvar')),
            ],
          ),
        ),
      ),
    );
  }
}
```

### Pontos que valem nota

- **Data de hoje como valor inicial**: `DateTime.now()` formatado com `DateFormat`, colocado no controller dentro do `initState`.
- **Só salvar se for válido**: o `if (!validate()) return;` vem **antes** de qualquer acesso ao banco.
- **`SingleChildScrollView`**: sem ele, o teclado cobre os campos e aparece aquela faixa amarela e preta de overflow.
- **`if (!mounted) return;`**: depois de um `await`, a tela pode já ter sido fechada. Esse teste evita usar um `context` que não existe mais.
- **`.trim()`**: tira espaços do começo e do fim, para `"   "` não passar como texto válido.
- A espécie pode ser um campo de texto validado contra a lista (como acima) ou um `DropdownButtonFormField`. Os dois atendem ao enunciado.

---

## 5. Questão 3: tela de listagem

A `ListaPage` é a tela inicial. Ela guarda a lista numa variável de estado, carrega do banco ao abrir e mostra cada item num `Card`.

```dart
class _ListaPageState extends State<ListaPage> {
  final BancoVacinas _banco = BancoVacinas();
  final DateFormat _formatoData = DateFormat('dd/MM/yyyy');
  List<Vacina> _vacinas = [];

  @override
  void initState() {
    super.initState();
    _carregar(); // recarrega do banco ao abrir a tela
  }

  Future<void> _carregar() async {
    final lista = await _banco.listar();
    setState(() {
      _vacinas = lista;
    });
  }

  Future<void> _abrirCadastro() async {
    final salvou = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const CadastroPage()),
    );
    if (salvou == true) {
      _carregar(); // recarrega depois de cadastrar
    }
  }

  Future<void> _marcarReforco(Vacina vacina, bool feito) async {
    await _banco.atualizarReforco(vacina.id!, feito);
    _carregar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PetVac')),
      body: _vacinas.isEmpty
          ? const Center(child: Text('Nenhuma vacina cadastrada'))
          : ListView.builder(
              itemCount: _vacinas.length,
              itemBuilder: (context, index) {
                final vacina = _vacinas[index];
                return Card(
                  child: ListTile(
                    title: Text('${vacina.nomePet} - ${vacina.vacina}'),
                    subtitle: Text(
                      'Veterinário(a): ${vacina.veterinario}\n'
                      'Aplicada em: ${_formatoData.format(vacina.dataAplicacao)}\n'
                      'Próxima dose: ${_formatoData.format(vacina.proximaDose)}',
                    ),
                    isThreeLine: true,
                    trailing: Checkbox(
                      value: vacina.reforcoFeito,
                      onChanged: (valor) => _marcarReforco(vacina, valor ?? false),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _abrirCadastro,
        child: const Icon(Icons.add),
      ),
    );
  }
}
```

### Como cada requisito é atendido

| Requisito do enunciado                      | Como foi feito                                                          |
| ------------------------------------------- | ----------------------------------------------------------------------- |
| `ListView` com `Card` em cada item          | `ListView.builder` devolve um `Card` com um `ListTile` dentro           |
| Pet, vacina, veterinário e datas formatadas | `title` e `subtitle` do `ListTile`, datas com `_formatoData.format(...)` |
| Check para reforço                          | `Checkbox` no `trailing`                                                |
| Recarregar ao abrir a tela                  | `_carregar()` no `initState`                                            |
| Recarregar ao cadastrar                     | `await Navigator.push(...)` e, se voltou `true`, `_carregar()`          |
| Tocar no check marca o reforço              | `onChanged` chama `atualizarReforco` e recarrega                        |

### Conceitos por trás

- **`ListView.builder`**: só constrói os itens que aparecem na tela, por isso funciona bem com listas grandes e já tem rolagem. `itemCount` diz quantos são e `itemBuilder` monta um item pelo índice.
- **`setState`**: avisa o Flutter que os dados mudaram e que ele deve chamar o `build` de novo. Mudar `_vacinas` sem `setState` não atualiza a tela.
- **Navegar com resultado**: `Navigator.push` devolve um `Future` que só termina quando a outra tela faz `pop`. O valor passado no `pop(context, true)` chega aqui como `salvou`.
- **`ListTile`**: um layout pronto com `leading` (esquerda), `title`, `subtitle` e `trailing` (direita). Economiza montar `Row` e `Column` na mão.
- **`valor ?? false`**: o `Checkbox` entrega `bool?` (pode ser nulo); o `??` usa `false` nesse caso.

---

## 6. Questão 4: datas com o pacote intl

O pacote `intl` traz a classe `DateFormat`, que converte `DateTime` em texto no formato que você quiser e vice-versa.

```dart
import 'package:intl/intl.dart';

final formato = DateFormat('dd/MM/yyyy');

formato.format(DateTime(2026, 12, 5));   // "05/12/2026"
formato.parseStrict('05/12/2026');       // DateTime(2026, 12, 5)
formato.parseStrict('31/02/2026');       // lança erro (data não existe)
```

| Letra  | Significa         | Exemplo |
| ------ | ----------------- | ------- |
| `dd`   | dia com 2 dígitos | 05      |
| `MM`   | mês com 2 dígitos | 12      |
| `yyyy` | ano com 4 dígitos | 2026    |
| `HH`   | hora (0 a 23)     | 14      |
| `mm`   | minutos           | 30      |

- **`MM` maiúsculo é mês, `mm` minúsculo é minuto.** Trocar os dois é o erro mais comum.
- `parse` aceita datas "tortas" e tenta ajustar; `parseStrict` recusa datas inválidas. Para validar formulário, use `parseStrict` dentro de um `try/catch`.

### Três formatos diferentes, cada um no seu lugar

| Onde                     | Formato                    | Como converter                                          |
| ------------------------ | -------------------------- | ------------------------------------------------------- |
| Na tela (o que o usuário vê/digita) | `05/12/2026`    | `DateFormat('dd/MM/yyyy').format(...)` / `.parseStrict(...)` |
| Na classe Dart           | `DateTime`                 | -                                                       |
| No banco (coluna TEXT)   | `2026-12-05T00:00:00.000`  | `toIso8601String()` / `DateTime.parse(...)`             |

Por que gravar em ISO 8601 e não em `dd/MM/yyyy`? Porque o ISO começa pelo ano, então a ordem alfabética do texto é a mesma ordem das datas. Isso faz o `orderBy: 'proxima_dose'` funcionar. Com `05/12/2026`, o banco ordenaria pelo dia, o que está errado.

---

## 7. Checklist e erros comuns

### Ordem sugerida na prova

1. `pubspec.yaml` com as dependências e `flutter pub get`.
2. Classe de dados com `toMap` e `fromMap`.
3. Classe do banco com `CREATE TABLE` copiado com cuidado do enunciado (nomes das colunas iguais).
4. `ListaPage` com a lista vazia e o botão `+`.
5. `CadastroPage` com o formulário e a validação.
6. Ligar as duas: `push` com `await` e `pop(context, true)`.
7. Formatar as datas e fazer o check do reforço.
8. Rodar, cadastrar dois itens, fechar o app e abrir de novo para confirmar que os dados ficaram.

### Erros comuns

| Sintoma                                                 | Causa provável                                                  |
| ------------------------------------------------------- | --------------------------------------------------------------- |
| `no such column: nomePet`                               | Chave do `toMap` diferente do nome da coluna                    |
| `no such table` ou coluna nova não aparece             | Tabela alterada depois do banco criado: desinstale o app        |
| Cadastrou mas a lista não mudou                         | Faltou o `await` no `push` ou faltou chamar `_carregar()`       |
| Lista não redesenha                                     | Alterou a variável sem `setState`                               |
| `type 'int' is not a subtype of type 'bool'`            | Esqueceu de converter `reforco_feito` (`== 1`)                  |
| Datas fora de ordem                                     | Gravou `dd/MM/yyyy` no banco em vez de ISO 8601                 |
| Data aparece com minutos no lugar do mês                | Usou `mm` em vez de `MM`                                        |
| Faixa amarela e preta ao abrir o teclado                | Formulário sem `SingleChildScrollView`                          |
| Salva mesmo com campo vazio                             | Faltou `if (!_formKey.currentState!.validate()) return;`        |
| `MissingPluginException` do sqflite                     | Rodou no Chrome/Windows: o sqflite puro só funciona em Android/iOS |

### Perguntas rápidas para se testar

- Por que o `id` é `int?` e não `int`?
- O que acontece se o `update` não tiver `where`?
- Quando o `onCreate` do `openDatabase` é executado?
- Qual a diferença entre `parse` e `parseStrict`?
- Como a `ListaPage` sabe que a `CadastroPage` salvou alguma coisa?
- O que o validator devolve quando o campo está certo?

---

## 8. Passo a passo na prova: do zero ao zip

Os comandos abaixo são para o terminal do VS Code (ou PowerShell), dentro da pasta onde o projeto vai ficar.

### 8.1 Criar o projeto

O nome do projeto vem do enunciado e precisa ser em minúsculas, com `_`:

```bash
flutter create carteira_vacinas_pet
cd carteira_vacinas_pet
```

Abra o `pubspec.yaml`, coloque as dependências abaixo de `flutter: sdk: flutter` (atenção à indentação de 2 espaços) e rode:

```bash
flutter pub get
```

### 8.2 Abrir o emulador e rodar

```bash
flutter emulators                       # lista os emuladores instalados
flutter emulators --launch <id>         # abre um deles (id da lista acima)
flutter devices                         # confirma que o Android aparece
flutter run                             # compila e abre o app
```

Também dá para abrir o emulador pelo Android Studio (Device Manager > botão de play).

Com o `flutter run` rodando, no terminal:

| Tecla | O que faz                                                         |
| ----- | ----------------------------------------------------------------- |
| `r`   | Hot reload: aplica a mudança mantendo a tela onde está            |
| `R`   | Hot restart: reinicia o app (use se mexeu no `initState` ou `main`) |
| `q`   | Encerra                                                           |

Rode no **emulador Android**, não no Chrome nem no Windows: o sqflite só funciona em Android/iOS.

### 8.3 Montar o código

1. Apague todo o conteúdo do `lib/main.dart` gerado (aquele do contador).
2. Crie as pastas `models`, `database` e `pages` dentro de `lib`.
3. Escreva os arquivos nesta ordem: `vacina.dart`, `banco_vacinas.dart`, `lista_page.dart`, `cadastro_page.dart` e por último o `main.dart`.
4. A cada arquivo, confira se não ficou nada sublinhado em vermelho no VS Code. Erro de import aparece como sublinhado no nome da classe.
5. O `test/widget_test.dart` gerado referencia `MyApp`, que não existe mais, e vai ficar vermelho. Apague o arquivo ou o conteúdo dele: ele não faz parte da entrega.

### 8.4 Testar antes de entregar

- [ ] Tentar salvar com campos vazios: precisa mostrar os erros e **não** gravar.
- [ ] Cadastrar dois itens: os dois aparecem na lista, com as datas em `dd/MM/yyyy`.
- [ ] Marcar o check de um item.
- [ ] Fechar o app de verdade (tirar da lista de apps recentes) e abrir de novo: os itens e o check continuam lá.

### 8.5 Gerar o zip da pasta lib

O nome do arquivo é o nome completo + a matrícula no final. No PowerShell, dentro da pasta do projeto:

```powershell
Compress-Archive -Path lib -DestinationPath "Henrique Moreira Gomes de Carvalho 1521218.zip"
```

Ou pelo Explorador de Arquivos: clique com o botão direito na pasta `lib` > **Compactar para arquivo ZIP** (no Windows 10: **Enviar para > Pasta compactada**) e renomeie o arquivo.

Antes de enviar, abra o zip e confira se a pasta `lib` está dentro, com todos os arquivos.

---

## 9. Adaptando para outro tema

Se a prova trocar o tema (livros, remédios, consultas, carros...), a estrutura é a mesma. Só muda o que está nesta lista:

| Arquivo                  | O que trocar                                                                                     |
| ------------------------ | ------------------------------------------------------------------------------------------------ |
| `pubspec.yaml`           | Nada, se as dependências forem as mesmas                                                         |
| Classe de dados          | Nome da classe, atributos, chaves do `toMap` e do `fromMap`, lista de valores aceitos            |
| Classe do banco          | Nome do arquivo `.db`, nome da tabela em **todos** os métodos, o `CREATE TABLE`, o `orderBy` e o método de atualizar |
| `CadastroPage`           | Um controller + um `TextFormField` + um validator por coluna (menos `id` e o campo 0/1)          |
| `ListaPage`              | Textos do `title`/`subtitle` e o campo ligado ao `Checkbox`                                      |
| `main.dart`              | Título e cor                                                                                     |

Como cada tipo de coluna vira código:

| Coluna no enunciado            | Tipo no Dart | `toMap` (ida)               | `fromMap` (volta)               | Campo no formulário              |
| ------------------------------ | ------------ | --------------------------- | ------------------------------- | -------------------------------- |
| `TEXT` (nome, descrição)       | `String`     | o próprio valor             | `map['coluna']`                 | texto obrigatório                |
| `TEXT` de data, ISO 8601       | `DateTime`   | `.toIso8601String()`        | `DateTime.parse(map['coluna'])` | texto `dd/mm/aaaa` + `parseStrict` |
| `TEXT` com valores fixos       | `String`     | o próprio valor             | `map['coluna']`                 | texto validado contra a lista    |
| `INTEGER` 0 = não, 1 = sim     | `bool`       | `valor ? 1 : 0`             | `map['coluna'] == 1`            | nenhum (é o check da lista)      |
| `INTEGER` número               | `int`        | o próprio valor             | `map['coluna']`                 | texto + `int.tryParse`           |
| `REAL` (preço, peso)           | `double`     | o próprio valor             | `(map['coluna'] as num).toDouble()` | texto + `double.tryParse`    |

Validator para número, caso caia:

```dart
String? _validarNumero(String? valor) {
  if (valor == null || double.tryParse(valor.replaceAll(',', '.')) == null) {
    return 'Digite um número';
  }
  return null;
}
```

Dica: na hora de trocar nomes, use **Ctrl+H** (substituir) no VS Code com "Diferenciar maiúsculas" ligado, um arquivo de cada vez, e confira cada troca.

---

## 10. Exercício de treino: Biblioteca

Faça sozinho, sem olhar o PetVac, e cronometre. Depois compare com o código de `carteira_vacinas_pet/lib`. A meta é terminar em menos de 1h30.

**Contexto:** o app MeusLivros controla os livros que você empresta para os amigos. Ele registra cada empréstimo, mostra a lista e indica se o livro já foi devolvido. Os dados ficam no aparelho, em SQLite.

**Nome do projeto:** `controle_emprestimos`

**Dependências:** `sqflite: ^2.4.2`, `path: ^1.9.0` e `intl: ^0.20.2`.

**Banco:** arquivo `emprestimos.db`, tabela `emprestimos`:

| Coluna             | Tipo SQLite | Restrição / observação                                       |
| ------------------ | ----------- | ------------------------------------------------------------ |
| `id`               | INTEGER     | PRIMARY KEY AUTOINCREMENT                                    |
| `titulo`           | TEXT        | NOT NULL                                                     |
| `autor`            | TEXT        | NOT NULL                                                     |
| `genero`           | TEXT        | NOT NULL, um dos valores: Romance, Técnico, Fantasia, Biografia, Outro |
| `amigo`            | TEXT        | NOT NULL, nome de quem pegou emprestado                      |
| `data_emprestimo`  | TEXT        | NOT NULL, ISO 8601                                           |
| `data_devolucao`   | TEXT        | NOT NULL, data combinada para devolver, ISO 8601             |
| `devolvido`        | INTEGER     | NOT NULL DEFAULT 0 (0 = não, 1 = sim)                        |

**Questão 1:** crie a classe de dados e a classe do banco, com conexão, cadastro e listagem.

**Questão 2:** crie a `CadastroPage`. A data do empréstimo começa com a data de hoje. Salvar só grava se o formulário for válido; depois de salvar, volta para a lista.

**Questão 3:** crie a `ListaPage` (tela inicial) com `ListView` e `Card`, mostrando título, autor, amigo e as duas datas, mais um check de "devolvido". A lista recarrega ao abrir e ao cadastrar; tocar no check marca como devolvido.

**Questão 4:** mostre as datas em `dd/MM/yyyy`.

**Desafios extras (se sobrar tempo):**

- A data de devolução não pode ser antes da data do empréstimo.
- Ordenar a lista pela data de devolução.
- Botão de excluir em cada card (`banco.delete` com `where`).
- Mostrar o card em vermelho quando a data de devolução já passou e o livro não foi devolvido.
