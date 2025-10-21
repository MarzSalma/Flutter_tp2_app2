import 'package:flutter/material.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: Text("Number to Words")),
        body: NumberConverter(),
      ),
    );
  }
}

class NumberConverter extends StatefulWidget {
  @override
  _NumberConverterState createState() => _NumberConverterState();
}

class _NumberConverterState extends State<NumberConverter> {
  final TextEditingController _controller = TextEditingController();
  String _result = "";
  bool _isArabic = false;

  // ---------------- English ----------------
  static const List<String> _enUnits = [
    "zero","one","two","three","four","five","six","seven","eight","nine",
    "ten","eleven","twelve","thirteen","fourteen","fifteen","sixteen",
    "seventeen","eighteen","nineteen"
  ];

  static const List<String> _enTens = [
    "", "", "twenty","thirty","forty","fifty","sixty","seventy","eighty","ninety"
  ];

  String _convertToEnglish(int n) {
    if (n < 20) return _enUnits[n];
    if (n < 100) {
      int tens = n ~/ 10;
      int units = n % 10;
      return units == 0 ? _enTens[tens] : "${_enTens[tens]}-${_enUnits[units]}";
    }
    if (n < 1000) {
      int hundreds = n ~/ 100;
      int rem = n % 100;
      return rem == 0
          ? "${_enUnits[hundreds]} hundred"
          : "${_enUnits[hundreds]} hundred and ${_convertToEnglish(rem)}";
    }
    if (n < 1000000) {
      int thousands = n ~/ 1000;
      int rem = n % 1000;
      return rem == 0
          ? "${_convertToEnglish(thousands)} thousand"
          : "${_convertToEnglish(thousands)} thousand ${_convertToEnglish(rem)}";
    }
    return "too big";
  }

  // ---------------- Arabic ----------------
  static const List<String> _arUnits = [
    "صفر","واحد","اثنان","ثلاثة","أربعة","خمسة","ستة","سبعة","ثمانية","تسعة",
    "عشرة","أحد عشر","اثنا عشر","ثلاثة عشر","أربعة عشر","خمسة عشر","ستة عشر",
    "سبعة عشر","ثمانية عشر","تسعة عشر"
  ];

  static const List<String> _arTens = [
    "", "", "عشرون","ثلاثون","أربعون","خمسون","ستون","سبعون","ثمانون","تسعون"
  ];

  String _convertToArabic(int n) {
    if (n < 20) return _arUnits[n];
    if (n < 100) {
      int tens = n ~/ 10;
      int units = n % 10;
      return units == 0 ? _arTens[tens] : "${_arUnits[units]} و ${_arTens[tens]}";
    }
    if (n < 1000) {
      int hundreds = n ~/ 100;
      int rem = n % 100;
      String hundredsWord;
      switch (hundreds) {
        case 1: hundredsWord = "مائة"; break;
        case 2: hundredsWord = "مائتان"; break;
        default: hundredsWord = "${_arUnits[hundreds]} مائة"; break;
      }
      return rem == 0 ? hundredsWord : "$hundredsWord و ${_convertToArabic(rem)}";
    }
    if (n < 1000000) {
      int thousands = n ~/ 1000;
      int rem = n % 1000;
      String thousandsWord;
      switch (thousands) {
        case 1: thousandsWord = "ألف"; break;
        case 2: thousandsWord = "ألفان"; break;
        default: thousandsWord = "${_convertToArabic(thousands)} ألف"; break;
      }
      return rem == 0 ? thousandsWord : "$thousandsWord و ${_convertToArabic(rem)}";
    }
    return "كبير جدا";
  }

  void _convert(bool toArabic) {
    int number = int.tryParse(_controller.text.trim()) ?? -1;
    if (number < 0) {
      setState(() {
        _result = toArabic ? "رقم غير صالح" : "Invalid number";
        _isArabic = toArabic;
      });
      return;
    }

    setState(() {
      _result = toArabic ? _convertToArabic(number) : _convertToEnglish(number);
      _isArabic = toArabic;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: "Enter a number",
              border: OutlineInputBorder(),
            ),
          ),
          SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(onPressed: () => _convert(false), child: Text("English")),
              SizedBox(width: 12),
              ElevatedButton(onPressed: () => _convert(true), child: Text("Arabic")),
            ],
          ),
          SizedBox(height: 24),
          if (_result.isNotEmpty)
            Container(
              padding: EdgeInsets.all(16),
              color: Colors.grey[200],
              child: Directionality(
                textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
                child: Text(_result, style: TextStyle(fontSize: 20)),
              ),
            ),
        ],
      ),
    );
  }
}
