import 'package:drift/drift.dart';

import 'app_database.dart';

part 'report_dao.g.dart';

/// Reports tablosu üzerinde CRUD işlemlerini yöneten DAO
@DriftAccessor(tables: [Reports])
class ReportDao extends DatabaseAccessor<AppDatabase> with _$ReportDaoMixin {
  ReportDao(super.db);

  Future<int> insertReport(ReportsCompanion entry) => into(reports).insert(entry);

  Future<List<Report>> getAllReports() =>
      (select(reports)..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).get();

  Future<Report?> getReportById(int id) =>
      (select(reports)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> deleteReportById(int id) =>
      (delete(reports)..where((t) => t.id.equals(id))).go();
}
