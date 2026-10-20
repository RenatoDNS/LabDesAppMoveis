// TEMPLATE 6: FORMULÁRIO VALIDADO (Form) + TEMA CENTRALIZADO + OBJETO PARA A TELA 2
// LEIA PRIMEIRO: GUIA_T6.md (na pasta t6_formulario_tema). No VS Code: Ctrl+Shift+V abre bonito.
//
// O exemplo é um cadastro de produto. Na prova você TROCA assunto, campos, textos e cores.
// Cada exemplo tem uma TAG (ex.: #CAMPO-EMAIL). Ctrl+Shift+F na tag = acha o exemplo.
// TROCAR = lugar onde entra um texto/valor da prova.
//
// Arquivos (renomeie para os nomes que a prova pedir — veja o guia, seção 3):
//   lib/main.dart                  -> main() + MaterialApp            #MAIN
//   lib/theme.dart                 -> cores + appTheme + tema escuro  #CORES #TEMA-...
//   lib/models/item.dart           -> classe do dado + getters        #MODELO #GETTERS
//   lib/pages/formulario_page.dart -> Tela 1 com o Form               #CAMPO-... #BOTAO-...
//   lib/pages/resultado_page.dart  -> Tela 2 que recebe o objeto      #RECEBER-OBJETO ...

import 'package:flutter/material.dart';

import 'pages/formulario_page.dart';
import 'theme.dart';

// #MAIN
void main() {
  runApp(const MyApp());
}

// Deixe o nome MyApp: o test/widget_test.dart criado pelo "flutter create" usa esse nome.
// Se trocar, o flutter analyze acusa erro no teste.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Meu App', // TROCAR
      debugShowCheckedModeBanner: false,
      theme: appTheme, // tema claro (theme.dart)
      darkTheme: appDarkTheme, // #TEMA-ESCURO: só se a prova pedir
      themeMode: ThemeMode.system, // #TEMA-ESCURO: segue o modo do aparelho
      home: const FormularioPage(), // TROCAR pelo nome da Tela 1 da prova
    );
  }
}
