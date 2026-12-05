// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => '.NET Packages';

  @override
  String get searchHint => 'Поиск пакетов...';

  @override
  String get nothingFound => 'Ничего не найдено';

  @override
  String nothingFoundFor(String query) {
    return 'По запросу «$query» ничего не найдено';
  }

  @override
  String get resetSearch => 'Сбросить поиск';

  @override
  String get packageDetails => 'Детали пакета';

  @override
  String error(String error) {
    return 'Ошибка: $error';
  }

  @override
  String get networkError => 'Отсутствует подключение к сети';

  @override
  String serverError(int code) {
    return 'Ошибка сервера ($code)';
  }

  @override
  String get unknownError => 'Неизвестная ошибка';

  @override
  String get retry => 'Повторить';

  @override
  String get backToHome => 'Вернуться на главный экран';

  @override
  String get availableVersions => 'Доступные версии';

  @override
  String showAllVersions(int count) {
    return 'Показать все ($count)';
  }

  @override
  String get showLessVersions => 'Свернуть';

  @override
  String get savedData => 'Показаны сохранённые данные';

  @override
  String get favorites => 'Избранное';

  @override
  String get favoritesEmpty => 'В избранном пока нет пакетов';

  @override
  String get favoritesLoadFailed => 'Не удалось загрузить избранное';

  @override
  String get favoritesSaveFailed => 'Не удалось обновить избранное';

  @override
  String get selectPackage => 'Выберите пакет';

  @override
  String get addFavorite => 'Добавить в избранное';

  @override
  String get removeFavorite => 'Убрать из избранного';

  @override
  String get exportFavorites => 'Экспортировать избранное';

  @override
  String exportSaved(String path) {
    return 'Файл сохранён по пути $path';
  }

  @override
  String exportDownloaded(String filename) {
    return 'Началось скачивание файла $filename';
  }

  @override
  String get exportUnsupported => 'На этой платформе экспорт в файл недоступен';

  @override
  String get exportFailed => 'Не удалось экспортировать избранное';

  @override
  String get changeTheme => 'Сменить тему';

  @override
  String get changeLanguage => 'Сменить язык';
}
