[![Developer LinkedIn | David González](https://img.shields.io/badge/Developer%20LinkedIn-David%20Gonz%C3%A1lez-0A66C2?style=for-the-badge&logo=linkedin&logoColor=white&labelColor=555555)](https://linkedin.com/in/davidgonzaleziniguez)



[dev-linkedin-badge]: https://img.shields.io/badge/Developer%20LinkedIn-David%20Gonz%C3%A1lez-0A66C2?style=for-the-badge&logo=linkedin&logoColor=white
[dev-linkedin-url]: https://linkedin.com/in/davidgonzaleziniguez

[Leer en español](README-es.md)

<br/> 

<h1><img src="assets/pngs/multitec_icon.png" alt="Logo" height="35"> Multitec App</h1>

> **Official App of the Multitec UA student community**

<br/> 

<div align="center">
<p>
  <a href="https://flutter.dev"><img src="https://img.shields.io/badge/Flutter-3.44.0-02569B?logo=flutter&logoColor=white" alt="Flutter"></a>
  <a href="https://dart.dev"><img src="https://img.shields.io/badge/Dart-3.8%2B-0175C2?logo=dart&logoColor=white" alt="Dart"></a>
  <img src="https://img.shields.io/badge/Architecture-Clean%20/ %20Hexagonal-blueviolet" alt="Architecture: Clean/Hexagonal">
  <a href="https://bloclibrary.dev/#/"><img src="https://img.shields.io/badge/State-BLoC-7f52ff" alt="BLoC"></a>
  <img src="https://img.shields.io/badge/Platforms-Android%20%20iOS%20%20Web-5E6C84?labelColor=55555" alt="Platforms: Android · iOS · Web">
</p>
</div>


Built with **Flutter**, following **Clean Architecture** and **BLoC**, talking to the Multitec member API over **Dio**, with **Firebase Auth** for Google sign-in on Android and iOS.

Multitec App is where Multitec UA members manage their membership and follow the association: pay and renew the membership fee, request Claude seats, see the events agenda, use the association's services and read its notices. Board members get their own tab.

[✨ Features](#features) • [⚙️ Technology](#technology) • [🏛️ Architecture](#architecture) • [🧩 Dependencies](#dependencies) • [🗺️ Roadmap](#roadmap) • [🚀 Getting Started](#getting-started) • [📫 Contact](#contact)

---

<h2 id="features">✨ Features</h2>

The app has four tabs (**Plans**, **Agenda**, **Services**, **Me**) plus **Board** for board members.

- **Plans (home)**: the membership fee, the Claude seats band, upcoming charges, the next event and the latest notice.
- **Membership fee**: join as a visitor (Stripe checkout), follow the application (pending, approved, rejected or refunded), renew, cancel with a reason, and manage the card and invoices in the Stripe billing portal.
- **Claude seats**: choose a tier, add, cancel or resume a seat, join the waiting list when the program is full, and open each seat's Stripe portal.
- **Agenda**: the association's events, with a detail page and attendance confirmation.
- **Services**: the service catalog and quick links, and the **Minecraft server** (status, allow or remove your IP). Cloud apps appear only with `MT_CLOUD=true`.
- **Board (board members only)**: a summary, pending approvals to accept or reject, and the health of the services.
- **Notifications and notices**: an in-app notifications list (mark all as read) and the board's notices with a detail page.
- **Me**: the member card, profile photo, notification preferences, theme, language, help and sign out.
- **Sign in**: Google through Firebase Auth on Android and iOS. The production web build runs behind Google IAP, which signs the member in (no sign-in screen).
- **Demo mode**: `MT_DEMO=true` runs on local demo data with a scenario switcher (active, expiring, expired, pending approval, payment failed, program full, rejected or refunded application, not a member, board, and more).
- **Light and dark themes**, **English and Spanish**.

---

<h2 id="technology">⚙️ Technology</h2>

- **Architecture**: Clean Architecture, feature-first (see [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md))
- **State management**: BLoC/Cubit (`SafeCubit`, freezed states)
- **Navigation**: GoRouter (stateful shell with one branch per tab)
- **Authentication**: Firebase Auth (Google Sign-In) on Android and iOS; Google IAP on the web build
- **Backend**: the Multitec member API (`server/`, FastAPI), with payments through Stripe
- **Networking**: Dio (`NetworkService`) with auth and language interceptors, and an HTTP cache on the member API: every GET asks the network first, and the last good answer is shown when the API cannot be reached (no connection, or a 500/502/503/504), never after a 401 or 403. Answers are kept per member and deleted when the session ends; the web build keeps them in memory only
- **Local storage**: Sembast (IO/Web) and SharedPreferences
- **Dependency injection**: `get_it`
- **Errors**: `Result` from `multiple_result` with a sealed `Failure`
- **Localization & theme**: `gen_l10n` (EN/ES) + light/dark theme
- **Platforms**: Android · iOS · Web

---

<h2 id="architecture">🏛️ Architecture</h2>

🔸 **Clean Architecture** + **BLoC**: each feature has its own `data/`, `domain/` and `presentation/` layers. The written rules, with examples from the code and the review checklist, are in **[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)**.

### Layer structure
🔹 **Data** — `datasources (remote + mock) • dtos • repository implementations`  
🔹 **Domain** — `entities • repositories (contracts) • usecases`  
🔹 **Presentation** — `cubits • screens • widgets`

```text
feature/
├── data/
│   ├── datasources/   # XRemoteDataSource (Dio) + XMockDataSource (demo)
│   ├── dtos/          # freezed + json_serializable, toDomain()
│   └── repositories/  # XRepositoryImpl, wrapped in guardAsync
│
├── domain/
│   ├── entities/      # freezed, no JSON
│   ├── repositories/  # contracts returning Result<T, Failure>
│   └── usecases/
│
└── presentation/
    ├── cubits/        # SafeCubit + freezed state
    ├── screens/
    └── widgets/
```


### Folder tree (summary)
>**Feature-first** structure (each feature encapsulates <code>data/</code>, <code>domain/</code> and <code>presentation/</code>)
```text
lib/
  core/
    config/           # Server features (what the API can do)
    constants/        # Environment (dart-defines, API base URL)
    database/         # Sembast (IO/Web)
    di/               # Dependency injection (get_it)
    exceptions/       # Failure, AppException, FailureMapper, guards
    l10n/             # ARB + gen_l10n
    network/          # NetworkService (Dio), member API client, interceptors
    preferences/      # SharedPreferences
    router/           # GoRouter, tab shell, route groups
    ui/               # Design system, theming, reusable components
    utils/            # SafeCubit, clock, formatting

  features/
    announcements/    # Notices
    app/              # Root widget and app-wide providers
    auth/             # Sign in, sign out, session
    events/           # Agenda
    junta/            # Board tab
    links/            # Quick links
    me/               # Me tab
    notifications/
    services/         # Services tab and the Minecraft server
    settings/         # Theme and language
    subscriptions/    # Membership fee, Claude seats, Plans tab, demo scenarios

  bootstrap.dart
  main_development.dart
  main_staging.dart
  main_production.dart
  main_web.dart       # Web build behind Google IAP
```

---
<h2 id="dependencies">🧩 Dependencies</h2>

**State management**
- `bloc` + `flutter_bloc`

**Routing**
- `go_router` 

**Persistence**
- `sembast` + `sembast_web` 
- `shared_preferences`, `path_provider`, `path`

**Firebase**
- `firebase_core`, `firebase_auth`

**DI**
- `get_it` 

**Serialization / Modeling**
- `freezed`, `freezed_annotation`, `json_serializable`, `json_annotation`

**Networking**
- `dio`
- `dio_cache_interceptor` + `http_cache_sembast_store`

**Utilities**
- `multiple_result` 
- `flutter_localizations`, `intl`
- `url_launcher`
- `qr_flutter`

**Testing & Code Quality**
- `bloc_test`
- `mocktail`
- `very_good_analysis`

**Automation & Productivity**
- `build_runner`
- `husky`, `commitlint_cli`
- `mason_cli`

---
<h2 id="roadmap">🗺️ Roadmap</h2>

- [ ] NFC member card to access the association’s space
- [ ] Online voting system for board elections
- [ ] Push notifications for announcements and event reminders
- [ ] Chat for long-term activities or events
- [ ] Suggestion box module

---

<h2 id="getting-started">🚀 Getting Started</h2>

### Downloading and installing project 🧑‍💻

Clone the project repository (choose one):

```sh
# Using SSH
git clone git@github.com:Multitec-UA/multitec-app.git
```

or

```sh
# Using HTTPS
git clone https://github.com/Multitec-UA/multitec-app.git
```

Then, navigate into the project folder:

```sh
cd multitec-app
```

Install **FVM** (Flutter Version Management) globally to manage Flutter SDK versions easily:

(Homebrew installation as example, more at [FVM official site](https://fvm.app/documentation/getting-started/installation))

```sh
brew install fvm
```

Use FVM to install the Flutter version specified in the `.fvmrc` file (Flutter 3.44.0, installed locally to the project):

```sh
fvm install
```

> ⚠️ After running `fvm install`, it is likely necessary to restart VSCode or at least its terminal for the changes to take effect and for VSCode to use the FVM-installed Flutter version properly.

### Downloading and installing project dependencies ✨

Fetch all packages:

```sh
fvm flutter pub get
```

The generated code (`*.freezed.dart`, `*.g.dart`, `lib/core/l10n/gen`) is committed. Regenerate it after changing a freezed or JSON class or an ARB file:

```sh
fvm dart run build_runner build --delete-conflicting-outputs
fvm flutter gen-l10n
```

Finally, install Husky git hooks:

```sh
fvm dart run husky install
```

### Running the app ▶️

There are three flavors (`development`, `staging`, `production`), each with its own entry point:

```sh
# On demo data (no Firebase, no API): the quickest way to see the app
fvm flutter run --flavor development -t lib/main_development.dart --dart-define=MT_DEMO=true

# Against a member API
fvm flutter run --flavor development -t lib/main_development.dart --dart-define=MT_API_BASE_URL=https://api.example.com/api
```

| `--dart-define` | Effect |
|---|---|
| `MT_DEMO=true` | Demo data and the scenario switcher, signed in as a demo member |
| `MT_API_BASE_URL=...` | The member API to use. Android and iOS default to the production member API; the plain web build without it runs on demo data |
| `MT_WEB_IAP=true` | The web build behind Google IAP (same-origin `/api`), built from `lib/main_web.dart` |
| `MT_CLOUD=true` | Shows Cloud apps in Services |

The production web build (what the root `Dockerfile` runs):

```sh
fvm flutter build web --release -t lib/main_web.dart --dart-define=MT_WEB_IAP=true
```

### Checks ✅

```sh
fvm flutter analyze
fvm flutter test
```

The data-layer contract is pinned by a golden (`test/core/network/data_contract`). To accept an intended change, run `UPDATE_CONTRACT=1 fvm flutter test test/core/network/data_contract`.

#### Golden tests are Linux baselines ⚠️

The screen goldens (files tagged `golden`, baselines in `goldens/` folders next to their tests) are generated on **Linux**, because CI runs the suite there. Flutter draws text slightly differently on each platform, so they **fail on macOS by design**. On a Mac, run the rest of the suite with:

```sh
fvm flutter test --exclude-tags golden
```

**Never run `--update-goldens` on macOS**: the suite would pass locally and fail on CI. When a screen really changes, regenerate its baselines in a Linux container with the Flutter version from `.fvmrc` (Docker, or [Colima](https://github.com/abiosoft/colima) on macOS), look at the new images, and commit them:

```sh
tool/goldens/update.sh                        # every golden test
tool/goldens/update.sh test/features/events   # only these paths
```

If a golden fails locally but CI is green for the branch (`gh run list --branch <branch>`), the baseline is right and the difference is the platform.

### Using Mason bricks 🧱

This project uses [Mason](https://pub.dev/packages/mason_cli) to generate new features inside `lib/features` (with their tests under `test/features`) following [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

Install Mason CLI and fetch the bricks:

```sh
dart pub global activate mason_cli
mason get
```

To generate a new feature, run:
```sh
mason make feature --name my_feature
fvm dart run build_runner build --delete-conflicting-outputs
```

---

<h2 id="contact">📫 Contact</h2>

<div align="center">

👨‍💻 **Developed by [David González Íñiguez](https://linkedin.com/in/davidgonzaleziniguez)**  

📧 [davidgab08@gmail.com](mailto:davidgab08@gmail.com)  
🔗 [linkedin.com/in/davidgonzaleziniguez](https://linkedin.com/in/davidgonzaleziniguez)

<br/>

⭐️ If you like this project, consider giving it a star!  
💬 Open to collaborations and Flutter opportunities.

</div>



<!-- MARKDOWN LINKS & IMAGES -->
<!-- https://www.markdownguide.org/basic-syntax/#reference-style-links -->
[linkedin-shield]: https://img.shields.io/badge/-LinkedIn-black.svg?style=for-the-badge&logo=linkedin&colorB=555
[linkedin-url]: https://linkedin.com/in/davidgonzaleziniguez
