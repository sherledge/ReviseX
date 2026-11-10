# 📚 ReviseX

A Flutter quiz app for fast, focused revision. It combines a local SQLite question bank, subject-wise performance tracking, AI-personalized quizzes and **QuickRevise**, which turns your own notes into mock questions.

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white)
![Riverpod](https://img.shields.io/badge/State-Riverpod-00B0FF)
![Drift](https://img.shields.io/badge/DB-Drift%20%2F%20SQLite-003B57?logo=sqlite&logoColor=white)
![TFLite](https://img.shields.io/badge/AI-TFLite-FF6F00?logo=tensorflow&logoColor=white)

---

## 📱 Screenshots

**QuickRevise flow**

| Start | Generating | Quiz | Complete |
|:---:|:---:|:---:|:---:|
| <img src="Welcome.png" width="200"/> | <img src="Waiting.png" width="200"/> | <img src="Checking.png" width="200"/> | <img src="Finish.png" width="200"/> |
| Upload your notes | Questions are generated | Answer with instant feedback | Results, restart or share |

---

## 🚀 Features

- 📖 **Standard Quiz:** randomly selects questions from the database.
- 🎛️ **Custom Quiz:** choose subjects, number of questions and time per question.
- 🤖 **AI Quiz:** personalizes the question mix based on your weak subjects using TFLite.
- ⚡ **QuickRevise:** upload your notes, generate mock questions from them and test your knowledge.
- 📊 **Subject-wise Performance Tracking:** see your strong and weak subjects.
- 💾 **Local Database (SQLite with Drift):** stores quiz questions and your progress offline.
- 📤 **Share results:** share your progress with friends and family.
- 🎨 **Custom dark UI theme.**

---

## 🛠️ Technologies Used

| Technology | Purpose |
|---|---|
| **Flutter (Dart)** | Cross-platform mobile UI |
| **Drift** | SQLite ORM for local database management |
| **Riverpod** | State management |
| **TFLite** | AI-based question selection |

---

## 🚀 Installation

```bash
# Clone the repository
git clone https://github.com/sherledge/ReviseX.git
cd ReviseX

# Install dependencies
flutter pub get

# Run the app
flutter run
```

To build an APK:

```bash
flutter build apk --release
```

---

## 🗃️ Database Schema

The app uses an SQLite database (`quiz.db`) with a `quiz` table:

```sql
CREATE TABLE quiz (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  subject TEXT,
  question TEXT,
  option_a TEXT,
  option_b TEXT,
  option_c TEXT,
  option_d TEXT,
  correct_answer TEXT,
  times_asked INTEGER
);
```

---

## 🎯 How the AI Quiz Works

A TFLite model decides how many questions to ask from each subject, so you practice more where you are weakest.

**Weakness score:**

```
weakness = 1 - (correct answers / total questions)
```

**Subjects covered:**

- Operating Systems
- Data Structures
- Database Management Systems
- Computer Organization and Architecture
- Formal Languages and Automata Theory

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
