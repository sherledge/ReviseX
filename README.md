# 📚 ReviseX

A Flutter revision app built around small daily quizzes. It keeps your streak, brings back what you got wrong until you know it, and turns your own notes into questions. Everything runs offline on the phone, with no account.

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white)
![Riverpod](https://img.shields.io/badge/State-Riverpod-00B0FF)
![Drift](https://img.shields.io/badge/DB-Drift%20%2F%20SQLite-003B57?logo=sqlite&logoColor=white)

---

## 🚀 Features

- **Daily five:** five questions picked for you each day. Finishing them, or reaching your daily goal, keeps the streak alive. Every 7 days in a row earns a freeze that covers a missed day.
- **Smart revision:** a question you get wrong comes back after 1, 3, 7 and 16 days. Right at every step means learned.
- **Smart quiz:** more questions from your weak subjects, based on your last 40 answers in each.
- **Custom quiz:** subjects, length, time per question, only new, missed or bookmarked questions, and an exam mode.
- **QuickRevise:** paste notes or open a text file and get multiple-choice questions, made on the phone.
- **Your own questions:** write, edit and search them, and import or export CSV.
- **Progress:** XP, levels, badges, weekly chart, study calendar and accuracy per subject.
- **402 built-in questions** in five computer science subjects, each with a short explanation.
- Share a result as a picture, light and dark mode, and quizzes you can leave and continue.

## 📄 CSV format

```
subject,question,A,B,C,D,answer,explanation
French,What does "bonjour" mean?,Hello,Goodbye,,,A,It is said on meeting someone.
```

C, D and the explanation can be empty. The answer is the letter of the right option, or its text.

## 🗂️ Code

| Folder | What is in it |
|---|---|
| `lib/logic` | Rules without any screens: revision dates, streaks, XP, question picking, notes to questions, CSV |
| `lib/data` | Database tables (Drift) |
| `lib/store.dart` | The app's data in memory, saved with every change |
| `lib/screens`, `lib/widgets`, `lib/theme.dart` | The interface |
| `assets/questions/bank.json` | The built-in questions. Raise `version` after editing it so that phones pick up the change |

## 🛠️ Build

```bash
flutter pub get
flutter test
flutter build apk --release
```

After changing `lib/data/database.dart`, run `dart run build_runner build`.

---

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch: `git checkout -b feature-name`
3. Commit your changes: `git commit -m "Add new feature"`
4. Push to GitHub: `git push origin feature-name`
5. Open a Pull Request

---

## 👤 Author

**Shabeer**

## 📄 License

Add a `LICENSE` file (MIT is a common choice) and mention it here.
