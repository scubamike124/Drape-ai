/// The user's public/profile data.
class UserProfile {
  const UserProfile({
    required this.id,
    required this.displayName,
    required this.handle,
    this.bio = '',
    this.isPublic = false,
    this.isCreator = false,
    required this.referralCode,
    this.referralsCompleted = 0,
    this.avatarUrl,
    this.isPro = false,
  });

  final String id;
  final String displayName;
  final String handle; // without @
  final String bio;
  final bool isPublic;
  final bool isCreator;
  final String referralCode;
  final int referralsCompleted; // 3 friends = 1 month Pro
  final String? avatarUrl;
  final bool isPro;

  UserProfile copyWith({
    String? id,
    String? displayName,
    String? handle,
    String? bio,
    bool? isPublic,
    bool? isCreator,
    String? referralCode,
    int? referralsCompleted,
    String? avatarUrl,
    bool? isPro,
  }) {
    return UserProfile(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      handle: handle ?? this.handle,
      bio: bio ?? this.bio,
      isPublic: isPublic ?? this.isPublic,
      isCreator: isCreator ?? this.isCreator,
      referralCode: referralCode ?? this.referralCode,
      referralsCompleted: referralsCompleted ?? this.referralsCompleted,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isPro: isPro ?? this.isPro,
    );
  }
}
