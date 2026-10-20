// TEMPLATE 4: TELA INICIAL (boas-vindas/login) + LISTA NA TELA 2
// Use quando: a primeira tela é de entrada (nome, login, menu) e a lista fica na segunda.
// Como usar: copie TUDO para lib/main.dart e procure (Ctrl+F) por TROCAR.
// ignore_for_file: use_key_in_widget_constructors, prefer_const_constructors_in_immutables

import 'package:flutter/material.dart';

void main() {
  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    home: TelaInicial(),
  ));
}

// ===== TELA 1: entrada =====
class TelaInicial extends StatefulWidget {
  @override
  State<TelaInicial> createState() => _TelaInicialState();
}

class _TelaInicialState extends State<TelaInicial> {
  TextEditingController campoNome = TextEditingController();

  void entrar() {
    if (campoNome.text.isEmpty) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => TelaLista(usuario: campoNome.text)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Bem-vindo')), // TROCAR
      body: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.list_alt, size: 80), // TROCAR: ícone
            SizedBox(height: 16),
            TextField(
              controller: campoNome,
              decoration: InputDecoration(labelText: 'Seu nome'), // TROCAR
            ),
            SizedBox(height: 16),
            ElevatedButton(onPressed: entrar, child: Text('Entrar')),
          ],
        ),
      ),
    );
  }
}

// ===== TELA 2: lista dinâmica =====
class TelaLista extends StatefulWidget {
  final String usuario; // chega da Tela 1
  TelaLista({required this.usuario});

  @override
  State<TelaLista> createState() => _TelaListaState();
}

class _TelaListaState extends State<TelaLista> {
  List<String> itens = []; // a lista em memória
  TextEditingController campo = TextEditingController();

  void adicionar() {
    if (campo.text.isEmpty) return;
    setState(() {
      itens.add(campo.text);
    });
    campo.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // numa tela Stateful, o dado recebido se usa com widget.nomeDoCampo
      appBar: AppBar(title: Text('Olá, ${widget.usuario}')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: campo,
                    decoration: InputDecoration(labelText: 'Novo item'), // TROCAR
                  ),
                ),
                IconButton(icon: Icon(Icons.add), onPressed: adicionar),
              ],
            ),
            Expanded(
              child: ListView.builder(
                itemCount: itens.length,
                itemBuilder: (context, i) {
                  return ListTile(
                    leading: Icon(Icons.check_box_outline_blank),
                    title: Text(itens[i]),
                    trailing: IconButton(
                      icon: Icon(Icons.delete),
                      onPressed: () {
                        setState(() {
                          itens.removeAt(i);
                        });
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
