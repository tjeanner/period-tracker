---
stepsCompleted: [1, 2, 3, 4, 5, 6, 7, 8]
lastStep: 8
status: 'complete'
completedAt: '2026-06-11'
inputDocuments:
  - "_bmad-output/planning-artifacts/prds/prd-Period Tracker-2026-06-10/prd.md"
  - "_bmad-output/planning-artifacts/ux-designs/ux-Period Tracker-2026-06-10/DESIGN.md"
  - "_bmad-output/planning-artifacts/ux-designs/ux-Period Tracker-2026-06-10/EXPERIENCE.md"
  - "_bmad-output/planning-artifacts/research/technical-flutter-state-management-storage-testing-research-2026-06-10.md"
  - "_bmad-output/planning-artifacts/briefs/brief-Period Tracker-2026-06-10/brief.md"
workflowType: 'architecture'
project_name: 'Period Tracker'
user_name: 'tan'
date: '2026-06-10'
---

# Architecture Decision Document

_This document builds collaboratively through step-by-step discovery. Sections are appended as we work through each architectural decision together._

## Starter Template Evaluation

### Primary Technology Domain

Mobile Flutter (iOS + Android + F-Droid) — framework établi par le PRD (NFR-008/009) et la recherche technique.

### Starter Options Considered

**Option A: `flutter create` (Flutter SDK officiel)**
Minimal, aucune opinion imposée. Point de départ standard pour tout projet Flutter.

**Option B: `very_good create flutter_app` (Very Good CLI 1.0.0)**
Starter opinioné par Very Good Ventures. Inclut multi-flavor, l10n, CI, coverage. Orienté BLoC historiquement — friction avec la stack Riverpod/Drift déjà définie.

### Selected Starter: `flutter create` — déjà appliqué

**Status:** Le projet a déjà été créé avec `flutter create`. Cette étape est complète.

**Architectural Decisions Provided by Starter:**

**Language & Runtime:**
Dart (Flutter SDK). Configuration analysis_options.yaml à compléter (flutter_lints + riverpod_lint).

**Build Tooling:**
Gradle (Android) + Xcode (iOS). Build flavor F-Droid à configurer via productFlavors.

**Testing Framework:**
flutter_test inclus. Patrol + mocktail à ajouter manuellement.

**Code Organization:**
Aucune structure imposée — Feature-First architecture définie dans les décisions suivantes.

**Development Experience:**
Hot reload natif Flutter. build_runner pour la génération Riverpod + Drift. GitHub Actions CI à configurer.

**Note:** Le projet étant déjà initialisé, la configuration de la structure Feature-First,
des dépendances et du build flavor F-Droid constitue le premier travail d'implémentation.

---

## Project Context Analysis

### Requirements Overview

**Functional Requirements:**
43 FRs across 8 feature categories:
- F1 Cycle Logging (FR-001–005): start/end dates, bleeding intensity, edit/delete, partial cycles
- F2 Symptom Logging (FR-006–013): mood, cramps, headache, acne, appetite, free-form notes
- F3 Predictions (FR-014–018): next cycle, fertility window, cycle length variation, moving-average algorithm
- F4 Visualisation (FR-019–023, FR-043): calendar view, trend chart, symptom overlay, irregularity flags
- F5 Notifications (FR-024–029): local-only scheduling, cycle alerts + medication reminders, opt-in permission
- F6 App Lock (FR-030–033): PIN/password/biometric, grace period, fallback chain
- F7 First Launch (FR-034–037): privacy screen gate, no setup wizard
- F8 Info View (FR-038–041): privacy commitments, manifesto, bug reporting via url_launcher

**Non-Functional Requirements:**
- Privacy/Data Sovereignty: Zero network permission (hard architectural constraint), no third-party SDKs with network access
- Security: AES-256 via SQLite3MultipleCiphers, hardware-backed key storage (Keychain/Keystore), no sensitive data in logs
- Platform/Distribution: App Store + Play Store + F-Droid; F-Droid build is Google-services-free
- Localisation: English + French at launch, device locale default with manual override
- Accessibility: WCAG 2.1 Level AA — contrast, touch targets (44pt/48dp), VoiceOver/TalkBack, text scaling 200%
- UX Quality: Competitive with Flo/Clue; platform conventions (HIG on iOS, Material 3 on Android)
- Monetisation: Free forever, no ads, no payment SDK

**Scale & Complexity:**
- Primary domain: Mobile Flutter (iOS + Android + F-Droid)
- Complexity level: Medium — well-scoped feature set, no backend, no real-time collaboration, solo developer
- Estimated architectural components: 10 (4 core features + 4 support features + 2 infrastructure modules)

### Technical Constraints & Dependencies

- **Zero internet permission**: Hard constraint; eliminates any SDK with network calls
- **SQLite3MultipleCiphers** (not SQLCipher): Drift 2.32.0+ with sqlite3 v3.x — sqlcipher_flutter_libs is obsolete
- **No FCM in F-Droid build**: Local notifications only via flutter_local_notifications + AlarmManager
- **Solo developer**: Architecture must be maintainable long-term without overengineering; use cases (domain interactors) optional
- **Open source**: No proprietary tooling; all dependencies must be open-source compatible

