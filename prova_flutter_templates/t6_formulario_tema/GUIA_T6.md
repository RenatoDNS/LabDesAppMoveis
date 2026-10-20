# T6: Formulário + Tema + Tela de confirmação

> **Abra este arquivo no VS Code e aperte `Ctrl+Shift+V`** para ver formatado.
>
> **Ideia:** você não escreve do zero. Copia a `lib/` do T6, roda, e vai **trocando** nome, texto e cor pelo que a prova pede. Cada exemplo no código tem uma **TAG** (ex.: `#CAMPO-EMAIL`): `Ctrl+Shift+F` + a tag leva direto ao exemplo.

---

## 1. Quando usar o T6

Use se a prova falar em **qualquer** destes:

- formulário com **validação** / mensagens de erro / `Form` / `TextFormField`
- **ThemeData** / tabela de cores e tamanhos de texto / "configurado pelo tema"
- enviar um **objeto** para a segunda tela / "recebe pelo construtor"
- tela de **confirmação** / resumo / detalhes depois de cadastrar

Se a prova for de **lista** (adicionar/remover itens, carrinho, total), use os T1–T5 e pegue do T6 só o tema e a validação.

---

## 2. O que tem na pasta

```
t6_formulario_tema/
├── GUIA_T6.md                ← este guia
├── lib/                      ← COPIAR PARA O PROJETO (app que funciona)
│   ├── main.dart             MaterialApp                      #MAIN
│   ├── theme.dart            cores + ThemeData                #CORES #TEMA-...
│   ├── models/item.dart      classe do dado + getters         #MODELO #GETTERS
│   └── pages/
│       ├── formulario_page.dart   Tela 1 (Form)               #CAMPO-... #BOTAO-...
│       └── resultado_page.dart    Tela 2 (recebe o objeto)    #RECEBER-OBJETO ...
└── extras/
    └── extras_main.dart      NÃO copiar inteiro: só consultar e copiar pedaços  #EXTRA-...
```

---

## 3. Passo a passo na prova (1h30)

| Tempo | O que fazer |
|---|---|
| **0–10 min** | Ler a prova **inteira**. Marcar: nomes de arquivos/classes exigidos, tabela de cores, campos com as **mensagens exatas**, o que cada botão faz. Ler a **rubrica**: ela diz exatamente o que vale ponto. |
| **10–15 min** | Criar e rodar a base (passos abaixo). |
| **15–25 min** | Renomear arquivos e classes para os da prova. |
| **25–45 min** | `theme.dart`: cores e estilos da tabela. É ponto fácil e vale muito. |
| **45–70 min** | Modelo + campos + validações + botões. |
| **70–80 min** | Tela 2. |
| **80–90 min** | Checklist (seção 9), `flutter analyze`, zip, entregar. |

### 3.1 Criar e rodar a base

1. No terminal: `flutter create prova` (nome em minúsculas, sem espaço) e abra a pasta `prova` no VS Code. Se o professor entregar um projeto pronto, use o dele.
2. **Apague a pasta `lib/` do projeto** e **cole no lugar a `lib/` do T6**.
3. Rode: `flutter run -d chrome` (ou F5 escolhendo Chrome).
4. **Se abriu o "Cadastro de produto", a base está certa.** Teste: clique em Salvar vazio (aparecem os erros), preencha e salve (abre a Tela 2), clique em Editar (volta preenchido).

> **Regra de ouro:** mude **uma coisa por vez** e salve (`Ctrl+S`). Se quebrar, `Ctrl+Z` até voltar a funcionar. Se a tela não atualizar, aperte **`R`** (maiúsculo) no terminal do `flutter run`.

### 3.2 Renomear para os nomes da prova

A prova costuma exigir nomes exatos de arquivos e classes (e isso vale ponto). Exemplo **inventado**: a prova pede `models/aluno.dart` com `class Aluno`, `pages/cadastro_page.dart` com `CadastroPage` e `pages/detalhe_page.dart` com `DetalhePage`.

