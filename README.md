# FrutaCheck: detector de calidad de frutas con CNN + Flutter

Prototipo (MVP) de la evaluación ordinaria de **Programación para Dispositivos Móviles** (Universidad de Colima, FIME, ICI 7°B).
Autor: Isaac Arzac Ramírez.

La app toma una foto (cámara o galería) de un **plátano, naranja o jitomate**, la clasifica con una red neuronal convolucional **MobileNetV2** en formato **TensorFlow Lite** que corre **dentro del teléfono, sin internet**, y muestra:

- fruta detectada y estado (buen estado o dañado/sobremaduro),
- porcentaje de confianza,
- semáforo de recomendación: verde = **APTO PARA COMPRA**, rojo = **NO COMPRAR**,
- ámbar = **NO ESTOY SEGURO** cuando la confianza es menor al 65 % (pide acercar o enfocar mejor).

## Contenido del repositorio

| Ruta | Descripción |
|---|---|
| `lib/main.dart` | Interfaz, cámara/galería e inferencia local |
| `lib/resultado.dart` | Interpretación de la salida del modelo y umbral del 65 % |
| `assets/model.tflite` | Modelo CNN convertido a TFLite (float32, entrada 224×224×3) |
| `assets/labels.txt` | 6 clases en el orden de salida del modelo |
| `notebook/FrutaCheck_CNN_entrenamiento.ipynb` | Entrenamiento en Google Colab (transfer learning + conversión) |
| `packages/tflite_v2` | Copia local del plugin `tflite_v2` actualizada para Gradle/AGP recientes |

## Modelo

- Dataset: *Fresh and Stale Images of Fruits and Vegetables* (Kaggle, Raghav R. Potdar), balanceado al mismo número de imágenes por clase y dividido 70/15/15.
- Clases: `jitomate_danado`, `jitomate_fresco`, `naranja_danado`, `naranja_fresco`, `platano_danado`, `platano_fresco`.
- Transfer learning con MobileNetV2 (ImageNet) y fine-tuning de las últimas capas.
- Resultados: 600 imágenes por clase (3600 en total), **94.8 % de precisión en validación y en prueba**; el .tflite da el mismo 94.8 %.

## Ejecutar

```bash
flutter pub get
flutter run            # con el celular conectado por USB
flutter build apk --release
```

## Capturas

| Inicio | Apto para compra | No comprar | Confianza < 65 % |
|---|---|---|---|
| <img src="screenshots/1_inicio.png" width="200"> | <img src="screenshots/2_apto.png" width="200"> | <img src="screenshots/3_no_comprar.png" width="200"> | <img src="screenshots/4_no_seguro.png" width="200"> |

Reporte técnico: [reporte/Reporte_Tecnico_FrutaCheck_Isaac_Arzac.pdf](reporte/Reporte_Tecnico_FrutaCheck_Isaac_Arzac.pdf)
