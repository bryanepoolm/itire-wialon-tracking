# iTire Tracking App - Demo de Monitoreo Vehicular

Esta es una aplicación móvil de demostración desarrollada en **Flutter** que se conecta a la **API remota de Wialon** para consultar y monitorear la telemetría en tiempo real de una unidad vehicular.

---

## 🛠️ Stack Tecnológico y Arquitectura

* **Framework**: Flutter [3.41.1] & Dart [3.10.1].
* **Gestor de Estado**: `flutter_bloc` (BLoC Pattern) para separar la lógica de negocio de la interfaz gráfica.
* **Cliente HTTP**: `dio` para el consumo eficiente de la API.
* **Inyector de Dependencias**: `get_it` para control y resolución limpia de dependencias.
* **Estructura de Carpetas**:

  ```text
  lib/
  ├── core/                # Recursos compartidos y lógica central de la app
  │   ├── blocs/           # BLoCs transversales (ej. AuthBloc)
  │   ├── constants/       # Constantes del entorno y traducción de errores
  │   ├── domain/          # Modelos comunes de dominio
  │   ├── repositories/    # Interfaces e implementaciones de Repositorios base
  │   ├── routes/          # Enrutamiento de la aplicación
  │   └── themes/          # Paleta de colores y estilos globales (AppColors)
  └── features/            # Módulos específicos de características (Feature-First)
      └── vehicle_details/ # Detalle del vehículo (páginas, bloc local y widgets)
  ```

---

## ⚙️ Requisitos Previos

* **Flutter SDK**: `>= 3.0.0`
* **Dart SDK**: `>= 3.0.0`
* Dispositivo móvil real o simulador configurado.
* Conexión a Internet activa.

---

## 🏃 Pasos para Ejecutar el Proyecto

Sigue estos comandos en tu terminal dentro de la raíz del proyecto:

### 1. Obtener dependencias de Flutter

Descarga todos los paquetes necesarios declarados en el `pubspec.yaml`:

```bash
flutter pub get
```

### 2. Ejecutar Análisis Estático (Opcional)

Para validar que el código no posee advertencias, errores de tipado o problemas de formato:

```bash
flutter analyze
```

### 3. Ejecutar la Aplicación

Inicia el proyecto en tu emulador o dispositivo físico conectado:

```bash
flutter run
```

---

## 🔍 Detalles sobre la Unidad de Demo

* **ID del Vehículo monitoreado**: `734455` (Buick Skylark Convertible).
* **Token de API utilizado**: Configurado de forma segura dentro de las constantes de entorno para la comunicación directa con el servidor de Wialon. Token actual proporcionado para la prueba tecnica.

---

## 👤 Autor

* **Desarrollador**: Bryan Edilberto Pool Mercado