### Cross-Cutting Concerns Identified

1. **Encryption key lifecycle**: Must resolve before any DB access on startup; key generation on first install
2. **Reactive local data flow**: Drift Streams feed Riverpod providers; UI updates must be instantaneous (no loading states for local ops)
3. **Accessibility layer**: Semantic labels on every interactive element; reduced motion support; 200% text scaling
4. **Platform behavioral delta**: Navigation chrome, biometrics, notification scheduling APIs differ by platform
5. **F-Droid build flavor**: Google-services-free build variant maintained alongside standard builds
6. **App Lock navigation gate**: Intercepts all navigation on launch and background-resume; must be resolved before any app content is rendered

---

## Core Architectural Decisions

### Decision Priority Analysis

**Critical Decisions (Block Implementation):**
- Navigation: Navigator 2.0 brut
- App Lock gate: Riverpod provider + widget substitution à la racine
- Database: Drift + SQLite3MultipleCiphers (encryption AES-256)
- Build flavor F-Droid: dart-define + productFlavors Gradle

**Important Decisions (Shape Architecture):**
- State management: Riverpod 3.0 + @riverpod codegen
- Architecture layers: Clean Architecture + Feature-First + MVVM + Use Cases
- Calendar: GridView custom
- Charts: fl_chart
- Key storage: flutter_secure_storage (Keychain/Keystore hardware-backed)

**Deferred Decisions (Post-V1):**
- Data export/import (V2 — PRD explicite)
- Panic mode / decoy screen (V2)

---

### Data Architecture

**Database ORM:** Drift 2.33.0+ avec sqlite3 v3.x (SQLite3MultipleCiphers)
- Remplace SQLCipher — `sqlcipher_flutter_libs` est obsolète
- Chiffrement AES-256 transparent à la couche SQLite

**Encryption Key Management:** flutter_secure_storage
- iOS: Keychain hardware-backed
- Android: Keystore AES-GCM + RSA OAEP (API 23+)
- Séquence startup: read key → si null: generate + write → passer à Drift

**Schema initial:**
```
cycles      (id, start_date, end_date?, created_at, updated_at)
symptoms    (id, date, type, value, note?, created_at)
settings    (key, value)   — non-sensible, dans shared_preferences
```

**Migrations:** Drift step-by-step — export schema JSON avant chaque changement,
bump schemaVersion, MigrationStrategy dans beforeOpen.

**Non-sensitive settings:** shared_preferences (theme, locale, grace period,
hasSeenPrivacyScreen — aucune donnée de santé)

---

### Authentication & Security

**App Lock gate:** Riverpod `appLockProvider` (AsyncNotifier) + widget
substitution à la racine de MaterialApp.home.
```dart
MaterialApp(
  home: Consumer(
    builder: (context, ref, _) {
      final isLocked = ref.watch(appLockProvider);
      return isLocked ? const AppLockScreen() : const MainNavigation();
    },
  ),
)
```
Le provider surveille: lock activé (settings), retour background
(AppLifecycleListener), grace period expiré.

**Biométrie + PIN/password:** local_auth — Face ID / Touch ID (iOS),
fingerprint / face (Android). Fallback chaîné: biométrie → PIN → password.
5 tentatives → lockout 30 secondes.

**Logs:** `avoid_print` lint enforced. Aucune donnée de santé dans les logs.
Crash reporters cloud interdits (zéro réseau).

---

### Frontend Architecture

**State Management:** Riverpod 3.0 avec @riverpod codegen
- Providers auto-dispose pour éviter les memory leaks
- `select()` pour limiter les rebuilds
- Pas de Singleton ni Service Locator — injection via providers

**Architecture layers:**
```
Presentation  (Widgets — observers passifs)
      ↓
ViewModels    (Riverpod Notifiers — state + orchestration)
      ↓
Use Cases     (pure Dart — logique métier isolée et testable)
      ↓
Repositories  (interfaces abstraites)
      ↓
Data Sources  (Drift DAOs + flutter_secure_storage)
```

**Navigation:** Navigator 2.0 brut
- Pas de router déclaratif — navigation impérative via NavigatorState
- App Lock gate géré au niveau widget (voir Authentication)
- 4 tabs: IndexedStack + BottomNavigationBar
- Routes poussées: push/pop standard (NotificationSettings, AppLockSetup)

**Calendar:** GridView custom 7 colonnes
- Contrôle total sur CalendarCell (8 états, dots positionnés, borders dashés)
- Alignement exact avec les specs DESIGN.md

**Charts:** fl_chart
- Line chart (Cycle Length) + Bar chart (Symptom Overlay)
- Tooltips natifs, points custom, annotation texte (irregular)
- Open source, compatible F-Droid

