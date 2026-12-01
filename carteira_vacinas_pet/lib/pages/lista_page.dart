import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../database/banco_vacinas.dart';
import '../models/vacina.dart';
import 'cadastro_page.dart';

// Tela inicial: mostra todas as vacinas gravadas no banco
class ListaPage extends StatefulWidget {
  const ListaPage({super.key});

  @override
  State<ListaPage> createState() => _ListaPageState();
}

class _ListaPageState extends State<ListaPage> {
  final BancoVacinas _banco = BancoVacinas();
  final DateFormat _formatoData = DateFormat('dd/MM/yyyy');

  List<Vacina> _vacinas = [];

  @override
  void initState() {
    super.initState();
    _carregar(); // carrega do banco ao abrir a tela
  }

  Future<void> _carregar() async {
    final lista = await _banco.listar();
    setState(() {
      _vacinas = lista;
    });
  }

  Future<void> _abrirCadastro() async {
    // Espera a tela de cadastro fechar; se salvou, recarrega a lista
    final salvou = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const CadastroPage()),
    );
    if (salvou == true) {
      _carregar();
    }
  }

  Future<void> _marcarReforco(Vacina vacina, bool feito) async {
    await _banco.atualizarReforco(vacina.id!, feito);
    _carregar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PetVac'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: _vacinas.isEmpty
          ? const Center(child: Text('Nenhuma vacina cadastrada'))
          : ListView.builder(
              itemCount: _vacinas.length,
              itemBuilder: (context, index) {
                final vacina = _vacinas[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.pets, color: Colors.teal),
                    title: Text('${vacina.nomePet} - ${vacina.vacina}'),
                    subtitle: Text(
                      'Veterinário(a): ${vacina.veterinario}\n'
                      'Aplicada em: ${_formatoData.format(vacina.dataAplicacao)}\n'
                      'Próxima dose: ${_formatoData.format(vacina.proximaDose)}',
                    ),
                    isThreeLine: true,
                    // Check do reforço: tocar marca como feito
                    trailing: Checkbox(
                      value: vacina.reforcoFeito,
                      onChanged: (valor) =>
                          _marcarReforco(vacina, valor ?? false),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _abrirCadastro,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}
