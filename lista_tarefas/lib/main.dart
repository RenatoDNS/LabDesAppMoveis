import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

void main() {
  runApp(ListaTarefasApp(banco: BancoTarefas(fabrica: escolherFabricaBanco())));
}

/// O sqflite só funciona nativamente no Android/iOS. No navegador e no
/// desktop é preciso usar as implementações "ffi" do mesmo pacote, que
/// expõem exatamente a mesma API.
DatabaseFactory escolherFabricaBanco() {
  if (kIsWeb) return databaseFactoryFfiWeb;
  switch (defaultTargetPlatform) {
    case TargetPlatform.windows:
    case TargetPlatform.linux:
    case TargetPlatform.macOS:
      sqfliteFfiInit();
      return databaseFactoryFfi;
    default:
      return databaseFactory;
  }
}

// =====================================================================
// Aplicativo e tema
// =====================================================================

class ListaTarefasApp extends StatelessWidget {
  const ListaTarefasApp({super.key, required this.banco});

  final BancoTarefas banco;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lista de Tarefas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1E88E5)),
      ),
      home: TelaListaTarefas(banco: banco),
    );
  }
}

// =====================================================================
// Modelo
// =====================================================================

/// Uma tarefa pendente (ou já concluída). O [id] é gerado pelo SQLite
/// e fica nulo enquanto a tarefa ainda não foi gravada.
class Tarefa {
  final int? id;
  final String titulo;
  final bool concluida;

  const Tarefa({this.id, required this.titulo, this.concluida = false});

  Tarefa copiarCom({int? id, bool? concluida}) => Tarefa(
    id: id ?? this.id,
    titulo: titulo,
    concluida: concluida ?? this.concluida,
  );

  /// O SQLite não tem tipo booleano, então [concluida] vira 0 ou 1.
  Map<String, Object?> paraMapa() => {
    'id': id,
    'titulo': titulo,
    'concluida': concluida ? 1 : 0,
  };

  factory Tarefa.deMapa(Map<String, Object?> mapa) => Tarefa(
    id: mapa['id'] as int,
    titulo: mapa['titulo'] as String,
    concluida: mapa['concluida'] == 1,
  );
}

// =====================================================================
// Banco de dados (SQLite)
// =====================================================================

/// Concentra todo o acesso à tabela `tarefas`: criar, listar, atualizar
/// e remover.
class BancoTarefas {
  BancoTarefas({required this.fabrica, this.caminho});

  final DatabaseFactory fabrica;

  /// Caminho do arquivo do banco. Se nulo, usa `tarefas.db` na pasta
  /// padrão de bancos da plataforma.
  final String? caminho;

  Database? _banco;

  Future<Database> _abrir() async {
    if (_banco != null) return _banco!;
    final arquivo =
        caminho ?? p.join(await fabrica.getDatabasesPath(), 'tarefas.db');
    _banco = await fabrica.openDatabase(
      arquivo,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, versao) => db.execute('''
          CREATE TABLE tarefas (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            titulo TEXT NOT NULL,
            concluida INTEGER NOT NULL DEFAULT 0
          )
        '''),
      ),
    );
    return _banco!;
  }

  Future<List<Tarefa>> listar() async {
    final db = await _abrir();
    final linhas = await db.query('tarefas', orderBy: 'id');
    return linhas.map(Tarefa.deMapa).toList();
  }

  Future<Tarefa> inserir(Tarefa tarefa) async {
    final db = await _abrir();
    final mapa = tarefa.paraMapa()..remove('id');
    final id = await db.insert('tarefas', mapa);
    return tarefa.copiarCom(id: id);
  }

  Future<void> atualizar(Tarefa tarefa) async {
    final db = await _abrir();
    await db.update(
      'tarefas',
      tarefa.paraMapa(),
      where: 'id = ?',
      whereArgs: [tarefa.id],
    );
  }

  Future<void> remover(int id) async {
    final db = await _abrir();
    await db.delete('tarefas', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> fechar() async {
    await _banco?.close();
    _banco = null;
  }
}

// =====================================================================
// Tela principal: a lista de tarefas
// =====================================================================

class TelaListaTarefas extends StatefulWidget {
  const TelaListaTarefas({super.key, required this.banco});

  final BancoTarefas banco;

  @override
  State<TelaListaTarefas> createState() => _TelaListaTarefasState();
}

class _TelaListaTarefasState extends State<TelaListaTarefas> {
  List<Tarefa> _tarefas = [];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final tarefas = await widget.banco.listar();
    if (!mounted) return;
    setState(() {
      _tarefas = tarefas;
      _carregando = false;
    });
  }

  Future<void> _incluir() async {
    final titulo = await showDialog<String>(
      context: context,
      builder: (context) => const DialogoNovaTarefa(),
    );
    if (titulo == null || titulo.trim().isEmpty) return;

    final nova = await widget.banco.inserir(Tarefa(titulo: titulo.trim()));
    if (!mounted) return;
    setState(() => _tarefas.add(nova));
  }

  Future<void> _alternarConcluida(int indice, bool concluida) async {
    final atualizada = _tarefas[indice].copiarCom(concluida: concluida);
    setState(() => _tarefas[indice] = atualizada);
    await widget.banco.atualizar(atualizada);
  }

  Future<void> _remover(int indice) async {
    final tarefa = _tarefas[indice];
    setState(() => _tarefas.removeAt(indice));
    await widget.banco.remover(tarefa.id!);
  }

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lista de Tarefas'),
        centerTitle: true,
        backgroundColor: cores.primary,
        foregroundColor: cores.onPrimary,
      ),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : _tarefas.isEmpty
          ? const Center(child: Text('Nenhuma tarefa cadastrada'))
          : ListView.builder(
              itemCount: _tarefas.length,
              itemBuilder: (context, indice) {
                final tarefa = _tarefas[indice];
                return ListTile(
                  key: ValueKey(tarefa.id),
                  leading: Checkbox(
                    value: tarefa.concluida,
                    onChanged: (valor) =>
                        _alternarConcluida(indice, valor ?? false),
                  ),
                  title: Text(
                    tarefa.titulo,
                    style: tarefa.concluida
                        ? const TextStyle(
                            decoration: TextDecoration.lineThrough,
                          )
                        : null,
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete),
                    color: Colors.red,
                    tooltip: 'Remover',
                    onPressed: () => _remover(indice),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incluir,
        tooltip: 'Incluir tarefa',
        child: const Icon(Icons.add),
      ),
    );
  }
}

// =====================================================================
// Diálogo para incluir uma tarefa
// =====================================================================

/// Pede o título da nova tarefa e o devolve ao fechar (ou `null` se o
/// usuário cancelar).
class DialogoNovaTarefa extends StatefulWidget {
  const DialogoNovaTarefa({super.key});

  @override
  State<DialogoNovaTarefa> createState() => _DialogoNovaTarefaState();
}

class _DialogoNovaTarefaState extends State<DialogoNovaTarefa> {
  final _controlador = TextEditingController();

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  void _salvar() => Navigator.pop(context, _controlador.text);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nova tarefa'),
      content: TextField(
        controller: _controlador,
        autofocus: true,
        decoration: const InputDecoration(labelText: 'Descrição'),
        onSubmitted: (_) => _salvar(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _salvar, child: const Text('Adicionar')),
      ],
    );
  }
}
