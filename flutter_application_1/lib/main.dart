import 'package:flutter/material.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(
          title: const Text("Автомобіль"),
        ),
       body: Column(
          children: [
            Center(
              child: Image(image: Image.asset( 'assets/image.png').image, width: 200, height: 200,),
            ),
            Center(
              child: Text("Авто"),
            ),
            Center(child: Text("Рік: 2022"),)
          ],
       ),
       bottomNavigationBar: BottomAppBar(
        child: BottomAppBar(

          child:Center(
            child: Text( "Всі права захищені" ),
          ),
        ),
       ),
      ),
    );
  }
}