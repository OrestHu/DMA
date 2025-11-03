import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({required this.title, super.key});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;
  final TextEditingController _inputController = TextEditingController();
  String? _inputError;

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
  }

  void _applyInput() {
    final rawText = _inputController.text.trim();

    if (rawText.isEmpty) {
      setState(() {
        _inputError = 'Введіть значення';
      });
      return;
    }

    if (rawText == 'Avada Kedavra') {
      setState(() {
        _counter = 0;
        _inputError = null;
      });
      _inputController.clear();
      return;
    }

    final parsedNumber = int.tryParse(rawText);
    if (parsedNumber == null) {
      setState(() {
        _inputError = 'Не можу перетворити "$rawText" на число';
      });
      return;
    }

    setState(() {
      _counter += parsedNumber;
      _inputError = null;
    });
    _inputController.clear();
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Text('You have pushed the button this many times:'),
              Text(
                '$_counter',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 32),
              TextField(
                controller: _inputController,
                decoration: InputDecoration(
                  labelText: 'Додайте значення до лічильника',
                  hintText: 'Наприклад 3 або Avada Kedavra',
                  errorText: _inputError,
                ),
                onSubmitted: (_) => _applyInput(),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _applyInput,
                child: const Text('Застосувати'),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}
