import 'package:flutter/material.dart';

/// Centralized icon mapping utility for categories.
///
/// **Purpose:**
/// - Stores small integer codes (0-53) in the database instead of raw icon codePoints
/// - Maps these codes to concrete Material [IconData] instances
/// - Enables Flutter's icon tree-shaking in release builds
///
/// **Why this approach:**
/// Previously, we stored `Icons.someIcon.codePoint` (large integers like 0xe80c)
/// directly in the database and constructed `IconData(codePoint, fontFamily: ...)`
/// at runtime. This breaks Flutter's icon tree-shaker because it can't analyze
/// which icons are actually used.
///
/// Now we store stable small codes (0, 1, 2...) and map them to const Icons.*
/// values here, letting the tree-shaker see all used glyphs at compile time.
///
/// **Usage:**
/// ```dart
/// // Reading from DB:
/// Icon(AppIcons.categoryIcon(category.icon))
///
/// // Storing to DB:
/// category.icon = AppIcons.categoryCodeForIcon(Icons.code);
/// ```
class AppIcons {
  AppIcons._(); // Private constructor - utility class with static methods only

  /// Maps a stored category icon code to its corresponding Material icon.
  ///
  /// **Parameters:**
  /// - [code]: Integer (0-53) stored in the database
  ///
  /// **Returns:**
  /// The concrete [IconData] for that code. Falls back to [Icons.category]
  /// if code is out of range.
  ///
  /// **Code ranges:**
  /// - 0-5: Education & Learning
  /// - 6-11: Work & Productivity
  /// - 12-17: Health & Fitness
  /// - 18-23: Creative & Arts
  /// - 24-29: Daily Life
  /// - 30-35: Hobbies & Entertainment
  /// - 36-41: Social & Communication
  /// - 42-47: Finance & Shopping
  /// - 48-53: Personal Development
  static IconData categoryIcon(int code) {
    switch (code) {
      // Education & learning (0-5)
      case 0:
        return Icons.school;
      case 1:
        return Icons.menu_book;
      case 2:
        return Icons.psychology;
      case 3:
        return Icons.science;
      case 4:
        return Icons.calculate;
      case 5:
        return Icons.translate;

      // Work & productivity (6-11)
      case 6:
        return Icons.work;
      case 7:
        return Icons.computer;
      case 8:
        return Icons.code;
      case 9:
        return Icons.business_center;
      case 10:
        return Icons.edit;
      case 11:
        return Icons.folder;

      // Health & fitness (12-17)
      case 12:
        return Icons.fitness_center;
      case 13:
        return Icons.self_improvement;
      case 14:
        return Icons.spa;
      case 15:
        return Icons.local_hospital;
      case 16:
        return Icons.sports_soccer;
      case 17:
        return Icons.directions_run;

      // Creative & Arts (18-23)
      case 18:
        return Icons.palette;
      case 19:
        return Icons.music_note;
      case 20:
        return Icons.camera;
      case 21:
        return Icons.movie;
      case 22:
        return Icons.brush;
      case 23:
        return Icons.piano;

      // Daily Life (24-29)
      case 24:
        return Icons.restaurant;
      case 25:
        return Icons.shopping_cart;
      case 26:
        return Icons.home;
      case 27:
        return Icons.directions_car;
      case 28:
        return Icons.flight;
      case 29:
        return Icons.hotel;

      // Hobbies & Entertainment (30-35)
      case 30:
        return Icons.videogame_asset;
      case 31:
        return Icons.sports_esports;
      case 32:
        return Icons.casino;
      case 33:
        return Icons.headphones;
      case 34:
        return Icons.pets;
      case 35:
        return Icons.park;

      // Social & Communication (36-41)
      case 36:
        return Icons.person;
      case 37:
        return Icons.group;
      case 38:
        return Icons.forum;
      case 39:
        return Icons.mail;
      case 40:
        return Icons.phone;
      case 41:
        return Icons.celebration;

      // Finance & Shopping (42-47)
      case 42:
        return Icons.attach_money;
      case 43:
        return Icons.account_balance;
      case 44:
        return Icons.credit_card;
      case 45:
        return Icons.shopping_bag;
      case 46:
        return Icons.local_offer;
      case 47:
        return Icons.savings;

      // Personal Development (48-53)
      case 48:
        return Icons.emoji_events;
      case 49:
        return Icons.lightbulb;
      case 50:
        return Icons.star;
      case 51:
        return Icons.favorite;
      case 52:
        return Icons.track_changes;
      case 53:
        return Icons.military_tech;

      default:
        return Icons.category;
    }
  }

