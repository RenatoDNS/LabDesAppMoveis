# geolocalizacao

App Flutter que mostra a localização atual do usuário no Google Maps.

- `geolocator`: pede permissão e pega a posição atual (GPS)
- `geocoding`: converte latitude/longitude em endereço
- `google_maps_flutter`: exibe o mapa com um marcador na sua posição

## Configurando a chave do Google Maps

A chave **não** fica no código, para não ir para o GitHub.

**Android**: adicione no arquivo `android/local.properties` (já ignorado pelo git):

```properties
MAPS_API_KEY=SUA_CHAVE_AQUI
```

**iOS**: troque `SUA_CHAVE_AQUI` em `ios/Runner/AppDelegate.swift`.

No Google Cloud Console, ative o **Maps SDK for Android** (e o **Maps SDK for iOS**, se for usar iOS).

## Rodando

```bash
flutter pub get
flutter run
```
