# NuGet Packages

Кроссплатформенное приложение на **Flutter (Dart)** для обзора, поиска и исследования каталога .NET / NuGet пакетов, их версий и метаданных в реальном времени.

Приложение полностью работает с сетью и выполняет запросы к публичному **NuGet Search API** (`https://azuresearch-usnc.nuget.org`).

---

## Предметная область и возможности

- **Просмотр каталога пакетов:** Загрузка реального списка популярных .NET пакетов через сеть с отображением их официальных иконок и описаний.
- **Поиск пакетов по ID:** Поиск пакетов строго по их названию/идентификатору (`q=id:...`).
- **Бесконечный скролл (Пагинация):** Ленивая подгрузка следующей страницы пакетов (по 20 элементов) при прокрутке списка к концу.
- **Обработка ошибок и оффлайн-режим:** Экран сетевой ошибки с кнопкой «Повторить» при отсутствии интернета или таймаутах сервера. Экран «Ничего не найдено» при пустой выдаче поиска.
- **Детальная страница пакета:** Отображение подробной информации о пакете, отсортированных версий от новых к старым (с возможностью компактного свертывания/раскрытия списка чипов).
- **Интернационализация и Темы:** Мгновенное переключение языка (RU / EN) и светлой/тёмной темы через кнопки в AppBar.

---

## Архитектура и стек технологий (Шаблон П32, ЛР3)

Приложение спроектировано по принципам **Clean Architecture** с разделением по фичам: `lib/features/package/{data, domain, presentation}`:

- **State Management:** `flutter_bloc` (`Cubit`). Используются чистые `sealed class` состояния (`PackageListState`, `PackageDetailState`) с исчерпывающей обработкой `switch (state)` в UI.
- **Сетевой слой (Network):** `DioClient` с базовым URL, таймаутами 10с и `LogInterceptor`. Ошибки сети оборачиваются в `LoadException` (`NetworkException`, `ServerException`, `UnknownLoadException`).
- **Data & DTO:** Использование DTO-моделей (`PackageDto`, `PackageVersionDto`, `PackageResponseDto`) с автогенерацией кода через `json_serializable` и `build_runner`.
- **Data Source & Repository:** `NetworkPackageDataSource` обращается к `PackageApi`, а `PackageRepository` реализует интерфейс `IPackageRepository`, транслируя DTO в доменные модели `PackageModel` через мапперы. **Никаких моков в коде нет.**
- **Навигация:** `go_router` с маршрутизацией по путям (`/` и `/package/:id`).
- **Dependency Injection:** Регистрация зависимостей в корне `app.dart` через `RepositoryProvider` и `MultiBlocProvider`.
- **Темы и Ресурсы:** Конфигурация тем вынесена в `AppTheme`, палитра в `AppColors`, утилиты работы с иконками в `ImageSources`.

---

## Команды запуска

### Подготовка проекта
- Скачивание зависимостей и генерация кода локализации/DTO:
  ```bash
  flutter pub get
  flutter pub run build_runner build --delete-conflicting-outputs
  ```

### Запуск в браузере (Chrome / Web)
```bash
flutter run -d chrome
```

### Запуск десктопного приложения (macOS)
*(Поддержка Sandbox-сети настроена в `DebugProfile.entitlements` / `Release.entitlements`)*:
```bash
flutter run -d macos
```

### Запуск на мобильных устройствах (Android / iOS)
```bash
flutter run
```
