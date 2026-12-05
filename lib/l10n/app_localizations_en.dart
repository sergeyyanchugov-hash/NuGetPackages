// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => '.NET Packages';

  @override
  String get searchHint => 'Search packages...';

  @override
  String get nothingFound => 'Nothing found';

  @override
  String nothingFoundFor(String query) {
    return 'Nothing found for \"$query\"';
  }

  @override
  String get resetSearch => 'Reset search';

  @override
  String get packageDetails => 'Package Details';

  @override
  String error(String error) {
    return 'Error: $error';
  }

  @override
  String get networkError => 'No internet connection';

  @override
  String serverError(int code) {
    return 'Server error ($code)';
  }

  @override
  String get unknownError => 'Unknown error';

  @override
  String get retry => 'Retry';

  @override
  String get backToHome => 'Back to Home';

  @override
  String get availableVersions => 'Available Versions';

  @override
  String showAllVersions(int count) {
    return 'Show all ($count)';
  }

  @override
  String get showLessVersions => 'Show less';

  @override
  String get savedData => 'Showing saved data';
}
