import 'package:flutter_test/flutter_test.dart';
import 'package:frutacheck/resultado.dart';

void main() {
  test('Fruta fresca con confianza alta es apta', () {
    final p = Prediccion('platano_fresco', 0.92);
    expect(p.fruta, 'Plátano');
    expect(p.veredicto, Veredicto.apto);
  });

  test('Fruta dañada con confianza alta es no comprar', () {
    expect(Prediccion('jitomate_danado\r', 0.80).veredicto, Veredicto.noComprar);
  });

  test('Confianza menor a 65 % es incierta', () {
    expect(Prediccion('naranja_fresco', 0.64).veredicto, Veredicto.incierto);
  });

  test('Ordena la salida del modelo de mayor a menor confianza', () {
    final l = Prediccion.desdeTflite([
      {'label': 'naranja_fresco', 'confidence': 0.1},
      {'label': 'naranja_danado', 'confidence': 0.9},
    ]);
    expect(l.first.etiqueta, 'naranja_danado');
  });
}
