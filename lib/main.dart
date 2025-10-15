import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: QuizScreen(),
  ));
}

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final List<Map<String, Object>> _questions = [
    {
      'question': 'What is the capital of France?',
      'answers': ['Berlin', 'Madrid', 'Paris', 'Rome'],
      'correct': 2,
    },
    {
      'question': 'Which programming language is used by Flutter?',
      'answers': ['Java', 'Dart', 'Python', 'C#'],
      'correct': 1,
    },
    {
      'question': 'Who developed Flutter?',
      'answers': ['Facebook', 'Microsoft', 'Google', 'Apple'],
      'correct': 2,
    },
  ];

  int _currentIndex = 0;
  int _score = 0;
  bool _quizFinished = false;
  int? _selectedAnswer;

  // Timer variables
  Timer? _timer;
  int _timeLeft = 10; // seconds

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timeLeft = 10;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 0) {
        setState(() {
          _timeLeft--;
        });
      } else {
        _autoNextQuestion(); // Auto move if time is up
      }
    });
  }

  void _selectAnswer(int index) {
    setState(() {
      _selectedAnswer = index;
    });
    _timer?.cancel(); // stop timer when answered
  }

  void _autoNextQuestion() {
    // If no answer was selected before time ran out, treat as incorrect and move on
    setState(() {
      if (_currentIndex < _questions.length - 1) {
        _currentIndex++;
        _selectedAnswer = null;
        _startTimer();
      } else {
        _quizFinished = true;
        _timer?.cancel();
      }
    });
  }

  void _nextQuestion() {
    if (_selectedAnswer == _questions[_currentIndex]['correct']) {
      _score++;
    }

    setState(() {
      if (_currentIndex < _questions.length - 1) {
        _currentIndex++;
        _selectedAnswer = null;
        _startTimer(); // restart timer for next question
      } else {
        _quizFinished = true;
        _timer?.cancel();
      }
    });
  }

  void _restartQuiz() {
    setState(() {
      _currentIndex = 0;
      _score = 0;
      _quizFinished = false;
      _selectedAnswer = null;
      _startTimer();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double progress =
        (_currentIndex + (_quizFinished ? 1 : 0)) / _questions.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Quiz App"),
        backgroundColor: Colors.deepPurple,
      ),
      body: _quizFinished
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "🎉 Quiz Finished!",
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  Text(
                    "Your Score: $_score / ${_questions.length}",
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _restartQuiz,
                    child: const Text("Restart Quiz"),
                  )
                ],
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Progress bar
                  LinearProgressIndicator(
                    value: progress,
                    backgroundColor: Colors.grey[300],
                    color: Colors.deepPurple,
                    minHeight: 8,
                  ),
                  const SizedBox(height: 20),

                  // Timer
                  Text(
                    "⏳ Time Left: $_timeLeft s",
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),

                  // Question text
                  Text(
                    _questions[_currentIndex]['question'] as String,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 20),

                  // Answer buttons
                  ...(_questions[_currentIndex]['answers'] as List<String>)
                      .asMap()
                      .entries
                      .map((entry) {
                    int idx = entry.key;
                    String answer = entry.value;

                    Color? color;
                    if (_selectedAnswer != null) {
                      if (idx == _questions[_currentIndex]['correct']) {
                        color = Colors.green;
                      } else if (idx == _selectedAnswer) {
                        color = Colors.red;
                      }
                    }

                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: color ?? Colors.deepPurple,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: _selectedAnswer == null
                            ? () => _selectAnswer(idx)
                            : null,
                        child: Text(answer),
                      ),
                    );
                  }),
                  const SizedBox(height: 20),

                  // Next button
                  if (_selectedAnswer != null)
                    ElevatedButton(
                      onPressed: _nextQuestion,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                      ),
                      child: Text(
                        _currentIndex == _questions.length - 1
                            ? "Finish Quiz"
                            : "Next Question",
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