**Feature-First folder structure:**
```
lib/
├── features/
│   ├── cycle/
│   │   ├── data/         # Drift DAOs, repo implementations
│   │   ├── domain/       # Entities, repo interfaces, use cases (pure Dart)
│   │   └── presentation/ # Widgets, Riverpod Notifiers
│   ├── symptoms/
│   ├── predictions/
│   ├── notifications/
│   ├── app_lock/
│   ├── settings/
│   └── info/
├── core/
│   ├── database/         # AppDatabase, encryption setup
│   ├── security/         # flutter_secure_storage wrapper
│   ├── theme/            # Material 3 custom theme, tokens DESIGN.md
│   └── l10n/             # Flutter gen-l10n (EN + FR)
└── main.dart
```

---

### Infrastructure & Deployment

**Build Flavors:**
- `standard`: Play Store + App Store (tous SDKs)
- `fdroid`: Sans Google Services (pas Firebase, FCM, Play Services)
- Implémentation: productFlavors Gradle + `dart-define`
- Flag: `const bool isFdroid = bool.fromEnvironment('FDROID_BUILD');`

**CI/CD:** GitHub Actions
- Pipeline: analyze → test → build APK → build iOS (no-codesign)
- Commit des fichiers `*.g.dart` générés par build_runner
- Release: Fastlane pour signing + soumission (Play Store, App Store, F-Droid)

**Linting:**
- flutter_lints + riverpod_lint + custom_lint
- `avoid_print` enforced (données de santé)

**Localisation:** Flutter gen-l10n (built-in)
- Langues: English + French au launch
- `l10n.yaml` à la racine, `.arb` files dans lib/l10n/

### Decision Impact Analysis

**Implementation Sequence:**
1. Setup core/database (AppDatabase + encryption key flow)
2. Setup core/security (flutter_secure_storage wrapper)
3. Implémenter feature/cycle (data → domain → presentation)
4. Implémenter feature/predictions (pure Dart use cases)
5. Implémenter feature/symptoms
6. Implémenter feature/app_lock (gate Riverpod)
7. Implémenter feature/notifications
8. Implémenter feature/settings + feature/info
9. Configurer build flavor F-Droid
10. Configurer CI GitHub Actions

**Cross-Component Dependencies:**
- Encryption key flow (core/security) est un prérequis de tout accès DB
- appLockProvider (feature/app_lock) est un prérequis de l'affichage de tout contenu
- predictions use cases dépendent de feature/cycle data
- notifications scheduling réagit aux changements de cycle (Drift streams)

---

## Implementation Patterns & Consistency Rules

### Critical Conflict Points Identified: 8 catégories

---

### Naming Patterns

**Dart Code:**
- Files: `snake_case.dart` (ex: `cycle_repository_impl.dart`)
- Classes: `PascalCase` (ex: `CycleRepositoryImpl`)
- Functions/variables: `camelCase` (ex: `startDate`, `getCycles()`)
- Constants: `camelCase` (ex: `kDefaultGracePeriod`)
- Private members: `_camelCase` (ex: `_db`)

**Drift (Data Layer):**
- Tables: `snake_case` pluriel (ex: `cycles`, `symptoms`)
- Columns: `snake_case` (ex: `start_date`, `end_date`)
- Generated classes: `CycleData`, `CyclesCompanion` — usage réservé à `data/`

**Domain Entities:**
- `PascalCase` singulier, pure Dart, zéro import Drift
  (ex: `Cycle`, `Symptom`, `CyclePhase`, `BleedingIntensity`)

**Use Cases:**
- `VerbNounUseCase` en PascalCase
  (ex: `GetCyclesUseCase`, `SaveCycleUseCase`, `DeleteCycleUseCase`,
   `ComputePredictionsUseCase`)

**Repositories:**
- Interface: `ICycleRepository` (préfixe `I`)
- Implémentation: `CycleRepositoryImpl`

**Riverpod Providers (avec @riverpod codegen):**
- Notifier: `CycleNotifier extends _$CycleNotifier`
  → génère: `cycleNotifierProvider`
- Provider simple: `@riverpod Future<List<Cycle>> cycles(ref)`
  → génère: `cyclesProvider`
- Repository provider: `cycleRepositoryProvider`
- UseCase provider: `getCyclesUseCaseProvider`

**Tests:**
- Suffix obligatoire: `_test.dart`
- Mirror exact de `lib/` dans `test/`

---

### Structure Patterns

**Feature folder (toutes les features suivent ce template):**
```
features/cycle/
├── data/
│   ├── datasources/      # Drift DAOs
│   ├── mappers/          # CycleMapper.toDomain() / toCompanion()
│   └── repositories/     # CycleRepositoryImpl
├── domain/
│   ├── entities/         # Cycle, CyclePhase (pure Dart)
│   ├── repositories/     # ICycleRepository (interface)
│   └── use_cases/        # GetCyclesUseCase, SaveCycleUseCase…
└── presentation/
    ├── notifiers/        # CycleNotifier (@riverpod)
    ├── screens/          # CalendarScreen
    └── widgets/          # CalendarCell, PredictionCard…
```

