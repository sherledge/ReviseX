import 'dart:ffi' show DynamicLibrary;
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:ReviseX/data/database.dart';
import 'package:ReviseX/logic/days.dart';
import 'package:ReviseX/logic/draft.dart';
import 'package:ReviseX/main.dart';
import 'package:ReviseX/screens/launch.dart' show resumeQuiz;
import 'package:ReviseX/store.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/open.dart';

/// Walks through the app like a user, on a small phone, in both themes and
/// with large text. Set SHOTS to a folder to also save a picture of each page.
final shots = Platform.environment['SHOTS'];

Future<void> loadFonts() async {
  Future<void> add(String family, List<String> files) async {
    final l = FontLoader(family);
    for (final f in files) {
      l.addFont(File(f).readAsBytes().then((b) => ByteData.sublistView(b)));
    }
    await l.load();
  }

  const f = 'assets/fonts';
  await add('DMSans', ['$f/DMSans_36pt-Regular.ttf', '$f/DMSans_36pt-Medium.ttf', '$f/DMSans_18pt-Bold.ttf', '$f/DMSans_18pt-Black.ttf']);
  await add('AnonymousPro', ['$f/AnonymousPro-Regular.ttf', '$f/AnonymousPro-Bold.ttf']);
  final root = Platform.environment['FLUTTER_ROOT'];
  final icons = File('$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (root != null && icons.existsSync()) await add('MaterialIcons', [icons.path]);
}

class Walk {
  final WidgetTester t;
  final String name;
  final Store store;
  DateTime now;
  int _n = 0;
  Walk(this.t, this.name, this.store, this.now);

  Future<void> settle() async {
    // Lets the database finish, then the animations.
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
    for (var i = 0; i < 8; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tap(Object what) async {
    final f = what is Finder ? what : find.text('$what');
    if (f.evaluate().isEmpty) {
      await t.scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).last);
    }
    await t.ensureVisible(f.first);
    await t.pump();
    await t.tap(f.first);
    await settle();
  }

  Future<void> shot(String page) async {
    expect(t.takeException(), isNull, reason: '$name: $page');
    if (shots == null) return;
    final box = t.firstRenderObject<RenderRepaintBoundary>(find.byKey(const Key('shot')));
    await t.runAsync(() async {
      final image = await box.toImage(pixelRatio: 1.5);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$shots/$name-${(_n++).toString().padLeft(2, '0')}-$page.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
  }
}

void main() {
  open.overrideFor(OperatingSystem.windows, () => DynamicLibrary.open('winsqlite3.dll'));
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final bankJson = File('assets/questions/bank.json').readAsStringSync();
  setUpAll(loadFonts);

  for (final (name, theme, scale, size) in [
    ('dark', 'dark', 1.0, const Size(390, 844)),
    ('light', 'light', 1.0, const Size(390, 844)),
    ('large-text', 'dark', 1.6, const Size(340, 640)),
  ]) {
    testWidgets('the whole app, $name', (t) async {
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      t.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearAllTestValues);
      final sent = <MethodCall>[];
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('revisex/phone'), (c) async {
        sent.add(c);
        return c.method == 'openText' ? {'name': 'Sheet', 'text': 'subject,question,A,B,C,D,answer\nFrench,Bonjour means,Hello,Bye,,,A\nFrench,broken\n'} : c.method == 'saveText' ? true : null;
      });

      var now = DateTime(2027, 1, 13, 10);
      late Store s;
      await t.runAsync(() async {
        s = Store(AppDatabase(NativeDatabase.memory()), clock: () => now, random: Random(5));
        await s.load(bankJson: bankJson);
        await s.set('theme', theme);
      });
      final w = Walk(t, name, s, now);
      await t.pumpWidget(RepaintBoundary(key: const Key('shot'), child: ProviderScope(overrides: [storeProvider.overrideWith((_) => s)], child: const ReviseXApp())));
      await w.settle();
      await w.shot('onboarding');
      await w.tap('Start revising');
      await w.shot('today-empty');
      await w.tap(find.text('Progress'));
      await w.shot('stats-empty');

      // Some weeks of history.
      await t.runAsync(() async {
        final end = now;
        for (var back = 40; back > 0; back--) {
          if (back % 9 == 0 || back == 12 || back == 13 || back == 20) continue;
          now = addDays(end, -back).add(const Duration(hours: 9));
          await s.refreshDay();
          final qs = s.pickSmart(5 + back % 8);
          await s.start(back.isEven ? QuizMode.daily : QuizMode.smart, qs);
          for (final q in qs) {
            final weak = q.subject == 'Automata Theory' || q.subject == 'Computer Organization';
            await s.answer(s.random.nextDouble() < (weak ? 0.45 : 0.85) ? q.answer : (q.answer + 1) % 4, 4000);
          }
          await s.finish();
        }
        now = end;
        await s.refreshDay();
      });
      await w.settle();
      await w.shot('stats');
      await t.drag(find.byType(ListView).first, const Offset(0, -620));
      await w.settle();
      await w.shot('stats-2');
      await t.drag(find.byType(ListView).first, const Offset(0, -900));
      await w.settle();
      await w.shot('stats-3');

      await w.tap(find.text('Today'));
      await w.shot('today');
      expect(s.dueQuestions, isNotEmpty);

      // The daily five: one wrong, the rest right.
      await w.tap(find.text('Daily five'));
      await w.shot('quiz');
      Question current() => s.questions[s.run!.ids[s.run!.picks.length]]!;
      await w.tap(find.byTooltip('Bookmark'));
      for (var i = 0; i < 5; i++) {
        final q = current();
        await w.tap(find.text(q.options[i == 1 ? (q.answer + 1) % 4 : q.answer]));
        expect(find.text(i == 1 ? 'Not quite' : 'Right'), findsOneWidget);
        if (i < 2) await w.shot(i == 1 ? 'wrong' : 'right');
        if (i == 2) {
          // Leave halfway and come back.
          await w.tap(find.text('Next'));
          await w.tap(find.byTooltip('Stop'));
          await w.shot('stop');
          await w.tap('Save and leave');
          await w.shot('today-resume');
          await w.tap('Go on with Daily five');
          expect(find.text('4/5'), findsOneWidget);
          continue;
        }
        await w.tap(i == 4 ? 'See result' : 'Next');
      }
      expect(find.text('4 of 5'), findsOneWidget);
      await t.pump(const Duration(seconds: 1));
      await w.shot('results');
      await w.tap(find.byTooltip('Share result'));
      await w.shot('share');
      await t.tap(find.text('Share'));
      await w.settle();
      expect(sent.last.method, 'shareImage');
      if (shots != null) File('$shots/$name-shared.png').writeAsBytesSync((sent.last.arguments as Map)['png'] as Uint8List);
      await w.tap('Try the 1 mistake again');
      expect(find.text('1/1'), findsOneWidget);

      // Time runs out when nobody answers.
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await w.tap(find.text(current().options[current().answer]));
      await w.tap('See result');
      await w.tap('Done');
      expect(s.todayLog.done, isTrue);
      await w.shot('today-done');

      // Practice.
      await w.tap(find.text('Practice'));
      await w.shot('practice');
      await w.tap('Smart quiz');
      await w.shot('smart');
      await w.tap(find.textContaining('Start 10'));
      await t.binding.handlePopRoute();
      await w.settle();
      await w.tap('Save and leave');
      await w.tap(find.text('Practice'));
      await w.tap('Custom quiz');
      await w.shot('custom');
      await w.tap('Exam mode');
      await w.tap(find.textContaining('Start 20'));
      for (var i = 0; i < 20; i++) {
        await w.tap(find.text(current().options[current().answer]));
      }
      expect(find.text('20 of 20'), findsOneWidget);
      expect(find.text('Exam'), findsOneWidget);
      await w.shot('exam-results');
      await w.tap('Done');

      // QuickRevise.
      await w.tap(find.text('Today'));
      await w.tap('QuickRevise');
      await w.shot('notes');
      await t.enterText(find.byType(TextField).first, 'Biology');
      await t.enterText(find.byType(TextField).last, 'Osmosis: the movement of water through a membrane\nDiffusion: the spreading of particles to low concentration\nMitosis: division of one cell into two equal cells\nRibosome: the place where proteins are built\n');
      await t.pump();
      await t.tap(find.text('Make questions'));
      for (var i = 0; i < 40 && find.text('Save and start quiz').evaluate().isEmpty; i++) {
        await w.settle();
      }
      await w.shot('drafts');
      await w.tap('Save and start quiz');
      expect(s.inSubject('Biology').length, 4);
      expect(find.text('1/4'), findsOneWidget);
      await w.shot('notes-quiz');
      await w.tap(find.byTooltip('Stop'));
      await w.tap('Save and leave');

      // Library.
      await w.tap(find.text('Library'));
      await w.tap('Import a CSV file');
      await w.shot('import');
      await w.tap('Add');
      expect(s.inSubject('French').length, 1);
      await t.pump(const Duration(seconds: 5));
      await w.shot('library');
      await w.tap('Biology');
      await w.shot('deck');
      await w.tap('The movement of water through a membrane');
      await w.shot('question');
      await w.tap('Edit');
      await w.shot('editor');
      await w.tap('Save question');
      await t.pageBack();
      await w.settle();
      await t.drag(find.byType(ListView).first, const Offset(0, 3000));
      await w.settle();
      await w.tap(find.byTooltip('Search questions'));
      await t.enterText(find.byType(TextField), 'deadlock');
      await w.settle();
      await w.shot('search');
      await t.pageBack();
      await w.settle();
      await w.tap('Write a question');
      await w.tap('Save question');
      expect(find.text('Write the question first.'), findsOneWidget);
      await t.pageBack();
      await w.settle();

      await t.tap(find.text('Today'));
      await w.settle();
      await w.tap(find.byTooltip('Settings'));
      await w.shot('settings');
      await w.tap('Reset my progress');
      await w.shot('reset');
      await w.tap('Reset');
      expect(s.xp, 0);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 10));
    });
  }

  testWidgets('time running out counts as wrong, and stops while the menu is open', (t) async {
    late Store s;
    await t.runAsync(() async {
      s = Store(AppDatabase(NativeDatabase.memory()), random: Random(1));
      await s.load(bankJson: bankJson);
      await s.set('onboarded', true);
      await s.set('seconds', 1);
      await s.addQuestions(const [Draft(subject: 'S', prompt: 'P', options: ['x', 'y'], answer: 0)], Source.mine);
      await s.start(QuizMode.custom, s.inSubject('S'));
    });
    await t.pumpWidget(ProviderScope(overrides: [storeProvider.overrideWith((_) => s)], child: const ReviseXApp()));
    // Not started from a tap, so it is not offered until something is answered.
    expect(find.text('Go on with Custom quiz'), findsNothing);
    final context = t.element(find.text('Daily five'));
    // ignore: use_build_context_synchronously
    resumeQuiz(context);
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    await t.tap(find.byTooltip('Stop'));
    await t.pump(const Duration(seconds: 1));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 1300)));
    await t.pump(const Duration(seconds: 1));
    expect(s.run!.picks, isEmpty);
    await t.tap(find.text('Keep going'));
    await t.pump(const Duration(seconds: 1));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 1300)));
    await t.pump(const Duration(seconds: 1));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Time ran out'), findsOneWidget);
    expect(s.run!.picks.single.chosen, isNull);
    await t.pumpWidget(const SizedBox());
  });
}
