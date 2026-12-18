import 'package:nocturne/data/mock_data.dart';
import 'package:nocturne/data/models/catalog.dart';

/// Simulates a network fetch so skeleton screens are real, not decorative.
/// Replace [_load] with an API call; nothing else needs to change.
class CatalogRepository {
  late final Future<Catalog> load = _load();

  Future<Catalog> _load() async {
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    return buildCatalog();
  }
}
