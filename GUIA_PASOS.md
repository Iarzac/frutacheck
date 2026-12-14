# Guía rápida: FrutaCheck (ordinario de Programación para Dispositivos Móviles)

## 1. Entrenar el modelo en Google Colab (~15-25 min)
1. Abre https://colab.research.google.com, ve a **Archivo > Subir notebook** y elige `notebook/FrutaCheck_CNN_entrenamiento.ipynb`.
2. Selecciona **Entorno de ejecución > Cambiar tipo de entorno de ejecución > T4 GPU**.
3. Selecciona **Entorno de ejecución > Ejecutar todas**. Si la descarga de Kaggle te pide credenciales, sube tu `kaggle.json`.
4. Al terminar se descarga `frutacheck_resultados.zip`. Descomprímelo.

Capturas en Colab:
- Salida de la celda **3** (tabla Clase / Train / Val / Test / Total): son los números de la Tabla 1 del reporte.
- **Figura 1** del reporte: `graficas_accuracy_loss.png` (viene en el zip).
- **Figura 2** del reporte: `matriz_confusion.png` (viene en el zip).
- Salida de la celda **6** (precisión en validación y en prueba, y classification report) y de la celda **7** (precisión del TFLite): de ahí salen los porcentajes del reporte.

## 2. Copiar el modelo a la app
Copia `model.tflite` y `labels.txt` del zip a `C:\Users\arzac\Desktop\PDM\frutacheck\assets\` y reemplaza el `labels.txt` que ya está ahí.

## 3. Comandos en la terminal de VS Code
Conecta el celular por USB con la depuración USB activada.

```powershell
cd C:\Users\arzac\Desktop\PDM\frutacheck
flutter pub get
flutter test
flutter devices
flutter run
```

APK para entregar:

```powershell
flutter build apk --release
flutter install
```

El APK queda en `build\app\outputs\flutter-apk\app-release.apk`.

## 4. Capturas en el celular
Usa frutas reales, que el modelo nunca vio durante el entrenamiento:
- **Captura 3:** fruta en buen estado con el semáforo en verde (APTO PARA COMPRA).
- **Captura 4:** fruta dañada o muy madura con el semáforo en rojo (NO COMPRAR).
- **Captura 5:** aviso en ámbar (foto borrosa o lejana, o de otro objeto, por ejemplo una taza).

Guárdalas en una carpeta `screenshots\` dentro del proyecto.

## 5. Subir a GitHub
Primero crea en GitHub un repositorio vacío llamado `frutacheck` (usuario Iarzac).

```powershell
git init
git add .
git commit -m "FrutaCheck: prototipo Flutter + CNN MobileNetV2 en TFLite"
git branch -M main
git remote add origin https://github.com/Iarzac/frutacheck.git
git push -u origin main
```

## 6. Reporte
Abre `reporte\Reporte_Tecnico_FrutaCheck_Isaac_Arzac.docx`, reemplaza cada recuadro gris y cada texto en amarillo, y guárdalo como PDF.
