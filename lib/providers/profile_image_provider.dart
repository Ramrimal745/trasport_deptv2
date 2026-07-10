import 'dart:io';
import 'package:flutter/material.dart';

class ProfileProvider extends ChangeNotifier {
  File? _profileImage;

  File? get profileImage => _profileImage;

  void setProfileImage(File file) {
    _profileImage = file;
    notifyListeners(); // 🔥 updates all screens
  }
}