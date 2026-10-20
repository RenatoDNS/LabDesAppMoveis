// EXTRAS DO T6: peças de formulário que podem aparecer numa outra versão da prova.
// Este arquivo é um app COMPLETO e SEPARADO, só para consulta.
//
// NA PROVA: NÃO copie este arquivo inteiro. Procure a TAG (Ctrl+F) e copie só o pedaço:
//   #EXTRA-DECIMAL    campo de preço/peso com vírgula
//   #EXTRA-SENHA      senha com olhinho + confirmar senha
//   #EXTRA-DATA       escolher data (calendário) e mostrar dd/mm/aaaa
//   #EXTRA-DROPDOWN   lista de opções validada
//   #EXTRA-SEGMENTO   escolher 1 entre poucas opções (no lugar de Radio)
//   #EXTRA-RADIO      (comentado) Radio, se a prova exigir esse widget
//   #EXTRA-CHECKBOX   caixinha de marcar (ex.: aceitar termos)
//   #EXTRA-SWITCH     liga/desliga
//   #EXTRA-SLIDER     barrinha de valor (nota, volume)
//   #EXTRA-SNACKBAR   aviso na parte de baixo da tela
//   #EXTRA-DIALOG     janela de confirmação (sim/não)
//   #EXTRA-RETORNO    Tela 2 devolve um valor para a Tela 1 (pop com valor)
//   #EXTRA-PRECO-TEXTO formatar R$ 10,50
//
// PARA VER FUNCIONANDO: num projeto de TESTE, cole este arquivo no lib/main.dart e rode.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      home: const ExtrasPage(),
    );
  }
}

// Objeto que vai para a Tela 2 (com tipos diferentes: double, DateTime, bool)
class Cadastro {
  final double preco;
  final DateTime data;
  final String categoria;
  final String turno;
  final bool receberNovidades;
  final double nota;

  const Cadastro({
    required this.preco,
    required this.data,
    required this.categoria,
    required this.turno,
    required this.receberNovidades,
    required this.nota,
  });

  // #EXTRA-PRECO-TEXTO: 10.5 -> "R$ 10,50" (a \ antes do $ é obrigatória)
  String get precoTexto => 'R\$ ${preco.toStringAsFixed(2).replaceAll('.', ',')}';

  // #EXTRA-DATA: DateTime -> "05/03/2026" (padLeft coloca o zero na frente)
  String get dataTexto {
    final dia = data.day.toString().padLeft(2, '0');
    final mes = data.month.toString().padLeft(2, '0');
    return '$dia/$mes/${data.year}';
  }
}

class ExtrasPage extends StatefulWidget {
  const ExtrasPage({super.key});

  @override
  State<ExtrasPage> createState() => _ExtrasPageState();
}

class _ExtrasPageState extends State<ExtrasPage> {
  final _formKey = GlobalKey<FormState>();
  final _precoController = TextEditingController();
  final _senhaController = TextEditingController();
  final _confirmarSenhaController = TextEditingController();
  final _dataController = TextEditingController();

  // Widgets que NÃO são campo de texto guardam o valor em variável + setState
  static const List<String> _categorias = ['Eletrônicos', 'Livros', 'Roupas'];
  String? _categoria; // dropdown (null = nada escolhido)
  String _turno = 'Manhã'; // segmento
  bool _aceitouTermos = false; // checkbox
  bool _receberNovidades = true; // switch
  double _nota = 5; // slider
  bool _senhaVisivel = false; // olhinho da senha
  DateTime? _dataEscolhida; // data

  @override
  void dispose() {
    _precoController.dispose();
    _senhaController.dispose();
    _confirmarSenhaController.dispose();
    _dataController.dispose();
    super.dispose();
  }

