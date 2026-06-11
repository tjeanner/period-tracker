import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:period_tracker/core/database/app_database.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  test('Database opens successfully with correct schema version', () async {
    expect(database.schemaVersion, 1);
  });

  test('cycles and symptoms tables exist in the database', () async {
    final customQuery = await database.customSelect(
      "SELECT name FROM sqlite_master WHERE type='table';",
      variables: [],
    ).get();

    final tableNames = customQuery.map((row) => row.read<String>('name')).toList();

    expect(tableNames, contains('cycles'));
    expect(tableNames, contains('symptoms'));
  });
}
