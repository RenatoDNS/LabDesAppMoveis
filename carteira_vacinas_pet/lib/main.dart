import 'package:flutter/material.dart';

import 'pages/lista_page.dart';

void main() {
  runApp(const PetVacApp());
}

class PetVacApp extends StatelessWidget {
  const PetVacApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PetVac',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      home: const ListaPage(),
    );
  }
}
