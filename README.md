# Dolores AR (`dolores_ar`)

Aplicación turística de **Realidad Aumentada** para visitar **Dolores Hidalgo**, construida con **Flutter** y desarrollo guiado por pruebas (**TDD**).

> Desarrollo Móvil Integral · UTNG  
> Prof. Anastacio Rodríguez García

## Características principales

- **RA por ubicación (GPS + Brújula + Cámara)**: cálculo de distancia geodésica (**Haversine**), rumbo inicial, diferencia angular circular (resolviendo el salto `359° → 1°`), filtro pasa-bajas circular para suavizar la brújula y proyección en campo de visión con pseudo-perspectiva.
- **RA de superficie (Modelo 3D)**: visor 3D interactivo con `model_viewer_plus` compatible con Scene Viewer (ARCore), Quick Look y WebXR.
- **Arquitectura desacoplada por contratos (`lib/dominio/fuentes.dart`)**: toda la matemática y lógica de negocio vive en `lib/dominio/` en **Dart puro** (sin imports de Flutter ni plugins), permitiendo pruebas instantáneas y **Modo Demo** para salón de clases sin GPS ni brújula.
- **Pasaporte turístico**: registro automático de sellos al estar a 40 metros o menos de cada lugar del catálogo de Dolores Hidalgo.
- **Privacidad y seguridad física**: permisos mínimos (`WhenInUse`), aviso de seguridad física al iniciar, aviso de privacidad y lista accesible de lugares sin cámara.

## Estructura del proyecto

```text
dolores_ar/
├── lib/
│   ├── dominio/              # Dart puro (sin Flutter ni plugins)
│   │   ├── catalogo.dart
│   │   ├── excepciones.dart
│   │   ├── fuentes.dart
│   │   ├── geo.dart
│   │   ├── lugar.dart
│   │   ├── motor_ar.dart
│   │   └── pasaporte.dart
│   ├── datos/
│   │   ├── fuentes_reales.dart     # geolocator + flutter_compass
│   │   └── fuentes_simuladas.dart  # Modo Demo sin GPS
│   ├── presentacion/
│   │   ├── ar_viewmodel.dart
│   │   ├── fondo_camara.dart
│   │   ├── pantalla_ar.dart
│   │   ├── pantalla_inicio.dart
│   │   └── pantalla_modelo3d.dart
│   └── main.dart
└── test/
    ├── ayudas_geo.dart
    ├── geo_test.dart
    ├── motor_ar_test.dart
    ├── pasaporte_test.dart
    └── ar_viewmodel_test.dart
```

## Cómo ejecutar

```powershell
cd dolores_ar

# Instalar dependencias
flutter pub get

# Ejecutar todas las pruebas TDD
flutter test

# Verificar análisis estático
flutter analyze

# Correr la aplicación en un dispositivo Android/iOS
flutter run
```