| No T6 | Como trocar | Vira (exemplo) |
|---|---|---|
| arquivo `models/item.dart` | no Explorer do VS Code: clique no arquivo, **F2**, digite o nome novo. Se perguntar **"Update imports?"**, clique **Yes** | `models/aluno.dart` |
| `class Item` | clique em `Item`, **F2**, digite o novo, Enter (troca em **todos** os arquivos) | `Aluno` |
| arquivo `pages/formulario_page.dart` | F2 no Explorer + Update imports | `pages/cadastro_page.dart` |
| `FormularioPage` | F2 no nome da classe | `CadastroPage` |
| arquivo `pages/resultado_page.dart` | F2 no Explorer + Update imports | `pages/detalhe_page.dart` |
| `ResultadoPage` | F2 no nome da classe | `DetalhePage` |
| parâmetro `item` em `ResultadoPage(item: ...)` | F2 em `item` dentro de `final Item item;` | `aluno` |
| campos `nome`, `email`, `codigo`, `quantidade` | F2 em cada um dentro da classe do modelo | os campos da prova |
| `MyApp` | **NÃO troque** (o teste padrão do `flutter create` usa esse nome) | `MyApp` |

> Se ficar sublinhado vermelho depois de renomear um arquivo, o import não atualizou. Abra o arquivo com erro e corrija a linha `import '...dart';` para o nome novo.

Depois: **`Ctrl+Shift+F` → `TROCAR`** e vá trocando cada texto que aparece na tela (títulos, labels, mensagens, botões).

---

## 4. Tradutor do enunciado: "a prova diz" → "o que escrever" → "onde"

### Tema (`theme.dart`)

| A prova diz... | Você escreve... | Tag |
|---|---|---|
| "Material 3" | `useMaterial3: true` | `#CORES` |
| "cor-semente", "seed" | `colorScheme: ColorScheme.fromSeed(seedColor: corPrimaria, primary: corPrimaria)` | `#CORES` |
| cor `#00897B` | `const Color corX = Color(0xFF00897B);` (**0xFF** + 6 dígitos) | `#CORES` |
| "fundo das telas" | `scaffoldBackgroundColor: corFundo` | `#CORES` |
| AppBar com fundo X e título branco | `appBarTheme: AppBarTheme(backgroundColor:, foregroundColor: Colors.white, titleTextStyle:)` | `#TEMA-APPBAR` |
| "centralizado" (título da AppBar) | `centerTitle: true` | `#TEMA-APPBAR` |
| `textTheme.headlineMedium` 26 sp #004D40 negrito | `headlineMedium: TextStyle(fontSize: 26, color: Color(0xFF004D40), fontWeight: FontWeight.bold)` | `#TEMA-TEXTOS` |
| "seminegrito (w600)" | `fontWeight: FontWeight.w600` | `#TEMA-TEXTOS` |
| "texto digitado" | é o `bodyLarge` | `#TEMA-TEXTOS` |
| `inputDecorationTheme.labelStyle` | `labelStyle: TextStyle(...)` | `#TEMA-CAMPOS` |
| `prefixIconColor` | `prefixIconColor: corPrimaria` | `#TEMA-CAMPOS` |
| `errorStyle` (mensagens de erro) | `errorStyle: TextStyle(fontSize:, color:)` | `#TEMA-CAMPOS` |
| "borda em foco 2 px raio 10" | `focusedBorder: OutlineInputBorder(borderRadius: ...circular(10), borderSide: BorderSide(color:, width: 2))` | `#TEMA-CAMPOS` |
| `elevatedButtonTheme` "altura 50, raio 10" | `minimumSize: Size.fromHeight(50)`, `shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))` | `#TEMA-BOTOES` |
| `outlinedButtonTheme` "borda e texto X" | `foregroundColor: X`, `side: BorderSide(color: X)` | `#TEMA-BOTOES` |
| `cardTheme (CardThemeData)` "elevação 3, raio 16" | `CardThemeData(elevation: 3, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)))` | `#TEMA-CARD` |
| "tema escuro", "darkTheme", "acompanhe o modo do aparelho" | `darkTheme: appDarkTheme` + `themeMode: ThemeMode.system` no `main.dart` | `#TEMA-ESCURO` |
| "sem repetir cores nos widgets", "a partir do tema" | nos widgets use **só** `Theme.of(context).textTheme.xxx` e `Theme.of(context).colorScheme.primary`. **Nunca** `TextStyle(color: ...)` dentro das telas | `#ESTILO-DO-TEMA` |

### Campos (`formulario_page.dart`)

