class DemoAccount {
  final String name;
  final String email;
  final String phone;
  final String role; // 'user' | 'moderator'

  const DemoAccount({
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
  });
}

class DemoSession {
  static const demoUser = DemoAccount(
    name: 'Nadya Putri (Demo)',
    email: 'demo@ruangaksi.id',
    phone: '+62 812-9876-5432',
    role: 'user',
  );

  static const demoModerator = DemoAccount(
    name: 'Moderator RuangAksi (Demo)',
    email: 'moderator@ruangaksi.id',
    phone: '+62 811-0000-1234',
    role: 'moderator',
  );

  static DemoAccount current = demoUser;

  static bool login(String email, String password) {
    final normalized = email.trim().toLowerCase();
    if (password != 'demo1234') return false;
    if (normalized == demoUser.email) {
      current = demoUser;
      return true;
    }
    if (normalized == demoModerator.email) {
      current = demoModerator;
      return true;
    }
    return false;
  }

  static void loginAsDemoUser() {
    current = demoUser;
  }

  static void loginAsDemoModerator() {
    current = demoModerator;
  }

  static void logout() {
    current = demoUser;
  }
}
