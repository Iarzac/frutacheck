/// Lógica de interpretación de la salida del modelo (sin dependencias de Flutter).
library;

/// Si la clase ganadora tiene menos de esta confianza no se da veredicto.
const double umbralConfianza = 0.65;

const Map<String, String> _nombresFruta = {
  'platano': 'Plátano',
  'naranja': 'Naranja',
  'jitomate': 'Jitomate',
};

enum Veredicto { apto, noComprar, incierto }

class Prediccion {
  Prediccion(String etiqueta, this.confianza) : etiqueta = etiqueta.trim();

  /// Etiqueta tal como viene en labels.txt, por ejemplo "platano_fresco".
  final String etiqueta;

  /// Probabilidad entre 0 y 1.
  final double confianza;

  String get _clave => etiqueta.split('_').first.toLowerCase();
  String get fruta => _nombresFruta[_clave] ?? etiqueta;
  bool get esFresco => etiqueta.toLowerCase().endsWith('_fresco');
  String get estado => esFresco ? 'Buen estado / Fresco' : 'Mal estado / Dañado o sobremaduro';
  String get porcentaje => '${(confianza * 100).toStringAsFixed(1)} %';

  Veredicto get veredicto {
    if (confianza < umbralConfianza) return Veredicto.incierto;
    return esFresco ? Veredicto.apto : Veredicto.noComprar;
  }

  /// Convierte la lista que devuelve Tflite.runModelOnImage.
  static List<Prediccion> desdeTflite(List<dynamic>? salida) {
    if (salida == null) return [];
    final lista = salida
        .map((e) => Prediccion(
              (e['label'] ?? '').toString(),
              (e['confidence'] as num?)?.toDouble() ?? 0.0,
            ))
        .toList();
    lista.sort((a, b) => b.confianza.compareTo(a.confianza));
    return lista;
  }
}
