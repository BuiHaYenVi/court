enum UserRole {
  player('Người chơi', 'player'),
  owner('Chủ sân', 'owner'),
  admin('Quản trị viên', 'admin');

  const UserRole(this.label, this.apiValue);

  final String label;
  final String apiValue;
}
