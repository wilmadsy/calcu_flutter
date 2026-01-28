import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';


class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String displayinput = "";
  String displayoutput = "";
  String formatResult(double value) {
    if (value == value.toInt()) {
      return value.toInt().toString(); // 15.0 → 15
    } else {
      return value.toString(); // 15.5 tetap 15.5
    }
  }

  bool justCalculated = false;
  Parser parser = Parser();
  ContextModel cm = ContextModel();

  onInput(String input) {
  if (input == 'C') {
    setState(() {
      displayinput = "";
      displayoutput = "0";
    });
    return;
  }

  // 🔹 Kalau pencet =
  if (input == '=') {
  try {
    String finalInput = displayinput.replaceAll('x', '*');

    Expression exp = parser.parse(finalInput);
    double result = exp.evaluate(EvaluationType.REAL, cm);

    setState(() {
      displayoutput = formatResult(result);
      displayinput = formatResult(result); // 🔥 HASIL DISIMPAN JADI INPUT BARU
      justCalculated = true;               // tanda habis pencet =
    });
  } catch (e) {
      setState(() {
        displayoutput = "Error";
      });
    }
    return;
  }


  // 🔹 Handle koma (.) biar nggak double di satu angka
  if (input == '.') {
    // Ambil angka terakhir setelah operator
    List<String> parts = displayinput.split(RegExp(r'[+\-x/]'));
    String lastPart = parts.isNotEmpty ? parts.last : "";

    if (lastPart.contains('.')) {
      return; // sudah ada koma, jangan tambah lagi
    }
  }

    // 🔥 HANDLE INPUT SETELAH PENCET = 
  if (justCalculated) {
    // Kalau setelah = pencet operator → LANJUT HITUNG
    if (RegExp(r'[+\-x/]').hasMatch(input)) {
      setState(() {
        displayinput = displayinput + input; // contoh: 11 + 
        justCalculated = false;
      });
    } 
    // Kalau setelah = pencet angka → MULAI HITUNG BARU
    else if (RegExp(r'[0-9.]').hasMatch(input)) {
      setState(() {
        displayinput = input; // mulai rumus baru
        displayoutput = "0";
        justCalculated = false;
      });
    }
  } else {
    // Tambah input biasa
    setState(() {
      displayinput += input;
    });
  }
    // 🔥 HITUNG LIVE PREVIEW
    try {
      String finalInput = displayinput.replaceAll('x', '*');

      Expression exp = parser.parse(finalInput);
      double result = exp.evaluate(EvaluationType.REAL, cm);

      setState(() {
        displayoutput = formatResult(result);
      });
    } catch (e) {
      // biarin aja kalau ekspresi belum valid
    }
  }


  @override
  Widget build(BuildContext context) {
    List<String> buttons = [
      '7',
      '8',
      '9',
      '/',
      '4',
      '5',
      '6',
      'x',
      '1',
      '2',
      '3',
      '-',
      'C',
      '0',
      '=',
      '+',
    ];
    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
        children: [
          Expanded(
            child: Container(
              alignment: Alignment.bottomRight,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    displayinput,
                    style: TextStyle(color: Colors.white, fontSize: 50),
                  ),
                  Text(
                    displayoutput,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.4),
                      fontSize: 50,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 19.0),
            child: Divider(color: Colors.white.withValues(alpha: 0.2)),
          ),
          Padding(
            padding: const EdgeInsets.all(11.0),
            child: GridView.builder(
              shrinkWrap: true,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
              ),
              itemCount: buttons.length,
              itemBuilder: (context, index) {
                Color textColor = Colors.white;
                Color backgroundColor = Colors.grey.withValues(alpha: 0.2);
                if (buttons[index] == '-' ||
                    buttons[index] == 'x' ||
                    buttons[index] == '+' ||
                    buttons[index] == '/') {
                  textColor = Colors.green;
                }
                if (buttons[index] == '=') {
                  textColor = Colors.black;
                  backgroundColor = Colors.green;
                }
                if (buttons[index] == 'C') {
                  textColor = Colors.black;
                  backgroundColor = Colors.red;
                }
                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: MaterialButton(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    color: backgroundColor,
                    child: Text(
                      buttons[index],
                      style: TextStyle(fontSize: 30, color: textColor),
                    ),
                    onPressed: () {
                      onInput(buttons[index]);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
