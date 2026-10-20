// TEMPLATE 5: CATÁLOGO NA TELA 1 + ITENS ESCOLHIDOS NA TELA 2
// Use quando: escolher itens de uma lista pronta (carrinho, favoritos, pedido, matrícula).
// Como usar: copie TUDO para lib/main.dart e procure (Ctrl+F) por TROCAR.
// ignore_for_file: use_key_in_widget_constructors, prefer_const_constructors_in_immutables

import 'package:flutter/material.dart';

void main() {
  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    home: TelaCatalogo(),
  ));
}

// ===== O DADO: TROCAR os campos para o tema da prova =====
class Produto {
  String nome;
  double preco;
  Produto(this.nome, this.preco);
}

// ===== TELA 1: catálogo =====
class TelaCatalogo extends StatefulWidget {
  @override
  State<TelaCatalogo> createState() => _TelaCatalogoState();
}

class _TelaCatalogoState extends State<TelaCatalogo> {
  // lista fixa do catálogo (TROCAR pelos itens do tema)
  List<Produto> catalogo = [
    Produto('Café', 8.0),
    Produto('Pão de queijo', 5.5),
    Produto('Suco', 7.0),
  ];
  List<Produto> carrinho = []; // os escolhidos: lista em memória

  void adicionarAoCarrinho(Produto p) {
    setState(() {
      carrinho.add(p);
    });
  }

  void abrirCarrinho() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => TelaCarrinho(carrinho: carrinho)),
    );
    setState(() {}); // ao voltar, atualiza o contador (a Tela 2 pode ter removido itens)
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Cardápio')), // TROCAR
      body: ListView.builder(
        itemCount: catalogo.length,
        itemBuilder: (context, i) {
          return ListTile(
            title: Text(catalogo[i].nome),
            subtitle: Text('R\$ ${catalogo[i].preco.toStringAsFixed(2)}'),
            trailing: IconButton(
              icon: Icon(Icons.add_shopping_cart),
              onPressed: () {
                adicionarAoCarrinho(catalogo[i]);
              },
            ),
          );
        },
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.all(16),
        child: ElevatedButton(
          onPressed: abrirCarrinho,
          child: Text('Ver carrinho (${carrinho.length})'), // TROCAR
        ),
      ),
    );
  }
}

// ===== TELA 2: itens escolhidos =====
class TelaCarrinho extends StatefulWidget {
  final List<Produto> carrinho; // chega da Tela 1 (é a MESMA lista)
  TelaCarrinho({required this.carrinho});

  @override
  State<TelaCarrinho> createState() => _TelaCarrinhoState();
}

class _TelaCarrinhoState extends State<TelaCarrinho> {
  double calcularTotal() {
    double total = 0;
    for (Produto p in widget.carrinho) {
      total = total + p.preco;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Carrinho')), // TROCAR
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: widget.carrinho.length,
              itemBuilder: (context, i) {
                return ListTile(
                  title: Text(widget.carrinho[i].nome),
                  subtitle: Text('R\$ ${widget.carrinho[i].preco.toStringAsFixed(2)}'),
                  trailing: IconButton(
                    icon: Icon(Icons.delete),
                    onPressed: () {
                      setState(() {
                        widget.carrinho.removeAt(i);
                      });
                    },
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Total: R\$ ${calcularTotal().toStringAsFixed(2)}',
              style: TextStyle(fontSize: 22),
            ),
          ),
        ],
      ),
    );
  }
}