| A prova diz... | Você escreve... | Tag |
|---|---|---|
| `Form` + `GlobalKey<FormState>` | `final _formKey = GlobalKey<FormState>();` e `Form(key: _formKey, child: ...)` | `#CONTROLLERS` `#FORM` |
| "cada campo usa um TextEditingController" | um `final _xController = TextEditingController();` por campo | `#CONTROLLERS` |
| "liberar os controllers", `dispose()` | `_xController.dispose();` para **cada** um | `#DISPOSE` |
| "conteúdo em SingleChildScrollView" | `body: SingleChildScrollView(child: Form(...))` | `#SCROLL` |
| ícone `Icons.xxx` | `prefixIcon: Icon(Icons.xxx)` | `#CAMPO-...` |
| "inicial maiúscula", `TextCapitalization.words` | `textCapitalization: TextCapitalization.words` | `#CAMPO-TEXTO` |
| "teclado de e-mail" | `keyboardType: TextInputType.emailAddress` | `#CAMPO-EMAIL` |
| "texto de exemplo" (cinza dentro do campo) | `hintText: '...'` | `#CAMPO-EMAIL` |
| "teclado numérico" / "telefone" | `TextInputType.number` / `TextInputType.phone` | `#CAMPO-DIGITOS` |
| "só dígitos" | `FilteringTextInputFormatter.digitsOnly` (precisa de `import 'package:flutter/services.dart';`) | `#CAMPO-DIGITOS` |
| "no máximo N caracteres" | `LengthLimitingTextInputFormatter(N)` | `#CAMPO-DIGITOS` |
| "passar de um campo ao seguinte" | `textInputAction: TextInputAction.next` (último: `.done`) | `#CAMPO-...` |
| Vazio → "mensagem" | `if (texto.isEmpty) return 'mensagem';` | `#VALIDADORES` |
| "nome e sobrenome", "duas palavras" | `texto.split(RegExp(r'\s+')).length < 2` | `#VALIDADORES` |
| "formato de e-mail inválido" | `RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$').hasMatch(texto)` | `#VALIDADORES` |
| "10 ou 11 dígitos" | `if (texto.length != 10 && texto.length != 11) return '...';` | `#VALIDADORES` |
| "entre 16 e 100" | `final n = int.tryParse(texto) ?? 0; if (n < 16 \|\| n > 100) return '...';` | `#VALIDADORES` |
| botões "ocupando toda a largura" | `crossAxisAlignment: CrossAxisAlignment.stretch` na Column (+ `minimumSize` do tema) | `#BOTOES` |

### Botões e navegação

| A prova diz... | Você escreve... | Tag |
|---|---|---|
| "chama validate()", "só navega quando válido" | `if (!_formKey.currentState!.validate()) return;` | `#BOTAO-SALVAR` |
| "nome sem espaços extras" | `.text.trim().split(RegExp(r'\s+')).join(' ')` | `#TRATAR-DADOS` |
| "sem espaços nas extremidades" | `.text.trim()` | `#TRATAR-DADOS` |
| "idade convertida para int" | `int.parse(_idadeController.text)` | `#TRATAR-DADOS` |
| "navega com Navigator.push" | `Navigator.push(context, MaterialPageRoute(builder: (context) => Tela2(obj: obj)));` | `#NAVEGAR-PUSH` |
| "Limpar apaga os campos e remove as mensagens de erro" | `.clear()` em cada controller + `_formKey.currentState!.reset();` | `#BOTAO-LIMPAR` |
| "volta com Navigator.pop", "campos continuam preenchidos" | `onPressed: () => Navigator.pop(context)` | `#VOLTAR-POP` |
| "botão de voltar padrão" na AppBar | não faça nada: aparece sozinho com `push` | — |

### Modelo e Tela 2

| A prova diz... | Você escreve... | Tag |
|---|---|---|
| "campos final", "construtor const", "parâmetros nomeados obrigatórios" | `final String nome;` + `const Aluno({required this.nome, ...});` | `#MODELO` |
| "getter primeiroNome" | `String get primeiroNome => nome.split(' ').first;` | `#GETTERS` |
| "getter que formata" (telefone, CPF, CEP) | `substring`: veja as **receitas** em `item.dart` | `#GETTERS` |
| "recebe o objeto pelo construtor", `required this.x` | `final Aluno aluno;` + `const DetalhePage({super.key, required this.aluno});` | `#RECEBER-OBJETO` |
| "não use variáveis globais nem estáticas" | passe **sempre** pelo construtor, como acima | `#RECEBER-OBJETO` |
| "centralizado na vertical e na horizontal" | `Center(child: Column(mainAxisSize: MainAxisSize.min, ...))` | `#CENTRALIZAR` |
| ícone "na cor primária" | `color: Theme.of(context).colorScheme.primary` | `#ICONE-GRANDE` |
| "Olá, <nome>!" | `Text('Olá, ${aluno.primeiroNome}!')` | `#USAR-GETTER` |
| "Card com os dados, cada um com ícone, rótulo e valor" | um `_LinhaDado(icone:, rotulo:, valor:)` por dado dentro do `Card` | `#CARD-DADOS` `#LINHA-DADO` |
| "idade com o sufixo anos" | `valor: '${aluno.idade} anos'` | `#CARD-DADOS` |