  /// Reverse mapping: converts a Material icon back to its stable code.
  ///
  /// **Purpose:**
  /// Used when creating or editing categories to store the icon as a small
  /// integer code instead of a raw codePoint.
  ///
  /// **Parameters:**
  /// - [icon]: A Material [IconData] instance (e.g., Icons.code)
  ///
  /// **Returns:**
  /// The corresponding integer code (0-53) for that icon. Returns 0 (Icons.school)
  /// as fallback if the icon isn't in the mapping.
  ///
  /// **Example:**
  /// ```dart
  /// // When saving a category:
  /// final code = AppIcons.categoryCodeForIcon(Icons.fitness_center); // Returns 12
  /// await db.update('categories', {'icon': code}, ...);
  /// ```
  static int categoryCodeForIcon(IconData icon) {
    // Education & learning (0-5)
    if (icon == Icons.school) return 0;
    if (icon == Icons.menu_book) return 1;
    if (icon == Icons.psychology) return 2;
    if (icon == Icons.science) return 3;
    if (icon == Icons.calculate) return 4;
    if (icon == Icons.translate) return 5;

    // Work & productivity (6-11)
    if (icon == Icons.work) return 6;
    if (icon == Icons.computer) return 7;
    if (icon == Icons.code) return 8;
    if (icon == Icons.business_center) return 9;
    if (icon == Icons.edit) return 10;
    if (icon == Icons.folder) return 11;

    // Health & fitness (12-17)
    if (icon == Icons.fitness_center) return 12;
    if (icon == Icons.self_improvement) return 13;
    if (icon == Icons.spa) return 14;
    if (icon == Icons.local_hospital) return 15;
    if (icon == Icons.sports_soccer) return 16;
    if (icon == Icons.directions_run) return 17;

    // Creative & Arts (18-23)
    if (icon == Icons.palette) return 18;
    if (icon == Icons.music_note) return 19;
    if (icon == Icons.camera) return 20;
    if (icon == Icons.movie) return 21;
    if (icon == Icons.brush) return 22;
    if (icon == Icons.piano) return 23;

    // Daily Life (24-29)
    if (icon == Icons.restaurant) return 24;
    if (icon == Icons.shopping_cart) return 25;
    if (icon == Icons.home) return 26;
    if (icon == Icons.directions_car) return 27;
    if (icon == Icons.flight) return 28;
    if (icon == Icons.hotel) return 29;

    // Hobbies & Entertainment (30-35)
    if (icon == Icons.videogame_asset) return 30;
    if (icon == Icons.sports_esports) return 31;
    if (icon == Icons.casino) return 32;
    if (icon == Icons.headphones) return 33;
    if (icon == Icons.pets) return 34;
    if (icon == Icons.park) return 35;

    // Social & Communication (36-41)
    if (icon == Icons.person) return 36;
    if (icon == Icons.group) return 37;
    if (icon == Icons.forum) return 38;
    if (icon == Icons.mail) return 39;
    if (icon == Icons.phone) return 40;
    if (icon == Icons.celebration) return 41;

    // Finance & Shopping (42-47)
    if (icon == Icons.attach_money) return 42;
    if (icon == Icons.account_balance) return 43;
    if (icon == Icons.credit_card) return 44;
    if (icon == Icons.shopping_bag) return 45;
    if (icon == Icons.local_offer) return 46;
    if (icon == Icons.savings) return 47;

    // Personal Development (48-53)
    if (icon == Icons.emoji_events) return 48;
    if (icon == Icons.lightbulb) return 49;
    if (icon == Icons.star) return 50;
    if (icon == Icons.favorite) return 51;
    if (icon == Icons.track_changes) return 52;
    if (icon == Icons.military_tech) return 53;

    // Fallback
    return 0;
  }
}
