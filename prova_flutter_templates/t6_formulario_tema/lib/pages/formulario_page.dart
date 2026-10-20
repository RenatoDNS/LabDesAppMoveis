// TELA 1: formulário com Form + GlobalKey + TextEditingController + validator.
// TROCAR: campos, ícones, textos e mensagens pelos da prova (mensagens com o texto EXATO).
// Para ADICIONAR/REMOVER um campo, veja o GUIA_T6.md, seção 5.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // necessário para inputFormatters

import '../models/item.dart';
import 'resultado_page.dart';

class FormularioPage extends StatefulWidget {
  const FormularioPage({super.key});

  @override
  State<FormularioPage> createState() => _FormularioPageState();
}

class _FormularioPageState extends State<FormularioPage> {
  // #CONTROLLERS ===== a chave do Form + um controller por campo =====
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _emailController = TextEditingController();
  final _codigoController = TextEditingController();
  final _quantidadeController = TextEditingController();

  // #DISPOSE ===== liberar TODOS os controllers (boa prática cobrada) =====
  @override
  void dispose() {
    _nomeController.dispose();
    _emailController.dispose();
    _codigoController.dispose();
    _quantidadeController.dispose();
    super.dispose();
  }

  // #VALIDADORES =====
  // Regra: retornar null = válido | retornar uma String = a mensagem de erro que aparece.
  // A ordem dos if importa: o primeiro que falhar é a mensagem mostrada.

  // Texto obrigatório + mínimo de palavras (ex.: "nome e sobrenome")
  String? _validarNome(String? valor) {
    final texto = valor?.trim() ?? '';
    if (texto.isEmpty) return 'Informe o nome do produto'; // TROCAR
    final palavras = texto.split(RegExp(r'\s+')); // separa por 1 ou mais espaços
    if (palavras.length < 2) return 'Digite pelo menos duas palavras'; // TROCAR
    // Mínimo de letras:  if (texto.length < 3) return 'Mínimo de 3 letras';
    // Só letras:         if (!RegExp(r'^[a-zA-ZÀ-ÿ ]+$').hasMatch(texto)) return 'Use só letras';
    return null;
  }

  // Formato de e-mail com RegExp (não basta ter "@")
  String? _validarEmail(String? valor) {
    final texto = valor?.trim() ?? '';
    if (texto.isEmpty) return 'Informe o e-mail'; // TROCAR
    final formatoEmail = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');
    if (!formatoEmail.hasMatch(texto)) return 'E-mail inválido'; // TROCAR
    return null;
  }

  // Quantidade exata de dígitos (código, CPF, CEP, telefone...)
  String? _validarCodigo(String? valor) {
    final texto = valor ?? '';
    if (texto.isEmpty) return 'Informe o código'; // TROCAR
    if (texto.length != 8) return 'O código deve ter 8 dígitos'; // TROCAR
    // DOIS tamanhos aceitos (ex.: 10 ou 11):
    //   if (texto.length != 10 && texto.length != 11) return '...';
    return null;
  }

  // Número inteiro dentro de uma faixa (idade, quantidade, nota...)
  String? _validarQuantidade(String? valor) {
    final texto = valor ?? '';
    if (texto.isEmpty) return 'Informe a quantidade'; // TROCAR
    final numero = int.tryParse(texto) ?? 0;
    if (numero < 1 || numero > 999) {
      return 'Quantidade deve estar entre 1 e 999'; // TROCAR faixa e texto
    }
    return null;
  }

