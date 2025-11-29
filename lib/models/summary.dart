class Summary {
  final int criticalAlerts;
  final int openAlerts;
  final int closedAlerts;
  final int savedPeople;

  Summary({
    required this.criticalAlerts,
    required this.openAlerts,
    required this.closedAlerts,
    required this.savedPeople,
  });

  factory Summary.fromJson(Map<String, dynamic> json) {
    return Summary(
      criticalAlerts: json['criticalAlerts'],
      openAlerts: json['openAlerts'],
      closedAlerts: json['closedAlerts'],
      savedPeople: json['savedPeople'],
    );
  }
}
