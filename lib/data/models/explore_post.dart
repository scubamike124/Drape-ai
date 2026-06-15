/// A discover-feed post from another user/creator.
class ExplorePost {
  const ExplorePost({
    required this.id,
    required this.imageUrl,
    required this.author,
    required this.authorHandle,
    this.caption = '',
    this.likes = 0,
    this.saved = false,
  });

  final String id;
  final String imageUrl;
  final String author;
  final String authorHandle;
  final String caption;
  final int likes;
  final bool saved;

  ExplorePost copyWith({bool? saved, int? likes}) {
    return ExplorePost(
      id: id,
      imageUrl: imageUrl,
      author: author,
      authorHandle: authorHandle,
      caption: caption,
      likes: likes ?? this.likes,
      saved: saved ?? this.saved,
    );
  }
}
