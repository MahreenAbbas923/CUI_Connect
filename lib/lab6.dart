import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  final AudioPlayer _player = AudioPlayer();

  void _playNote(String file) async {
    await _player.play(AssetSource(file));
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          title: Text('Xylophone'),
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
        ),
        body: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [

            GestureDetector(
              onTap: () => _playNote('note1.wav'),
              child: Card(
                color: Colors.red,
                elevation: 8,
                margin: EdgeInsets.symmetric(horizontal: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(child: Text('Note A', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold))),
                ),
              ),
            ),

            GestureDetector(
              onTap: () => _playNote('note2.wav'),
              child: Card(
                color: Colors.orange,
                elevation: 8,
                margin: EdgeInsets.symmetric(horizontal: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(child: Text('Note B', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold))),
                ),
              ),
            ),

            GestureDetector(
              onTap: () => _playNote('note3.wav'),
              child: Card(
                color: Colors.yellow,
                elevation: 8,
                margin: EdgeInsets.symmetric(horizontal: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(child: Text('Note C', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold))),
                ),
              ),
            ),

            GestureDetector(
              onTap: () => _playNote('note4.wav'),
              child: Card(
                color: Colors.green,
                elevation: 8,
                margin: EdgeInsets.symmetric(horizontal: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(child: Text('Note D', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold))),
                ),
              ),
            ),

            GestureDetector(
              onTap: () => _playNote('note5.wav'),
              child: Card(
                color: Colors.blue,
                elevation: 8,
                margin: EdgeInsets.symmetric(horizontal: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(child: Text('Note E', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold))),
                ),
              ),
            ),

            GestureDetector(
              onTap: () => _playNote('note6.wav'),
              child: Card(
                color: Colors.purple,
                elevation: 8,
                margin: EdgeInsets.symmetric(horizontal: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(child: Text('Note F', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold))),
                ),
              ),
            ),

            GestureDetector(
              onTap: () => _playNote('note7.wav'),
              child: Card(
                color: Colors.pink,
                elevation: 8,
                margin: EdgeInsets.symmetric(horizontal: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(child: Text('Note G', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold))),
                ),
              ),
            ),

          ],
        ),
      ),
    );
  }
}