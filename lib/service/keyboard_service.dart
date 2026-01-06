// keyboard_service.dart
import 'package:flutter/services.dart';
import 'dart:async';

class KeyboardService {
  // Stream controller for keyboard input
  final _inputController = StreamController<String>.broadcast();
  Stream<String> get inputStream => _inputController.stream;

  // Buffer to store incoming characters
  String _buffer = '';
  Timer? _bufferTimer;

  KeyboardService() {
    // Set up hardware keyboard listener
    HardwareKeyboard.instance.addHandler(_handleKeyEvent);
  }

  bool _handleKeyEvent(KeyEvent event) {
    // Only process key down events
    if (event is! KeyDownEvent) return false;

    // Convert the key to character
    String? char = event.character;
    if (char == null) {
      // Handle special keys if needed
      if (event.logicalKey == LogicalKeyboardKey.enter) {
        if (_buffer.isNotEmpty) {
          _inputController.add(_buffer);
          _buffer = '';
        }
        return true;
      }
      return false;
    }

    // Add character to buffer
    _buffer += char;

    // Reset buffer timer
    _bufferTimer?.cancel();
    _bufferTimer = Timer(const Duration(milliseconds: 100), () {
      if (_buffer.isNotEmpty) {
        _inputController.add(_buffer);
        _buffer = '';
      }
    });

    // Return false to allow normal text input to work
    return false;
  }

  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    _inputController.close();
    _bufferTimer?.cancel();
  }
}



// For web platform, add this to index.html
/*
<script>
  // Prevent default keyboard behavior
  document.addEventListener('keydown', function(e) {
    if (document.activeElement.tagName !== 'INPUT' && 
        document.activeElement.tagName !== 'TEXTAREA') {
      e.preventDefault();
    }
  });
</script>
*/