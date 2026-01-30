class Review {
  final String id;
  final String customerName;
  final String customerImage;
  final double rating;
  final String comment;
  final DateTime date;
  final String? reply;
  final DateTime? replyDate;

  Review({
    required this.id,
    required this.customerName,
    required this.customerImage,
    required this.rating,
    required this.comment,
    required this.date,
    this.reply,
    this.replyDate,
  });

  Review copyWith({
    String? id,
    String? customerName,
    String? customerImage,
    double? rating,
    String? comment,
    DateTime? date,
    String? reply,
    DateTime? replyDate,
  }) {
    return Review(
      id: id ?? this.id,
      customerName: customerName ?? this.customerName,
      customerImage: customerImage ?? this.customerImage,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      date: date ?? this.date,
      reply: reply ?? this.reply,
      replyDate: replyDate ?? this.replyDate,
    );
  }
}
