import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/vacina.dart';

// Classe responsável pela conexão com o banco e pelo cadastro e listagem
class BancoVacinas {
  static Database? _db;

  // Abre o banco (só na primeira vez) e devolve a conexão
  Future<Database> get db async {
    _db ??= await _abrirBanco();
    return _db!;
  }

  Future<Database> _abrirBanco() async {
    final caminho = join(await getDatabasesPath(), 'vacinas.db');

    return openDatabase(
      caminho,
      version: 1,
      // Só roda quando o arquivo do banco ainda não existe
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

  // Cadastra uma vacina e devolve o id gerado
  Future<int> inserir(Vacina vacina) async {
    final banco = await db;
    final dados = vacina.toMap();
    dados.remove('id'); // o AUTOINCREMENT gera o id
    return banco.insert('vacinas', dados);
  }

  // Lista todas as vacinas, ordenadas pela data da próxima dose
  Future<List<Vacina>> listar() async {
    final banco = await db;
    final linhas = await banco.query('vacinas', orderBy: 'proxima_dose');
    return linhas.map((linha) => Vacina.fromMap(linha)).toList();
  }

  // Marca (ou desmarca) o reforço como feito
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
