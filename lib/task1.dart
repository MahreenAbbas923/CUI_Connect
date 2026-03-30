import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

const List<Color> _colors = [Colors.red, Colors.green, Colors.orange];
int _colorIndex = 0;

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Card(
            color: _colors[_colorIndex],
            elevation: 8,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: GestureDetector(
              onTap: () {
                _colorIndex = (_colorIndex + 1) % _colors.length;
                (context as Element).markNeedsBuild();
              },
              child: Padding(
                padding: EdgeInsets.all(60),
                child: Text(
                  'Tap me!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
