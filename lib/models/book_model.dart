class BookModel {
  final String id;
  final String title;
  final String author;
  final String swapFor;
  final String condition;
  final String imageUrl;
  final String ownerId;
  final String status;
  final String? swapOfferId;
  final DateTime createdAt;

  BookModel({
    required this.id,
    required this.title,
    required this.author,
    required this.swapFor,
    required this.condition,
    required this.imageUrl,
    required this.ownerId,
    this.status = 'Active',
    this.swapOfferId,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'swapFor': swapFor,
      'condition': condition,
      'imageUrl': imageUrl,
      'ownerId': ownerId,
      'status': status,
      'swapOfferId': swapOfferId,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  factory BookModel.fromMap(Map<String, dynamic> map) {
    return BookModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      author: map['author'] ?? '',
      swapFor: map['swapFor'] ?? '',
      condition: map['condition'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      ownerId: map['ownerId'] ?? '',
      status: map['status'] ?? 'Active',
      swapOfferId: map['swapOfferId'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
    );
  }
}