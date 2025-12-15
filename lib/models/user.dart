enum UserRole {
  admin('Администратор'),
  teacher('Преподаватель'),
  volunteer('Волонтер'),
  participant('Участник'),
  guest('Гость');

  final String displayName;
  const UserRole(this.displayName);

  static UserRole fromPgUsername(String username) {
    return switch (username.toLowerCase()) {
      'it_school_admin' => UserRole.admin,
      'track_teacher' => UserRole.teacher,
      'school_volunteer' => UserRole.volunteer,
      'it_participant' => UserRole.participant,
      _ => UserRole.guest,
    };
  }
}

class User {
  final String id;
  final String username;
  final String fullName;
  final UserRole role;
  final String email;

  User({
    required this.id,
    required this.username,
    required this.fullName,
    required this.role,
    this.email = '',
  });

  factory User.fromPgLogin(String username) {
    final role = UserRole.fromPgUsername(username);
    final fullName = switch (username.toLowerCase()) {
      'it_school_admin' => 'Администратор IT-Школы',
      'track_teacher' => 'Преподаватель трека',
      'school_volunteer' => 'Волонтер школы',
      'it_participant' => 'Участник IT-Школы',
      _ => 'Гость',
    };

    return User(
      id: 'pg_$username',
      username: username,
      fullName: fullName,
      role: role,
      email: '$username@it-school.ru',
    );
  }

  factory User.guest() {
    return User(
      id: '0',
      username: 'guest',
      fullName: 'Гостевой пользователь',
      role: UserRole.guest,
      email: 'guest@it-school.ru',
    );
  }
}