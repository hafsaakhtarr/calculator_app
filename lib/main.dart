import 'package:flutter/material.dart';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color.fromARGB(255, 12, 4, 78)),
        useMaterial3: true,
      ),
      home: const CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  String _displayValue = '0';
  double? _firstOperand;
  String? _operator;
  bool _shouldResetDisplay = false;
  
  // Graduate Feature 1: Calculation History
  List<String> _history = [];
  // Graduate Feature 2: Multi-operation tracking
  String _currentExpression = '';

  void _onNumberPressed(String number) {
    setState(() {
      if (_shouldResetDisplay) {
        _displayValue = number;
        _shouldResetDisplay = false;
      } else {
        if (_displayValue == '0') {
          _displayValue = number;
        } else {
          _displayValue += number;
        }
      }
    });
  }

  void _onDecimalPressed() {
    setState(() {
      if (_shouldResetDisplay) {
        _displayValue = '0.';
        _shouldResetDisplay = false;
      } else {
        if (!_displayValue.contains('.')) {
          _displayValue += '.';
        }
      }
    });
  }

  // Feature: Backspace/Delete
  void _onBackspacePressed() {
    setState(() {
      if (_displayValue.length > 1) {
        _displayValue = _displayValue.substring(0, _displayValue.length - 1);
      } else {
        _displayValue = '0';
      }
    });
  }

  void _onOperatorPressed(String operator) {
    setState(() {
      final currentValue = double.tryParse(_displayValue) ?? 0;

      // Graduate Feature 2: Multi-operation - calculate pending operation first
      if (_firstOperand != null && _operator != null && !_shouldResetDisplay) {
        _performCalculation();
      }

      if (_currentExpression.isEmpty) {
        _currentExpression = _displayValue;
      } else if (!_shouldResetDisplay) {
        _currentExpression = _displayValue;
      }
      _currentExpression += ' $operator ';

      _firstOperand = currentValue;
      _operator = operator;
      _shouldResetDisplay = true;
    });
  }

  void _performCalculation() {
    if (_firstOperand == null || _operator == null) return;

    final secondOperand = double.tryParse(_displayValue) ?? 0;
    double result = 0;

    switch (_operator) {
      case '+':
        result = _firstOperand! + secondOperand;
        break;
      case '-':
        result = _firstOperand! - secondOperand;
        break;
      case '*':
        result = _firstOperand! * secondOperand;
        break;
      case '/':
        result = secondOperand != 0 ? _firstOperand! / secondOperand : 0;
        break;
    }

    if (result % 1 == 0) {
      _displayValue = result.toInt().toString();
    } else {
      _displayValue = result.toStringAsFixed(10).replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    }
    _firstOperand = null;
    _operator = null;
  }

  void _onEqualsPressed() {
    setState(() {
      if (_firstOperand != null && _operator != null) {
        final operand2 = _displayValue;
        _performCalculation();
        
        // Graduate Feature 1: Record calculation to history
        String historyEntry = '$_currentExpression$operand2 = $_displayValue';
        _history.insert(0, historyEntry);
        _currentExpression = '';
        
        _shouldResetDisplay = true;
      }
    });
  }

  void _onClearPressed() {
    setState(() {
      _displayValue = '0';
      _firstOperand = null;
      _operator = null;
      _shouldResetDisplay = false;
      _currentExpression = '';
    });
  }

  // Graduate Feature 1: Clear history
  void _onClearHistoryPressed() {
    setState(() {
      _history.clear();
    });
  }

  // Graduate Feature 1: Reuse history item
  void _reuseHistoryItem(String historyEntry) {
    setState(() {
      final parts = historyEntry.split('= ');
      if (parts.length == 2) {
        _displayValue = parts[1];
        _shouldResetDisplay = true;
      }
    });
  }

  Widget _buildButton(String label, VoidCallback onPressed, {Color? backgroundColor, double flex = 1}) {
    return Expanded(
      flex: flex.toInt(),
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: backgroundColor,
            padding: const EdgeInsets.symmetric(vertical: 20.0),
          ),
          onPressed: onPressed,
          child: Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  // Graduate Feature 1: History panel
  Widget _buildHistoryPanel() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outline),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('History', style: TextStyle(fontWeight: FontWeight.bold)),
                if (_history.isNotEmpty)
                  TextButton.icon(
                    onPressed: _onClearHistoryPressed,
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text('Clear', style: TextStyle(fontSize: 12)),
                  ),
              ],
            ),
          ),
          Expanded(
            child: _history.isEmpty
                ? Center(
                    child: Text('No history', style: TextStyle(color: Theme.of(context).colorScheme.outline)),
                  )
                : ListView.builder(
                    itemCount: _history.length,
                    itemBuilder: (context, index) {
                      return InkWell(
                        onTap: () => _reuseHistoryItem(_history[index]),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                          child: Text(
                            _history[index],
                            style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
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

  Widget _buildPortraitLayout(Color operatorColor, Color clearColor) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(4.0),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: clearColor,
                    padding: const EdgeInsets.symmetric(vertical: 20.0),
                  ),
                  onPressed: _onClearPressed,
                  child: const Text('C', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
            _buildButton('⌫', _onBackspacePressed),
            _buildButton('/', () => _onOperatorPressed('/'), backgroundColor: operatorColor),
            _buildButton('*', () => _onOperatorPressed('*'), backgroundColor: operatorColor),
          ],
        ),
        Row(
          children: [
            _buildButton('7', () => _onNumberPressed('7')),
            _buildButton('8', () => _onNumberPressed('8')),
            _buildButton('9', () => _onNumberPressed('9')),
            _buildButton('-', () => _onOperatorPressed('-'), backgroundColor: operatorColor),
          ],
        ),
        Row(
          children: [
            _buildButton('4', () => _onNumberPressed('4')),
            _buildButton('5', () => _onNumberPressed('5')),
            _buildButton('6', () => _onNumberPressed('6')),
            _buildButton('+', () => _onOperatorPressed('+'), backgroundColor: operatorColor),
          ],
        ),
        Row(
          children: [
            _buildButton('1', () => _onNumberPressed('1')),
            _buildButton('2', () => _onNumberPressed('2')),
            _buildButton('3', () => _onNumberPressed('3')),
            _buildButton('=', _onEqualsPressed, backgroundColor: operatorColor),
          ],
        ),
        Row(
          children: [
            _buildButton('0', () => _onNumberPressed('0')),
            _buildButton('.', _onDecimalPressed),
          ],
        ),
      ],
    );
  }

  // Graduate Feature 3: Landscape layout
  Widget _buildLandscapeLayout(Color operatorColor, Color clearColor) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Column(
            children: [
              Expanded(
                flex: 1,
                child: Container(
                  width: double.infinity,
                  color: Theme.of(context).colorScheme.primaryContainer,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.all(12.0),
                  child: Text(
                    _displayValue,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onPrimaryContainer,
                        ),
                    textAlign: TextAlign.right,
                  ),
                ),
              ),
              Expanded(flex: 3, child: Padding(padding: const EdgeInsets.all(4.0), child: _buildHistoryPanel())),
            ],
          ),
        ),
        Expanded(
          flex: 1,
          child: Padding(
            padding: const EdgeInsets.all(4.0),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Row(children: [
                    _buildButton('7', () => _onNumberPressed('7'), flex: 1),
                    _buildButton('8', () => _onNumberPressed('8'), flex: 1),
                    _buildButton('9', () => _onNumberPressed('9'), flex: 1),
                  ]),
                  Row(children: [
                    _buildButton('4', () => _onNumberPressed('4'), flex: 1),
                    _buildButton('5', () => _onNumberPressed('5'), flex: 1),
                    _buildButton('6', () => _onNumberPressed('6'), flex: 1),
                  ]),
                  Row(children: [
                    _buildButton('1', () => _onNumberPressed('1'), flex: 1),
                    _buildButton('2', () => _onNumberPressed('2'), flex: 1),
                    _buildButton('3', () => _onNumberPressed('3'), flex: 1),
                  ]),
                  Row(children: [
                    _buildButton('0', () => _onNumberPressed('0'), flex: 1),
                    _buildButton('.', _onDecimalPressed, flex: 1),
                    _buildButton('+', () => _onOperatorPressed('+'), backgroundColor: operatorColor, flex: 1),
                  ]),
                  Row(children: [
                    _buildButton('-', () => _onOperatorPressed('-'), backgroundColor: operatorColor, flex: 1),
                    _buildButton('*', () => _onOperatorPressed('*'), backgroundColor: operatorColor, flex: 1),
                    _buildButton('/', () => _onOperatorPressed('/'), backgroundColor: operatorColor, flex: 1),
                  ]),
                  Row(children: [
                    _buildButton('=', _onEqualsPressed, backgroundColor: operatorColor, flex: 2),
                    _buildButton('⌫', _onBackspacePressed, flex: 1),
                  ]),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Padding(
                          padding: const EdgeInsets.all(4.0),
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: clearColor,
                              padding: const EdgeInsets.symmetric(vertical: 16.0),
                            ),
                            onPressed: _onClearPressed,
                            child: const Text('C', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final operatorColor = Theme.of(context).colorScheme.primaryContainer;
    final clearColor = Theme.of(context).colorScheme.errorContainer;
    // Graduate Feature 3: Detect landscape orientation
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculator'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: isLandscape
          ? _buildLandscapeLayout(operatorColor, clearColor)
          : Column(
              children: [
                Expanded(
                  flex: 1,
                  child: Container(
                    width: double.infinity,
                    color: Theme.of(context).colorScheme.primaryContainer,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.all(24.0),
                    child: Text(
                      _displayValue,
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                            color: Theme.of(context).colorScheme.onPrimaryContainer,
                          ),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ),
                Expanded(flex: 1, child: Padding(padding: const EdgeInsets.all(8.0), child: _buildHistoryPanel())),
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: _buildPortraitLayout(operatorColor, clearColor),
                  ),
                ),
              ],
            ),
    );
  }
}