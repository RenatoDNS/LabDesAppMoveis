import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_tarefas/main.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  late BancoTarefas banco;

  setUp(() {
    banco = BancoTarefas(
      fabrica: databaseFactoryFfiNoIsolate,
      caminho: inMemoryDatabasePath,
    );
  });

  tearDown(() => banco.fechar());

  test('banco: inserir, listar, atualizar e remover', () async {
    final arroz = await banco.inserir(const Tarefa(titulo: 'Arroz'));
    await banco.inserir(const Tarefa(titulo: 'Feijão'));

    var tarefas = await banco.listar();
    expect(tarefas.map((t) => t.titulo), ['Arroz', 'Feijão']);
    expect(tarefas.every((t) => !t.concluida), isTrue);

    await banco.atualizar(arroz.copiarCom(concluida: true));
    tarefas = await banco.listar();
    expect(tarefas.first.concluida, isTrue);

    await banco.remover(arroz.id!);
    tarefas = await banco.listar();
    expect(tarefas.map((t) => t.titulo), ['Feijão']);
  });

  testWidgets('incluir, marcar e remover tarefa pela tela', (tester) async {
    await tester.runAsync(() => banco.inserir(const Tarefa(titulo: 'Arroz')));

    // O acesso ao banco é assíncrono de verdade, então é preciso deixar o
    // tempo real correr (runAsync) antes de redesenhar a tela.
    Future<void> esperarBanco() async {
      await tester.runAsync(
        () => Future.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(ListaTarefasApp(banco: banco));
    await esperarBanco();
    expect(find.text('Arroz'), findsOneWidget);

    // Incluir.
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Feijão');
    await tester.tap(find.text('Adicionar'));
    await tester.pumpAndSettle();
    await esperarBanco();
    expect(find.text('Feijão'), findsOneWidget);

    // Marcar como concluída.
    await tester.tap(find.byType(Checkbox).last);
    await esperarBanco();
    final salvas = (await tester.runAsync(banco.listar))!;
    expect(salvas.last.concluida, isTrue);

    // Remover.
    await tester.tap(find.byIcon(Icons.delete).first);
    await esperarBanco();
    expect(find.text('Arroz'), findsNothing);
    final restantes = (await tester.runAsync(banco.listar))!;
    expect(restantes.map((t) => t.titulo), ['Feijão']);
  });
}
