import 'package:flutter/material.dart';
import '../services/prefs_service.dart';
import '../main.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _currentTheme = 'system';
  String _currentLanguage = 'en';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final theme = await PrefsService.getTheme();
    String lang = await PrefsService.getLanguage();
    
    // Validate language to prevent DropdownButton crash
    const supportedLanguages = ['en', 'km', 'ja'];
    if (!supportedLanguages.contains(lang)) {
      lang = 'en';
    }

    setState(() {
      _currentTheme = theme;
      _currentLanguage = lang;
    });
  }

  void _updateTheme(String? newTheme) {
    if (newTheme == null) return;
    
    PrefsService.setTheme(newTheme);
    setState(() {
      _currentTheme = newTheme;
    });

    // Update global app state
    ThemeMode mode;
    switch (newTheme) {
      case 'light': mode = ThemeMode.light; break;
      case 'dark': mode = ThemeMode.dark; break;
      case 'system':
      default: mode = ThemeMode.system; break;
    }
    MyApp.of(context)?.updateTheme(mode);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Theme updated to $newTheme')),
    );
  }

  void _updateLanguage(String? newLang) {
    if (newLang == null) return;

    PrefsService.setLanguage(newLang);
    setState(() {
      _currentLanguage = newLang;
    });

    // Update global app state
    MyApp.of(context)?.updateLanguage(newLang);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Language updated to $newLang')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            title: const Text('Theme Mode'),
            trailing: DropdownButton<String>(
              value: _currentTheme,
              onChanged: _updateTheme,
              items: const [
                DropdownMenuItem(value: 'light', child: Text('Light')),
                DropdownMenuItem(value: 'dark', child: Text('Dark')),
                DropdownMenuItem(value: 'system', child: Text('System')),
              ],
            ),
          ),
          const Divider(),
          ListTile(
            title: const Text('Language'),
            trailing: DropdownButton<String>(
              value: _currentLanguage,
              onChanged: _updateLanguage,
              items: const [
                DropdownMenuItem(value: 'en', child: Text('English')),
                DropdownMenuItem(value: 'km', child: Text('Khmer')),
                DropdownMenuItem(value: 'ja', child: Text('Japanese')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
