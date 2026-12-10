import 'package:flutter/foundation.dart';

class UserAccount {
  final String name;
  final String email;
  final String password;

  UserAccount(this.name, this.email, this.password);
}

class Session extends ChangeNotifier {
  final List<UserAccount> accounts = [];
  UserAccount? current;

  String get name => current?.name ?? '';

  String? signUp(String name, String email, String password, String confirm) {
    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();
    if (cleanName.isEmpty) return 'Enter your name';
    if (!cleanEmail.contains('@') || !cleanEmail.contains('.')) {
      return 'Enter a valid email';
    }
    if (password.length < 4) return 'Password is too short';
    if (password != confirm) return 'Passwords do not match';
    for (final account in accounts) {
      if (account.email == cleanEmail) return 'This email is already used';
    }
    final account = UserAccount(cleanName, cleanEmail, password);
    accounts.add(account);
    current = account;
    notifyListeners();
    return null;
  }

  String? signIn(String email, String password) {
    final cleanEmail = email.trim().toLowerCase();
    for (final account in accounts) {
      if (account.email == cleanEmail && account.password == password) {
        current = account;
        notifyListeners();
        return null;
      }
    }
    return 'Incorrect email or password';
  }

  void signOut() {
    current = null;
    notifyListeners();
  }
}

final session = Session();
