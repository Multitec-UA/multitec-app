[![Developer LinkedIn | David González](https://img.shields.io/badge/Developer%20LinkedIn-David%20Gonz%C3%A1lez-0A66C2?style=for-the-badge&logo=linkedin&logoColor=white&labelColor=555555)](https://linkedin.com/in/davidgonzaleziniguez)

[dev-linkedin-badge]: https://img.shields.io/badge/Developer%20LinkedIn-David%20Gonz%C3%A1lez-0A66C2?style=for-the-badge&logo=linkedin&logoColor=white
[dev-linkedin-url]: https://linkedin.com/in/davidgonzaleziniguez

[Read in English](README.md)

<br/>

<h1><img src="assets/pngs/multitec_icon.png" alt="Logo" height="35"> Multitec App</h1>

> **Aplicación oficial de la comunidad de estudiantes Multitec UA**

<br/>

<div align="center">
<p>
  <a href="https://flutter.dev"><img src="https://img.shields.io/badge/Flutter-3.50.3-02569B?logo=flutter&logoColor=white" alt="Flutter"></a>
  <a href="https://dart.dev"><img src="https://img.shields.io/badge/Dart-3.8%2B-0175C2?logo=dart&logoColor=white" alt="Dart"></a>
  <img src="https://img.shields.io/badge/Architecture-Clean%20/ %20Hexagonal-blueviolet" alt="Architecture: Clean/Hexagonal">
  <a href="https://bloclibrary.dev/#/"><img src="https://img.shields.io/badge/State-BLoC-7f52ff" alt="BLoC"></a>
  <img src="https://img.shields.io/badge/Platforms-Android%20%20iOS%20%20Web-5E6C84?labelColor=55555" alt="Platforms: Android · iOS · Web">
</p>
</div>

Desarrollada en Flutter con **BLoC** y **Clean Architecture**, conectada a la API de socios de Multitec mediante **Dio**, con **Firebase Auth** para el inicio de sesión con Google en Android e iOS.

Multitec App es el lugar donde los miembros de Multitec UA gestionan su membresía y siguen la actividad de la asociación: pagar y renovar la cuota, solicitar plazas de Claude, consultar la agenda de eventos, usar los servicios de la asociación y leer sus avisos. Los miembros de la junta tienen su propia pestaña.

[✨ Funcionalidades](#funcionalidades) • [⚙️ Tecnología](#tecnologia) • [🏛️ Arquitectura](#arquitectura) • [🧩 Dependencias](#dependencias) • [🗺️ Roadmap](#roadmap) • [🚀 Getting Started](#getting-started) • [📫 Contacto](#contacto)

---

<h2 id="funcionalidades">✨ Funcionalidades</h2>

La aplicación tiene cuatro pestañas (**Planes**, **Agenda**, **Servicios**, **Yo**) y **Junta** para los miembros de la junta.

- **Planes (inicio)**: la cuota, la banda de plazas de Claude, los próximos cargos, el próximo evento y el último aviso.
- **Cuota de socio**: alta como visitante (pago con Stripe), seguimiento de la solicitud (pendiente, aprobada, rechazada o reembolsada), renovación, baja con motivo y gestión de la tarjeta y las facturas en el portal de facturación de Stripe.
- **Plazas de Claude**: elegir un nivel, añadir, cancelar o reactivar una plaza, apuntarse a la lista de espera cuando el programa está completo y abrir el portal de Stripe de cada plaza.
- **Agenda**: los eventos de la asociación, con página de detalle y confirmación de asistencia.
- **Servicios**: el catálogo de servicios y los enlaces rápidos, y el **servidor de Minecraft** (estado, permitir o quitar tu IP). Las aplicaciones Cloud solo aparecen con `MT_CLOUD=true`.
- **Junta (solo junta)**: un resumen, las solicitudes pendientes para aprobar o rechazar y el estado de los servicios.
- **Notificaciones y avisos**: una lista de notificaciones dentro de la aplicación (marcar todas como leídas) y los avisos de la junta con página de detalle.
- **Yo**: el carné de socio, la foto de perfil, las preferencias de notificaciones, el tema, el idioma, la ayuda y el cierre de sesión.
- **Inicio de sesión**: Google mediante Firebase Auth en Android e iOS. La versión web de app.multitecua.com funciona detrás de Google IAP, que identifica al socio (sin pantalla de inicio de sesión).
- **Modo demo**: `MT_DEMO=true` funciona con datos de demostración locales y un selector de escenarios (activo, a punto de vencer, vencido, pendiente de aprobación, pago fallido, programa completo, solicitud rechazada o reembolsada, no socio, junta, entre otros).
- **Tema claro y oscuro**, **inglés y español**.

---

<h2 id="tecnologia">⚙️ Tecnología</h2>

- **Arquitectura**: Clean Architecture, organizada por features (ver [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md))
- **Gestor de estados**: BLoC/Cubit (`SafeCubit`, estados con freezed)
- **Navegación**: GoRouter (shell con estado y una rama por pestaña)
- **Autenticación**: Firebase Auth (Google Sign-In) en Android e iOS; Google IAP en la versión web
- **Backend**: la API de socios de Multitec (`server/`, FastAPI), con pagos mediante Stripe
- **Red**: Dio (`NetworkService`) con interceptores de autenticación e idioma, y una caché HTTP en la API de socios: cada GET pregunta primero a la red, y se muestra la última respuesta buena cuando no se llega a la API (sin conexión, o un 500/502/503/504), nunca tras un 401 o 403. Las respuestas se guardan por socio y se borran al cerrar la sesión; la versión web solo las guarda en memoria
- **Almacenamiento local**: Sembast (IO/Web) y SharedPreferences
- **Inyección de dependencias**: `get_it`
- **Errores**: `Result` de `multiple_result` con un `Failure` sellado
- **Localización y tema**: `gen_l10n` (EN/ES) + tema claro/oscuro
- **Plataformas**: Android · iOS · Web

---

<h2 id="arquitectura">🏛️ Arquitectura</h2>

🔸 **Clean Architecture** + **BLoC**: cada feature tiene sus propias capas `data/`, `domain/` y `presentation/`. Las reglas escritas, con ejemplos del código y la lista de revisión, están en **[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)** (en inglés).

### Estructura por capas
🔹 **Data** — `datasources (remoto + mock) • dtos • implementaciones de repositorios`  
🔹 **Domain** — `entidades • repositorios (contratos) • casos de uso`  
🔹 **Presentation** — `cubits • pantallas • widgets`

```text
feature/
├── data/
│   ├── datasources/   # XRemoteDataSource (Dio) + XMockDataSource (demo)
│   ├── dtos/          # freezed + json_serializable, toDomain()
│   └── repositories/  # XRepositoryImpl, envuelto en guardAsync
│
├── domain/
│   ├── entities/      # freezed, sin JSON
│   ├── repositories/  # contratos que devuelven Result<T, Failure>
│   └── usecases/
│
└── presentation/
    ├── cubits/        # SafeCubit + estado freezed
    ├── screens/
    └── widgets/
```

### Árbol de carpetas (resumen)

> Estructura **feature-first** (cada feature encapsula <code>data/</code>, <code>domain/</code> y <code>presentation/</code>)

```text
lib/
  core/
    config/           # Funciones del servidor (qué puede hacer la API)
    constants/        # Environment (dart-defines, URL base de la API)
    database/         # Sembast (IO/Web)
    di/               # Inyección de dependencias (get_it)
    exceptions/       # Failure, AppException, FailureMapper, guards
    l10n/             # ARB + gen_l10n
    network/          # NetworkService (Dio), cliente de la API de socios, interceptores
    preferences/      # SharedPreferences
    router/           # GoRouter, shell de pestañas, grupos de rutas
    ui/               # Sistema de diseño, temas y componentes reutilizables
    utils/            # SafeCubit, reloj, formato

  features/
    announcements/    # Avisos
    app/              # Widget raíz y providers de toda la app
    auth/             # Inicio y cierre de sesión, sesión
    events/           # Agenda
    junta/            # Pestaña de la junta
    links/            # Enlaces rápidos
    me/               # Pestaña Yo
    notifications/
    services/         # Servicios y el servidor de Minecraft
    settings/         # Tema e idioma
    subscriptions/    # Cuota, plazas de Claude, Planes, escenarios demo

  bootstrap.dart
  main_development.dart
  main_staging.dart
  main_production.dart
  main_web.dart       # Versión web detrás de Google IAP
```

---

<h2 id="dependencias">🧩 Dependencias</h2>

**Gestión de estado**

- `bloc` + `flutter_bloc`

**Navegación**

- `go_router`

**Persistencia**

- `sembast` + `sembast_web`
- `shared_preferences`, `path_provider`, `path`

**Firebase**

- `firebase_core`, `firebase_auth`

**Inyección de dependencias**

- `get_it`

**Serialización / Modelado**

- `freezed`, `freezed_annotation`, `json_serializable`, `json_annotation`

**Red**

- `dio`
- `dio_cache_interceptor` + `http_cache_sembast_store`

**Utilidades**

- `multiple_result`
- `flutter_localizations`, `intl`
- `url_launcher`
- `qr_flutter`

**Testing y calidad de código**

- `bloc_test`
- `mocktail`
- `very_good_analysis`

**Automatización y productividad**

- `build_runner`
- `husky`, `commitlint_cli`
- `mason_cli`

---

<h2 id="roadmap">🗺️ Roadmap</h2>

- [ ] Carné de socio NFC para acceder al local de la asociación
- [ ] Sistema de votación online para elecciones de la junta
- [ ] Notificaciones push para anuncios y recordatorios de eventos
- [ ] Chat para actividades o eventos de larga duración
- [ ] Módulo de buzón de sugerencias

---

<h2 id="getting-started">🚀 Getting Started</h2>

### Descarga e instalación del proyecto 🧑‍💻

Clona el repositorio del proyecto (elige una opción):

```sh
# Usando SSH
git clone git@github.com:Multitec-UA/multitec-app.git
```

o

```sh
# Usando HTTPS
git clone https://github.com/Multitec-UA/multitec-app.git
```

Después, entra en la carpeta del proyecto:

```sh
cd multitec-app
```

Instala **FVM** (Flutter Version Management) de forma global para gestionar las versiones del SDK de Flutter:

(Instalación con Homebrew como ejemplo, más opciones en la [web oficial de FVM](https://fvm.app/documentation/getting-started/installation))

```sh
brew install fvm
```

Usa FVM para instalar la versión de Flutter indicada en `.fvmrc` (Flutter 3.50.3, instalada de forma local en el proyecto):

```sh
fvm install
```

> ⚠️ Después de ejecutar `fvm install`, probablemente tengas que reiniciar VSCode, o al menos su terminal, para que use la versión de Flutter instalada con FVM.

### Instalación de dependencias del proyecto ✨

Descarga todos los paquetes:

```sh
fvm flutter pub get
```

El código generado (`*.freezed.dart`, `*.g.dart`, `lib/core/l10n/gen`) está en el repositorio. Vuelve a generarlo después de cambiar una clase freezed o JSON o un archivo ARB:

```sh
fvm dart run build_runner build --delete-conflicting-outputs
fvm flutter gen-l10n
```

Por último, instala los hooks de Git con Husky:

```sh
fvm dart run husky install
```

### Ejecutar la aplicación ▶️

Hay tres flavors (`development`, `staging`, `production`), cada uno con su punto de entrada:

```sh
# Con datos de demostración (sin Firebase ni API): la forma más rápida de ver la app
fvm flutter run --flavor development -t lib/main_development.dart --dart-define=MT_DEMO=true

# Contra una API de socios
fvm flutter run --flavor development -t lib/main_development.dart --dart-define=MT_API_BASE_URL=https://api.example.com/api
```

| `--dart-define` | Efecto |
|---|---|
| `MT_DEMO=true` | Datos de demostración y selector de escenarios, con sesión de un socio de demostración |
| `MT_API_BASE_URL=...` | La API de socios que se usa. En Android e iOS, por defecto la API de socios de producción; la versión web sin este valor usa datos de demostración |
| `MT_WEB_IAP=true` | La versión web detrás de Google IAP (`/api` en el mismo origen), compilada desde `lib/main_web.dart` |
| `MT_CLOUD=true` | Muestra las aplicaciones Cloud en Servicios |

La versión web de producción (la que ejecuta el `Dockerfile` de la raíz):

```sh
fvm flutter build web --release -t lib/main_web.dart --dart-define=MT_WEB_IAP=true
```

### Comprobaciones ✅

```sh
fvm flutter analyze
fvm flutter test
```

El contrato de la capa de datos está fijado con un golden (`test/core/network/data_contract`). Para aceptar un cambio intencionado, ejecuta `UPDATE_CONTRACT=1 fvm flutter test test/core/network/data_contract`.

#### Los golden tests son referencias de Linux ⚠️

Los goldens de pantalla (archivos con la etiqueta `golden`, referencias en carpetas `goldens/` junto a sus tests) se generan en **Linux**, porque la CI ejecuta la suite allí. Flutter dibuja el texto de forma ligeramente distinta en cada plataforma, así que **fallan en macOS por diseño**. En un Mac, ejecuta el resto de la suite con:

```sh
fvm flutter test --exclude-tags golden
```

**No ejecutes nunca `--update-goldens` en macOS**: la suite pasaría en local y fallaría en la CI. Cuando una pantalla cambia de verdad, regenera sus referencias en un contenedor Linux con la versión de Flutter de `.fvmrc` (Docker, o [Colima](https://github.com/abiosoft/colima) en macOS), revisa las imágenes nuevas y súbelas:

```sh
tool/goldens/update.sh                        # todos los golden tests
tool/goldens/update.sh test/features/events   # solo estas rutas
```

Si un golden falla en local pero la CI está en verde para la rama (`gh run list --branch <rama>`), la referencia es correcta y la diferencia es la plataforma.

### Uso de bricks con Mason 🧱

Este proyecto utiliza [Mason](https://pub.dev/packages/mason_cli) para generar nuevas features dentro de `lib/features` (con sus tests en `test/features`) siguiendo [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

Instala la CLI de Mason y descarga los bricks:

```sh
dart pub global activate mason_cli
mason get
```

Para generar una nueva feature, ejecuta:

```sh
mason make feature --name mi_feature
fvm dart run build_runner build --delete-conflicting-outputs
```

---

<h2 id="contacto">📫 Contacto</h2>

<div align="center">

👨‍💻 **Desarrollado por [David González Íñiguez](https://linkedin.com/in/davidgonzaleziniguez)**

📧 [davidgab08@gmail.com](mailto:davidgab08@gmail.com)  
🔗 [linkedin.com/in/davidgonzaleziniguez](https://linkedin.com/in/davidgonzaleziniguez)

<br/>

⭐️ Si te ha gustado el proyecto, ¡considera dejar una estrella!  
💬 Abierto a colaboraciones y oportunidades relacionadas con Flutter.

</div>

<!-- MARKDOWN LINKS & IMAGES -->
<!-- https://www.markdownguide.org/basic-syntax/#reference-style-links -->

[linkedin-shield]: https://img.shields.io/badge/-LinkedIn-black.svg?style=for-the-badge&logo=linkedin&colorB=555
[linkedin-url]: https://linkedin.com/in/davidgonzaleziniguez
