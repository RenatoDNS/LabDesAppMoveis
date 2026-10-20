// TEMPLATE 3: LISTA NA TELA 1 + DETALHE DO ITEM NA TELA 2
// Use quando: ao tocar num item da lista, abre outra tela mostrando os dados dele.
// Como usar: copie TUDO para lib/main.dart e procure (Ctrl+F) por TROCAR.
// ignore_for_file: use_key_in_widget_constructors, prefer_const_constructors_in_immutables

import 'package:flutter/material.dart';

void main() {
  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    home: TelaLista(),
  ));
}

// ===== O DADO: TROCAR os campos para o tema da prova =====
class Item {
  String nome;
  String descricao;
  Item(this.nome, this.descricao);
}

// ===== TELA 1: lista + campos para adicionar =====
class TelaLista extends StatefulWidget {
  @override
  State<TelaLista> createState() => _TelaListaState();
}

class _TelaListaState extends State<TelaLista> {
  // a lista em memória, já começa com 2 itens (TROCAR ou deixar vazia: [])
  List<Item> itens = [
    Item('Exemplo 1', 'Descrição do exemplo 1'),
    Item('Exemplo 2', 'Descrição do exemplo 2'),
  ];
  TextEditingController campoNome = TextEditingController();
  TextEditingController campoDescricao = TextEditingController();

  void adicionar() {
    if (campoNome.text.isEmpty) return;
    setState(() {
      itens.add(Item(campoNome.text, campoDescricao.text));
    });
    campoNome.clear();
    campoDescricao.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Lista')), // TROCAR
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: campoNome,
              decoration: InputDecoration(labelText: 'Nome'), // TROCAR
            ),
            TextField(
              controller: campoDescricao,
              decoration: InputDecoration(labelText: 'Descrição'), // TROCAR
            ),
            SizedBox(height: 8),
            ElevatedButton(onPressed: adicionar, child: Text('Adicionar')),
            Expanded(
              child: ListView.builder(
                itemCount: itens.length,
                itemBuilder: (context, i) {
                  return ListTile(
                    title: Text(itens[i].nome),
                    trailing: Icon(Icons.arrow_forward),
                    onTap: () {
                      // abre a Tela 2 levando o item tocado
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => TelaDetalhe(item: itens[i])),
                      );
                    },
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

// ===== TELA 2: mostra o item recebido =====
class TelaDetalhe extends StatelessWidget {
  final Item item; // chega da Tela 1
  TelaDetalhe({required this.item});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Detalhes')), // TROCAR
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Nome: ${item.nome}', style: TextStyle(fontSize: 22)),
            SizedBox(height: 8),
            Text('Descrição: ${item.descricao}', style: TextStyle(fontSize: 18)),
            SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text('Voltar'),
            ),
          ],
        ),
      ),
    );
  }
}
