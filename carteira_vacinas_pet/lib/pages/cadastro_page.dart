import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../database/banco_vacinas.dart';
import '../models/vacina.dart';

// Tela de cadastro de uma nova vacina
class CadastroPage extends StatefulWidget {
  const CadastroPage({super.key});

  @override
  State<CadastroPage> createState() => _CadastroPageState();
}

class _CadastroPageState extends State<CadastroPage> {
  final _formKey = GlobalKey<FormState>();
  final DateFormat _formatoData = DateFormat('dd/MM/yyyy');

  final _nomePetController = TextEditingController();
  final _especieController = TextEditingController();
  final _vacinaController = TextEditingController();
  final _veterinarioController = TextEditingController();
  final _dataAplicacaoController = TextEditingController();
  final _proximaDoseController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Data da vacina começa com a data de hoje
    _dataAplicacaoController.text = _formatoData.format(DateTime.now());
  }

  @override
  void dispose() {
    _nomePetController.dispose();
    _especieController.dispose();
    _vacinaController.dispose();
    _veterinarioController.dispose();
    _dataAplicacaoController.dispose();
    _proximaDoseController.dispose();
    super.dispose();
  }

  // Campo obrigatório
  String? _validarTexto(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Campo obrigatório';
    }
    return null;
  }

  // A espécie precisa ser um dos valores aceitos
  String? _validarEspecie(String? valor) {
    if (!Vacina.especies.contains(valor?.trim())) {
      return 'Use: ${Vacina.especies.join(', ')}';
    }
    return null;
  }

  // Tenta converter o texto dd/MM/yyyy em DateTime (null se inválido)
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

  String? _validarProximaDose(String? valor) {
    final erro = _validarData(valor);
    if (erro != null) return erro;

    final aplicacao = _lerData(_dataAplicacaoController.text);
    if (aplicacao != null && _lerData(valor!)!.isBefore(aplicacao)) {
      return 'Deve ser depois da data da vacina';
    }
    return null;
  }

  Future<void> _salvar() async {
    // Só grava no banco se o formulário for válido
    if (!_formKey.currentState!.validate()) return;

    final vacina = Vacina(
      nomePet: _nomePetController.text.trim(),
      especie: _especieController.text.trim(),
      vacina: _vacinaController.text.trim(),
      veterinario: _veterinarioController.text.trim(),
      dataAplicacao: _lerData(_dataAplicacaoController.text)!,
      proximaDose: _lerData(_proximaDoseController.text)!,
    );

    await BancoVacinas().inserir(vacina);

    if (!mounted) return;
    // Volta para a listagem avisando que salvou
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nova vacina'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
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
                controller: _especieController,
                decoration: const InputDecoration(
                  labelText: 'Espécie',
                  hintText: 'Cão, Gato, Ave, Roedor ou Outro',
                ),
                validator: _validarEspecie,
              ),
              TextFormField(
                controller: _vacinaController,
                decoration: const InputDecoration(labelText: 'Vacina'),
                validator: _validarTexto,
              ),
              TextFormField(
                controller: _veterinarioController,
                decoration: const InputDecoration(
                  labelText: 'Veterinário(a)',
                ),
                validator: _validarTexto,
              ),
              TextFormField(
                controller: _dataAplicacaoController,
                keyboardType: TextInputType.datetime,
                decoration: const InputDecoration(
                  labelText: 'Data da vacina',
                  hintText: 'dd/mm/aaaa',
                ),
                validator: _validarData,
              ),
              TextFormField(
                controller: _proximaDoseController,
                keyboardType: TextInputType.datetime,
                decoration: const InputDecoration(
                  labelText: 'Próxima dose',
                  hintText: 'dd/mm/aaaa',
                ),
                validator: _validarProximaDose,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _salvar,
                  child: const Text('Salvar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
