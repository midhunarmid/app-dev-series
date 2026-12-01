// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $OrderRowsTable extends OrderRows
    with TableInfo<$OrderRowsTable, OrderRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OrderRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<String> number = GeneratedColumn<String>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalMinorMeta = const VerificationMeta(
    'totalMinor',
  );
  @override
  late final GeneratedColumn<int> totalMinor = GeneratedColumn<int>(
    'total_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _placedOnMeta = const VerificationMeta(
    'placedOn',
  );
  @override
  late final GeneratedColumn<DateTime> placedOn = GeneratedColumn<DateTime>(
    'placed_on',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isFavouriteMeta = const VerificationMeta(
    'isFavourite',
  );
  @override
  late final GeneratedColumn<bool> isFavourite = GeneratedColumn<bool>(
    'is_favourite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_favourite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    number,
    title,
    status,
    totalMinor,
    currency,
    placedOn,
    note,
    isFavourite,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'orders';
  @override
  VerificationContext validateIntegrity(
    Insertable<OrderRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('total_minor')) {
      context.handle(
        _totalMinorMeta,
        totalMinor.isAcceptableOrUnknown(data['total_minor']!, _totalMinorMeta),
      );
    } else if (isInserting) {
      context.missing(_totalMinorMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('placed_on')) {
      context.handle(
        _placedOnMeta,
        placedOn.isAcceptableOrUnknown(data['placed_on']!, _placedOnMeta),
      );
    } else if (isInserting) {
      context.missing(_placedOnMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('is_favourite')) {
      context.handle(
        _isFavouriteMeta,
        isFavourite.isAcceptableOrUnknown(
          data['is_favourite']!,
          _isFavouriteMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OrderRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OrderRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}number'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      totalMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_minor'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      placedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}placed_on'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      isFavourite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favourite'],
      )!,
    );
  }

  @override
  $OrderRowsTable createAlias(String alias) {
    return $OrderRowsTable(attachedDatabase, alias);
  }
}

