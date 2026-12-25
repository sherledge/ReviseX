// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $QuestionsTable extends Questions
    with TableInfo<$QuestionsTable, Question> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuestionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _bankIdMeta = const VerificationMeta('bankId');
  @override
  late final GeneratedColumn<int> bankId = GeneratedColumn<int>(
      'bank_id', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _subjectMeta =
      const VerificationMeta('subject');
  @override
  late final GeneratedColumn<String> subject = GeneratedColumn<String>(
      'subject', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _promptMeta = const VerificationMeta('prompt');
  @override
  late final GeneratedColumn<String> prompt = GeneratedColumn<String>(
      'prompt', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _optionsMeta =
      const VerificationMeta('options');
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> options =
      GeneratedColumn<String>('options', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<List<String>>($QuestionsTable.$converteroptions);
  static const VerificationMeta _answerMeta = const VerificationMeta('answer');
  @override
  late final GeneratedColumn<int> answer = GeneratedColumn<int>(
      'answer', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _whyMeta = const VerificationMeta('why');
  @override
  late final GeneratedColumn<String> why = GeneratedColumn<String>(
      'why', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumnWithTypeConverter<Source, int> source =
      GeneratedColumn<int>('source', aliasedName, false,
              type: DriftSqlType.int, requiredDuringInsert: true)
          .withConverter<Source>($QuestionsTable.$convertersource);
  static const VerificationMeta _bookmarkedMeta =
      const VerificationMeta('bookmarked');
  @override
  late final GeneratedColumn<bool> bookmarked = GeneratedColumn<bool>(
      'bookmarked', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("bookmarked" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _hiddenMeta = const VerificationMeta('hidden');
  @override
  late final GeneratedColumn<bool> hidden = GeneratedColumn<bool>(
      'hidden', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("hidden" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _retiredMeta =
      const VerificationMeta('retired');
  @override
  late final GeneratedColumn<bool> retired = GeneratedColumn<bool>(
      'retired', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("retired" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        bankId,
        subject,
        prompt,
        options,
        answer,
        why,
        source,
        bookmarked,
        hidden,
        retired
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'questions';
  @override
  VerificationContext validateIntegrity(Insertable<Question> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('bank_id')) {
      context.handle(_bankIdMeta,
          bankId.isAcceptableOrUnknown(data['bank_id']!, _bankIdMeta));
    }
    if (data.containsKey('subject')) {
      context.handle(_subjectMeta,
          subject.isAcceptableOrUnknown(data['subject']!, _subjectMeta));
    } else if (isInserting) {
      context.missing(_subjectMeta);
    }
    if (data.containsKey('prompt')) {
      context.handle(_promptMeta,
          prompt.isAcceptableOrUnknown(data['prompt']!, _promptMeta));
    } else if (isInserting) {
      context.missing(_promptMeta);
    }
    context.handle(_optionsMeta, const VerificationResult.success());
    if (data.containsKey('answer')) {
      context.handle(_answerMeta,
          answer.isAcceptableOrUnknown(data['answer']!, _answerMeta));
    } else if (isInserting) {
      context.missing(_answerMeta);
    }
    if (data.containsKey('why')) {
      context.handle(
          _whyMeta, why.isAcceptableOrUnknown(data['why']!, _whyMeta));
    }
    context.handle(_sourceMeta, const VerificationResult.success());
    if (data.containsKey('bookmarked')) {
      context.handle(
          _bookmarkedMeta,
          bookmarked.isAcceptableOrUnknown(
              data['bookmarked']!, _bookmarkedMeta));
    }
    if (data.containsKey('hidden')) {
      context.handle(_hiddenMeta,
          hidden.isAcceptableOrUnknown(data['hidden']!, _hiddenMeta));
    }
    if (data.containsKey('retired')) {
      context.handle(_retiredMeta,
          retired.isAcceptableOrUnknown(data['retired']!, _retiredMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Question map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Question(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      bankId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}bank_id']),
      subject: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}subject'])!,
      prompt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}prompt'])!,
      options: $QuestionsTable.$converteroptions.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}options'])!),
      answer: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}answer'])!,
      why: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}why'])!,
      source: $QuestionsTable.$convertersource.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}source'])!),
      bookmarked: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}bookmarked'])!,
      hidden: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}hidden'])!,
      retired: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}retired'])!,
    );
  }

  @override
  $QuestionsTable createAlias(String alias) {
    return $QuestionsTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $converteroptions =
      const OptionsConverter();
  static JsonTypeConverter2<Source, int, int> $convertersource =
      const EnumIndexConverter<Source>(Source.values);
}

class Question extends DataClass implements Insertable<Question> {
  final int id;

  /// The question's id in assets/questions/bank.json; null for the user's own.
  final int? bankId;
  final String subject;
  final String prompt;
  final List<String> options;
  final int answer;
  final String why;
  final Source source;
  final bool bookmarked;

  /// Hidden by the user ("don't ask again").
  final bool hidden;

  /// Removed from a newer question bank. Kept so old answers still make sense.
  final bool retired;
  const Question(
      {required this.id,
      this.bankId,
      required this.subject,
      required this.prompt,
      required this.options,
      required this.answer,
      required this.why,
      required this.source,
      required this.bookmarked,
      required this.hidden,
      required this.retired});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || bankId != null) {
      map['bank_id'] = Variable<int>(bankId);
    }
    map['subject'] = Variable<String>(subject);
    map['prompt'] = Variable<String>(prompt);
    {
      map['options'] =
          Variable<String>($QuestionsTable.$converteroptions.toSql(options));
    }
    map['answer'] = Variable<int>(answer);
    map['why'] = Variable<String>(why);
    {
      map['source'] =
          Variable<int>($QuestionsTable.$convertersource.toSql(source));
    }
    map['bookmarked'] = Variable<bool>(bookmarked);
    map['hidden'] = Variable<bool>(hidden);
    map['retired'] = Variable<bool>(retired);
    return map;
  }

  QuestionsCompanion toCompanion(bool nullToAbsent) {
    return QuestionsCompanion(
      id: Value(id),
      bankId:
          bankId == null && nullToAbsent ? const Value.absent() : Value(bankId),
      subject: Value(subject),
      prompt: Value(prompt),
      options: Value(options),
      answer: Value(answer),
      why: Value(why),
      source: Value(source),
      bookmarked: Value(bookmarked),
      hidden: Value(hidden),
      retired: Value(retired),
    );
  }

  factory Question.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Question(
      id: serializer.fromJson<int>(json['id']),
      bankId: serializer.fromJson<int?>(json['bankId']),
      subject: serializer.fromJson<String>(json['subject']),
      prompt: serializer.fromJson<String>(json['prompt']),
      options: serializer.fromJson<List<String>>(json['options']),
      answer: serializer.fromJson<int>(json['answer']),
      why: serializer.fromJson<String>(json['why']),
      source: $QuestionsTable.$convertersource
          .fromJson(serializer.fromJson<int>(json['source'])),
      bookmarked: serializer.fromJson<bool>(json['bookmarked']),
      hidden: serializer.fromJson<bool>(json['hidden']),
      retired: serializer.fromJson<bool>(json['retired']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'bankId': serializer.toJson<int?>(bankId),
      'subject': serializer.toJson<String>(subject),
      'prompt': serializer.toJson<String>(prompt),
      'options': serializer.toJson<List<String>>(options),
      'answer': serializer.toJson<int>(answer),
      'why': serializer.toJson<String>(why),
      'source': serializer
          .toJson<int>($QuestionsTable.$convertersource.toJson(source)),
      'bookmarked': serializer.toJson<bool>(bookmarked),
      'hidden': serializer.toJson<bool>(hidden),
      'retired': serializer.toJson<bool>(retired),
    };
  }

  Question copyWith(
          {int? id,
          Value<int?> bankId = const Value.absent(),
          String? subject,
          String? prompt,
          List<String>? options,
          int? answer,
          String? why,
          Source? source,
          bool? bookmarked,
          bool? hidden,
          bool? retired}) =>
      Question(
        id: id ?? this.id,
        bankId: bankId.present ? bankId.value : this.bankId,
        subject: subject ?? this.subject,
        prompt: prompt ?? this.prompt,
        options: options ?? this.options,
        answer: answer ?? this.answer,
        why: why ?? this.why,
        source: source ?? this.source,
        bookmarked: bookmarked ?? this.bookmarked,
        hidden: hidden ?? this.hidden,
        retired: retired ?? this.retired,
      );
  Question copyWithCompanion(QuestionsCompanion data) {
    return Question(
      id: data.id.present ? data.id.value : this.id,
      bankId: data.bankId.present ? data.bankId.value : this.bankId,
      subject: data.subject.present ? data.subject.value : this.subject,
      prompt: data.prompt.present ? data.prompt.value : this.prompt,
      options: data.options.present ? data.options.value : this.options,
      answer: data.answer.present ? data.answer.value : this.answer,
      why: data.why.present ? data.why.value : this.why,
      source: data.source.present ? data.source.value : this.source,
      bookmarked:
          data.bookmarked.present ? data.bookmarked.value : this.bookmarked,
      hidden: data.hidden.present ? data.hidden.value : this.hidden,
      retired: data.retired.present ? data.retired.value : this.retired,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Question(')
          ..write('id: $id, ')
          ..write('bankId: $bankId, ')
          ..write('subject: $subject, ')
          ..write('prompt: $prompt, ')
          ..write('options: $options, ')
          ..write('answer: $answer, ')
          ..write('why: $why, ')
          ..write('source: $source, ')
          ..write('bookmarked: $bookmarked, ')
          ..write('hidden: $hidden, ')
          ..write('retired: $retired')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, bankId, subject, prompt, options, answer,
      why, source, bookmarked, hidden, retired);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Question &&
          other.id == this.id &&
          other.bankId == this.bankId &&
          other.subject == this.subject &&
          other.prompt == this.prompt &&
          other.options == this.options &&
          other.answer == this.answer &&
          other.why == this.why &&
          other.source == this.source &&
          other.bookmarked == this.bookmarked &&
          other.hidden == this.hidden &&
          other.retired == this.retired);
}

class QuestionsCompanion extends UpdateCompanion<Question> {
  final Value<int> id;
  final Value<int?> bankId;
  final Value<String> subject;
  final Value<String> prompt;
  final Value<List<String>> options;
  final Value<int> answer;
  final Value<String> why;
  final Value<Source> source;
  final Value<bool> bookmarked;
  final Value<bool> hidden;
  final Value<bool> retired;
  const QuestionsCompanion({
    this.id = const Value.absent(),
    this.bankId = const Value.absent(),
    this.subject = const Value.absent(),
    this.prompt = const Value.absent(),
    this.options = const Value.absent(),
    this.answer = const Value.absent(),
    this.why = const Value.absent(),
    this.source = const Value.absent(),
    this.bookmarked = const Value.absent(),
    this.hidden = const Value.absent(),
    this.retired = const Value.absent(),
  });
  QuestionsCompanion.insert({
    this.id = const Value.absent(),
    this.bankId = const Value.absent(),
    required String subject,
    required String prompt,
    required List<String> options,
    required int answer,
    this.why = const Value.absent(),
    required Source source,
    this.bookmarked = const Value.absent(),
    this.hidden = const Value.absent(),
    this.retired = const Value.absent(),
  })  : subject = Value(subject),
        prompt = Value(prompt),
        options = Value(options),
        answer = Value(answer),
        source = Value(source);
  static Insertable<Question> custom({
    Expression<int>? id,
    Expression<int>? bankId,
    Expression<String>? subject,
    Expression<String>? prompt,
    Expression<String>? options,
    Expression<int>? answer,
    Expression<String>? why,
    Expression<int>? source,
    Expression<bool>? bookmarked,
    Expression<bool>? hidden,
    Expression<bool>? retired,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bankId != null) 'bank_id': bankId,
      if (subject != null) 'subject': subject,
      if (prompt != null) 'prompt': prompt,
      if (options != null) 'options': options,
      if (answer != null) 'answer': answer,
      if (why != null) 'why': why,
      if (source != null) 'source': source,
      if (bookmarked != null) 'bookmarked': bookmarked,
      if (hidden != null) 'hidden': hidden,
      if (retired != null) 'retired': retired,
    });
  }

  QuestionsCompanion copyWith(
      {Value<int>? id,
      Value<int?>? bankId,
      Value<String>? subject,
      Value<String>? prompt,
      Value<List<String>>? options,
      Value<int>? answer,
      Value<String>? why,
      Value<Source>? source,
      Value<bool>? bookmarked,
      Value<bool>? hidden,
      Value<bool>? retired}) {
    return QuestionsCompanion(
      id: id ?? this.id,
      bankId: bankId ?? this.bankId,
      subject: subject ?? this.subject,
      prompt: prompt ?? this.prompt,
      options: options ?? this.options,
      answer: answer ?? this.answer,
      why: why ?? this.why,
      source: source ?? this.source,
      bookmarked: bookmarked ?? this.bookmarked,
      hidden: hidden ?? this.hidden,
      retired: retired ?? this.retired,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (bankId.present) {
      map['bank_id'] = Variable<int>(bankId.value);
    }
    if (subject.present) {
      map['subject'] = Variable<String>(subject.value);
    }
    if (prompt.present) {
      map['prompt'] = Variable<String>(prompt.value);
    }
    if (options.present) {
      map['options'] = Variable<String>(
          $QuestionsTable.$converteroptions.toSql(options.value));
    }
    if (answer.present) {
      map['answer'] = Variable<int>(answer.value);
    }
    if (why.present) {
      map['why'] = Variable<String>(why.value);
    }
    if (source.present) {
      map['source'] =
          Variable<int>($QuestionsTable.$convertersource.toSql(source.value));
    }
    if (bookmarked.present) {
      map['bookmarked'] = Variable<bool>(bookmarked.value);
    }
    if (hidden.present) {
      map['hidden'] = Variable<bool>(hidden.value);
    }
    if (retired.present) {
      map['retired'] = Variable<bool>(retired.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuestionsCompanion(')
          ..write('id: $id, ')
          ..write('bankId: $bankId, ')
          ..write('subject: $subject, ')
          ..write('prompt: $prompt, ')
          ..write('options: $options, ')
          ..write('answer: $answer, ')
          ..write('why: $why, ')
          ..write('source: $source, ')
          ..write('bookmarked: $bookmarked, ')
          ..write('hidden: $hidden, ')
          ..write('retired: $retired')
          ..write(')'))
        .toString();
  }
}

class $ReviewCardsTable extends ReviewCards
    with TableInfo<$ReviewCardsTable, ReviewCard> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReviewCardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _questionIdMeta =
      const VerificationMeta('questionId');
  @override
  late final GeneratedColumn<int> questionId = GeneratedColumn<int>(
      'question_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _stepMeta = const VerificationMeta('step');
  @override
  late final GeneratedColumn<int> step = GeneratedColumn<int>(
      'step', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _dueMeta = const VerificationMeta('due');
  @override
  late final GeneratedColumn<String> due = GeneratedColumn<String>(
      'due', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [questionId, step, due];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'review_cards';
  @override
  VerificationContext validateIntegrity(Insertable<ReviewCard> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('question_id')) {
      context.handle(
          _questionIdMeta,
          questionId.isAcceptableOrUnknown(
              data['question_id']!, _questionIdMeta));
    }
    if (data.containsKey('step')) {
      context.handle(
          _stepMeta, step.isAcceptableOrUnknown(data['step']!, _stepMeta));
    } else if (isInserting) {
      context.missing(_stepMeta);
    }
    if (data.containsKey('due')) {
      context.handle(
          _dueMeta, due.isAcceptableOrUnknown(data['due']!, _dueMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {questionId};
  @override
  ReviewCard map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReviewCard(
      questionId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}question_id'])!,
      step: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}step'])!,
      due: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}due']),
    );
  }

  @override
  $ReviewCardsTable createAlias(String alias) {
    return $ReviewCardsTable(attachedDatabase, alias);
  }
}

class ReviewCard extends DataClass implements Insertable<ReviewCard> {
  final int questionId;
  final int step;

  /// yyyy-MM-dd, or null once the question is learned.
  final String? due;
  const ReviewCard({required this.questionId, required this.step, this.due});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['question_id'] = Variable<int>(questionId);
    map['step'] = Variable<int>(step);
    if (!nullToAbsent || due != null) {
      map['due'] = Variable<String>(due);
    }
    return map;
  }

  ReviewCardsCompanion toCompanion(bool nullToAbsent) {
    return ReviewCardsCompanion(
      questionId: Value(questionId),
      step: Value(step),
      due: due == null && nullToAbsent ? const Value.absent() : Value(due),
    );
  }

  factory ReviewCard.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReviewCard(
      questionId: serializer.fromJson<int>(json['questionId']),
      step: serializer.fromJson<int>(json['step']),
      due: serializer.fromJson<String?>(json['due']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'questionId': serializer.toJson<int>(questionId),
      'step': serializer.toJson<int>(step),
      'due': serializer.toJson<String?>(due),
    };
  }

  ReviewCard copyWith(
          {int? questionId,
          int? step,
          Value<String?> due = const Value.absent()}) =>
      ReviewCard(
        questionId: questionId ?? this.questionId,
        step: step ?? this.step,
        due: due.present ? due.value : this.due,
      );
  ReviewCard copyWithCompanion(ReviewCardsCompanion data) {
    return ReviewCard(
      questionId:
          data.questionId.present ? data.questionId.value : this.questionId,
      step: data.step.present ? data.step.value : this.step,
      due: data.due.present ? data.due.value : this.due,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReviewCard(')
          ..write('questionId: $questionId, ')
          ..write('step: $step, ')
          ..write('due: $due')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(questionId, step, due);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReviewCard &&
          other.questionId == this.questionId &&
          other.step == this.step &&
          other.due == this.due);
}

class ReviewCardsCompanion extends UpdateCompanion<ReviewCard> {
  final Value<int> questionId;
  final Value<int> step;
  final Value<String?> due;
  const ReviewCardsCompanion({
    this.questionId = const Value.absent(),
    this.step = const Value.absent(),
    this.due = const Value.absent(),
  });
  ReviewCardsCompanion.insert({
    this.questionId = const Value.absent(),
    required int step,
    this.due = const Value.absent(),
  }) : step = Value(step);
  static Insertable<ReviewCard> custom({
    Expression<int>? questionId,
    Expression<int>? step,
    Expression<String>? due,
  }) {
    return RawValuesInsertable({
      if (questionId != null) 'question_id': questionId,
      if (step != null) 'step': step,
      if (due != null) 'due': due,
    });
  }

  ReviewCardsCompanion copyWith(
      {Value<int>? questionId, Value<int>? step, Value<String?>? due}) {
    return ReviewCardsCompanion(
      questionId: questionId ?? this.questionId,
      step: step ?? this.step,
      due: due ?? this.due,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (questionId.present) {
      map['question_id'] = Variable<int>(questionId.value);
    }
    if (step.present) {
      map['step'] = Variable<int>(step.value);
    }
    if (due.present) {
      map['due'] = Variable<String>(due.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReviewCardsCompanion(')
          ..write('questionId: $questionId, ')
          ..write('step: $step, ')
          ..write('due: $due')
          ..write(')'))
        .toString();
  }
}

class $AnswersTable extends Answers with TableInfo<$AnswersTable, Answer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnswersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _questionIdMeta =
      const VerificationMeta('questionId');
  @override
  late final GeneratedColumn<int> questionId = GeneratedColumn<int>(
      'question_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _subjectMeta =
      const VerificationMeta('subject');
  @override
  late final GeneratedColumn<String> subject = GeneratedColumn<String>(
      'subject', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _chosenMeta = const VerificationMeta('chosen');
  @override
  late final GeneratedColumn<int> chosen = GeneratedColumn<int>(
      'chosen', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _correctMeta =
      const VerificationMeta('correct');
  @override
  late final GeneratedColumn<bool> correct = GeneratedColumn<bool>(
      'correct', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("correct" IN (0, 1))'));
  static const VerificationMeta _millisMeta = const VerificationMeta('millis');
  @override
  late final GeneratedColumn<int> millis = GeneratedColumn<int>(
      'millis', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
      'at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, questionId, subject, chosen, correct, millis, at];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'answers';
  @override
  VerificationContext validateIntegrity(Insertable<Answer> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('question_id')) {
      context.handle(
          _questionIdMeta,
          questionId.isAcceptableOrUnknown(
              data['question_id']!, _questionIdMeta));
    } else if (isInserting) {
      context.missing(_questionIdMeta);
    }
    if (data.containsKey('subject')) {
      context.handle(_subjectMeta,
          subject.isAcceptableOrUnknown(data['subject']!, _subjectMeta));
    } else if (isInserting) {
      context.missing(_subjectMeta);
    }
    if (data.containsKey('chosen')) {
      context.handle(_chosenMeta,
          chosen.isAcceptableOrUnknown(data['chosen']!, _chosenMeta));
    }
    if (data.containsKey('correct')) {
      context.handle(_correctMeta,
          correct.isAcceptableOrUnknown(data['correct']!, _correctMeta));
    } else if (isInserting) {
      context.missing(_correctMeta);
    }
    if (data.containsKey('millis')) {
      context.handle(_millisMeta,
          millis.isAcceptableOrUnknown(data['millis']!, _millisMeta));
    } else if (isInserting) {
      context.missing(_millisMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Answer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Answer(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      questionId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}question_id'])!,
      subject: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}subject'])!,
      chosen: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}chosen']),
      correct: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}correct'])!,
      millis: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}millis'])!,
      at: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}at'])!,
    );
  }

  @override
  $AnswersTable createAlias(String alias) {
    return $AnswersTable(attachedDatabase, alias);
  }
}

class Answer extends DataClass implements Insertable<Answer> {
  final int id;
  final int questionId;
  final String subject;

  /// Index into the question's options; null when time ran out.
  final int? chosen;
  final bool correct;
  final int millis;
  final DateTime at;
  const Answer(
      {required this.id,
      required this.questionId,
      required this.subject,
      this.chosen,
      required this.correct,
      required this.millis,
      required this.at});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['question_id'] = Variable<int>(questionId);
    map['subject'] = Variable<String>(subject);
    if (!nullToAbsent || chosen != null) {
      map['chosen'] = Variable<int>(chosen);
    }
    map['correct'] = Variable<bool>(correct);
    map['millis'] = Variable<int>(millis);
    map['at'] = Variable<DateTime>(at);
    return map;
  }

  AnswersCompanion toCompanion(bool nullToAbsent) {
    return AnswersCompanion(
      id: Value(id),
      questionId: Value(questionId),
      subject: Value(subject),
      chosen:
          chosen == null && nullToAbsent ? const Value.absent() : Value(chosen),
      correct: Value(correct),
      millis: Value(millis),
      at: Value(at),
    );
  }

  factory Answer.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Answer(
      id: serializer.fromJson<int>(json['id']),
      questionId: serializer.fromJson<int>(json['questionId']),
      subject: serializer.fromJson<String>(json['subject']),
      chosen: serializer.fromJson<int?>(json['chosen']),
      correct: serializer.fromJson<bool>(json['correct']),
      millis: serializer.fromJson<int>(json['millis']),
      at: serializer.fromJson<DateTime>(json['at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'questionId': serializer.toJson<int>(questionId),
      'subject': serializer.toJson<String>(subject),
      'chosen': serializer.toJson<int?>(chosen),
      'correct': serializer.toJson<bool>(correct),
      'millis': serializer.toJson<int>(millis),
      'at': serializer.toJson<DateTime>(at),
    };
  }

  Answer copyWith(
          {int? id,
          int? questionId,
          String? subject,
          Value<int?> chosen = const Value.absent(),
          bool? correct,
          int? millis,
          DateTime? at}) =>
      Answer(
        id: id ?? this.id,
        questionId: questionId ?? this.questionId,
        subject: subject ?? this.subject,
        chosen: chosen.present ? chosen.value : this.chosen,
        correct: correct ?? this.correct,
        millis: millis ?? this.millis,
        at: at ?? this.at,
      );
  Answer copyWithCompanion(AnswersCompanion data) {
    return Answer(
      id: data.id.present ? data.id.value : this.id,
      questionId:
          data.questionId.present ? data.questionId.value : this.questionId,
      subject: data.subject.present ? data.subject.value : this.subject,
      chosen: data.chosen.present ? data.chosen.value : this.chosen,
      correct: data.correct.present ? data.correct.value : this.correct,
      millis: data.millis.present ? data.millis.value : this.millis,
      at: data.at.present ? data.at.value : this.at,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Answer(')
          ..write('id: $id, ')
          ..write('questionId: $questionId, ')
          ..write('subject: $subject, ')
          ..write('chosen: $chosen, ')
          ..write('correct: $correct, ')
          ..write('millis: $millis, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, questionId, subject, chosen, correct, millis, at);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Answer &&
          other.id == this.id &&
          other.questionId == this.questionId &&
          other.subject == this.subject &&
          other.chosen == this.chosen &&
          other.correct == this.correct &&
          other.millis == this.millis &&
          other.at == this.at);
}

class AnswersCompanion extends UpdateCompanion<Answer> {
  final Value<int> id;
  final Value<int> questionId;
  final Value<String> subject;
  final Value<int?> chosen;
  final Value<bool> correct;
  final Value<int> millis;
  final Value<DateTime> at;
  const AnswersCompanion({
    this.id = const Value.absent(),
    this.questionId = const Value.absent(),
    this.subject = const Value.absent(),
    this.chosen = const Value.absent(),
    this.correct = const Value.absent(),
    this.millis = const Value.absent(),
    this.at = const Value.absent(),
  });
  AnswersCompanion.insert({
    this.id = const Value.absent(),
    required int questionId,
    required String subject,
    this.chosen = const Value.absent(),
    required bool correct,
    required int millis,
    required DateTime at,
  })  : questionId = Value(questionId),
        subject = Value(subject),
        correct = Value(correct),
        millis = Value(millis),
        at = Value(at);
  static Insertable<Answer> custom({
    Expression<int>? id,
    Expression<int>? questionId,
    Expression<String>? subject,
    Expression<int>? chosen,
    Expression<bool>? correct,
    Expression<int>? millis,
    Expression<DateTime>? at,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (questionId != null) 'question_id': questionId,
      if (subject != null) 'subject': subject,
      if (chosen != null) 'chosen': chosen,
      if (correct != null) 'correct': correct,
      if (millis != null) 'millis': millis,
      if (at != null) 'at': at,
    });
  }

  AnswersCompanion copyWith(
      {Value<int>? id,
      Value<int>? questionId,
      Value<String>? subject,
      Value<int?>? chosen,
      Value<bool>? correct,
      Value<int>? millis,
      Value<DateTime>? at}) {
    return AnswersCompanion(
      id: id ?? this.id,
      questionId: questionId ?? this.questionId,
      subject: subject ?? this.subject,
      chosen: chosen ?? this.chosen,
      correct: correct ?? this.correct,
      millis: millis ?? this.millis,
      at: at ?? this.at,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (questionId.present) {
      map['question_id'] = Variable<int>(questionId.value);
    }
    if (subject.present) {
      map['subject'] = Variable<String>(subject.value);
    }
    if (chosen.present) {
      map['chosen'] = Variable<int>(chosen.value);
    }
    if (correct.present) {
      map['correct'] = Variable<bool>(correct.value);
    }
    if (millis.present) {
      map['millis'] = Variable<int>(millis.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnswersCompanion(')
          ..write('id: $id, ')
          ..write('questionId: $questionId, ')
          ..write('subject: $subject, ')
          ..write('chosen: $chosen, ')
          ..write('correct: $correct, ')
          ..write('millis: $millis, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }
}

class $DayLogsTable extends DayLogs with TableInfo<$DayLogsTable, DayLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DayLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
      'day', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _answeredMeta =
      const VerificationMeta('answered');
  @override
  late final GeneratedColumn<int> answered = GeneratedColumn<int>(
      'answered', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _correctMeta =
      const VerificationMeta('correct');
  @override
  late final GeneratedColumn<int> correct = GeneratedColumn<int>(
      'correct', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _xpMeta = const VerificationMeta('xp');
  @override
  late final GeneratedColumn<int> xp = GeneratedColumn<int>(
      'xp', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _doneMeta = const VerificationMeta('done');
  @override
  late final GeneratedColumn<bool> done = GeneratedColumn<bool>(
      'done', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("done" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _dailyQuizMeta =
      const VerificationMeta('dailyQuiz');
  @override
  late final GeneratedColumn<bool> dailyQuiz = GeneratedColumn<bool>(
      'daily_quiz', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("daily_quiz" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _frozenMeta = const VerificationMeta('frozen');
  @override
  late final GeneratedColumn<bool> frozen = GeneratedColumn<bool>(
      'frozen', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("frozen" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns =>
      [day, answered, correct, xp, done, dailyQuiz, frozen];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'day_logs';
  @override
  VerificationContext validateIntegrity(Insertable<DayLog> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day')) {
      context.handle(
          _dayMeta, day.isAcceptableOrUnknown(data['day']!, _dayMeta));
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('answered')) {
      context.handle(_answeredMeta,
          answered.isAcceptableOrUnknown(data['answered']!, _answeredMeta));
    }
    if (data.containsKey('correct')) {
      context.handle(_correctMeta,
          correct.isAcceptableOrUnknown(data['correct']!, _correctMeta));
    }
    if (data.containsKey('xp')) {
      context.handle(_xpMeta, xp.isAcceptableOrUnknown(data['xp']!, _xpMeta));
    }
    if (data.containsKey('done')) {
      context.handle(
          _doneMeta, done.isAcceptableOrUnknown(data['done']!, _doneMeta));
    }
    if (data.containsKey('daily_quiz')) {
      context.handle(_dailyQuizMeta,
          dailyQuiz.isAcceptableOrUnknown(data['daily_quiz']!, _dailyQuizMeta));
    }
    if (data.containsKey('frozen')) {
      context.handle(_frozenMeta,
          frozen.isAcceptableOrUnknown(data['frozen']!, _frozenMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {day};
  @override
  DayLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DayLog(
      day: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}day'])!,
      answered: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}answered'])!,
      correct: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}correct'])!,
      xp: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}xp'])!,
      done: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}done'])!,
      dailyQuiz: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}daily_quiz'])!,
      frozen: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}frozen'])!,
    );
  }

  @override
  $DayLogsTable createAlias(String alias) {
    return $DayLogsTable(attachedDatabase, alias);
  }
}

class DayLog extends DataClass implements Insertable<DayLog> {
  final String day;
  final int answered;
  final int correct;
  final int xp;

  /// The daily goal was reached or the daily quiz was finished.
  final bool done;
  final bool dailyQuiz;

  /// A missed day that a streak freeze covered.
  final bool frozen;
  const DayLog(
      {required this.day,
      required this.answered,
      required this.correct,
      required this.xp,
      required this.done,
      required this.dailyQuiz,
      required this.frozen});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    map['answered'] = Variable<int>(answered);
    map['correct'] = Variable<int>(correct);
    map['xp'] = Variable<int>(xp);
    map['done'] = Variable<bool>(done);
    map['daily_quiz'] = Variable<bool>(dailyQuiz);
    map['frozen'] = Variable<bool>(frozen);
    return map;
  }

  DayLogsCompanion toCompanion(bool nullToAbsent) {
    return DayLogsCompanion(
      day: Value(day),
      answered: Value(answered),
      correct: Value(correct),
      xp: Value(xp),
      done: Value(done),
      dailyQuiz: Value(dailyQuiz),
      frozen: Value(frozen),
    );
  }

  factory DayLog.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DayLog(
      day: serializer.fromJson<String>(json['day']),
      answered: serializer.fromJson<int>(json['answered']),
      correct: serializer.fromJson<int>(json['correct']),
      xp: serializer.fromJson<int>(json['xp']),
      done: serializer.fromJson<bool>(json['done']),
      dailyQuiz: serializer.fromJson<bool>(json['dailyQuiz']),
      frozen: serializer.fromJson<bool>(json['frozen']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'answered': serializer.toJson<int>(answered),
      'correct': serializer.toJson<int>(correct),
      'xp': serializer.toJson<int>(xp),
      'done': serializer.toJson<bool>(done),
      'dailyQuiz': serializer.toJson<bool>(dailyQuiz),
      'frozen': serializer.toJson<bool>(frozen),
    };
  }

  DayLog copyWith(
          {String? day,
          int? answered,
          int? correct,
          int? xp,
          bool? done,
          bool? dailyQuiz,
          bool? frozen}) =>
      DayLog(
        day: day ?? this.day,
        answered: answered ?? this.answered,
        correct: correct ?? this.correct,
        xp: xp ?? this.xp,
        done: done ?? this.done,
        dailyQuiz: dailyQuiz ?? this.dailyQuiz,
        frozen: frozen ?? this.frozen,
      );
  DayLog copyWithCompanion(DayLogsCompanion data) {
    return DayLog(
      day: data.day.present ? data.day.value : this.day,
      answered: data.answered.present ? data.answered.value : this.answered,
      correct: data.correct.present ? data.correct.value : this.correct,
      xp: data.xp.present ? data.xp.value : this.xp,
      done: data.done.present ? data.done.value : this.done,
      dailyQuiz: data.dailyQuiz.present ? data.dailyQuiz.value : this.dailyQuiz,
      frozen: data.frozen.present ? data.frozen.value : this.frozen,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DayLog(')
          ..write('day: $day, ')
          ..write('answered: $answered, ')
          ..write('correct: $correct, ')
          ..write('xp: $xp, ')
          ..write('done: $done, ')
          ..write('dailyQuiz: $dailyQuiz, ')
          ..write('frozen: $frozen')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(day, answered, correct, xp, done, dailyQuiz, frozen);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DayLog &&
          other.day == this.day &&
          other.answered == this.answered &&
          other.correct == this.correct &&
          other.xp == this.xp &&
          other.done == this.done &&
          other.dailyQuiz == this.dailyQuiz &&
          other.frozen == this.frozen);
}

class DayLogsCompanion extends UpdateCompanion<DayLog> {
  final Value<String> day;
  final Value<int> answered;
  final Value<int> correct;
  final Value<int> xp;
  final Value<bool> done;
  final Value<bool> dailyQuiz;
  final Value<bool> frozen;
  final Value<int> rowid;
  const DayLogsCompanion({
    this.day = const Value.absent(),
    this.answered = const Value.absent(),
    this.correct = const Value.absent(),
    this.xp = const Value.absent(),
    this.done = const Value.absent(),
    this.dailyQuiz = const Value.absent(),
    this.frozen = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DayLogsCompanion.insert({
    required String day,
    this.answered = const Value.absent(),
    this.correct = const Value.absent(),
    this.xp = const Value.absent(),
    this.done = const Value.absent(),
    this.dailyQuiz = const Value.absent(),
    this.frozen = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : day = Value(day);
  static Insertable<DayLog> custom({
    Expression<String>? day,
    Expression<int>? answered,
    Expression<int>? correct,
    Expression<int>? xp,
    Expression<bool>? done,
    Expression<bool>? dailyQuiz,
    Expression<bool>? frozen,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (answered != null) 'answered': answered,
      if (correct != null) 'correct': correct,
      if (xp != null) 'xp': xp,
      if (done != null) 'done': done,
      if (dailyQuiz != null) 'daily_quiz': dailyQuiz,
      if (frozen != null) 'frozen': frozen,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DayLogsCompanion copyWith(
      {Value<String>? day,
      Value<int>? answered,
      Value<int>? correct,
      Value<int>? xp,
      Value<bool>? done,
      Value<bool>? dailyQuiz,
      Value<bool>? frozen,
      Value<int>? rowid}) {
    return DayLogsCompanion(
      day: day ?? this.day,
      answered: answered ?? this.answered,
      correct: correct ?? this.correct,
      xp: xp ?? this.xp,
      done: done ?? this.done,
      dailyQuiz: dailyQuiz ?? this.dailyQuiz,
      frozen: frozen ?? this.frozen,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (answered.present) {
      map['answered'] = Variable<int>(answered.value);
    }
    if (correct.present) {
      map['correct'] = Variable<int>(correct.value);
    }
    if (xp.present) {
      map['xp'] = Variable<int>(xp.value);
    }
    if (done.present) {
      map['done'] = Variable<bool>(done.value);
    }
    if (dailyQuiz.present) {
      map['daily_quiz'] = Variable<bool>(dailyQuiz.value);
    }
    if (frozen.present) {
      map['frozen'] = Variable<bool>(frozen.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DayLogsCompanion(')
          ..write('day: $day, ')
          ..write('answered: $answered, ')
          ..write('correct: $correct, ')
          ..write('xp: $xp, ')
          ..write('done: $done, ')
          ..write('dailyQuiz: $dailyQuiz, ')
          ..write('frozen: $frozen, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
      'key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
      'value', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(Insertable<Setting> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
          _keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
          _valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      key: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      value: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}value'])!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final String key;
  final String value;
  const Setting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(
      key: Value(key),
      value: Value(value),
    );
  }

  factory Setting.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  Setting copyWith({String? key, String? value}) => Setting(
        key: key ?? this.key,
        value: value ?? this.value,
      );
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setting && other.key == this.key && other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  })  : key = Value(key),
        value = Value(value);
  static Insertable<Setting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith(
      {Value<String>? key, Value<String>? value, Value<int>? rowid}) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $QuestionsTable questions = $QuestionsTable(this);
  late final $ReviewCardsTable reviewCards = $ReviewCardsTable(this);
  late final $AnswersTable answers = $AnswersTable(this);
  late final $DayLogsTable dayLogs = $DayLogsTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities =>
      [questions, reviewCards, answers, dayLogs, settings];
}

typedef $$QuestionsTableCreateCompanionBuilder = QuestionsCompanion Function({
  Value<int> id,
  Value<int?> bankId,
  required String subject,
  required String prompt,
  required List<String> options,
  required int answer,
  Value<String> why,
  required Source source,
  Value<bool> bookmarked,
  Value<bool> hidden,
  Value<bool> retired,
});
typedef $$QuestionsTableUpdateCompanionBuilder = QuestionsCompanion Function({
  Value<int> id,
  Value<int?> bankId,
  Value<String> subject,
  Value<String> prompt,
  Value<List<String>> options,
  Value<int> answer,
  Value<String> why,
  Value<Source> source,
  Value<bool> bookmarked,
  Value<bool> hidden,
  Value<bool> retired,
});

class $$QuestionsTableFilterComposer
    extends Composer<_$AppDatabase, $QuestionsTable> {
  $$QuestionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get bankId => $composableBuilder(
      column: $table.bankId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get subject => $composableBuilder(
      column: $table.subject, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get prompt => $composableBuilder(
      column: $table.prompt, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
      get options => $composableBuilder(
          column: $table.options,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get answer => $composableBuilder(
      column: $table.answer, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get why => $composableBuilder(
      column: $table.why, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Source, Source, int> get source =>
      $composableBuilder(
          column: $table.source,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<bool> get bookmarked => $composableBuilder(
      column: $table.bookmarked, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get hidden => $composableBuilder(
      column: $table.hidden, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get retired => $composableBuilder(
      column: $table.retired, builder: (column) => ColumnFilters(column));
}

class $$QuestionsTableOrderingComposer
    extends Composer<_$AppDatabase, $QuestionsTable> {
  $$QuestionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get bankId => $composableBuilder(
      column: $table.bankId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get subject => $composableBuilder(
      column: $table.subject, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get prompt => $composableBuilder(
      column: $table.prompt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get options => $composableBuilder(
      column: $table.options, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get answer => $composableBuilder(
      column: $table.answer, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get why => $composableBuilder(
      column: $table.why, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get bookmarked => $composableBuilder(
      column: $table.bookmarked, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get hidden => $composableBuilder(
      column: $table.hidden, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get retired => $composableBuilder(
      column: $table.retired, builder: (column) => ColumnOrderings(column));
}

class $$QuestionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $QuestionsTable> {
  $$QuestionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get bankId =>
      $composableBuilder(column: $table.bankId, builder: (column) => column);

  GeneratedColumn<String> get subject =>
      $composableBuilder(column: $table.subject, builder: (column) => column);

  GeneratedColumn<String> get prompt =>
      $composableBuilder(column: $table.prompt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get options =>
      $composableBuilder(column: $table.options, builder: (column) => column);

  GeneratedColumn<int> get answer =>
      $composableBuilder(column: $table.answer, builder: (column) => column);

  GeneratedColumn<String> get why =>
      $composableBuilder(column: $table.why, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Source, int> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<bool> get bookmarked => $composableBuilder(
      column: $table.bookmarked, builder: (column) => column);

  GeneratedColumn<bool> get hidden =>
      $composableBuilder(column: $table.hidden, builder: (column) => column);

  GeneratedColumn<bool> get retired =>
      $composableBuilder(column: $table.retired, builder: (column) => column);
}

class $$QuestionsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $QuestionsTable,
    Question,
    $$QuestionsTableFilterComposer,
    $$QuestionsTableOrderingComposer,
    $$QuestionsTableAnnotationComposer,
    $$QuestionsTableCreateCompanionBuilder,
    $$QuestionsTableUpdateCompanionBuilder,
    (Question, BaseReferences<_$AppDatabase, $QuestionsTable, Question>),
    Question,
    PrefetchHooks Function()> {
  $$QuestionsTableTableManager(_$AppDatabase db, $QuestionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuestionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuestionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuestionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int?> bankId = const Value.absent(),
            Value<String> subject = const Value.absent(),
            Value<String> prompt = const Value.absent(),
            Value<List<String>> options = const Value.absent(),
            Value<int> answer = const Value.absent(),
            Value<String> why = const Value.absent(),
            Value<Source> source = const Value.absent(),
            Value<bool> bookmarked = const Value.absent(),
            Value<bool> hidden = const Value.absent(),
            Value<bool> retired = const Value.absent(),
          }) =>
              QuestionsCompanion(
            id: id,
            bankId: bankId,
            subject: subject,
            prompt: prompt,
            options: options,
            answer: answer,
            why: why,
            source: source,
            bookmarked: bookmarked,
            hidden: hidden,
            retired: retired,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int?> bankId = const Value.absent(),
            required String subject,
            required String prompt,
            required List<String> options,
            required int answer,
            Value<String> why = const Value.absent(),
            required Source source,
            Value<bool> bookmarked = const Value.absent(),
            Value<bool> hidden = const Value.absent(),
            Value<bool> retired = const Value.absent(),
          }) =>
              QuestionsCompanion.insert(
            id: id,
            bankId: bankId,
            subject: subject,
            prompt: prompt,
            options: options,
            answer: answer,
            why: why,
            source: source,
            bookmarked: bookmarked,
            hidden: hidden,
            retired: retired,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$QuestionsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $QuestionsTable,
    Question,
    $$QuestionsTableFilterComposer,
    $$QuestionsTableOrderingComposer,
    $$QuestionsTableAnnotationComposer,
    $$QuestionsTableCreateCompanionBuilder,
    $$QuestionsTableUpdateCompanionBuilder,
    (Question, BaseReferences<_$AppDatabase, $QuestionsTable, Question>),
    Question,
    PrefetchHooks Function()>;
typedef $$ReviewCardsTableCreateCompanionBuilder = ReviewCardsCompanion
    Function({
  Value<int> questionId,
  required int step,
  Value<String?> due,
});
typedef $$ReviewCardsTableUpdateCompanionBuilder = ReviewCardsCompanion
    Function({
  Value<int> questionId,
  Value<int> step,
  Value<String?> due,
});

class $$ReviewCardsTableFilterComposer
    extends Composer<_$AppDatabase, $ReviewCardsTable> {
  $$ReviewCardsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get questionId => $composableBuilder(
      column: $table.questionId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get step => $composableBuilder(
      column: $table.step, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get due => $composableBuilder(
      column: $table.due, builder: (column) => ColumnFilters(column));
}

class $$ReviewCardsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReviewCardsTable> {
  $$ReviewCardsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get questionId => $composableBuilder(
      column: $table.questionId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get step => $composableBuilder(
      column: $table.step, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get due => $composableBuilder(
      column: $table.due, builder: (column) => ColumnOrderings(column));
}

class $$ReviewCardsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReviewCardsTable> {
  $$ReviewCardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get questionId => $composableBuilder(
      column: $table.questionId, builder: (column) => column);

  GeneratedColumn<int> get step =>
      $composableBuilder(column: $table.step, builder: (column) => column);

  GeneratedColumn<String> get due =>
      $composableBuilder(column: $table.due, builder: (column) => column);
}

class $$ReviewCardsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ReviewCardsTable,
    ReviewCard,
    $$ReviewCardsTableFilterComposer,
    $$ReviewCardsTableOrderingComposer,
    $$ReviewCardsTableAnnotationComposer,
    $$ReviewCardsTableCreateCompanionBuilder,
    $$ReviewCardsTableUpdateCompanionBuilder,
    (ReviewCard, BaseReferences<_$AppDatabase, $ReviewCardsTable, ReviewCard>),
    ReviewCard,
    PrefetchHooks Function()> {
  $$ReviewCardsTableTableManager(_$AppDatabase db, $ReviewCardsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReviewCardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReviewCardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReviewCardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> questionId = const Value.absent(),
            Value<int> step = const Value.absent(),
            Value<String?> due = const Value.absent(),
          }) =>
              ReviewCardsCompanion(
            questionId: questionId,
            step: step,
            due: due,
          ),
          createCompanionCallback: ({
            Value<int> questionId = const Value.absent(),
            required int step,
            Value<String?> due = const Value.absent(),
          }) =>
              ReviewCardsCompanion.insert(
            questionId: questionId,
            step: step,
            due: due,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ReviewCardsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ReviewCardsTable,
    ReviewCard,
    $$ReviewCardsTableFilterComposer,
    $$ReviewCardsTableOrderingComposer,
    $$ReviewCardsTableAnnotationComposer,
    $$ReviewCardsTableCreateCompanionBuilder,
    $$ReviewCardsTableUpdateCompanionBuilder,
    (ReviewCard, BaseReferences<_$AppDatabase, $ReviewCardsTable, ReviewCard>),
    ReviewCard,
    PrefetchHooks Function()>;
typedef $$AnswersTableCreateCompanionBuilder = AnswersCompanion Function({
  Value<int> id,
  required int questionId,
  required String subject,
  Value<int?> chosen,
  required bool correct,
  required int millis,
  required DateTime at,
});
typedef $$AnswersTableUpdateCompanionBuilder = AnswersCompanion Function({
  Value<int> id,
  Value<int> questionId,
  Value<String> subject,
  Value<int?> chosen,
  Value<bool> correct,
  Value<int> millis,
  Value<DateTime> at,
});

class $$AnswersTableFilterComposer
    extends Composer<_$AppDatabase, $AnswersTable> {
  $$AnswersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get questionId => $composableBuilder(
      column: $table.questionId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get subject => $composableBuilder(
      column: $table.subject, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get chosen => $composableBuilder(
      column: $table.chosen, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get correct => $composableBuilder(
      column: $table.correct, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get millis => $composableBuilder(
      column: $table.millis, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get at => $composableBuilder(
      column: $table.at, builder: (column) => ColumnFilters(column));
}

class $$AnswersTableOrderingComposer
    extends Composer<_$AppDatabase, $AnswersTable> {
  $$AnswersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get questionId => $composableBuilder(
      column: $table.questionId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get subject => $composableBuilder(
      column: $table.subject, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get chosen => $composableBuilder(
      column: $table.chosen, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get correct => $composableBuilder(
      column: $table.correct, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get millis => $composableBuilder(
      column: $table.millis, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get at => $composableBuilder(
      column: $table.at, builder: (column) => ColumnOrderings(column));
}

class $$AnswersTableAnnotationComposer
    extends Composer<_$AppDatabase, $AnswersTable> {
  $$AnswersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get questionId => $composableBuilder(
      column: $table.questionId, builder: (column) => column);

  GeneratedColumn<String> get subject =>
      $composableBuilder(column: $table.subject, builder: (column) => column);

  GeneratedColumn<int> get chosen =>
      $composableBuilder(column: $table.chosen, builder: (column) => column);

  GeneratedColumn<bool> get correct =>
      $composableBuilder(column: $table.correct, builder: (column) => column);

  GeneratedColumn<int> get millis =>
      $composableBuilder(column: $table.millis, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);
}

class $$AnswersTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AnswersTable,
    Answer,
    $$AnswersTableFilterComposer,
    $$AnswersTableOrderingComposer,
    $$AnswersTableAnnotationComposer,
    $$AnswersTableCreateCompanionBuilder,
    $$AnswersTableUpdateCompanionBuilder,
    (Answer, BaseReferences<_$AppDatabase, $AnswersTable, Answer>),
    Answer,
    PrefetchHooks Function()> {
  $$AnswersTableTableManager(_$AppDatabase db, $AnswersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AnswersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AnswersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AnswersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> questionId = const Value.absent(),
            Value<String> subject = const Value.absent(),
            Value<int?> chosen = const Value.absent(),
            Value<bool> correct = const Value.absent(),
            Value<int> millis = const Value.absent(),
            Value<DateTime> at = const Value.absent(),
          }) =>
              AnswersCompanion(
            id: id,
            questionId: questionId,
            subject: subject,
            chosen: chosen,
            correct: correct,
            millis: millis,
            at: at,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int questionId,
            required String subject,
            Value<int?> chosen = const Value.absent(),
            required bool correct,
            required int millis,
            required DateTime at,
          }) =>
              AnswersCompanion.insert(
            id: id,
            questionId: questionId,
            subject: subject,
            chosen: chosen,
            correct: correct,
            millis: millis,
            at: at,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AnswersTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AnswersTable,
    Answer,
    $$AnswersTableFilterComposer,
    $$AnswersTableOrderingComposer,
    $$AnswersTableAnnotationComposer,
    $$AnswersTableCreateCompanionBuilder,
    $$AnswersTableUpdateCompanionBuilder,
    (Answer, BaseReferences<_$AppDatabase, $AnswersTable, Answer>),
    Answer,
    PrefetchHooks Function()>;
typedef $$DayLogsTableCreateCompanionBuilder = DayLogsCompanion Function({
  required String day,
  Value<int> answered,
  Value<int> correct,
  Value<int> xp,
  Value<bool> done,
  Value<bool> dailyQuiz,
  Value<bool> frozen,
  Value<int> rowid,
});
typedef $$DayLogsTableUpdateCompanionBuilder = DayLogsCompanion Function({
  Value<String> day,
  Value<int> answered,
  Value<int> correct,
  Value<int> xp,
  Value<bool> done,
  Value<bool> dailyQuiz,
  Value<bool> frozen,
  Value<int> rowid,
});

class $$DayLogsTableFilterComposer
    extends Composer<_$AppDatabase, $DayLogsTable> {
  $$DayLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(
      column: $table.day, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get answered => $composableBuilder(
      column: $table.answered, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get correct => $composableBuilder(
      column: $table.correct, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get xp => $composableBuilder(
      column: $table.xp, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get done => $composableBuilder(
      column: $table.done, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get dailyQuiz => $composableBuilder(
      column: $table.dailyQuiz, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get frozen => $composableBuilder(
      column: $table.frozen, builder: (column) => ColumnFilters(column));
}

class $$DayLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $DayLogsTable> {
  $$DayLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day => $composableBuilder(
      column: $table.day, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get answered => $composableBuilder(
      column: $table.answered, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get correct => $composableBuilder(
      column: $table.correct, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get xp => $composableBuilder(
      column: $table.xp, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get done => $composableBuilder(
      column: $table.done, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get dailyQuiz => $composableBuilder(
      column: $table.dailyQuiz, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get frozen => $composableBuilder(
      column: $table.frozen, builder: (column) => ColumnOrderings(column));
}

class $$DayLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DayLogsTable> {
  $$DayLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get answered =>
      $composableBuilder(column: $table.answered, builder: (column) => column);

  GeneratedColumn<int> get correct =>
      $composableBuilder(column: $table.correct, builder: (column) => column);

  GeneratedColumn<int> get xp =>
      $composableBuilder(column: $table.xp, builder: (column) => column);

  GeneratedColumn<bool> get done =>
      $composableBuilder(column: $table.done, builder: (column) => column);

  GeneratedColumn<bool> get dailyQuiz =>
      $composableBuilder(column: $table.dailyQuiz, builder: (column) => column);

  GeneratedColumn<bool> get frozen =>
      $composableBuilder(column: $table.frozen, builder: (column) => column);
}

class $$DayLogsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $DayLogsTable,
    DayLog,
    $$DayLogsTableFilterComposer,
    $$DayLogsTableOrderingComposer,
    $$DayLogsTableAnnotationComposer,
    $$DayLogsTableCreateCompanionBuilder,
    $$DayLogsTableUpdateCompanionBuilder,
    (DayLog, BaseReferences<_$AppDatabase, $DayLogsTable, DayLog>),
    DayLog,
    PrefetchHooks Function()> {
  $$DayLogsTableTableManager(_$AppDatabase db, $DayLogsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DayLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DayLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DayLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> day = const Value.absent(),
            Value<int> answered = const Value.absent(),
            Value<int> correct = const Value.absent(),
            Value<int> xp = const Value.absent(),
            Value<bool> done = const Value.absent(),
            Value<bool> dailyQuiz = const Value.absent(),
            Value<bool> frozen = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              DayLogsCompanion(
            day: day,
            answered: answered,
            correct: correct,
            xp: xp,
            done: done,
            dailyQuiz: dailyQuiz,
            frozen: frozen,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String day,
            Value<int> answered = const Value.absent(),
            Value<int> correct = const Value.absent(),
            Value<int> xp = const Value.absent(),
            Value<bool> done = const Value.absent(),
            Value<bool> dailyQuiz = const Value.absent(),
            Value<bool> frozen = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              DayLogsCompanion.insert(
            day: day,
            answered: answered,
            correct: correct,
            xp: xp,
            done: done,
            dailyQuiz: dailyQuiz,
            frozen: frozen,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$DayLogsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $DayLogsTable,
    DayLog,
    $$DayLogsTableFilterComposer,
    $$DayLogsTableOrderingComposer,
    $$DayLogsTableAnnotationComposer,
    $$DayLogsTableCreateCompanionBuilder,
    $$DayLogsTableUpdateCompanionBuilder,
    (DayLog, BaseReferences<_$AppDatabase, $DayLogsTable, DayLog>),
    DayLog,
    PrefetchHooks Function()>;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnFilters(column));
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnOrderings(column));
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SettingsTable,
    Setting,
    $$SettingsTableFilterComposer,
    $$SettingsTableOrderingComposer,
    $$SettingsTableAnnotationComposer,
    $$SettingsTableCreateCompanionBuilder,
    $$SettingsTableUpdateCompanionBuilder,
    (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
    Setting,
    PrefetchHooks Function()> {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SettingsCompanion(
            key: key,
            value: value,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) =>
              SettingsCompanion.insert(
            key: key,
            value: value,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SettingsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SettingsTable,
    Setting,
    $$SettingsTableFilterComposer,
    $$SettingsTableOrderingComposer,
    $$SettingsTableAnnotationComposer,
    $$SettingsTableCreateCompanionBuilder,
    $$SettingsTableUpdateCompanionBuilder,
    (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
    Setting,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$QuestionsTableTableManager get questions =>
      $$QuestionsTableTableManager(_db, _db.questions);
  $$ReviewCardsTableTableManager get reviewCards =>
      $$ReviewCardsTableTableManager(_db, _db.reviewCards);
  $$AnswersTableTableManager get answers =>
      $$AnswersTableTableManager(_db, _db.answers);
  $$DayLogsTableTableManager get dayLogs =>
      $$DayLogsTableTableManager(_db, _db.dayLogs);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
}
