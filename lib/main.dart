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
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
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
  String _display = '0';
  double? _storedValue;
  String? _operation;
  bool _replaceDisplay = true;
  bool _clearOnNextDigit = false;

  void _inputDigit(String digit) {
    setState(() {
      if (_clearOnNextDigit) {
        _display = '0';
        _clearOnNextDigit = false;
      }
      if (_replaceDisplay) {
        _display = digit;
        _replaceDisplay = false;
      } else if (_display == '0') {
        _display = digit;
      } else if (_display.length < 12) {
        _display += digit;
      }
    });
  }

  void _inputDecimal() {
    setState(() {
      if (_clearOnNextDigit) {
        _display = '0';
        _clearOnNextDigit = false;
      }
      if (_replaceDisplay) {
        _display = '0.';
        _replaceDisplay = false;
      } else if (!_display.contains('.')) {
        _display += '.';
      }
    });
  }

  void _clear() {
    setState(() {
      _display = '0';
      _storedValue = null;
      _operation = null;
      _replaceDisplay = true;
      _clearOnNextDigit = false;
    });
  }

  void _toggleSign() {
    setState(() {
      if (_display != '0') {
        _display = _display.startsWith('-')
            ? _display.substring(1)
            : '-$_display';
      }
    });
  }

  void _percent() {
    setState(() {
      final value = double.tryParse(_display);
      if (value != null) {
        _display = _format(value / 100);
        _replaceDisplay = true;
      }
    });
  }

  void _chooseOperation(String operation) {
    final value = double.tryParse(_display);
    if (value == null) return;

    setState(() {
      if (_storedValue != null &&
          _operation != null &&
          !_replaceDisplay) {
        _calculate();
      } else {
        _storedValue = value;
      }
      _operation = operation;
      _replaceDisplay = true;
    });
  }

  void _calculate() {
    final value = double.tryParse(_display);
    if (_storedValue == null || _operation == null || value == null) return;

    double result;
    switch (_operation) {
      case '+':
        result = _storedValue! + value;
        break;
      case '-':
        result = _storedValue! - value;
        break;
      case '*':
        result = _storedValue! * value;
        break;
      case '/':
        if (value == 0) {
          setState(() {
            _display = 'Error';
            _storedValue = null;
            _operation = null;
            _replaceDisplay = true;
            _clearOnNextDigit = true;
          });
          return;
        }
        result = _storedValue! / value;
        break;
      default:
        return;
    }

    setState(() {
      _display = _format(result);
      _storedValue = null;
      _operation = null;
      _replaceDisplay = true;
    });
  }

  String _format(double value) {
    if (value == 0) return '0';
    if (value.abs() >= 1000000000000) {
      return value.toStringAsExponential(6);
    }
    var text = value.toStringAsFixed(10);
    text = text.replaceFirst(RegExp(r'\.?0+$'), '');
    if (text == '-0') text = '0';
    if (text.length > 12) return value.toStringAsExponential(6);
    return text;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final gap = constraints.maxWidth < 360 ? 8.0 : 10.0;
            final buttonSize = (constraints.maxWidth - gap * 3) / 4;
            final availableHeight =
                constraints.maxHeight - 40 - 88 - gap * 6;
            final rowSize = availableHeight / 5;
            final size = buttonSize < rowSize ? buttonSize : rowSize;

            return Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      _display,
                      key: const ValueKey('calculator_display'),
                      maxLines: 1,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 88,
                        fontWeight: FontWeight.w300,
                        letterSpacing: -2,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: gap * 2),
                _row(gap, size, [
                  _CalcButton(
                    label: _operation == null ? 'AC' : 'C',
                    color: const Color(0xFFA5A5A5),
                    textColor: Colors.black,
                    onTap: _clear,
                  ),
                  _CalcButton(
                    label: '+/-',
                    color: const Color(0xFFA5A5A5),
                    textColor: Colors.black,
                    onTap: _toggleSign,
                  ),
                  _CalcButton(
                    label: '%',
                    color: const Color(0xFFA5A5A5),
                    textColor: Colors.black,
                    onTap: _percent,
                  ),
                  _CalcButton(
                    label: '/',
                    color: const Color(0xFFFF9F0A),
                    onTap: () => _chooseOperation('/'),
                  ),
                ]),
                SizedBox(height: gap),
                _row(gap, size, [
                  _CalcButton(label: '7', onTap: () => _inputDigit('7')),
                  _CalcButton(label: '8', onTap: () => _inputDigit('8')),
                  _CalcButton(label: '9', onTap: () => _inputDigit('9')),
                  _CalcButton(
                    label: '*',
                    color: const Color(0xFFFF9F0A),
                    onTap: () => _chooseOperation('*'),
                  ),
                ]),
                SizedBox(height: gap),
                _row(gap, size, [
                  _CalcButton(label: '4', onTap: () => _inputDigit('4')),
                  _CalcButton(label: '5', onTap: () => _inputDigit('5')),
                  _CalcButton(label: '6', onTap: () => _inputDigit('6')),
                  _CalcButton(
                    label: '-',
                    color: const Color(0xFFFF9F0A),
                    onTap: () => _chooseOperation('-'),
                  ),
                ]),
                SizedBox(height: gap),
                _row(gap, size, [
                  _CalcButton(label: '1', onTap: () => _inputDigit('1')),
                  _CalcButton(label: '2', onTap: () => _inputDigit('2')),
                  _CalcButton(label: '3', onTap: () => _inputDigit('3')),
                  _CalcButton(
                    label: '+',
                    color: const Color(0xFFFF9F0A),
                    onTap: () => _chooseOperation('+'),
                  ),
                ]),
                SizedBox(height: gap),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: size * 2 + gap,
                      height: size,
                      child: ElevatedButton(
                        onPressed: () => _inputDigit('0'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF333333),
                          foregroundColor: Colors.white,
                          shape: const StadiumBorder(),
                          elevation: 0,
                        ),
                        child: const Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: EdgeInsets.only(left: 22),
                            child: Text(
                              '0',
                              style: TextStyle(fontSize: 34),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: gap),
                    SizedBox(
                      width: size,
                      height: size,
                      child: _CalcButton(
                        label: '.',
                        onTap: _inputDecimal,
                      ).build(context),
                    ),
                    SizedBox(width: gap),
                    SizedBox(
                      width: size,
                      height: size,
                      child: _CalcButton(
                        label: '=',
                        color: const Color(0xFFFF9F0A),
                        onTap: _calculate,
                      ).build(context),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _row(double gap, double size, List<_CalcButton> buttons) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < buttons.length; i++) ...[
          if (i > 0) SizedBox(width: gap),
          SizedBox(
            width: size,
            height: size,
            child: buttons[i].build(context),
          ),
        ],
      ],
    );
  }
}

class _CalcButton {
  const _CalcButton({
    required this.label,
    required this.onTap,
    this.color = const Color(0xFF333333),
    this.textColor = Colors.white,
  });

  final String label;
  final VoidCallback onTap;
  final Color color;
  final Color textColor;

  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: textColor,
        shape: const CircleBorder(),
        elevation: 0,
        padding: EdgeInsets.zero,
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 34,
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }
}
