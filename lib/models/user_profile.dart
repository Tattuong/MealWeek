class UserProfile {
  final String name;
  final double? bodyWeightKg;
  final String avatarEmoji;

  factory UserProfile.empty() => const UserProfile(name: '', avatarEmoji: '🍽️');

  const UserProfile({
    this.name = '',
    this.bodyWeightKg,
    this.avatarEmoji = '🍽️',
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'bodyWeightKg': bodyWeightKg,
        'avatarEmoji': avatarEmoji,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        name: json['name'] as String? ?? '',
        bodyWeightKg: (json['bodyWeightKg'] as num?)?.toDouble(),
        avatarEmoji: json['avatarEmoji'] as String? ?? '🍽️',
      );

  UserProfile copyWith({
    String? name,
    double? bodyWeightKg,
    String? avatarEmoji,
  }) =>
      UserProfile(
        name: name ?? this.name,
        bodyWeightKg: bodyWeightKg ?? this.bodyWeightKg,
        avatarEmoji: avatarEmoji ?? this.avatarEmoji,
      );
}
