import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'database.g.dart';

class OptionsConverter extends TypeConverter<List<String>, String> {
  const OptionsConverter();
  @override
  List<String> fromSql(String fromDb) => (jsonDecode(fromDb) as List).cast<String>();
  @override
  String toSql(List<String> value) => jsonEncode(value);
}

/// Where a question came from.
enum Source { bank, mine, notes }

class Questions extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// The question's id in assets/questions/bank.json; null for the user's own.
  IntColumn get bankId => integer().nullable().unique()();
  TextColumn get subject => text()();
  TextColumn get prompt => text()();
  TextColumn get options => text().map(const OptionsConverter())();
  IntColumn get answer => integer()();
  TextColumn get why => text().withDefault(const Constant(''))();
  IntColumn get source => intEnum<Source>()();
  BoolColumn get bookmarked => boolean().withDefault(const Constant(false))();

  /// Hidden by the user ("don't ask again").
  BoolColumn get hidden => boolean().withDefault(const Constant(false))();

  /// Removed from a newer question bank. Kept so old answers still make sense.
  BoolColumn get retired => boolean().withDefault(const Constant(false))();
}

/// One question's place in the revision schedule. See logic/revision.dart.
@DataClassName('ReviewCard')
class ReviewCards extends Table {
  IntColumn get questionId => integer()();
  IntColumn get step => integer()();

  /// yyyy-MM-dd, or null once the question is learned.
  TextColumn get due => text().nullable()();
  @override
  Set<Column> get primaryKey => {questionId};
}

class Answers extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get questionId => integer()();
  TextColumn get subject => text()();

  /// Index into the question's options; null when time ran out.
  IntColumn get chosen => integer().nullable()();
  BoolColumn get correct => boolean()();
  IntColumn get millis => integer()();
  DateTimeColumn get at => dateTime()();
}

@DataClassName('DayLog')
class DayLogs extends Table {
  TextColumn get day => text()();
  IntColumn get answered => integer().withDefault(const Constant(0))();
  IntColumn get correct => integer().withDefault(const Constant(0))();
  IntColumn get xp => integer().withDefault(const Constant(0))();

  /// The daily goal was reached or the daily quiz was finished.
  BoolColumn get done => boolean().withDefault(const Constant(false))();
  BoolColumn get dailyQuiz => boolean().withDefault(const Constant(false))();

  /// A missed day that a streak freeze covered.
  BoolColumn get frozen => boolean().withDefault(const Constant(false))();
  @override
  Set<Column> get primaryKey => {day};
}

class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [Questions, ReviewCards, Answers, DayLogs, Settings])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _open());

  @override
  int get schemaVersion => 1;
}

LazyDatabase _open() => LazyDatabase(() async {
      final folder = await getApplicationDocumentsDirectory();
      // Version 1 of the app left a copy of its question bank here.
      final old = File(p.join(folder.path, 'quiz.db'));
      if (await old.exists()) await old.delete();
      return NativeDatabase.createInBackground(File(p.join(folder.path, 'revisex.db')));
    });
