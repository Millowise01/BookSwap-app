class SwapModel {
  final String id;
  final String bookOfferedId;
  final String bookRequestedId;
  final String senderId;
  final String recipientId;
  final String state;
  final DateTime timestamp;

  SwapModel({
    required this.id,
    required this.bookOfferedId,
    required this.bookRequestedId,
    required this.senderId,
    required this.recipientId,
    this.state = 'Pending',
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'bookOfferedId': bookOfferedId,
      'bookRequestedId': bookRequestedId,
      'senderId': senderId,
      'recipientId': recipientId,
      'state': state,
      'timestamp': timestamp.millisecondsSinceEpoch,
    };
  }

  factory SwapModel.fromMap(Map<String, dynamic> map) {
    return SwapModel(
      id: map['id'] ?? '',
      bookOfferedId: map['bookOfferedId'] ?? '',
      bookRequestedId: map['bookRequestedId'] ?? '',
      senderId: map['senderId'] ?? '',
      recipientId: map['recipientId'] ?? '',
      state: map['state'] ?? 'Pending',
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] ?? 0),
    );
  }
}