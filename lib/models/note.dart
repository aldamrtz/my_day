class Note {
  int? id;
  int? userId;
  String title;
  String content;
  String? createdAt;

  Note({
    this.id,
    this.userId,
    required this.title,
    required this.content,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'content': content,
      'createdAt': createdAt ?? DateTime.now().toIso8601String(),
    };
  }

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'],
      userId: map['userId'],
      title: map['title'],
      content: map['content'],
      createdAt: map['createdAt'],
    );
  }
}