**Règles:**
- Pas de barrel files (`index.dart`) — mauvais pour le tree shaking Flutter
- Chaque fichier exporte une seule classe/fonction principale
- Les widgets de présentation n'importent jamais `drift` ou `sqlite3`
- La couche `domain/` n'importe jamais `flutter/` — pure Dart uniquement

**Tests (mirror de lib/):**
```
test/
├── features/cycle/
│   ├── data/repositories/cycle_repository_impl_test.dart
│   ├── domain/use_cases/get_cycles_use_case_test.dart
│   └── presentation/notifiers/cycle_notifier_test.dart
├── core/database/app_database_test.dart
└── e2e/                  # Patrol tests
```

---

### Format Patterns

**Dates dans Drift:** `int` (Unix timestamp en millisecondes)
- Drift `DateTimeAsIntConverter` — mapping automatique `DateTime` ↔ `int`
- Jamais de `TEXT` ISO pour les dates en DB
- Les entités domain utilisent `DateTime` (Dart natif)
- L'UI utilise des strings localisées — formatage uniquement en presentation layer

**Champs nullables:**
- `end_date` dans `cycles` est nullable (cycle en cours)
- Modélisé comme `DateTime?` dans l'entité `Cycle`
- Drift: colonne nullable avec `.nullable()`

**Enums Dart → Drift:**
- Stocker les enums comme `TEXT` (nom de la valeur)
- Mapper via `TextConverter` custom par enum
- Ex: `BleedingIntensity.heavy` → `"heavy"` en DB

---

### Communication Patterns

**Riverpod State — règles d'usage:**
- `AsyncNotifier<T>` : état async (lecture DB, opérations avec chargement)
- `Notifier<T>` : état sync (UI state, form toggles)
- `StateProvider` : scalaire simple uniquement (ex: index de tab actif)
- `ref.watch()` dans `build()` uniquement
- `ref.read()` dans les méthodes d'action uniquement (jamais dans build)

**AsyncValue — pattern UI obligatoire:**
```dart
ref.watch(cyclesProvider).when(
  data: (cycles) => CycleList(cycles: cycles),
  loading: () => const CycleListSkeleton(),
  error: (e, st) => ErrorDisplay(message: e.toString()),
);
```
- `isRefreshing` : conserver les données précédentes à l'écran
- Jamais de `AsyncValue.loading` pour les writes locaux (instantanés)

**Drift Streams → Riverpod:**
```dart
// Dans AsyncNotifier.build() — stream réactif
@override
Stream<List<Cycle>> build() => ref
    .watch(cycleRepositoryProvider)
    .watchCycles();
```
- `StreamNotifier<T>` pour les providers basés sur des streams Drift
- Les writes (`insert`, `update`, `delete`) via méthodes du Notifier

---

### Process Patterns

**Gestion d'erreurs:**
- Notifiers: `try/catch` interne → `state = AsyncValue.error(e, st)`
- `AppException` sealed class dans `core/` pour les erreurs typées du domain
- Jamais d'exceptions Drift/SQLite brutes qui remontent jusqu'à l'UI
- Mapping: `DriftException` → `AppException` dans le Repository
```dart
sealed class AppException {
  const AppException();
}
class DatabaseException extends AppException { ... }
class ValidationException extends AppException { ... }
```

**Mapper Pattern (entité domain ↔ Drift):**
```dart
// features/cycle/data/mappers/cycle_mapper.dart
class CycleMapper {
  static Cycle toDomain(CycleData data) => Cycle(
    id: data.id,
    startDate: DateTime.fromMillisecondsSinceEpoch(data.startDate),
    endDate: data.endDate != null
        ? DateTime.fromMillisecondsSinceEpoch(data.endDate!)
        : null,
  );

  static CyclesCompanion toCompanion(Cycle cycle) => CyclesCompanion(
    startDate: Value(cycle.startDate.millisecondsSinceEpoch),
    endDate: Value(cycle.endDate?.millisecondsSinceEpoch),
  );
}
```

**Haptic Feedback — placement:**
- Toujours dans la couche presentation (widgets/screens)
- Appelé après confirmation de succès du Notifier
- Jamais dans les use cases ou repositories

**Adaptations plateforme:**
- `defaultTargetPlatform` et `Platform.isIOS` uniquement dans presentation/
- Jamais dans domain/ ou data/

**Loading states:**
- Initial load: skeleton/shimmer widget
- Local writes: pas de loading state (opération instantanée)
- Erreur: `ErrorDisplay` widget avec message localisé

---

### Enforcement Guidelines

**All AI Agents MUST:**
- Jamais importer `drift` ou `sqlite3` en dehors de `data/`
- Jamais importer `flutter/` dans `domain/`
- Toujours passer par un Use Case depuis un Notifier
- Stocker toutes les dates en `int` (ms) dans Drift
- Placer les tests dans `test/` en miroir de `lib/`
- Utiliser `AsyncValue.when()` pour tout état async dans l'UI
- Préfixer les interfaces Repository avec `I`
- Nommer les Use Cases `VerbNounUseCase`

