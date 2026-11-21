import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Geolocalização',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      home: const MapaScreen(),
    );
  }
}

class MapaScreen extends StatefulWidget {
  const MapaScreen({super.key});

  @override
  State<MapaScreen> createState() => _MapaScreenState();
}

class _MapaScreenState extends State<MapaScreen> {
  // Posição inicial enquanto a localização real não chega (PUC Minas - Praça da Liberdade)
  static const LatLng _posicaoInicial = LatLng(-19.9327, -43.9378);

  GoogleMapController? _mapController;
  final Set<Marker> _marcadores = {};

  Position? _posicaoAtual;
  String? _endereco;
  String? _erro;
  bool _carregando = false;

  @override
  void initState() {
    super.initState();
    _obterLocalizacao();
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    // Se a localização chegou antes do mapa ficar pronto, centraliza agora
    if (_posicaoAtual != null) _centralizarNaPosicao(_posicaoAtual!);
  }

  /// Verifica se o serviço de localização está ligado e se o app tem permissão.
  Future<void> _verificarPermissoes() async {
    final servicoAtivo = await Geolocator.isLocationServiceEnabled();
    if (!servicoAtivo) {
      return Future.error('O serviço de localização (GPS) está desligado.');
    }

    LocationPermission permissao = await Geolocator.checkPermission();
    if (permissao == LocationPermission.denied) {
      permissao = await Geolocator.requestPermission();
    }

    if (permissao == LocationPermission.denied) {
      return Future.error('Permissão de localização negada.');
    }
    if (permissao == LocationPermission.deniedForever) {
      return Future.error(
        'Permissão de localização negada permanentemente. '
        'Libere-a nas configurações do aparelho.',
      );
    }
  }

  /// Pega a localização atual, converte em endereço e atualiza o mapa.
  Future<void> _obterLocalizacao() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });

    try {
      await _verificarPermissoes();

      final posicao = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      final endereco = await _buscarEndereco(posicao);

      setState(() {
        _posicaoAtual = posicao;
        _endereco = endereco;
        _marcadores
          ..clear()
          ..add(
            Marker(
              markerId: const MarkerId('minha_localizacao'),
              position: LatLng(posicao.latitude, posicao.longitude),
              infoWindow: InfoWindow(
                title: 'Você está aqui',
                snippet: endereco ?? _formatarCoordenadas(posicao),
              ),
            ),
          );
      });

      _centralizarNaPosicao(posicao);
    } catch (e) {
      setState(() => _erro = e.toString());
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  /// Converte latitude/longitude em um endereço legível (geocodificação reversa).
  Future<String?> _buscarEndereco(Position posicao) async {
    try {
      final locais = await Geocoding().placemarkFromCoordinates(
        posicao.latitude,
        posicao.longitude,
      );
      if (locais.isEmpty) return null;

      final local = locais.first;
      final cidade = local.locality ?? local.subAdministrativeArea;

      // Em alguns aparelhos o campo "street" já vem com o endereço completo
      final rua = local.street;
      if (rua != null && cidade != null && rua.contains(cidade)) return rua;

      final partes = [
        rua,
        local.subLocality,
        cidade,
        local.administrativeArea,
      ].where((p) => p != null && p.isNotEmpty);

      return partes.isEmpty ? null : partes.join(', ');
    } catch (_) {
      // Sem internet ou geocoder indisponível: mostra só as coordenadas
      return null;
    }
  }

  void _centralizarNaPosicao(Position posicao) {
    _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: LatLng(posicao.latitude, posicao.longitude),
          zoom: 17,
        ),
      ),
    );
  }

  String _formatarCoordenadas(Position p) =>
      '${p.latitude.toStringAsFixed(6)}, ${p.longitude.toStringAsFixed(6)}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Minha Localização'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Stack(
        children: [
          GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: const CameraPosition(
              target: _posicaoInicial,
              zoom: 12,
            ),
            markers: _marcadores,
            myLocationEnabled: _posicaoAtual != null,
            myLocationButtonEnabled: false,
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: _buildPainelInfo(),
          ),
        ],
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 120),
        child: FloatingActionButton(
          onPressed: _carregando ? null : _obterLocalizacao,
          tooltip: 'Atualizar localização',
          child: _carregando
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.my_location),
        ),
      ),
    );
  }

  Widget _buildPainelInfo() {
    Widget conteudo;

    if (_erro != null) {
      conteudo = Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.red),
          const SizedBox(width: 12),
          Expanded(child: Text(_erro!)),
          TextButton(
            onPressed: _obterLocalizacao,
            child: const Text('Tentar novamente'),
          ),
        ],
      );
    } else if (_posicaoAtual == null) {
      conteudo = const Row(
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          SizedBox(width: 12),
          Text('Obtendo sua localização...'),
        ],
      );
    } else {
      final p = _posicaoAtual!;
      conteudo = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(Icons.place, color: Colors.red),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _endereco ?? 'Endereço não disponível',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('Latitude: ${p.latitude.toStringAsFixed(6)}'),
          Text('Longitude: ${p.longitude.toStringAsFixed(6)}'),
          Text('Precisão: ±${p.accuracy.toStringAsFixed(0)} m'),
        ],
      );
    }

    return Card(
      elevation: 4,
      child: Padding(padding: const EdgeInsets.all(16), child: conteudo),
    );
  }
}
