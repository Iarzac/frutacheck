import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tflite_v2/tflite_v2.dart';

import 'resultado.dart';

void main() {
  runApp(const FrutaCheckApp());
}

class FrutaCheckApp extends StatelessWidget {
  const FrutaCheckApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FrutaCheck',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E7D32)),
        useMaterial3: true,
      ),
      home: const PantallaAnalisis(),
    );
  }
}

class PantallaAnalisis extends StatefulWidget {
  const PantallaAnalisis({super.key});

  @override
  State<PantallaAnalisis> createState() => _PantallaAnalisisState();
}

class _PantallaAnalisisState extends State<PantallaAnalisis> {
  final ImagePicker _picker = ImagePicker();

  File? _imagen;
  bool _modeloListo = false;
  bool _analizando = false;
  String? _error;
  List<Prediccion> _predicciones = [];

  @override
  void initState() {
    super.initState();
    _cargarModelo();
  }

  @override
  void dispose() {
    Tflite.close();
    super.dispose();
  }

  // 1. Carga del modelo .tflite y las etiquetas (una sola vez)
  Future<void> _cargarModelo() async {
    try {
      final res = await Tflite.loadModel(
        model: 'assets/model.tflite',
        labels: 'assets/labels.txt',
        numThreads: 2,
        isAsset: true,
        useGpuDelegate: false,
      );
      debugPrint('Modelo cargado: $res');
      if (mounted) setState(() => _modeloListo = true);
    } catch (e) {
      debugPrint('Error al cargar el modelo: $e');
      if (mounted) setState(() => _error = 'No se pudo cargar el modelo de IA.');
    }
  }

  // 2. Tomar foto con la cámara o elegirla de la galería
  Future<void> _seleccionarImagen(ImageSource origen) async {
    if (!_modeloListo || _analizando) return;
    try {
      final XFile? foto = await _picker.pickImage(
        source: origen,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 90,
      );
      if (foto == null) return; // el usuario canceló
      setState(() {
        _imagen = File(foto.path);
        _predicciones = [];
        _error = null;
      });
      await _analizar(foto.path);
    } catch (e) {
      debugPrint('Error al obtener la imagen: $e');
      if (mounted) setState(() => _error = 'No se pudo abrir la cámara o la galería.');
    }
  }