**Anti-Patterns à éviter:**
- `print()` — interdit (`avoid_print` lint enforced)
- Appel direct de `appDatabase` dans un Notifier
- Stocker des données de santé dans `shared_preferences`
- `setState()` dans des widgets qui ont accès à Riverpod
- Barrel files (`index.dart`) dans les features

---

## Project Structure & Boundaries

### Complete Project Directory Structure

```
period_tracker/
├── .github/
│   └── workflows/
│       └── ci.yml                          # analyze → test → build
├── android/
│   └── app/
│       └── build.gradle                    # productFlavors: standard, fdroid
├── ios/
│   └── Runner/
│       └── Info.plist
├── lib/
│   ├── main.dart                           # ProviderScope, bootstrap, encryption init
│   ├── app.dart                            # MaterialApp, theme, l10n, appLock gate
│   ├── navigation/
│   │   └── main_navigation.dart            # IndexedStack + BottomNavigationBar (4 tabs)
│   ├── core/
│   │   ├── database/
│   │   │   ├── app_database.dart           # Drift AppDatabase (schema + migrations)
│   │   │   ├── app_database.g.dart         # généré par build_runner
│   │   │   └── encryption_service.dart     # Key gen + flutter_secure_storage
│   │   ├── errors/
│   │   │   └── app_exception.dart          # sealed class AppException
│   │   ├── theme/
│   │   │   ├── app_theme.dart              # ThemeData light + dark (Material 3)
│   │   │   ├── app_colors.dart             # Tokens DESIGN.md (primary, phases, neutrals)
│   │   │   └── app_text_styles.dart        # Nunito type scale
│   │   ├── l10n/
│   │   │   ├── app_en.arb                  # Strings English
│   │   │   └── app_fr.arb                  # Strings French
│   │   └── utils/
│   │       ├── date_formatter.dart         # DateTime → String localisé (presentation only)
│   │       └── haptics.dart                # HapticFeedback wrappers (light/medium/success)
│   └── features/
│       ├── cycle/                          # F1 Cycle Logging + F4 Calendar view
│       │   ├── data/
│       │   │   ├── datasources/
│       │   │   │   └── cycle_dao.dart      # Drift DAO (watchCycles, insertCycle…)
│       │   │   ├── mappers/
│       │   │   │   └── cycle_mapper.dart   # CycleData ↔ Cycle entity
│       │   │   └── repositories/
│       │   │       └── cycle_repository_impl.dart
│       │   ├── domain/
│       │   │   ├── entities/
│       │   │   │   ├── cycle.dart          # id, startDate, endDate?, phase
│       │   │   │   ├── cycle_phase.dart    # enum: menstruation/follicular/ovulation/luteal
│       │   │   │   └── bleeding_intensity.dart  # enum: spotting/light/medium/heavy
│       │   │   ├── repositories/
│       │   │   │   └── i_cycle_repository.dart
│       │   │   └── use_cases/
│       │   │       ├── get_cycles_use_case.dart
│       │   │       ├── save_cycle_use_case.dart      # FR-001, FR-002, FR-003
│       │   │       ├── update_cycle_use_case.dart    # FR-004
│       │   │       └── delete_cycle_use_case.dart    # FR-004
│       │   └── presentation/
│       │       ├── notifiers/
│       │       │   ├── cycle_notifier.dart           # StreamNotifier<List<Cycle>>
│       │       │   └── cycle_notifier.g.dart
│       │       ├── screens/
│       │       │   └── calendar_screen.dart          # Tab 1 (FR-019, FR-020, FR-021)
│       │       └── widgets/
│       │           ├── calendar_grid.dart            # GridView 7 colonnes
│       │           ├── calendar_cell.dart            # CalendarCell (8 états)
│       │           ├── day_detail_sheet.dart         # DayDetailSheet (FR-001→FR-013)
│       │           ├── log_fab.dart                  # LogFAB
│       │           └── month_header.dart             # navigation mois + chevrons
│       ├── symptoms/                       # F2 Symptom Logging
│       │   ├── data/
│       │   │   ├── datasources/
│       │   │   │   └── symptom_dao.dart
│       │   │   ├── mappers/
│       │   │   │   └── symptom_mapper.dart
│       │   │   └── repositories/
│       │   │       └── symptom_repository_impl.dart
│       │   ├── domain/
│       │   │   ├── entities/
│       │   │   │   ├── symptom.dart        # id, date, type, value, note?
│       │   │   │   ├── symptom_type.dart   # enum: mood/cramps/headache/acne/appetite/note
│       │   │   │   ├── mood.dart           # enum: happy/neutral/sad/anxious/irritable
│       │   │   │   └── cramp_intensity.dart # enum: none/mild/moderate/severe
│       │   │   ├── repositories/
│       │   │   │   └── i_symptom_repository.dart
│       │   │   └── use_cases/
│       │   │       ├── get_symptoms_for_date_use_case.dart   # FR-006→FR-011
│       │   │       ├── save_symptom_use_case.dart
│       │   │       └── delete_symptom_use_case.dart          # FR-013
│       │   └── presentation/
│       │       ├── notifiers/
│       │       │   ├── symptom_notifier.dart
│       │       │   └── symptom_notifier.g.dart
│       │       └── widgets/
│       │           ├── symptom_tile.dart             # SymptomTile (grid item)
│       │           └── symptom_grid.dart             # 3-column grid
│       ├── predictions/                    # F3 Predictions
│       │   ├── domain/
│       │   │   ├── entities/
│       │   │   │   ├── cycle_prediction.dart         # nextStart, fertWindow, avg, min, max
│       │   │   │   └── fertility_window.dart
│       │   │   └── use_cases/
│       │   │       └── compute_predictions_use_case.dart  # Pure Dart, moving average
│       │   └── presentation/
│       │       ├── notifiers/
│       │       │   ├── predictions_notifier.dart     # dérivé du cycle stream
│       │       │   └── predictions_notifier.g.dart
│       │       └── widgets/
│       │           ├── prediction_card.dart          # PredictionCard (FR-014→FR-018)
│       │           └── phase_chip.dart               # PhaseChip
│       ├── trends/                         # F4 Visualisation (Trends tab)
│       │   └── presentation/
│       │       ├── notifiers/
│       │       │   ├── trends_notifier.dart
│       │       │   └── trends_notifier.g.dart
│       │       ├── screens/
│       │       │   └── trends_screen.dart            # Tab 2 (FR-022, FR-043, FR-023)
│       │       └── widgets/
│       │           ├── cycle_length_chart.dart       # fl_chart line chart (FR-022)
│       │           └── symptom_overlay_chart.dart    # fl_chart bar chart (FR-043)
│       ├── notifications/                  # F5 Notifications
│       │   ├── data/
│       │   │   └── notification_service.dart         # flutter_local_notifications
│       │   ├── domain/
│       │   │   ├── entities/
│       │   │   │   └── notification_config.dart      # type, leadTime, enabled
│       │   │   └── use_cases/
│       │   │       ├── schedule_notifications_use_case.dart  # FR-024, FR-025, FR-027
│       │   │       └── cancel_notification_use_case.dart     # FR-029
│       │   └── presentation/
│       │       ├── notifiers/
│       │       │   ├── notification_notifier.dart
│       │       │   └── notification_notifier.g.dart
│       │       └── screens/
│       │           └── notification_settings_screen.dart     # FR-024→FR-029
│       ├── app_lock/                       # F6 App Lock
│       │   ├── domain/
│       │   │   └── use_cases/
│       │   │       ├── authenticate_use_case.dart    # biométrie + PIN/password
│       │   │       └── check_lock_status_use_case.dart  # settings + lifecycle
│       │   └── presentation/
│       │       ├── notifiers/
│       │       │   ├── app_lock_notifier.dart        # appLockProvider (gate Riverpod)
│       │       │   └── app_lock_notifier.g.dart
│       │       ├── screens/
│       │       │   ├── app_lock_screen.dart          # FR-031, FR-032, FR-033
│       │       │   └── app_lock_setup_screen.dart    # FR-030
│       │       └── widgets/
│       │           └── pin_pad.dart
│       ├── onboarding/                     # F7 First Launch
│       │   └── presentation/
│       │       └── screens/
│       │           └── privacy_screen.dart           # FR-034→FR-037
│       ├── settings/                       # Settings + NFR-013 locale override
│       │   ├── domain/
│       │   │   └── use_cases/
│       │   │       └── update_settings_use_case.dart
│       │   └── presentation/
│       │       ├── notifiers/
│       │       │   ├── settings_notifier.dart        # theme + locale + grace period
│       │       │   └── settings_notifier.g.dart
│       │       └── screens/
│       │           └── settings_screen.dart          # Tab 4
│       └── info/                           # F8 Info View
│           └── presentation/
│               └── screens/
│                   └── info_screen.dart              # FR-038→FR-041, Tab 3
├── test/
│   ├── features/
│   │   ├── cycle/
│   │   │   ├── data/repositories/cycle_repository_impl_test.dart
│   │   │   ├── domain/use_cases/
│   │   │   │   ├── get_cycles_use_case_test.dart
│   │   │   │   └── save_cycle_use_case_test.dart
│   │   │   └── presentation/notifiers/cycle_notifier_test.dart
│   │   ├── symptoms/
│   │   │   └── domain/use_cases/save_symptom_use_case_test.dart
│   │   └── predictions/
│   │       └── domain/use_cases/compute_predictions_use_case_test.dart
│   ├── core/
│   │   └── database/app_database_test.dart  # Drift NativeDatabase.memory()
│   └── e2e/
│       ├── add_cycle_test.dart              # Patrol
│       └── app_lock_test.dart              # Patrol
├── pubspec.yaml
├── pubspec.lock
├── analysis_options.yaml                   # flutter_lints + riverpod_lint
├── l10n.yaml                               # Flutter gen-l10n config
└── build.yaml                             # build_runner config
```