---

## 5. Receita: adicionar um campo novo

Exemplo: a prova tem um campo **CPF** a mais. Um campo mexe sempre nos **mesmos 7 lugares** (siga na ordem; o VS Code sublinha de vermelho o que faltar):

```dart
// 1. models/item.dart: campo + construtor
final String cpf;
const Item({..., required this.cpf});

// 2. formulario_page.dart (#CONTROLLERS): o controller
final _cpfController = TextEditingController();

// 3. formulario_page.dart (#DISPOSE): liberar
_cpfController.dispose();

// 4. formulario_page.dart (#VALIDADORES): o validador
String? _validarCpf(String? valor) {
  final texto = valor ?? '';
  if (texto.isEmpty) return 'Informe o CPF';
  if (texto.length != 11) return 'CPF deve ter 11 dígitos';
  return null;
}

// 5. formulario_page.dart: o TextFormField (copie um parecido, ex.: #CAMPO-DIGITOS)
TextFormField(
  controller: _cpfController,
  decoration: const InputDecoration(labelText: 'CPF', prefixIcon: Icon(Icons.badge_outlined)),
  keyboardType: TextInputType.number,
  inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(11)],
  textInputAction: TextInputAction.next,
  validator: _validarCpf,
),

// 6. formulario_page.dart (#BOTAO-SALVAR + #BOTAO-LIMPAR): criar o objeto e limpar
cpf: _cpfController.text,
_cpfController.clear();

// 7. resultado_page.dart (#CARD-DADOS): mostrar
_LinhaDado(icone: Icons.badge_outlined, rotulo: 'CPF', valor: item.cpf),
```

**Remover um campo:** os mesmos 7 lugares, apagando. Comece pelo modelo (passo 1): o vermelho mostra onde mais apagar.

---

## 6. Receitas de validação

Cole dentro do validador, **antes** do `return null;`:

```dart
if (texto.isEmpty) return 'Campo obrigatório';                     // vazio
if (texto.length < 3) return 'Mínimo de 3 caracteres';             // mínimo
if (texto.split(RegExp(r'\s+')).length < 2) return 'Nome e sobrenome'; // 2+ palavras
if (!RegExp(r'^[a-zA-ZÀ-ÿ ]+$').hasMatch(texto)) return 'Só letras';   // só letras
if (texto.length != 8) return 'Deve ter 8 dígitos';                 // tamanho exato
if (texto.length != 10 && texto.length != 11) return '10 ou 11 dígitos'; // 2 tamanhos
final n = int.tryParse(texto) ?? 0;                                 // faixa (inteiro)
if (n < 16 || n > 100) return 'Entre 16 e 100';
final d = double.tryParse(texto.replaceAll(',', '.'));              // decimal
if (d == null || d <= 0) return 'Valor inválido';
if (texto != _senhaController.text) return 'Senhas diferentes';     // comparar campos
```

> **Copie a mensagem EXATAMENTE como está na prova** (acento, ponto, maiúscula). É o que o professor confere.

---

## 7. Extras (`extras/extras_main.dart`)

Para quando a prova pedir algo que o app base não tem. **Não copie o arquivo inteiro**: procure a tag e copie só o pedaço.

