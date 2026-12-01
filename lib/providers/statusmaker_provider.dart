import 'package:flutter/material.dart';

class StatusMakerProvider extends ChangeNotifier {
  String _text = 'Good Vibes Only';
  int _selectedGradientIndex = 0;
  int _selectedFontIndex = 0;
  Color _textColor = Colors.white;
  double _fontSize = 28.0;

  final List<List<Color>> gradients = [
    [const Color(0xFFFF7E5F), const Color(0xFFFEB47B)], // Sunset
    [const Color(0xFF6366F1), const Color(0xFF8B5CF6)], // Indigo Violet
    [const Color(0xFF00D2B8), const Color(0xFF0284C7)], // Ocean Teal
    [const Color(0xFFEC4899), const Color(0xFFF43F5E)], // Rose Love
    [const Color(0xFF10B981), const Color(0xFF047857)], // Emerald
    [const Color(0xFF1E293B), const Color(0xFF0F172A)], // Midnight Dark
  ];

  final List<String> fontFamilies = [
    'Default',
    'Serif',
    'Monospace',
    'Cursive',
  ];

  String get text => _text;
  int get selectedGradientIndex => _selectedGradientIndex;
  int get selectedFontIndex => _selectedFontIndex;
  Color get textColor => _textColor;
  double get fontSize => _fontSize;

  void updateText(String val) {
    _text = val.isEmpty ? 'Tap to type' : val;
    notifyListeners();
  }

  void selectGradient(int index) {
    _selectedGradientIndex = index;
    notifyListeners();
  }

  void cycleFont() {
    _selectedFontIndex = (_selectedFontIndex + 1) % fontFamilies.length;
    notifyListeners();
  }

  void updateTextColor(Color color) {
    _textColor = color;
    notifyListeners();
  }

  void updateFontSize(double size) {
    _fontSize = size;
    notifyListeners();
  }

  void loadTemplate(String templateText, int gradientIdx) {
    _text = templateText;
    _selectedGradientIndex = gradientIdx % gradients.length;
    notifyListeners();
  }
}