### Architectural Boundaries

**Security Boundary (core/database + core/security):**
- `encryption_service.dart` est le seul composant à appeler `flutter_secure_storage`
- Aucun autre fichier n'accède directement au Keychain/Keystore
- La clé de chiffrement n'est jamais exposée hors de `encryption_service.dart`
- Séquence obligatoire au startup: `encryption_service.init()` → `AppDatabase.open()`

**Data Boundary (data/ layers uniquement):**
- `drift` et `sqlite3` ne s'importent que dans `core/database/` et `features/*/data/`
- Les entités Drift (`CycleData`, `CyclesCompanion`) ne franchissent jamais la frontière `data/`
- Les entités domain traversent librement domain/ → presentation/

**Platform Boundary (presentation/ uniquement):**
- `defaultTargetPlatform`, `Platform.isIOS`, `HapticFeedback` uniquement dans `presentation/`
- Les widgets iOS-spécifiques (CupertinoTabBar) uniquement dans `navigation/`
- Domain et data layers restent 100% cross-platform

**Prediction Boundary (pure Dart, sans repository):**
- `compute_predictions_use_case.dart` prend `List<Cycle>` en entrée, retourne `CyclePrediction`
- Aucun accès DB — les données arrivent via le `CycleNotifier`
- Testable sans aucun mock