  // 3. Inferencia local (on-device, sin internet)
  Future<void> _analizar(String ruta) async {
    setState(() => _analizando = true);
    try {
      // El modelo trae su propio reescalado a [-1, 1], por eso se mandan
      // los píxeles tal cual (0-255): (pixel - 0) / 1
      final salida = await Tflite.runModelOnImage(
        path: ruta,
        imageMean: 0.0,
        imageStd: 1.0,
        numResults: 6,
        threshold: 0.0,
        asynch: true,
      );
      if (!mounted) return;
      final lista = Prediccion.desdeTflite(salida);
      setState(() {
        _predicciones = lista;
        if (lista.isEmpty) _error = 'El modelo no devolvió resultados.';
      });
    } catch (e) {
      debugPrint('Error en la inferencia: $e');
      if (mounted) setState(() => _error = 'Ocurrió un error al analizar la imagen.');
    } finally {
      if (mounted) setState(() => _analizando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ocupado = !_modeloListo || _analizando;
    return Scaffold(
      appBar: AppBar(
        title: const Text('FrutaCheck'),
        centerTitle: true,
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Toma una foto de un plátano, una naranja o un jitomate para saber si conviene comprarlo.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15),
              ),
              const SizedBox(height: 14),
              _VistaPrevia(imagen: _imagen),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: ocupado ? null : () => _seleccionarImagen(ImageSource.camera),
                      icon: const Icon(Icons.photo_camera),
                      label: const Text('Cámara'),
                      style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: ocupado ? null : () => _seleccionarImagen(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library),
                      label: const Text('Galería'),
                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _panelResultado(),
              const SizedBox(height: 16),
              Text(
                _modeloListo
                    ? 'Modelo MobileNetV2 (TFLite) · análisis en el teléfono, sin internet'
                    : 'Cargando modelo de IA...',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _panelResultado() {
    if (_error != null) {
      return _Tarjeta(
        color: Colors.grey.shade200,
        child: Row(children: [
          const Icon(Icons.error_outline, color: Colors.black54),
          const SizedBox(width: 10),
          Expanded(child: Text(_error!, style: const TextStyle(fontSize: 16))),
        ]),
      );
    }
    if (_analizando) {
      return const _Tarjeta(
        color: Color(0xFFF1F8E9),
        child: Column(children: [
          CircularProgressIndicator(),
          SizedBox(height: 10),
          Text('Analizando...', style: TextStyle(fontSize: 16)),
        ]),
      );
    }
    if (_predicciones.isEmpty) {
      return const _Tarjeta(
        color: Color(0xFFF5F5F5),
        child: Row(children: [
          _Semaforo(encendido: null),
          SizedBox(width: 16),
          Expanded(
            child: Text('Aún no hay análisis.\nUsa la cámara o elige una foto.',
                style: TextStyle(fontSize: 16)),
          ),
        ]),
      );
    }

    final p = _predicciones.first;
    final v = p.veredicto;
    final (Color fondo, Color fuerte, String titulo, String mensaje, IconData icono) = switch (v) {
      Veredicto.apto => (
          const Color(0xFFE8F5E9),
          const Color(0xFF2E7D32),
          'APTO PARA COMPRA',
          'Se ve en buen estado.',
          Icons.check_circle
        ),
      Veredicto.noComprar => (
          const Color(0xFFFFEBEE),
          const Color(0xFFC62828),
          'NO COMPRAR',
          'Se ve dañado o sobremaduro.',
          Icons.cancel
        ),
      Veredicto.incierto => (
          const Color(0xFFFFF8E1),
          const Color(0xFFEF8F00),
          'NO ESTOY SEGURO',
          'La confianza es menor al 65 %. Acerca la cámara, enfoca bien el producto y usa buena luz.',
          Icons.center_focus_weak
        ),
    };

    return _Tarjeta(
      color: fondo,
      borde: fuerte,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _Semaforo(encendido: v),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Icon(icono, color: fuerte, size: 26),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(titulo,
                            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: fuerte)),
                      ),
                    ]),
                    const SizedBox(height: 6),
                    Text(mensaje, style: const TextStyle(fontSize: 15)),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 26),
          if (v != Veredicto.incierto) ...[
            _Dato('Fruta detectada', p.fruta),
            _Dato('Estado', p.estado),
          ] else
            _Dato('Posible resultado', '${p.fruta} · ${p.esFresco ? 'fresco' : 'dañado'}'),
          _Dato('Confianza', p.porcentaje),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: p.confianza,
              minHeight: 10,
              color: fuerte,
              backgroundColor: Colors.white,
            ),
          ),
          if (_predicciones.length > 1) ...[
            const SizedBox(height: 14),
            Text('Otras posibilidades', style: TextStyle(fontSize: 13, color: Colors.grey[700])),
            for (final o in _predicciones.skip(1).take(2))
              Text('• ${o.fruta} ${o.esFresco ? 'fresco' : 'dañado'}: ${o.porcentaje}',
                  style: TextStyle(fontSize: 13, color: Colors.grey[700])),
          ],
        ],
      ),
    );
  }
}

class _VistaPrevia extends StatelessWidget {
  const _VistaPrevia({required this.imagen});
  final File? imagen;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF2E7D32), width: 2),
        ),
        child: imagen == null
            ? const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_basket_outlined, size: 90, color: Colors.grey),
                  SizedBox(height: 8),
                  Text('Sin imagen', style: TextStyle(color: Colors.grey)),
                ],
              )
            : ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.file(imagen!, fit: BoxFit.cover),
              ),
      ),
    );
  }
}

/// Semáforo vertical: rojo = no comprar, ámbar = incierto, verde = apto.
class _Semaforo extends StatelessWidget {
  const _Semaforo({required this.encendido});
  final Veredicto? encendido;

  Widget _luz(Color color, bool on) => Container(
        margin: const EdgeInsets.symmetric(vertical: 3),
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: on ? color : color.withValues(alpha: 0.18),
          boxShadow: on ? [BoxShadow(color: color.withValues(alpha: 0.7), blurRadius: 10)] : null,
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
      decoration: BoxDecoration(color: const Color(0xFF263238), borderRadius: BorderRadius.circular(12)),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        _luz(const Color(0xFFE53935), encendido == Veredicto.noComprar),
        _luz(const Color(0xFFFFB300), encendido == Veredicto.incierto),
        _luz(const Color(0xFF43A047), encendido == Veredicto.apto),
      ]),
    );
  }
}

class _Tarjeta extends StatelessWidget {
  const _Tarjeta({required this.color, required this.child, this.borde});
  final Color color;
  final Color? borde;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        border: borde != null ? Border.all(color: borde!, width: 2) : null,
      ),
      child: child,
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato(this.etiqueta, this.valor);
  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text('$etiqueta:', style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
          Expanded(child: Text(valor)),
        ],
      ),
    );
  }
}
