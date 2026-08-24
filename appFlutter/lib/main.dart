import 'package:flutter/material.dart';
import 'screens/config_screen.dart';
import 'screens/data_screen.dart';
import 'screens/file_screen.dart';
import '../l10n/app_localizations.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sensor App',
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(
        primarySwatch: Colors.yellow, 
        primaryColor: Colors.yellow[800], 
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          selectedItemColor: Colors.yellow[800], 
        ),
        inputDecorationTheme: InputDecorationTheme(
          labelStyle: TextStyle(color: Colors.black),
          focusedBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.black), 
          ),
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.grey), 
          ),
        ),
      ),
      debugShowCheckedModeBanner: false, 
      home: HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  bool _isCollecting = false; 

  final List<Widget> _children = [];

  @override
  void initState() {
    super.initState();
    _children.addAll([
      const ConfigScreen(),
      DataScreen(
      onCollectingStatusChanged: _updateCollectingStatus,
      onTabTapped : onTabTapped,
      ),
      FileScreen(),
    ]);
  }


  void _updateCollectingStatus(bool isCollecting) {
    setState(() {
      _isCollecting = isCollecting;
    });
  }

  void onTabTapped(int index) {
    if (_isCollecting) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Pare a coleta antes de sair desta tela."),
        ),
      );
      return; 
    }
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _children[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        onTap: onTabTapped,
        currentIndex: _currentIndex,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings),
            label: AppLocalizations.of(context)!.titleSettings,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.data_usage),
            label: AppLocalizations.of(context)!.titleSensors,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.file_copy),
            label: AppLocalizations.of(context)!.titleFiles,
          ),
        ],
      ),
    );
  }
}