### Requirements to Structure Mapping

| Feature PRD | Répertoire principal | Fichiers clés |
|---|---|---|
| F1 Cycle Logging | `features/cycle/` | `save_cycle_use_case`, `cycle_dao`, `day_detail_sheet` |
| F2 Symptom Logging | `features/symptoms/` | `save_symptom_use_case`, `symptom_dao`, `symptom_tile` |
| F3 Predictions | `features/predictions/` | `compute_predictions_use_case`, `prediction_card` |
| F4 Visualisation (Calendar) | `features/cycle/presentation/` | `calendar_screen`, `calendar_cell` |
| F4 Visualisation (Trends) | `features/trends/` | `trends_screen`, `cycle_length_chart`, `symptom_overlay_chart` |
| F5 Notifications | `features/notifications/` | `notification_service`, `notification_settings_screen` |
| F6 App Lock | `features/app_lock/` | `app_lock_notifier`, `app_lock_screen`, `pin_pad` |
| F7 First Launch | `features/onboarding/` | `privacy_screen` |
| F8 Info View | `features/info/` | `info_screen` |
| NFR-005/006 Encryption | `core/database/` | `encryption_service`, `app_database` |
| NFR-013/014 Localisation | `core/l10n/` | `app_en.arb`, `app_fr.arb` |
| NFR Design System | `core/theme/` | `app_colors`, `app_text_styles`, `app_theme` |

### Data Flow

**Lecture réactive (Drift Stream → UI):**
```
SQLite → Drift DAO.watch() → ICycleRepository.watchCycles()
  → CycleRepositoryImpl → CycleNotifier (StreamNotifier.build())
  → ref.watch(cycleNotifierProvider) → CalendarScreen rebuild
```

**Write (action utilisateur → DB):**
```
CalendarCell.onTap → DayDetailSheet → "Save" button
  → CycleNotifier.saveCycle(input)
  → SaveCycleUseCase.execute(cycle)
  → ICycleRepository.saveCycle(cycle)
  → CycleRepositoryImpl → CycleDAO.insertCycle()
  → Drift Stream émet → CalendarScreen rebuild instantané
```

**Startup (chiffrement → DB):**
```
main.dart → EncryptionService.init()
  → flutter_secure_storage.read('db_key')
  → si null: generate AES key → write to secure storage
  → AppDatabase.open(encryptionKey)
  → Drift prêt → ProviderScope → app démarre
```

---

## Architecture Validation Results

### Coherence Validation ✅

**Decision Compatibility:**
Flutter 3.x + Riverpod 3.0 + Drift 2.33.0 + sqlite3 v3.x : stack complète
vérifiée compatible (recherche juin 2026). Navigator 2.0 + widget gate Riverpod :
pattern standard, aucun conflit. fl_chart (Canvas) + Material 3 : découplés.

**Pattern Consistency:**
Conventions de nommage cohérentes sur toutes les features. AsyncValue natif
aligné avec Riverpod 3.0. DateTimeAsIntConverter = converter built-in Drift.
Mapper pattern uniforme (CycleMapper, SymptomMapper).

**Structure Alignment:**
Feature-First supporte les 43 FRs sans overlap. Boundaries data/domain/presentation
respectées. core/ centralise les concerns transversaux.

---

### Requirements Coverage Validation ✅

**Functional Requirements (43 FRs):** Tous couverts architecturalement.
Voir "Requirements to Structure Mapping" dans Project Structure.

