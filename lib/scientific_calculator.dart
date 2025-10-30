import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';
import 'dart:math' as math;

class ScientificCalculator extends StatefulWidget {
  const ScientificCalculator({super.key});
  
  @override
  State<ScientificCalculator> createState() => _ScientificCalculatorState();
}

class _ScientificCalculatorState extends State<ScientificCalculator> {
  String userInput = '';
  String result = '0';
  bool isDegree = true;

  final List<String> buttons = [
    'sin', 'cos', 'tan', 'log', 'ln', '√',
    '^', '!', 'π', 'e', '(', ')',
    'AC', 'DEL', '/', '×', '-', '+',
    '7', '8', '9', '4', '5', '6',
    '1', '2', '3', '0', '.', '=', 'deg/rad'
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
      } else if (text == 'deg/rad') {
        isDegree = !isDegree;
      } else {
        userInput += text;
      }
    });
  }

  void calculateResult() {
    String finalInput = userInput
        .replaceAll('×', '*')
        .replaceAll('÷', '/')
        .replaceAll('√', 'sqrt')
        .replaceAll('π', math.pi.toString())
        .replaceAll('e', math.e.toString());

    try {
      finalInput = _processTrigFunctions(finalInput);
      Parser parser = Parser();
      Expression exp = parser.parse(finalInput);
      ContextModel cm = ContextModel();
      double eval = exp.evaluate(EvaluationType.REAL, cm);
      result = eval.toString();
    } catch (e) {
      result = 'Error';
    }
  }

  String _processTrigFunctions(String input) {
    input = input.replaceAllMapped(
      RegExp(r'sin\(([^)]+)\)'),
          (m) => '(${_trigValue("sin", m[1]!)} )',
    );
    input = input.replaceAllMapped(
      RegExp(r'cos\(([^)]+)\)'),
          (m) => '(${_trigValue("cos", m[1]!)} )',
    );
    input = input.replaceAllMapped(
      RegExp(r'tan\(([^)]+)\)'),
          (m) => '(${_trigValue("tan", m[1]!)} )',
    );
    return input;
  }

  String _trigValue(String func, String value) {
    try {
      Parser parser = Parser();
      Expression exp = parser.parse(value);
      double x = exp.evaluate(EvaluationType.REAL, ContextModel());
      if (isDegree) {
        x = x * math.pi / 180;
      }

      double result = 0;
      switch (func) {
        case 'sin':
          result = math.sin(x);
          break;
        case 'cos':
          result = math.cos(x);
          break;
        case 'tan':
          result = math.tan(x);
          break;
      }
      return result.toString();
    } catch (e) {
      return '0';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Scientific Calculator'),
        backgroundColor: Colors.black,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              child: Text(
                isDegree ? 'Mode: DEG' : 'Mode: RAD',
                style: const TextStyle(fontSize: 16, color: Colors.white70),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Display Area
          Expanded(
            flex: 2,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              alignment: Alignment.bottomRight,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    userInput,
                    style: const TextStyle(fontSize: 22, color: Colors.white70),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    result,
                    style: const TextStyle(
                      fontSize: 32,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Buttons Area
          Expanded(
            flex: 5,
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.all(6),
              itemCount: buttons.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 6,
                crossAxisSpacing: 6,
                mainAxisSpacing: 6,
              ),
              itemBuilder: (context, index) {
                final button = buttons[index];
                return InkWell(
                  onTap: () => buttonPressed(button),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    decoration: BoxDecoration(
                      color: _getButtonColor(button),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      button,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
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
    if (button == '=' ||
        button == '+' ||
        button == '-' ||
        button == '×' ||
        button == '/' ||
        button == '^') {
      return Colors.blueAccent;
    }
    if (button == 'deg/rad') return Colors.green;
    return Colors.grey[850]!;
  }
}