| Precisa de... | Tag | O que copiar |
|---|---|---|
| preço / peso com vírgula | `#EXTRA-DECIMAL` | o `TextFormField` + o `double.parse(...replaceAll(',', '.'))` |
| mostrar `R$ 10,50` | `#EXTRA-PRECO-TEXTO` | o getter `precoTexto` (`'R\$ '`: barra antes do `$`) |
| senha / confirmar senha | `#EXTRA-SENHA` | os 2 `TextFormField` + a variável `_senhaVisivel` |
| data com calendário | `#EXTRA-DATA` | o `TextFormField` readOnly + o método `_escolherData` + o getter `dataTexto` |
| lista de opções | `#EXTRA-DROPDOWN` | o `DropdownButtonFormField` + `_categorias` + `_categoria` |
| escolher 1 entre poucas | `#EXTRA-SEGMENTO` (ou `#EXTRA-RADIO`) | o `SegmentedButton` + `_turno` |
| caixinha de marcar | `#EXTRA-CHECKBOX` | o `CheckboxListTile` + `_aceitouTermos` (e o `if` no salvar) |
| liga/desliga | `#EXTRA-SWITCH` | o `SwitchListTile` + `_receberNovidades` |
| nota / barrinha | `#EXTRA-SLIDER` | o `Slider` + `_nota` |
| aviso embaixo | `#EXTRA-SNACKBAR` | o método `_mostrarAviso` |
| "tem certeza?" | `#EXTRA-DIALOG` | o método `_confirmarLimpar` |
| Tela 2 devolve resposta | `#EXTRA-RETORNO` | o `await Navigator.push<bool>` + `if (!mounted) return;` + o `Navigator.pop(context, true)` |

> Widget que **não é campo de texto** (dropdown, checkbox, switch, slider) guarda o valor numa **variável** e muda com **`setState`**. No Limpar, volte essas variáveis ao valor inicial dentro de um `setState`.

---

## 8. Quando der erro

| O que aconteceu | O que fazer |
|---|---|
| Sublinhado vermelho depois de renomear arquivo | Corrija o `import '...';` no topo do arquivo com erro |
| `CardThemeData isn't defined` | Flutter antigo: troque `CardThemeData(` por `CardTheme(` |
| `initialValue isn't defined` no Dropdown | Flutter antigo: troque `initialValue:` por `value:` |
| `RadioGroup isn't defined` | Flutter antigo: use a forma "ANTIGO" comentada em `#EXTRA-RADIO` |
| `FilteringTextInputFormatter isn't defined` | Falta `import 'package:flutter/services.dart';` no topo |
| Erro no texto com `R$` | Escreva `'R\$ 10'` |
| Tela amarela/preta "overflowed" ao abrir o teclado | Envolva o conteúdo em `SingleChildScrollView` (`#SCROLL`) |
| Clico em Salvar com erro e muda de tela mesmo assim | Falta o `return` no `if (!_formKey.currentState!.validate()) return;` |
| Mensagem de erro não some no Limpar | Falta `_formKey.currentState!.reset();` |
| Volta para a Tela 1 vazia | Você usou `push` para voltar. Use `Navigator.pop(context)` |
| Mudei e não aparece na tela | Salve (`Ctrl+S`); se não resolver, `R` maiúsculo no terminal |
| `flutter analyze` com avisos de `const` | Rode no terminal: **`dart fix --apply`** (coloca os `const` sozinho) e rode o analyze de novo |
| Erro no `test/widget_test.dart` | Você trocou o nome `MyApp`. Volte para `MyApp`, ou apague a pasta `test/` |

---

## 9. Checklist antes de entregar

Confira um por um (é praticamente a rubrica):

- [ ] **Arquivos** com os nomes exatos da prova; `main.dart` com `theme: appTheme` e o `home:` certo
- [ ] **Cores** da tabela no `theme.dart`, nenhuma cor/tamanho fixo dentro das telas
- [ ] **textTheme**: cada estilo da tabela com tamanho, cor e peso; telas usando `Theme.of(context).textTheme`
- [ ] **inputDecorationTheme** (borda, foco, ícone, label, erro), **botões** e **card** no tema
- [ ] Cada campo: **ícone**, **teclado**, **capitalização/formatters**, **mensagens exatas**
- [ ] Botão principal: `validate()`, dados tratados (`trim`, `int.parse`), **só navega se válido**
- [ ] Limpar: `clear()` em **todos** + `reset()`
- [ ] Modelo: `final` + `const` + `required` + getters testados com os exemplos do enunciado
- [ ] Tela 2: recebe o **objeto** pelo construtor; centralizada; Card com todos os dados formatados
- [ ] Voltar com `Navigator.pop` e os campos continuam preenchidos
- [ ] `dispose()` de **todos** os controllers
- [ ] Bônus (se tiver tempo): tema escuro (`#TEMA-ESCURO`)
- [ ] Terminal: **`dart fix --apply`** e depois **`flutter analyze`** → `No issues found!`
- [ ] App roda no Chrome
- [ ] Zip **com o nome pedido** (ex.: `prova_NomeSobrenome.zip`) e enviado no Canvas **antes do horário**