**Non-Functional Requirements:**
- NFR-001 Zero network: ✅ Pas de SDK réseau, build F-Droid sans Google services
- NFR-005/006 Encryption: ✅ SQLite3MultipleCiphers + encryption_service.dart
- NFR-007 No logs: ✅ avoid_print lint enforced
- NFR-008/009 Distribution: ✅ productFlavors + dart-define FDROID_BUILD
- NFR-013/014 Localisation: ✅ Flutter gen-l10n, EN + FR .arb
- NFR-015/016 Accessibility: ✅ Semantic labels dans presentation/, WCAG 2.1 AA
- NFR-017 Health disclaimer: ✅ privacy_screen + info_screen
- NFR-020/021 UX Quality: ✅ core/theme/ avec tokens DESIGN.md complets

---

### Gap Analysis Results

**Gap 1 — Startup gate à deux niveaux (onboarding + app lock)**

Le consumer dans app.dart doit gérer deux états séquentiels :
```dart
@riverpod
StartupState startupState(ref) {
  final hasSeenPrivacy = ref.watch(settingsNotifierProvider)
      .valueOrNull?.hasSeenPrivacyScreen ?? false;
  if (!hasSeenPrivacy) return StartupState.onboarding;
  final isLocked = ref.watch(appLockNotifierProvider).valueOrNull ?? false;
  if (isLocked) return StartupState.locked;
  return StartupState.ready;
}
// app.dart Consumer: switch sur StartupState → screen correspondant
```

Nouveau fichier: `lib/features/onboarding/domain/use_cases/check_onboarding_use_case.dart`

**Gap 2 — Schéma Symptom (table corrigée)**

```sql
symptoms (
  id         INTEGER PRIMARY KEY AUTOINCREMENT,
  date       INTEGER NOT NULL,       -- Unix ms
  type       TEXT NOT NULL,          -- SymptomType enum name
  raw_value  TEXT,                   -- enum name OU "true" pour booléens
  note       TEXT,                   -- free-form (FR-011), nullable
  created_at INTEGER NOT NULL
)
```
Entité: `Symptom { id, date, type: SymptomType, rawValue: String?, note: String? }`

**Gaps mineurs résolus:**

Dépendances manquantes dans pubspec.yaml:
```yaml
local_auth: ^2.x          # Biométrie (F6 App Lock)
url_launcher: ^6.x        # Bug reporting (FR-040, F8 Info)
```

Note pour les agents: `features/predictions/` n'a intentionnellement
pas de couche `data/` — `ComputePredictionsUseCase` est pur Dart,
il reçoit `List<Cycle>` en paramètre depuis le `PredictionsNotifier`.
Ne pas créer de DAO ou Repository pour les prédictions.

---

### Architecture Completeness Checklist

**Requirements Analysis**
- [x] Project context thoroughly analyzed
- [x] Scale and complexity assessed
- [x] Technical constraints identified
- [x] Cross-cutting concerns mapped

**Architectural Decisions**
- [x] Critical decisions documented with versions
- [x] Technology stack fully specified
- [x] Integration patterns defined
- [x] Performance considerations addressed

**Implementation Patterns**
- [x] Naming conventions established
- [x] Structure patterns defined
- [x] Communication patterns specified
- [x] Process patterns documented

**Project Structure**
- [x] Complete directory structure defined
- [x] Component boundaries established
- [x] Integration points mapped
- [x] Requirements to structure mapping complete

---

### Architecture Readiness Assessment

**Overall Status:** READY FOR IMPLEMENTATION

**Confidence Level:** High

**Key Strengths:**
- Architecture privacy-by-design native (zéro réseau architectural, pas seulement politique)
- Stack 100% vérifiée compatible Flutter 3.x / juin 2026
- Prediction engine pur Dart — testable sans aucun mock, aucune dépendance externe
- Build flavor F-Droid clairement séparé via dart-define
- Boundaries strictes data/domain/presentation préviennent les couplages accidentels

**Areas for Future Enhancement (V2):**
- Data export/import (encrypted JSON via share_plus + file_picker)
- Panic mode / decoy screen
- Irregularity threshold configurable par l'utilisateur
- Biométrie optionnelle pour déverrouiller la DB (flutter_local_auth Phase 2)

---

### Implementation Handoff

**AI Agent Guidelines:**
- Suivre toutes les décisions architecturales exactement telles que documentées
- Respecter les patterns d'implémentation (Naming, Structure, Format, Communication)
- Respecter les frontières data/domain/presentation sans exception
- Se référer à ce document pour toute question architecturale

**First Implementation Priority:**
1. Configurer pubspec.yaml (toutes les dépendances incluant local_auth + url_launcher)
2. Configurer analysis_options.yaml + l10n.yaml + build.yaml
3. Implémenter core/database/ (AppDatabase + encryption_service)
4. Implémenter core/theme/ (tokens DESIGN.md)
5. Implémenter feature/cycle/ (data → domain → presentation)
