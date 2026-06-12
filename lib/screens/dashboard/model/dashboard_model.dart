class BirthdayModel {
  final int id;
  final String name;
  final String mobile;
  final String? whatsapp;
  final DateTime? anniversaryDate;
  final int? villageId;
  final String? area;
  final Village? village;

  BirthdayModel({
    required this.id,
    required this.name,
    required this.mobile,
    this.whatsapp,
    this.anniversaryDate,
    this.villageId,
    this.area,
    this.village,
  });

  factory BirthdayModel.fromJson(Map<String, dynamic> json) {
    return BirthdayModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      mobile: json['mobile'] ?? '',
      whatsapp: json['whatsapp'],
      anniversaryDate: json['anniversary_date'] != null
          ? DateTime.tryParse(json['anniversary_date'])
          : null,
      villageId: json['village_id'],
      area: json['area'],
      village:
      json['village'] != null ? Village.fromJson(json['village']) : null,
    );
  }

  BirthdayModel copyWith({
    int? id,
    String? name,
    String? mobile,
    String? whatsapp,
    DateTime? anniversaryDate,
    int? villageId,
    String? area,
    Village? village,
  }) {
    return BirthdayModel(
      id: id ?? this.id,
      name: name ?? this.name,
      mobile: mobile ?? this.mobile,
      whatsapp: whatsapp ?? this.whatsapp,
      anniversaryDate: anniversaryDate ?? this.anniversaryDate,
      villageId: villageId ?? this.villageId,
      area: area ?? this.area,
      village: village ?? this.village,
    );
  }
}
class Village {
  final int id;
  final String name;

  Village({
    required this.id,
    required this.name,
  });

  factory Village.fromJson(Map<String, dynamic> json) {
    return Village(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
    );
  }

  Village copyWith({
    int? id,
    String? name,
  }) {
    return Village(
      id: id ?? this.id,
      name: name ?? this.name,
    );
  }
}

class SocialLinksModel {
  final String? facebookLink;
  final String? whatsappLink;
  final String? instagramLink;
  final String? linkedinLink;
  final String? twitterLink;
  final String? emailLink;
  final String? youtubeLink;

  SocialLinksModel({
    this.facebookLink,
    this.whatsappLink,
    this.instagramLink,
    this.linkedinLink,
    this.twitterLink,
    this.emailLink,
    this.youtubeLink,
  });

  factory SocialLinksModel.fromJson(Map<String, dynamic> json) {
    return SocialLinksModel(
      facebookLink: json['facebook_link'],
      whatsappLink: json['whatsapp_link'],
      instagramLink: json['instagram_link'],
      linkedinLink: json['linkedin_link'],
      twitterLink: json['twitter_link'],
      emailLink: json['email_link'],
      youtubeLink: json['youtube_link'],
    );
  }
}

class DashboardCountersModel {
  final int newEventCount;
  final int newCustomerCount;
  final int newGalleryCount;
  final int newCommitteeCount;

  DashboardCountersModel({
    this.newEventCount = 0,
    this.newCustomerCount = 0,
    this.newGalleryCount = 0,
    this.newCommitteeCount = 0,
  });

  factory DashboardCountersModel.fromJson(Map<String, dynamic> json) {
    return DashboardCountersModel(
      newEventCount: json['new_event_count'] ?? 0,
      newCustomerCount: json['new_customer_count'] ?? 0,
      newGalleryCount: json['new_gallery_count'] ?? 0,
      newCommitteeCount: json['new_committee_count'] ?? 0,
    );
  }
}
