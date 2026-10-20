// TELA 2: recebe o OBJETO pelo construtor e mostra os dados centralizados num Card.

import 'package:flutter/material.dart';

import '../models/item.dart';

class ResultadoPage extends StatelessWidget {
  // #RECEBER-OBJETO: campo final + required this.xxx no construtor.
  // NÃO use variável global nem static para passar dados entre telas.
  final Item item;

  const ResultadoPage({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final textos = tema.textTheme;

    return Scaffold(
      // O botão voltar (seta) aparece sozinho porque chegamos com Navigator.push
      appBar: AppBar(title: const Text('Produto salvo')), // TROCAR
      // #CENTRALIZAR: Center + Column(mainAxisSize: min) = meio da tela (vertical e horizontal)
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // #ICONE-GRANDE
              Icon(
                Icons.task_alt, // TROCAR (ex.: Icons.check_circle)
                size: 72,
                color: tema.colorScheme.primary, // "cor primária" vinda do tema
              ),
              const SizedBox(height: 16),
              Text(
                'Tudo certo!', // TROCAR
                textAlign: TextAlign.center,
                style: textos.headlineMedium,
              ),
              const SizedBox(height: 4),
              // #USAR-GETTER: texto + valor do objeto com ${...}
              Text(
                'Produto: ${item.primeiraPalavra}', // TROCAR
                textAlign: TextAlign.center,
                style: textos.titleMedium,
              ),
              const SizedBox(height: 24),

              // #CARD-DADOS ===== uma _LinhaDado por campo do objeto =====
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    children: [
                      _LinhaDado(
                        icone: Icons.inventory_2_outlined, // TROCAR
                        rotulo: 'Nome', // TROCAR
                        valor: item.nome,
                      ),
                      _LinhaDado(
                        icone: Icons.alternate_email,
                        rotulo: 'Fornecedor',
                        valor: item.email,
                      ),
                      _LinhaDado(
                        icone: Icons.qr_code,
                        rotulo: 'Código',
                        valor: item.codigoFormatado, // getter de formatação
                      ),
                      _LinhaDado(
                        icone: Icons.numbers,
                        rotulo: 'Quantidade',
                        valor: '${item.quantidade} un.', // número + sufixo
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // #VOLTAR-POP: pop volta para a MESMA Tela 1 -> campos continuam preenchidos.
              // ERRADO: Navigator.push para a Tela 1 (cria tela NOVA e vazia).
              OutlinedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.edit_outlined), // TROCAR
                label: const Text('Editar'), // TROCAR
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// #LINHA-DADO: widget reaproveitável = ícone + rótulo (texto pequeno) + valor (texto maior).
// TROCAR os estilos se a prova disser que rótulo/valor usam outro textTheme.
class _LinhaDado extends StatelessWidget {
  final IconData icone;
  final String rotulo;
  final String valor;

  const _LinhaDado({
    required this.icone,
    required this.rotulo,
    required this.valor,
  });

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;

    return ListTile(
      leading: Icon(icone, color: Theme.of(context).colorScheme.primary),
      title: Text(rotulo, style: textos.bodyMedium), // rótulo
      subtitle: Text(valor, style: textos.bodyLarge), // valor
    );
  }
}
