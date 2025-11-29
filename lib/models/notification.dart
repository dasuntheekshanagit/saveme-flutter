import 'package:savesrilanka_flutter/models/location.dart';
import 'package:savesrilanka_flutter/models/contact.dart';
import 'package:savesrilanka_flutter/models/photo.dart';
import 'package:savesrilanka_flutter/models/acknowledgement.dart';

class Notification {
  final int? id;
  final String reporterName;
  final List<Contact>? reporterContacts;
  final Location location;
  final String locationDescription;
  final String incidentType;
  final String severity;
  final bool roadBlocked;
  final bool isOpen;
  final DateTime incidentTime;
  final List<Photo>? photos;
  final List<Acknowledgement>? acknowledgements;
  final int affectedPeople;
  final int affectedChildren;
  final int affectedAdults;
  final int affectedInjured;
  final String comments;
  final double? waterLevel;
  final int trueReports;
  final int spamReports;

  Notification({
    this.id,
    required this.reporterName,
    this.reporterContacts,
    required this.location,
    required this.locationDescription,
    required this.incidentType,
    required this.severity,
    required this.roadBlocked,
    this.isOpen = true,
    required this.incidentTime,
    this.photos,
    this.acknowledgements,
    required this.affectedPeople,
    required this.affectedChildren,
    required this.affectedAdults,
    required this.affectedInjured,
    required this.comments,
    this.waterLevel,
    this.trueReports = 0,
    this.spamReports = 0,
  });

  factory Notification.fromJson(Map<String, dynamic> json) {
    return Notification(
      id: json['id'],
      reporterName: json['reporterName'],
      reporterContacts: (json['reporterContacts'] as List?)
          ?.map((i) => Contact.fromJson(i))
          .toList(),
      location: Location.fromJson(json['location']),
      locationDescription: json['locationDescription'],
      incidentType: json['incidentType'],
      severity: json['severity'],
      roadBlocked: json['roadBlocked'],
      isOpen: json['open'],
      incidentTime: DateTime.parse(json['incidentTime']),
      photos: (json['photos'] as List?)?.map((i) => Photo.fromJson(i)).toList(),
      acknowledgements: (json['acknowledgements'] as List?)
          ?.map((i) => Acknowledgement.fromJson(i))
          .toList(),
      affectedPeople: json['affectedPeople'],
      affectedChildren: json['affectedChildren'],
      affectedAdults: json['affectedAdults'],
      affectedInjured: json['affectedInjured'],
      comments: json['comments'],
      waterLevel: json['waterLevel']?.toDouble(),
      trueReports: json['trueReports'],
      spamReports: json['spamReports'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'reporterName': reporterName,
      'reporterContacts': reporterContacts?.map((e) => e.toJson()).toList(),
      'location': location.toJson(),
      'locationDescription': locationDescription,
      'incidentType': incidentType,
      'severity': severity,
      'roadBlocked': roadBlocked,
      'isOpen': isOpen,
      'incidentTime': incidentTime.toIso8601String(),
      'photos': photos?.map((e) => e.toJson()).toList(),
      'acknowledgements': acknowledgements?.map((e) => e.toJson()).toList(),
      'affectedPeople': affectedPeople,
      'affectedChildren': affectedChildren,
      'affectedAdults': affectedAdults,
      'affectedInjured': affectedInjured,
      'comments': comments,
      'waterLevel': waterLevel,
      'trueReports': trueReports,
      'spamReports': spamReports,
    };
  }
}
