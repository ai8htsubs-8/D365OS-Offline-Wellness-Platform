import 'package:sqflite/sqflite.dart';

import '../models/profile_models.dart';

final class UserProfileRepository {
  const UserProfileRepository(this.db);
  final Database db;

  Future<UserProfile?> getActive() async {
    final rows = await db.query('user_profile', orderBy: 'id ASC', limit: 1);
    return rows.isEmpty ? null : UserProfile.fromMap(rows.single);
  }

  Future<List<UserProfile>> list() async {
    final rows = await db.query('user_profile', orderBy: 'id ASC');
    return rows.map(UserProfile.fromMap).toList(growable: false);
  }

  Future<UserProfile> create(UserProfile profile) async {
    final existing = await getActive();
    if (existing != null) return existing;
    final id = await db.insert(
      'user_profile',
      profile.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
    final saved = await db.query(
      'user_profile',
      where: 'id = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    return UserProfile.fromMap(saved.single);
  }

  Future<UserProfile> save(UserProfile profile) async {
    final existing = await getActive();
    if (existing == null) return create(profile);
    final updated = profile.copyWith(
      id: existing.id,
      profileCreatedAt: existing.profileCreatedAt,
      profileUpdatedAt: DateTime.now().toUtc(),
    );
    await db.update(
      'user_profile',
      updated.toMap(),
      where: 'id = ?',
      whereArgs: <Object?>[existing.id],
    );
    final row = await db.query(
      'user_profile',
      where: 'id = ?',
      whereArgs: <Object?>[existing.id],
      limit: 1,
    );
    return UserProfile.fromMap(row.single);
  }
}
