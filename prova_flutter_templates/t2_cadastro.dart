// TEMPLATE 2: LISTA NA TELA 1 + FORMULÁRIO DE CADASTRO NA TELA 2
// Use quando: um botão abre outra tela para cadastrar, e o item aparece na lista ao voltar.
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

// ===== TELA 1: mostra a lista =====
class TelaLista extends StatefulWidget {
  @override
  State<TelaLista> createState() => _TelaListaState();
}

class _TelaListaState extends State<TelaLista> {
  List<Item> itens = []; // a lista em memória

  // Abre a Tela 2 e ESPERA ela devolver um Item
  void abrirCadastro() async {
    Item? novo = await Navigator.push<Item>(
      context,
      MaterialPageRoute(builder: (context) => TelaCadastro()),
    );
    if (novo != null) {
      setState(() {
        itens.add(novo);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Itens cadastrados')), // TROCAR
      body: ListView.builder(
        itemCount: itens.length,
        itemBuilder: (context, i) {
          return ListTile(
            title: Text(itens[i].nome),
            subtitle: Text(itens[i].descricao),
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
      floatingActionButton: FloatingActionButton(
        onPressed: abrirCadastro,
        child: Icon(Icons.add),
      ),
    );
  }
}

// ===== TELA 2: formulário =====
class TelaCadastro extends StatefulWidget {
  @override
  State<TelaCadastro> createState() => _TelaCadastroState();
}

class _TelaCadastroState extends State<TelaCadastro> {
  TextEditingController campoNome = TextEditingController();
  TextEditingController campoDescricao = TextEditingController();

  void salvar() {
    if (campoNome.text.isEmpty) return;
    // Volta para a Tela 1 levando o Item novo
    Navigator.pop(context, Item(campoNome.text, campoDescricao.text));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Novo item')), // TROCAR
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: campoNome,
              decoration: InputDecoration(labelText: 'Nome'), // TROCAR
            ),
            SizedBox(height: 8),
            TextField(
              controller: campoDescricao,
              decoration: InputDecoration(labelText: 'Descrição'), // TROCAR
            ),
            SizedBox(height: 16),
            ElevatedButton(onPressed: salvar, child: Text('Salvar')),
          ],
        ),
      ),
    );
  }
}
