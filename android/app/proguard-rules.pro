# TensorFlow Lite: no eliminar ni renombrar clases usadas por JNI
-keep class org.tensorflow.** { *; }
-dontwarn org.tensorflow.lite.gpu.**
