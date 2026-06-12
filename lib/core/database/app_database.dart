import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../errors/app_exception.dart';
import '../../features/cycle/data/datasources/cycle_dao.dart';

part 'app_database.g.dart';

class DateTimeAsIntConverter extends TypeConverter<DateTime, int> {
  const DateTimeAsIntConverter();

  @override
  DateTime fromSql(int fromDb) {
    return DateTime.fromMillisecondsSinceEpoch(fromDb, isUtc: true);
  }

  @override
  int toSql(DateTime value) {
    return value.millisecondsSinceEpoch;
  }
}

@DataClassName('CycleData')
class Cycles extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get startDate => integer().map(const DateTimeAsIntConverter())();
  IntColumn get endDate => integer().map(const DateTimeAsIntConverter()).nullable()();
  TextColumn get bleedingIntensity => text().nullable()();
  IntColumn get createdAt => integer().map(const DateTimeAsIntConverter())();
  IntColumn get updatedAt => integer().map(const DateTimeAsIntConverter())();
}

class Symptoms extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get date => integer().map(const DateTimeAsIntConverter())();
  TextColumn get type => text()();
  TextColumn get rawValue => text()();
  TextColumn get note => text().nullable()();
  IntColumn get createdAt => integer().map(const DateTimeAsIntConverter())();
}

@DriftDatabase(tables: [Cycles, Symptoms], daos: [CycleDao])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  static AppDatabase open(Uint8List encryptionKey) {
    if (encryptionKey.length != 32) {
      throw DatabaseException('Invalid encryption key length');
    }
    final hexKey = encryptionKey.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return AppDatabase(LazyDatabase(() async {
      final dbFolder = await getApplicationDocumentsDirectory();
      final file = File(p.join(dbFolder.path, 'period_tracker.db'));
      return NativeDatabase.createInBackground(
        file,
        setup: (rawDb) {
          rawDb.execute("PRAGMA key = \"x'$hexKey'\"");
        },
      );
    }));
  }

  static Future<void> deleteFile() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'period_tracker.db'));
    if (await file.exists()) await file.delete();
  }

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (m) => m.createAll(),
      onUpgrade: (m, from, to) async {
        if (from == 1 && to == 2) {
          await m.addColumn(cycles, cycles.bleedingIntensity);
        }
      },
      beforeOpen: (details) async {
        // If opened with wrong key (keychain cleared, old DB file survived),
        // Drift throws on first query. Map DriftException → DatabaseException
        // in the Repository layer and delete the file to allow a fresh start.
      },
    );
  }
}

@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  throw UnimplementedError('appDatabaseProvider must be overridden in ProviderScope');
}
