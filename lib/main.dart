import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'screens/contact_list_screen.dart';

void main() {
  runApp(const MyContactApp());
}

class MyContactApp extends StatelessWidget {
  const MyContactApp({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoApp(
      title: 'Contacts',
      theme: const CupertinoThemeData(
        primaryColor: CupertinoColors.systemBlue,
        brightness: Brightness.light,
      ),
      home: const ContactListScreen(),
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        DefaultMaterialLocalizations.delegate,
        DefaultCupertinoLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
    );
  }
}
