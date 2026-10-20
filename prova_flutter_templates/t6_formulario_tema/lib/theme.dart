// TEMA CENTRALIZADO: toda cor e tamanho fica AQUI, nunca repetido nos widgets.
// Nas telas use: Theme.of(context).textTheme.xxx e Theme.of(context).colorScheme.primary
//
// COMO LER A TABELA DE CORES/TEXTOS DA PROVA:
// cada linha "Elemento | Propriedade | Tamanho | Cor | Estilo" vira um TextStyle:
//   "18 sp"        -> fontSize: 18
//   "#004D40"      -> color: Color(0xFF004D40)       (sempre 0xFF + os 6 dígitos)
//   "negrito"      -> fontWeight: FontWeight.bold
//   "seminegrito"  -> fontWeight: FontWeight.w600
//   "normal"       -> não precisa colocar fontWeight
//   "branco"       -> Colors.white
//   "2 px" (borda) -> BorderSide(width: 2)
//   "raio 10"      -> BorderRadius.circular(10)
//   "elevação 3"   -> elevation: 3
//   "altura 50"    -> minimumSize: const Size.fromHeight(50)

import 'package:flutter/material.dart';

// #CORES ===== TROCAR todas pelos valores da prova =====
// Dica: crie uma constante por cor da tabela e use o nome dela no tema.
const Color corPrimaria = Color(0xFF3949AB); // exemplo: índigo
const Color corFundo = Color(0xFFE8EAF6);
const Color corTitulo = Color(0xFF1A237E);
const Color corTexto = Color(0xFF212121);
const Color corTextoSecundario = Color(0xFF616161);
const Color corErro = Color(0xFFD32F2F);

const double raio = 8; // TROCAR (raio dos campos e botões)

final ThemeData appTheme = ThemeData(
  useMaterial3: true, // "Material 3"
  // "cor-semente" = seedColor. primary força a cor exata da tabela.
  colorScheme: ColorScheme.fromSeed(
    seedColor: corPrimaria,
    primary: corPrimaria,
    error: corErro,
  ),
  scaffoldBackgroundColor: corFundo, // "fundo das telas"

  // #TEMA-APPBAR ===== barra superior =====
  appBarTheme: const AppBarTheme(
    backgroundColor: corPrimaria,
    foregroundColor: Colors.white, // cor dos ícones e do botão voltar
    centerTitle: true, // "centralizado"
    titleTextStyle: TextStyle(
      fontSize: 20, // TROCAR
      fontWeight: FontWeight.bold,
      color: Colors.white,
    ),
  ),

  // #TEMA-TEXTOS ===== TROCAR tamanho/cor/peso de cada estilo =====
  // Só defina os que a prova pedir. Outros nomes possíveis:
  // headlineLarge, headlineSmall, titleLarge, titleSmall, bodySmall, labelLarge.
  // Atenção: o texto DIGITADO nos campos usa bodyLarge.
  textTheme: const TextTheme(
    headlineMedium: TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.bold,
      color: corTitulo,
    ),
    titleMedium: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: corTitulo,
    ),
    bodyLarge: TextStyle(fontSize: 16, color: corTexto),
    bodyMedium: TextStyle(fontSize: 13, color: corTextoSecundario),
  ),

  // #TEMA-CAMPOS ===== aparência de TODOS os TextFormField =====
  inputDecorationTheme: const InputDecorationTheme(
    filled: true, // fundo do campo preenchido...
    fillColor: Colors.white, // ...com branco
    labelStyle: TextStyle(fontSize: 14, color: corTextoSecundario), // "label"
    prefixIconColor: corPrimaria, // cor do ícone da esquerda
    errorStyle: TextStyle(fontSize: 12, color: corErro), // mensagem de erro
    border: OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(raio)),
    ),
    enabledBorder: OutlineInputBorder(
      // borda normal (sem foco)
      borderRadius: BorderRadius.all(Radius.circular(raio)),
      borderSide: BorderSide(color: Colors.black26),
    ),
    focusedBorder: OutlineInputBorder(
      // "borda em foco" = quando o campo está selecionado
      borderRadius: BorderRadius.all(Radius.circular(raio)),
      borderSide: BorderSide(color: corPrimaria, width: 2),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(raio)),
      borderSide: BorderSide(color: corErro),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(raio)),
      borderSide: BorderSide(color: corErro, width: 2),
    ),
  ),

  // #TEMA-BOTOES ===== ElevatedButton (botão cheio) =====
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: corPrimaria, // fundo
      foregroundColor: Colors.white, // texto e ícone
      minimumSize: const Size.fromHeight(48), // TROCAR altura; largura = toda
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(raio)),
      textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
    ),
  ),

  // #TEMA-BOTOES ===== OutlinedButton (botão só com borda) =====
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: corPrimaria, // texto e ícone
      side: const BorderSide(color: corPrimaria), // borda
      minimumSize: const Size.fromHeight(48),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(raio)),
      textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
    ),
  ),

  // #TEMA-CARD ===== Card =====
  // Se der erro "CardThemeData isn't defined" (Flutter antigo), troque por CardTheme.
  cardTheme: CardThemeData(
    color: Colors.white,
    elevation: 2, // TROCAR
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  ),

  // #TEMA-OUTROS: mesma ideia para outros widgets, se a prova pedir:
  // textButtonTheme: TextButtonThemeData(
  //   style: TextButton.styleFrom(foregroundColor: corPrimaria),
  // ),
  // filledButtonTheme: FilledButtonThemeData(
  //   style: FilledButton.styleFrom(backgroundColor: corPrimaria),
  // ),
  // floatingActionButtonTheme: const FloatingActionButtonThemeData(
  //   backgroundColor: corPrimaria,
  //   foregroundColor: Colors.white,
  // ),
  // listTileTheme: const ListTileThemeData(iconColor: corPrimaria),
  // snackBarTheme: const SnackBarThemeData(backgroundColor: corTitulo),
);

// #TEMA-ESCURO ===== no main.dart: darkTheme: appDarkTheme + themeMode: ThemeMode.system
final ThemeData appDarkTheme = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: corPrimaria,
    brightness: Brightness.dark,
  ),
);
