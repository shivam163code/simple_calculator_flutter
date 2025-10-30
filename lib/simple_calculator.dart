import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';
import 'history_screen.dart';
import 'scientific_calculator.dart';

class SimpleCalculator extends StatefulWidget {
  const SimpleCalculator({super.key});

  @override
  State<SimpleCalculator> createState() => _SimpleCalculatorState();
}

class _SimpleCalculatorState extends State<SimpleCalculator> {
  String userInput = '';
  String result = '0';
  static List<String> history = []; // store calculations

  final List<String> buttons = [
    'AC', 'DEL', '%', '/',
    '7', '8', '9', '×',
    '4', '5', '6', '-',
    '1', '2', '3', '+',
    '0', '.', '=',
  ];

  void buttonPressed(String text) {
    setState(() {
      if (text == 'AC') {
        userInput = '';
        result = '0';
      } else if (text == 'DEL') {
        if (userInput.isNotEmpty) {
          userInput = userInput.substring(0, userInput.length - 1);
        }
      } else if (text == '=') {
        calculateResult();
      } else {
        userInput += text;
      }
    });
  }

  void calculateResult() {
    String finalInput = userInput.replaceAll('×', '*').replaceAll('÷', '/');

    try {
      Parser parser = Parser();
      Expression exp = parser.parse(finalInput);
      ContextModel cm = ContextModel();
      double eval = exp.evaluate(EvaluationType.REAL, cm);
      result = eval.toString();

      // add to history
      history.add("$userInput = $result");
    } catch (e) {
      result = 'Error';
    }
  }

  void navigateToHistory() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => HistoryScreen(history: history)),
    );
  }

  void navigateToScientific() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ScientificCalculator()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Simple Calculator'),
        backgroundColor: Colors.black,
        actions: [
          TextButton(
            onPressed: navigateToHistory,
            child: const Text('History', style: TextStyle(color: Colors.white)),
          ),
          TextButton(
            onPressed: navigateToScientific,
            child: const Text('Scientific', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(20),
              alignment: Alignment.bottomRight,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(userInput, style: const TextStyle(fontSize: 32, color: Colors.white70)),
                  const SizedBox(height: 10),
                  Text(result, style: const TextStyle(fontSize: 48, color: Colors.white, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: GridView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: buttons.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4, crossAxisSpacing: 10, mainAxisSpacing: 10,
              ),
              itemBuilder: (context, index) {
                final button = buttons[index];
                return CalculatorButton(
                  text: button,
                  color: _getButtonColor(button),
                  onTap: () => buttonPressed(button),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Color _getButtonColor(String button) {
    if (button == 'AC') return Colors.redAccent;
    if (button == 'DEL') return Colors.orangeAccent;
    if (button == '=' || button == '+' || button == '-' || button == '×' || button == '/' || button == '%') {
      return Colors.blueAccent;
    }
    return Colors.grey[850]!;
  }
}

class CalculatorButton extends StatelessWidget {
  final String text;
  final Color color;
  final VoidCallback onTap;

  const CalculatorButton({super.key, required this.text, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(16)),
        alignment: Alignment.center,
        child: Text(text, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
