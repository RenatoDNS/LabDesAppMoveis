# notificacoes

App Flutter com notificações locais, feito a partir do tutorial "Implementando Notificações Básicas em Flutter".

- `flutter_local_notifications`: mostra, agenda e cancela notificações
- `timezone` + `flutter_timezone`: fuso horário local, necessário para agendar notificações

## O que o app faz

| Botão | O que acontece |
| --- | --- |
| Mostrar Notificação Simples | Notificação na hora |
| Agendar Notificação (5s) | Notificação aparece 5 segundos depois |
| Notificação com Payload | Ao tocar nela, o payload (JSON) aparece numa SnackBar e no console |
| Notificação Contínua (Ongoing) | Fica presa na barra de status (só some no "Cancelar") |
| Cancelar Todas as Notificações | Remove todas |

## Diferenças em relação ao tutorial

O tutorial usa uma versão antiga do plugin. Na versão atual (v23):

- `schedule()` não existe mais: usa-se `zonedSchedule()` com `TZDateTime` (pacote `timezone`)
- `show()`, `initialize()` e `zonedSchedule()` usam parâmetros nomeados (`id:`, `title:`, `body:`, `notificationDetails:`, `settings:`)
- `onDidReceiveLocalNotification` (iOS < 10) foi removido
- Não é preciso trocar o `MainActivity` para `FlutterFragmentActivity`
- O Android precisa de `compileSdk = 37` e de *desugaring* em `android/app/build.gradle.kts`
- O `AndroidManifest.xml` precisa dos `receiver` do plugin para as notificações agendadas funcionarem

## Rodando

```bash
flutter pub get
flutter run
```

No Android 13+ o app pede permissão de notificação ao abrir. Ao agendar, o Android 12+ pode abrir a tela de "Alarmes e lembretes": se negar, a notificação ainda é agendada, mas pode atrasar um pouco.
