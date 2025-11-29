class Acknowledgement {
  final int? id;
  final String phoneNumber;

  Acknowledgement({this.id, required this.phoneNumber});

  factory Acknowledgement.fromJson(Map<String, dynamic> json) {
    return Acknowledgement(
      id: json['id'],
      phoneNumber: json['phoneNumber'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'phoneNumber': phoneNumber,
    };
  }
}
