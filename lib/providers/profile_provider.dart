
import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/user_profile.dart';

class ProfileProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  UserProfile? profile;

  Future<void> loadProfile() async {
    profile = await _db.getProfile();

    notifyListeners();
  }

  Future<void> saveProfile(UserProfile user) async {
    await _db.saveProfile(user);

    await loadProfile();
  }
}
