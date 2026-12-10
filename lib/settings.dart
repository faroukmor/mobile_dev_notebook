import 'package:flutter/material.dart';


class Settings extends StatefulWidget {
  
  const Settings({super.key});

  @override
  State<Settings> createState() => _Settings();
}

class _Settings extends State<Settings> {
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //backgroundColor: const Color.fromARGB(255, 1, 44, 42),
      appBar: AppBar(
        title: Text('Settings'),
        //actions:
        ),
    );
  }
}