  // #EXTRA-DATA: abre o calendário e escreve a data no campo
  Future<void> _escolherData() async {
    final data = await showDatePicker(
      context: context,
      initialDate: _dataEscolhida ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (data == null) return; // usuário cancelou
    setState(() {
      _dataEscolhida = data;
      final dia = data.day.toString().padLeft(2, '0');
      final mes = data.month.toString().padLeft(2, '0');
      _dataController.text = '$dia/$mes/${data.year}';
    });
  }

  // #EXTRA-SNACKBAR: aviso rápido na parte de baixo.
  // hideCurrentSnackBar() tira o aviso anterior; sem ele, os avisos fazem fila.
  void _mostrarAviso(String texto) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    // Checkbox obrigatória: validação "na mão" + aviso
    if (!_aceitouTermos) {
      _mostrarAviso('Aceite os termos para continuar');
      return;
    }

    final cadastro = Cadastro(
      // #EXTRA-DECIMAL: aceita "10,5" e "10.5"
      preco: double.parse(_precoController.text.replaceAll(',', '.')),
      data: _dataEscolhida!,
      categoria: _categoria!,
      turno: _turno,
      receberNovidades: _receberNovidades,
      nota: _nota,
    );

    // #EXTRA-RETORNO: await espera a Tela 2 fechar e pega o valor do pop
    final confirmou = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => ResumoPage(cadastro: cadastro)),
    );
    if (!mounted) return; // obrigatório antes de usar context depois de await
    if (confirmou == true) {
      _mostrarAviso('Cadastro confirmado!');
    } else {
      _mostrarAviso('Você voltou para corrigir');
    }
  }

  // #EXTRA-DIALOG: pergunta antes de limpar
  Future<void> _confirmarLimpar() async {
    final limpar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Limpar formulário?'),
        content: const Text('Tudo o que foi digitado será apagado.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Limpar'),
          ),
        ],
      ),
    );
    if (limpar != true) return;

    _precoController.clear();
    _senhaController.clear();
    _confirmarSenhaController.clear();
    _dataController.clear();
    _formKey.currentState!.reset();
    setState(() {
      // variáveis voltam ao valor inicial
      _categoria = null;
      _turno = 'Manhã';
      _aceitouTermos = false;
      _receberNovidades = true;
      _nota = 5;
      _dataEscolhida = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Extras de formulário')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // #EXTRA-DECIMAL ===== número com vírgula =====
              TextFormField(
                controller: _precoController,
                decoration: const InputDecoration(
                  labelText: 'Preço',
                  prefixText: 'R\$ ', // texto fixo antes do valor
                  prefixIcon: Icon(Icons.attach_money),
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
                validator: (valor) {
                  final texto = (valor ?? '').replaceAll(',', '.');
                  if (texto.isEmpty) return 'Informe o preço';
                  final preco = double.tryParse(texto);
                  if (preco == null) return 'Preço inválido';
                  if (preco <= 0) return 'Preço deve ser maior que zero';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // #EXTRA-SENHA ===== senha escondida + botão de mostrar =====
              TextFormField(
                controller: _senhaController,
                obscureText: !_senhaVisivel, // true = mostra bolinhas
                decoration: InputDecoration(
                  labelText: 'Senha',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _senhaVisivel ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: () =>
                        setState(() => _senhaVisivel = !_senhaVisivel),
                  ),
                ),
                validator: (valor) {
                  if ((valor ?? '').isEmpty) return 'Informe a senha';
                  if (valor!.length < 6) return 'Mínimo de 6 caracteres';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Confirmar senha: compara com o OUTRO controller
              TextFormField(
                controller: _confirmarSenhaController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Confirmar senha',
                  prefixIcon: Icon(Icons.lock_outline),
                ),
                validator: (valor) {
                  if (valor != _senhaController.text) {
                    return 'As senhas não conferem';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // #EXTRA-DATA ===== campo que abre o calendário =====
              TextFormField(
                controller: _dataController,
                readOnly: true, // não deixa digitar; só pelo calendário
                onTap: _escolherData,
                decoration: const InputDecoration(
                  labelText: 'Data',
                  prefixIcon: Icon(Icons.calendar_today),
                ),
                validator: (valor) =>
                    (valor ?? '').isEmpty ? 'Escolha a data' : null,
              ),
              const SizedBox(height: 16),

              // #EXTRA-DROPDOWN ===== lista de opções validada =====
              // Flutter antigo: se "initialValue" der erro, troque por "value".
              DropdownButtonFormField<String>(
                initialValue: _categoria,
                decoration: const InputDecoration(
                  labelText: 'Categoria',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: _categorias
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (valor) => setState(() => _categoria = valor),
                validator: (valor) =>
                    valor == null ? 'Escolha uma categoria' : null,
              ),
              const SizedBox(height: 16),

              // #EXTRA-SEGMENTO ===== escolher 1 entre poucas opções =====
              const Text('Turno'),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'Manhã', label: Text('Manhã')),
                  ButtonSegment(value: 'Tarde', label: Text('Tarde')),
                  ButtonSegment(value: 'Noite', label: Text('Noite')),
                ],
                selected: {_turno},
                onSelectionChanged: (escolha) =>
                    setState(() => _turno = escolha.first),
              ),
              // #EXTRA-RADIO (só se a prova exigir Radio):
              // Flutter NOVO (3.35+): RadioGroup em volta dos RadioListTile
              //   RadioGroup<String>(
              //     groupValue: _turno,
              //     onChanged: (v) => setState(() => _turno = v!),
              //     child: const Column(children: [
              //       RadioListTile(value: 'Manhã', title: Text('Manhã')),
              //       RadioListTile(value: 'Tarde', title: Text('Tarde')),
              //     ]),
              //   ),
              // Flutter ANTIGO: groupValue e onChanged em CADA RadioListTile
              //   RadioListTile<String>(
              //     value: 'Manhã', groupValue: _turno, title: const Text('Manhã'),
              //     onChanged: (v) => setState(() => _turno = v!),
              //   ),
              const SizedBox(height: 16),

              // #EXTRA-SLIDER ===== valor numa barrinha =====
              Text('Nota: ${_nota.round()}'),
              Slider(
                value: _nota,
                min: 0,
                max: 10,
                divisions: 10, // de 1 em 1
                label: _nota.round().toString(),
                onChanged: (valor) => setState(() => _nota = valor),
              ),

              // #EXTRA-SWITCH ===== liga/desliga =====
              SwitchListTile(
                title: const Text('Receber novidades'),
                value: _receberNovidades,
                onChanged: (valor) => setState(() => _receberNovidades = valor),
              ),

              // #EXTRA-CHECKBOX ===== caixinha de marcar =====
              CheckboxListTile(
                title: const Text('Li e aceito os termos'),
                value: _aceitouTermos,
                controlAffinity: ListTileControlAffinity.leading, // caixa à esquerda
                onChanged: (valor) =>
                    setState(() => _aceitouTermos = valor ?? false),
              ),
              const SizedBox(height: 24),

              ElevatedButton(onPressed: _salvar, child: const Text('Salvar')),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _confirmarLimpar,
                child: const Text('Limpar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Tela 2 que DEVOLVE um valor: Navigator.pop(context, valor)
class ResumoPage extends StatelessWidget {
  final Cadastro cadastro;

  const ResumoPage({super.key, required this.cadastro});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Resumo')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          ListTile(title: const Text('Preço'), subtitle: Text(cadastro.precoTexto)),
          ListTile(title: const Text('Data'), subtitle: Text(cadastro.dataTexto)),
          ListTile(title: const Text('Categoria'), subtitle: Text(cadastro.categoria)),
          ListTile(title: const Text('Turno'), subtitle: Text(cadastro.turno)),
          ListTile(
            title: const Text('Nota'),
            subtitle: Text(cadastro.nota.round().toString()),
          ),
          ListTile(
            title: const Text('Novidades'),
            subtitle: Text(cadastro.receberNovidades ? 'Sim' : 'Não'), // bool -> texto
          ),
          const SizedBox(height: 24),
          // #EXTRA-RETORNO: o valor do pop chega no "await Navigator.push" da Tela 1
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirmar'),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Corrigir'),
          ),
        ],
      ),
    );
  }
}