  // #BOTAO-SALVAR ===== valida -> trata os dados -> cria o objeto -> navega =====
  void _salvar() {
    // validate() roda TODOS os validators e mostra os erros em vermelho.
    // Se algum falhar, retorna false e o return impede de mudar de tela.
    if (!_formKey.currentState!.validate()) return;

    // #TRATAR-DADOS: limpar o texto ANTES de criar o objeto
    final item = Item(
      // trim + juntar espaços repetidos: "  Caneta   Azul " -> "Caneta Azul"
      nome: _nomeController.text.trim().split(RegExp(r'\s+')).join(' '),
      email: _emailController.text.trim(), // tira espaços só das pontas
      codigo: _codigoController.text, // já é só dígitos (inputFormatters)
      quantidade: int.parse(_quantidadeController.text), // texto -> int
      // decimal: double.parse(_precoController.text.replaceAll(',', '.')),
    );

    // #NAVEGAR-PUSH: passa o OBJETO inteiro pelo construtor da Tela 2
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ResultadoPage(item: item)),
    );
  }

  // #BOTAO-LIMPAR ===== apaga os campos E as mensagens de erro =====
  void _limpar() {
    _nomeController.clear();
    _emailController.clear();
    _codigoController.clear();
    _quantidadeController.clear();
    _formKey.currentState!.reset(); // reset() tira as mensagens vermelhas
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme; // #ESTILO-DO-TEMA: estilos vêm do tema

    return Scaffold(
      appBar: AppBar(title: const Text('Novo produto')), // TROCAR título da AppBar
      // #SCROLL: SingleChildScrollView evita erro de "overflow" quando o teclado sobe
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        // #FORM: o Form envolve TODOS os campos e recebe a key
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch, // filhos com largura toda
            children: [
              // #TITULO-SUBTITULO
              Text(
                'Cadastro de produto', // TROCAR
                textAlign: TextAlign.center,
                style: textos.headlineMedium, // TROCAR se a prova pedir outro estilo
              ),
              const SizedBox(height: 4),
              Text(
                'Preencha os dados abaixo', // TROCAR
                textAlign: TextAlign.center,
                style: textos.bodyMedium,
              ),
              const SizedBox(height: 24),

              // #CAMPO-TEXTO ===== texto livre, Maiúscula Em Cada Palavra =====
              TextFormField(
                controller: _nomeController,
                decoration: const InputDecoration(
                  labelText: 'Nome do produto', // TROCAR (texto do label)
                  prefixIcon: Icon(Icons.inventory_2_outlined), // TROCAR ícone
                ),
                textCapitalization: TextCapitalization.words,
                // .sentences = só a 1ª letra | .characters = TUDO MAIÚSCULO
                textInputAction: TextInputAction.next, // Enter pula pro próximo campo
                validator: _validarNome,
              ),
              const SizedBox(height: 16),

              // #CAMPO-EMAIL ===== teclado com @ + texto cinza de exemplo =====
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'E-mail do fornecedor', // TROCAR
                  hintText: 'nome@empresa.com', // "texto de exemplo" = hintText
                  prefixIcon: Icon(Icons.alternate_email), // TROCAR
                ),
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                validator: _validarEmail,
              ),
              const SizedBox(height: 16),

              // #CAMPO-DIGITOS ===== só dígitos, com máximo de caracteres =====
              // (telefone, CPF, CEP, matrícula, código...)
              TextFormField(
                controller: _codigoController,
                decoration: const InputDecoration(
                  labelText: 'Código', // TROCAR
                  prefixIcon: Icon(Icons.qr_code), // TROCAR
                ),
                keyboardType: TextInputType.number, // telefone: TextInputType.phone
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly, // bloqueia letras
                  LengthLimitingTextInputFormatter(8), // TROCAR o máximo
                ],
                textInputAction: TextInputAction.next,
                validator: _validarCodigo,
              ),
              const SizedBox(height: 16),

              // #CAMPO-NUMERO ===== inteiro numa faixa (idade, quantidade...) =====
              TextFormField(
                controller: _quantidadeController,
                decoration: const InputDecoration(
                  labelText: 'Quantidade', // TROCAR
                  prefixIcon: Icon(Icons.numbers), // TROCAR
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(3), // TROCAR
                ],
                textInputAction: TextInputAction.done, // último campo: "done"
                validator: _validarQuantidade,
              ),
              const SizedBox(height: 24),

              // #BOTOES ===== cheio + com borda (cores/altura vêm do tema) =====
              // Sem ícone: ElevatedButton(onPressed: _salvar, child: const Text('Salvar'))
              ElevatedButton.icon(
                onPressed: _salvar,
                icon: const Icon(Icons.save_outlined), // TROCAR
                label: const Text('Salvar'), // TROCAR
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _limpar,
                icon: const Icon(Icons.close), // TROCAR
                label: const Text('Limpar'), // TROCAR
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Precisa de dropdown, checkbox, data, senha, preço, SnackBar, diálogo?
// Veja extras/extras_main.dart (tags #EXTRA-...).
