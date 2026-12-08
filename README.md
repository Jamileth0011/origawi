# origawi
Aplicación para aprender origami

Origawi es una aplicación móvil de origami diseñada para enseñar a doblar papel paso a paso, sin necesidad de conexión a internet. 
Proyecto de la clase de "aplicaciones moviles".

## Prerrequisitos
- Flutter SDK (versión 3.0 o superior)
- Android Studio o VS Code
- Un dispositivo Android 8 en adelante y iOS 15
- Gama media

## Cómo instalar
Para probar la aplicación en un dispositivo Android:
1. Ve a la sección de **Releases** de este repositorio.
2. Descarga el archivo `.apk` más reciente.
3. Abre el archivo en tu dispositivo y acepta la instalación de orígenes desconocidos.


## Cómo funciona
La app cuenta con un catálogo de figuras de origami.
Puedes buscar, filtrar ya sea por dificultad, categoria o tipo.
Puedes guardar tus origamis favoritos. y al entrar a tal tutorial, la app muestra diagramas e imágenes paso a paso de dicho origami, mostrando un porcentaje del proceso,
ademas de escoger directamente el paso de la figura manualmente. Los favoritos se guardan localmente en el teléfono sin limite de cantidad.

## Stack Tecnológico
- **Framework:** Flutter
- **Lenguaje:** Dart
- **Almacenamiento local:** shared_preferences (para los favoritos)
- **Plataformas soportadas:** Android, iOS


## Cómo compilar el proyecto (No tomarle cuenta)
1. Clona este repositorio.
2. Ejecuta `flutter pub get` para instalar las dependencias.
3. Conecta tu dispositivo o emulador.
4. Ejecuta `flutter run`.
5. Para generar un APK de producción, ejecuta `flutter build apk --release`.