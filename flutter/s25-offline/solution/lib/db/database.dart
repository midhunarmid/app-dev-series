import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

/// A table is a Dart class (session 25, "Tables").
@TableIndex(name: 'orders_by_date', columns: {#placedOn})
class OrderRows extends Table {
  @override
  String get tableName => 'orders';

  TextColumn get id => text()();
  TextColumn get number => text()();
  TextColumn get title => text()();
  TextColumn get status => text()();
  IntColumn get totalMinor => integer()();
  TextColumn get currency => text()();
  DateTimeColumn get placedOn => dateTime()();
  TextColumn get note => text().nullable()();
  BoolColumn get isFavourite => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [OrderRows])
class AppDatabase extends _$AppDatabase {
  /// Pass an executor in tests: AppDatabase(NativeDatabase.memory()).
  AppDatabase([QueryExecutor? executor]) : super(executor ?? driftDatabase(name: 'orders'));

  @override
  int get schemaVersion => 1;

  /// A stream that emits whenever the table changes: Room's Flow queries, in Dart.
  Stream<List<OrderRow>> watchAll() =>
      (select(orderRows)..orderBy([(o) => OrderingTerm.desc(o.placedOn)])).watch();

  /// Delete and insert in ONE transaction, so watchers never see an empty list.
  /// Favourites the user set locally are kept.
  Future<void> replaceAll(List<OrderRowsCompanion> rows) => transaction(() async {
        final favs = await favouriteIds();
        await delete(orderRows).go();
        await batch((b) => b.insertAll(orderRows, [
              for (final r in rows) r.copyWith(isFavourite: Value(favs.contains(r.id.value) || r.isFavourite.value)),
            ]));
      });

  Future<Set<String>> favouriteIds() async {
    final q = selectOnly(orderRows)
      ..addColumns([orderRows.id])
      ..where(orderRows.isFavourite.equals(true));
    return {for (final row in await q.get()) row.read(orderRows.id)!};
  }

  Future<void> setFavourite(String id, {required bool favourite}) =>
      (update(orderRows)..where((o) => o.id.equals(id))).write(OrderRowsCompanion(isFavourite: Value(favourite)));
}
