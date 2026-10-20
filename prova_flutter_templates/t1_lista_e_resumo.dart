// TEMPLATE 1: LISTA NA TELA 1 + RESUMO NA TELA 2
// Use quando: digitar itens numa tela, ver a lista, e um botão leva para outra tela.
// Como usar: copie TUDO para lib/main.dart e procure (Ctrl+F) por TROCAR.
// ignore_for_file: use_key_in_widget_constructors, prefer_const_constructors_in_immutables

import 'package:flutter/material.dart';

void main() {
  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    home: TelaUm(),
  ));
}

// ===== TELA 1: digita, adiciona e vê a lista =====
class TelaUm extends StatefulWidget {
  @override
  State<TelaUm> createState() => _TelaUmState();
}

class _TelaUmState extends State<TelaUm> {
  List<String> itens = []; // a lista em memória
  TextEditingController campo = TextEditingController();

  void adicionar() {
    if (campo.text.isEmpty) return; // campo vazio: não faz nada
    setState(() {
      itens.add(campo.text);
    });
    campo.clear();
  }

  void remover(int i) {
    setState(() {
      itens.removeAt(i);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Minha lista')), // TROCAR: título
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: campo,
              decoration: InputDecoration(labelText: 'Digite um item'), // TROCAR
            ),
            SizedBox(height: 8),
            ElevatedButton(onPressed: adicionar, child: Text('Adicionar')),
            Expanded(
              child: ListView.builder(
                itemCount: itens.length,
                itemBuilder: (context, i) {
                  return ListTile(
                    title: Text(itens[i]),
                    trailing: IconButton(
                      icon: Icon(Icons.delete),
                      onPressed: () {
                        remover(i);
                      },
                    ),
                  );
                },
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => TelaDois(itens: itens)),
                );
              },
              child: Text('Ver resumo'), // TROCAR: texto do botão
            ),
          ],
        ),
      ),
    );
  }
}

// ===== TELA 2: recebe a lista e mostra um resumo =====
class TelaDois extends StatelessWidget {
  final List<String> itens; // chega da Tela 1
  TelaDois({required this.itens});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Resumo')), // TROCAR
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Total de itens: ${itens.length}', style: TextStyle(fontSize: 22)),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // volta para a Tela 1
              },
              child: Text('Voltar'),
            ),
          ],
        ),
      ),
    );
  }
}
