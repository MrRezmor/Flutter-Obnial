import 'package:material_ui/material_ui.dart';

void main() => runApp(const CalculatorApp());

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.orange,
        brightness: Brightness.dark,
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
  String _expression = '';
  double? _first;
  String? _op;
  bool _startNew = true;

  static const List<List<String>> _rows = [
    ['C', '⌫', '%', '÷'],
    ['7', '8', '9', '×'],
    ['4', '5', '6', '−'],
    ['1', '2', '3', '+'],
    ['±', '0', '.', '='],
  ];

  String _format(double v) {
    if (v.isNaN || v.isInfinite) return 'Error';
    if (v == v.truncateToDouble() && v.abs() < 1e15) {
      return v.toInt().toString();
    }
    String s = v.toStringAsFixed(8);
    s = s.replaceAll(RegExp(r'0+$'), '');
    s = s.replaceAll(RegExp(r'\.$'), '');
    return s;
  }

  double _compute(double a, double b, String op) {
    switch (op) {
      case '+':
        return a + b;
      case '−':
        return a - b;
      case '×':
        return a * b;
      case '÷':
        return b == 0 ? double.nan : a / b;
      default:
        return b;
    }
  }

  void _reset() {
    _display = '0';
    _expression = '';
    _first = null;
    _op = null;
    _startNew = true;
  }

  void _onPressed(String label) {
    setState(() {
      if (_display == 'Error' && label != 'C') _reset();

      if (RegExp(r'^[0-9]$').hasMatch(label)) {
        if (_startNew || _display == '0') {
          _display = label;
        } else if (_display.length < 15) {
          _display += label;
        }
        _startNew = false;
        return;
      }

      switch (label) {
        case '.':
          if (_startNew) {
            _display = '0.';
            _startNew = false;
          } else if (!_display.contains('.')) {
            _display += '.';
          }
          break;

        case 'C':
          _reset();
          break;

        case '⌫':
          if (!_startNew && _display.length > 1) {
            _display = _display.substring(0, _display.length - 1);
            if (_display == '-') _display = '0';
          } else {
            _display = '0';
          }
          break;

        case '±':
          if (_display != '0') {
            _display =
                _display.startsWith('-') ? _display.substring(1) : '-$_display';
          }
          break;

        case '%':
          _display = _format(double.parse(_display) / 100);
          _startNew = true;
          break;

        case '+':
        case '−':
        case '×':
        case '÷':
          final current = double.parse(_display);
          if (_op != null && _first != null && !_startNew) {
            // Chain operations: 2 + 3 + ... computes 2 + 3 first
            final result = _compute(_first!, current, _op!);
            _first = result;
            _display = _format(result);
          } else {
            _first = current;
          }
          if (_display == 'Error') {
            _reset();
            _display = 'Error';
            break;
          }
          _op = label;
          _expression = '${_format(_first!)} $label';
          _startNew = true;
          break;

        case '=':
          if (_op != null && _first != null) {
            final second = double.parse(_display);
            final result = _compute(_first!, second, _op!);
            _expression = '${_format(_first!)} $_op ${_format(second)} =';
            _display = _format(result);
            _first = null;
            _op = null;
            _startNew = true;
          }
          break;
      }
    });
  }

  Color _buttonColor(String label) {
    if (['÷', '×', '−', '+', '='].contains(label)) return Colors.orange;
    if (['C', '⌫', '%', '±'].contains(label)) return Colors.grey.shade700;
    return Colors.grey.shade900;
  }

  Widget _buildButton(String label) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: SizedBox.expand(
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: _buttonColor(label),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            onPressed: () => _onPressed(label),
            child: Text(label, style: const TextStyle(fontSize: 28)),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Calculator'), centerTitle: true),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 2,
              child: Container(
                alignment: Alignment.bottomRight,
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _expression,
                      style: TextStyle(fontSize: 22, color: Colors.grey.shade500),
                    ),
                    const SizedBox(height: 8),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _display,
                        style: const TextStyle(
                          fontSize: 64,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 4,
              child: Column(
                children: [
                  for (final row in _rows)
                    Expanded(
                      child: Row(
                        children: [for (final label in row) _buildButton(label)],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}