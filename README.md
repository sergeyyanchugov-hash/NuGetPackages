# NuGet Packages

Кроссплатформенное приложение на **Flutter (Dart)** для обзора, поиска и исследования каталога .NET / NuGet пакетов, их версий и метаданных в реальном времени.

Каталог загружается из публичного **NuGet Search API** (`https://azuresearch-usnc.nuget.org`). При обрыве соединения или таймауте приложение показывает сохранённые результаты.

---

## Предметная область и возможности

- **Просмотр каталога пакетов:** Загрузка реального списка популярных .NET пакетов через сеть с отображением их официальных иконок и описаний.
- **Поиск пакетов по ID:** Поиск пакетов строго по их названию/идентификатору (`q=id:...`).
- **Бесконечный скролл (Пагинация):** Ленивая подгрузка следующей страницы пакетов (по 20 элементов) при прокрутке списка к концу.
- **Обработка ошибок:** Локализованные сообщения о сетевых, серверных и непредвиденных ошибках с кнопкой «Повторить». При пустой выдаче поиска отображается «Ничего не найдено».
- **Детальная страница пакета:** Данные загружаются по точному ID через `q=packageid:...`. При пустом ответе отображается «Пакет не найден». На странице можно раскрыть список версий от новых к старым.
- **Настройки:** Язык (RU / EN) и тема читаются из хранилища до первого кадра.
- **Избранное:** Звезда на экране деталей сохраняет пакет целиком. Избранное открывается без сети и экспортируется в `nuget-favorites.json`.
- **Адаптивная раскладка:** От 840 логических пикселей список расположен слева, детали справа. В узком окне детали открываются поверх списка.

---

## Архитектура и стек технологий (ЛР6)

Приложение спроектировано по принципам **Clean Architecture** с разделением по фичам: `lib/features/package/{data, domain, presentation}`:

- **State Management:** `flutter_bloc` (`Cubit`). Используются чистые `sealed class` состояния (`PackageListState`, `PackageDetailState`) с исчерпывающей обработкой `switch (state)` в UI.
- **Сетевой слой (Network):** `DioClient` с базовым URL, таймаутами 10с и `LogInterceptor`. Ошибки сети оборачиваются в `LoadException` (`NetworkException`, `ServerException`, `UnknownLoadException`).
- **Data & DTO:** Использование DTO-моделей (`PackageDto`, `PackageVersionDto`, `PackageResponseDto`) с автогенерацией кода через `json_serializable` и `build_runner`.
- **Data Source & Repository:** `NetworkPackageDataSource` обращается к `PackageApi`, а `PackageRepository` реализует интерфейс `IPackageRepository`, транслируя DTO в доменные модели `PackageModel` через мапперы.
- **Локальный источник:** `SharedPreferencesAsync` хранит страницы каталога, открытые детали и избранное как JSON через `StoredPackageDto`. Флаг `fromCache` передаётся из репозитория в состояние Cubit. Ответы сервера с ошибками обрабатываются напрямую.
- **Настройки и экспорт:** `SharedPreferencesWithCache` хранит тему и язык. В браузере `package:web` запускает скачивание файла, на macOS `path_provider` и `dart:io` записывают файл в папку документов приложения и показывают путь.
- **Навигация:** `go_router` объединяет каталог, избранное и детали в одном `ShellRoute`.
- **Dependency Injection:** Регистрация зависимостей в корне `app.dart` через `RepositoryProvider` и `MultiBlocProvider`.
- **Темы и Ресурсы:** Конфигурация тем вынесена в `AppTheme`, палитра в `AppColors`, утилиты работы с иконками в `ImageSources`.

---

## Команды запуска

### Подготовка проекта

Нужен Flutter SDK с Dart 3.13 или новее.

- Скачивание зависимостей и генерация кода локализации/DTO:
  ```bash
  flutter pub get
  flutter gen-l10n
  dart run build_runner build
  ```

### Chrome

```bash
flutter run -d chrome --web-port 8080
```

Для проверки перезагрузки страницы с полностью отключённой сетью запустите автономную веб-сборку. Порт 8080 должен быть свободен.

```bash
flutter build web --no-web-resources-cdn --pwa-strategy=none
python3 -m http.server 8080 --bind 127.0.0.1 --directory build/web
```

Откройте `http://localhost:8080` в обычном окне Chrome. Дождитесь загрузки каталога и активации `offline-worker.js` в DevTools → Application → Service Workers. Включите Network → Offline и обновите страницу. Для проверки пустого кэша удалите ключи `packages.*` в Application → Local Storage, сохранив service worker, который запускает веб-интерфейс без сети.

При каждом запуске используйте тот же адрес и порт, чтобы браузер открывал то же хранилище.

### macOS

Для локального запуска требуется Xcode. Сетевой доступ настроен в `DebugProfile.entitlements` и `Release.entitlements`.

```bash
flutter run -d macos
```

Откройте каталог и добавьте пакет в избранное. После перезапуска с отключённой сетью проверьте настройки, каталог и избранное. При экспорте приложение покажет полный путь к файлу.

## Скриншоты для PR

- Chrome без сети — [каталог с плашкой](docs/lab-6/chrome-offline-catalog.png), [избранное](docs/lab-6/chrome-offline-favorites.png), [ошибка при пустом кэше](docs/lab-6/chrome-offline-empty.png).
- Chrome DevTools — [ключи Local Storage](docs/lab-6/chrome-local-storage.png).
- Адаптивная раскладка — [широкое окно](docs/lab-6/chrome-wide.png), [узкое окно](docs/lab-6/chrome-narrow.png).
- Экспорт в Chrome — [сообщение](docs/lab-6/chrome-export.png), [файл в загрузках](docs/lab-6/chrome-downloads.png).
- macOS — [каталог после перезапуска без сети](docs/lab-6/macos-offline-catalog.png), [избранное и путь к экспортированному файлу](docs/lab-6/macos-export.png).
