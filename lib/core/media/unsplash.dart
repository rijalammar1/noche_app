/// Single source of truth for remote photos.
///
/// Each entry is the path of a photo on the Unsplash CDN (images.unsplash.com).
/// Swap [photo] for the Unsplash API (with photographer attribution) in
/// production; no call site needs to change.
abstract final class Unsplash {
  // Venue / event covers.
  static const crowdLasers = 'photo-1578736641330-3155e606cd40'; // A. J.
  static const redNeon =
      'flagged/photo-1569660987730-3323d8d01e1b'; // Artem Bryzgalov
  static const djMixer = 'photo-1547210841-2ceb0c5f0679'; // Krys Amon
  static const pool = [crowdLasers, redNeon, djMixer];

  // DJ portraits.
  static const djFilm = 'photo-1667320922052-56642433c212'; // D T
  static const djStudio = 'photo-1516223725307-6f76b9ec8742'; // Tanner Boriack
  static const djStage = 'photo-1596485952606-35cd3df9f3e8'; // Susanne Neumair
  static const djOutdoor = 'photo-1757564622600-4ee5fbadac2e'; // Skye Horton
  static const djPool = [djFilm, djStudio, djStage, djOutdoor, djMixer];

  static String photo(String path, {int width = 900}) =>
      'https://images.unsplash.com/$path?auto=format&fit=crop&w=$width&q=80';

  /// Deterministic pick so the same item always gets the same photo.
  static String pick(int index, {int width = 900}) =>
      photo(pool[index % pool.length], width: width);

  static String dj(int index, {int width = 300}) =>
      photo(djPool[index % djPool.length], width: width);
}