class OrderRow extends DataClass implements Insertable<OrderRow> {
  final String id;
  final String number;
  final String title;
  final String status;
  final int totalMinor;
  final String currency;
  final DateTime placedOn;
  final String? note;
  final bool isFavourite;
  const OrderRow({
    required this.id,
    required this.number,
    required this.title,
    required this.status,
    required this.totalMinor,
    required this.currency,
    required this.placedOn,
    this.note,
    required this.isFavourite,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['number'] = Variable<String>(number);
    map['title'] = Variable<String>(title);
    map['status'] = Variable<String>(status);
    map['total_minor'] = Variable<int>(totalMinor);
    map['currency'] = Variable<String>(currency);
    map['placed_on'] = Variable<DateTime>(placedOn);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['is_favourite'] = Variable<bool>(isFavourite);
    return map;
  }

  OrderRowsCompanion toCompanion(bool nullToAbsent) {
    return OrderRowsCompanion(
      id: Value(id),
      number: Value(number),
      title: Value(title),
      status: Value(status),
      totalMinor: Value(totalMinor),
      currency: Value(currency),
      placedOn: Value(placedOn),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      isFavourite: Value(isFavourite),
    );
  }

  factory OrderRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OrderRow(
      id: serializer.fromJson<String>(json['id']),
      number: serializer.fromJson<String>(json['number']),
      title: serializer.fromJson<String>(json['title']),
      status: serializer.fromJson<String>(json['status']),
      totalMinor: serializer.fromJson<int>(json['totalMinor']),
      currency: serializer.fromJson<String>(json['currency']),
      placedOn: serializer.fromJson<DateTime>(json['placedOn']),
      note: serializer.fromJson<String?>(json['note']),
      isFavourite: serializer.fromJson<bool>(json['isFavourite']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'number': serializer.toJson<String>(number),
      'title': serializer.toJson<String>(title),
      'status': serializer.toJson<String>(status),
      'totalMinor': serializer.toJson<int>(totalMinor),
      'currency': serializer.toJson<String>(currency),
      'placedOn': serializer.toJson<DateTime>(placedOn),
      'note': serializer.toJson<String?>(note),
      'isFavourite': serializer.toJson<bool>(isFavourite),
    };
  }

  OrderRow copyWith({
    String? id,
    String? number,
    String? title,
    String? status,
    int? totalMinor,
    String? currency,
    DateTime? placedOn,
    Value<String?> note = const Value.absent(),
    bool? isFavourite,
  }) => OrderRow(
    id: id ?? this.id,
    number: number ?? this.number,
    title: title ?? this.title,
    status: status ?? this.status,
    totalMinor: totalMinor ?? this.totalMinor,
    currency: currency ?? this.currency,
    placedOn: placedOn ?? this.placedOn,
    note: note.present ? note.value : this.note,
    isFavourite: isFavourite ?? this.isFavourite,
  );
  OrderRow copyWithCompanion(OrderRowsCompanion data) {
    return OrderRow(
      id: data.id.present ? data.id.value : this.id,
      number: data.number.present ? data.number.value : this.number,
      title: data.title.present ? data.title.value : this.title,
      status: data.status.present ? data.status.value : this.status,
      totalMinor: data.totalMinor.present
          ? data.totalMinor.value
          : this.totalMinor,
      currency: data.currency.present ? data.currency.value : this.currency,
      placedOn: data.placedOn.present ? data.placedOn.value : this.placedOn,
      note: data.note.present ? data.note.value : this.note,
      isFavourite: data.isFavourite.present
          ? data.isFavourite.value
          : this.isFavourite,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OrderRow(')
          ..write('id: $id, ')
          ..write('number: $number, ')
          ..write('title: $title, ')
          ..write('status: $status, ')
          ..write('totalMinor: $totalMinor, ')
          ..write('currency: $currency, ')
          ..write('placedOn: $placedOn, ')
          ..write('note: $note, ')
          ..write('isFavourite: $isFavourite')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    number,
    title,
    status,
    totalMinor,
    currency,
    placedOn,
    note,
    isFavourite,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OrderRow &&
          other.id == this.id &&
          other.number == this.number &&
          other.title == this.title &&
          other.status == this.status &&
          other.totalMinor == this.totalMinor &&
          other.currency == this.currency &&
          other.placedOn == this.placedOn &&
          other.note == this.note &&
          other.isFavourite == this.isFavourite);
}

class OrderRowsCompanion extends UpdateCompanion<OrderRow> {
  final Value<String> id;
  final Value<String> number;
  final Value<String> title;
  final Value<String> status;
  final Value<int> totalMinor;
  final Value<String> currency;
  final Value<DateTime> placedOn;
  final Value<String?> note;
  final Value<bool> isFavourite;
  final Value<int> rowid;
  const OrderRowsCompanion({
    this.id = const Value.absent(),
    this.number = const Value.absent(),
    this.title = const Value.absent(),
    this.status = const Value.absent(),
    this.totalMinor = const Value.absent(),
    this.currency = const Value.absent(),
    this.placedOn = const Value.absent(),
    this.note = const Value.absent(),
    this.isFavourite = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OrderRowsCompanion.insert({
    required String id,
    required String number,
    required String title,
    required String status,
    required int totalMinor,
    required String currency,
    required DateTime placedOn,
    this.note = const Value.absent(),
    this.isFavourite = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       number = Value(number),
       title = Value(title),
       status = Value(status),
       totalMinor = Value(totalMinor),
       currency = Value(currency),
       placedOn = Value(placedOn);
  static Insertable<OrderRow> custom({
    Expression<String>? id,
    Expression<String>? number,
    Expression<String>? title,
    Expression<String>? status,
    Expression<int>? totalMinor,
    Expression<String>? currency,
    Expression<DateTime>? placedOn,
    Expression<String>? note,
    Expression<bool>? isFavourite,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (number != null) 'number': number,
      if (title != null) 'title': title,
      if (status != null) 'status': status,
      if (totalMinor != null) 'total_minor': totalMinor,
      if (currency != null) 'currency': currency,
      if (placedOn != null) 'placed_on': placedOn,
      if (note != null) 'note': note,
      if (isFavourite != null) 'is_favourite': isFavourite,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OrderRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? number,
    Value<String>? title,
    Value<String>? status,
    Value<int>? totalMinor,
    Value<String>? currency,
    Value<DateTime>? placedOn,
    Value<String?>? note,
    Value<bool>? isFavourite,
    Value<int>? rowid,
  }) {
    return OrderRowsCompanion(
      id: id ?? this.id,
      number: number ?? this.number,
      title: title ?? this.title,
      status: status ?? this.status,
      totalMinor: totalMinor ?? this.totalMinor,
      currency: currency ?? this.currency,
      placedOn: placedOn ?? this.placedOn,
      note: note ?? this.note,
      isFavourite: isFavourite ?? this.isFavourite,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (number.present) {
      map['number'] = Variable<String>(number.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (totalMinor.present) {
      map['total_minor'] = Variable<int>(totalMinor.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (placedOn.present) {
      map['placed_on'] = Variable<DateTime>(placedOn.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (isFavourite.present) {
      map['is_favourite'] = Variable<bool>(isFavourite.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OrderRowsCompanion(')
          ..write('id: $id, ')
          ..write('number: $number, ')
          ..write('title: $title, ')
          ..write('status: $status, ')
          ..write('totalMinor: $totalMinor, ')
          ..write('currency: $currency, ')
          ..write('placedOn: $placedOn, ')
          ..write('note: $note, ')
          ..write('isFavourite: $isFavourite, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $OrderRowsTable orderRows = $OrderRowsTable(this);
  late final Index ordersByDate = Index(
    'orders_by_date',
    'CREATE INDEX orders_by_date ON orders (placed_on)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [orderRows, ordersByDate];
}

typedef $$OrderRowsTableCreateCompanionBuilder =
    OrderRowsCompanion Function({
      required String id,
      required String number,
      required String title,
      required String status,
      required int totalMinor,
      required String currency,
      required DateTime placedOn,
      Value<String?> note,
      Value<bool> isFavourite,
      Value<int> rowid,
    });
typedef $$OrderRowsTableUpdateCompanionBuilder =
    OrderRowsCompanion Function({
      Value<String> id,
      Value<String> number,
      Value<String> title,
      Value<String> status,
      Value<int> totalMinor,
      Value<String> currency,
      Value<DateTime> placedOn,
      Value<String?> note,
      Value<bool> isFavourite,
      Value<int> rowid,
    });

class $$OrderRowsTableFilterComposer
    extends Composer<_$AppDatabase, $OrderRowsTable> {
  $$OrderRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalMinor => $composableBuilder(
    column: $table.totalMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get placedOn => $composableBuilder(
    column: $table.placedOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavourite => $composableBuilder(
    column: $table.isFavourite,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OrderRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $OrderRowsTable> {
  $$OrderRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalMinor => $composableBuilder(
    column: $table.totalMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get placedOn => $composableBuilder(
    column: $table.placedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavourite => $composableBuilder(
    column: $table.isFavourite,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OrderRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OrderRowsTable> {
  $$OrderRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get totalMinor => $composableBuilder(
    column: $table.totalMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<DateTime> get placedOn =>
      $composableBuilder(column: $table.placedOn, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<bool> get isFavourite => $composableBuilder(
    column: $table.isFavourite,
    builder: (column) => column,
  );
}

class $$OrderRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OrderRowsTable,
          OrderRow,
          $$OrderRowsTableFilterComposer,
          $$OrderRowsTableOrderingComposer,
          $$OrderRowsTableAnnotationComposer,
          $$OrderRowsTableCreateCompanionBuilder,
          $$OrderRowsTableUpdateCompanionBuilder,
          (OrderRow, BaseReferences<_$AppDatabase, $OrderRowsTable, OrderRow>),
          OrderRow,
          PrefetchHooks Function()
        > {
  $$OrderRowsTableTableManager(_$AppDatabase db, $OrderRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OrderRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OrderRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OrderRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> number = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> totalMinor = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<DateTime> placedOn = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<bool> isFavourite = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OrderRowsCompanion(
                id: id,
                number: number,
                title: title,
                status: status,
                totalMinor: totalMinor,
                currency: currency,
                placedOn: placedOn,
                note: note,
                isFavourite: isFavourite,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String number,
                required String title,
                required String status,
                required int totalMinor,
                required String currency,
                required DateTime placedOn,
                Value<String?> note = const Value.absent(),
                Value<bool> isFavourite = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OrderRowsCompanion.insert(
                id: id,
                number: number,
                title: title,
                status: status,
                totalMinor: totalMinor,
                currency: currency,
                placedOn: placedOn,
                note: note,
                isFavourite: isFavourite,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OrderRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OrderRowsTable,
      OrderRow,
      $$OrderRowsTableFilterComposer,
      $$OrderRowsTableOrderingComposer,
      $$OrderRowsTableAnnotationComposer,
      $$OrderRowsTableCreateCompanionBuilder,
      $$OrderRowsTableUpdateCompanionBuilder,
      (OrderRow, BaseReferences<_$AppDatabase, $OrderRowsTable, OrderRow>),
      OrderRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$OrderRowsTableTableManager get orderRows =>
      $$OrderRowsTableTableManager(_db, _db.orderRows);
}
