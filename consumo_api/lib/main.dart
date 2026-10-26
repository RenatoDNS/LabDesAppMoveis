import 'dart:convert'; // para usar o json.decode
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; // "as http" é um apelido para a biblioteca

void main() {
  runApp(
    MaterialApp(
      title: 'Consumo de API',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
      ),
      home: const Home(),
    ),
  );
}

// =====================================================================
// Tela principal: busca o endereço pelo CEP usando a API do ViaCEP
// =====================================================================

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  // Controlador que guarda o texto digitado no campo do CEP
  final TextEditingController _controladorCep = TextEditingController();

  String _resultado = "Digite um CEP e clique em Buscar";
  bool _carregando = false;

  // "async" porque a função precisa esperar (await) a resposta da internet
  Future<void> _recuperarCep() async {
    // Pega o CEP digitado e tira traço, ponto e espaços
    String cep = _controladorCep.text
        .trim()
        .replaceAll("-", "")
        .replaceAll(".", "");

    // Todo CEP tem 8 números
    if (cep.length != 8 || int.tryParse(cep) == null) {
      setState(() {
        _resultado = "CEP inválido, digite 8 números";
      });
      return;
    }

    // Mostra o "carregando" enquanto espera a resposta
    setState(() {
      _carregando = true;
    });

    String texto;

    try {
      String url = "https://viacep.com.br/ws/$cep/json/";

      // Faz a requisição GET para a API e espera a resposta
      http.Response response = await http.get(Uri.parse(url));
      // debugPrint é o print do Flutter (aparece no console de debug)
      debugPrint("resposta: ${response.body}");

      // Transforma o texto JSON em um Map (chave -> valor)
      Map<String, dynamic> retorno = json.decode(response.body);

      // Quando o CEP não existe, a API devolve {"erro": "true"}
      if (retorno.containsKey("erro")) {
        texto = "CEP não encontrado";
      } else {
        // O "?? ''" usa texto vazio caso o campo venha nulo
        String logradouro = retorno["logradouro"] ?? "";
        String complemento = retorno["complemento"] ?? "";
        String bairro = retorno["bairro"] ?? "";
        String localidade = retorno["localidade"] ?? "";
        String uf = retorno["uf"] ?? "";

        texto = "$logradouro $complemento\n$bairro\n$localidade - $uf";
      }
    } catch (erro) {
      // Cai aqui se não tiver internet ou se a API não responder
      texto = "Erro ao buscar. Verifique sua internet.";
    }

    // setState avisa o Flutter que os dados mudaram e redesenha a tela
    setState(() {
      _carregando = false;
      _resultado = texto;
    });
  }

  @override
  void dispose() {
    _controladorCep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Consumo de serviço web"),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Container(
        padding: const EdgeInsets.all(40),
        child: Column(
          children: <Widget>[
            TextField(
              controller: _controladorCep,
              keyboardType: TextInputType.number,
              maxLength: 8,
              decoration: const InputDecoration(
                labelText: "Digite o CEP. Ex: 01001000",
              ),
            ),
            ElevatedButton(
              onPressed: _recuperarCep,
              child: const Text("Buscar CEP"),
            ),
            const SizedBox(height: 30),
            _carregando
                ? const CircularProgressIndicator()
                : Text(
                    _resultado,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 18),
                  ),
          ],
        ),
      ),
    );
  }
}
