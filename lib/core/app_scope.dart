import 'package:flutter/widgets.dart';
import 'package:nocturne/data/booking_repository.dart';
import 'package:nocturne/data/catalog_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Hand-rolled DI: one object holding the app's long-lived services.
class AppDependencies {
  AppDependencies({required this.catalog, required this.bookings});
  final CatalogRepository catalog;
  final BookingsController bookings;

  /// Selected bottom-nav tab; lets any screen jump between tabs.
  final ValueNotifier<int> tab = ValueNotifier<int>(0);

  static Future<AppDependencies> create() async {
    final prefs = await SharedPreferences.getInstance();
    final bookings = BookingsController(BookingStore(prefs));
    await bookings.load();
    return AppDependencies(catalog: CatalogRepository(), bookings: bookings);
  }
}

class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.deps, required super.child});
  final AppDependencies deps;

  static AppDependencies of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.deps;

  @override
  bool updateShouldNotify(AppScope oldWidget) => deps != oldWidget.deps;
}
