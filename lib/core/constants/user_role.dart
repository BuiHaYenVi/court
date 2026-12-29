enum UserRole {
  player('Người chơi', 'player'),
  owner('Chủ sân', 'owner');

  const UserRole(this.label, this.apiValue);

  final String label;
  final String apiValue;
}
