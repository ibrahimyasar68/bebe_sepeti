import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

/// Geçmiş analiz raporlarını saklayan tablo
class Reports extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get reportText => text()();
  TextColumn get imagePath => text()();
  TextColumn get category => text()(); // 'yiyecek' | 'oyuncak' | 'elbise'
  DateTimeColumn get createdAt => dateTime()();
}

/// Uygulamanın yerel SQLite veritabanı (Drift ile tip güvenli erişim)
@DriftDatabase(tables: [Reports])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'bebe_sepeti.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
