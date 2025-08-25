class UserCampaign {
  final String id;
  final String userId;
  final String campaignId;
  final DateTime joinedDate;

  UserCampaign({
    required this.id,
    required this.userId,
    required this.campaignId,
    required this.joinedDate,
  });

  factory UserCampaign.fromJson(Map<String, dynamic> json) {
    return UserCampaign(
      id: json['id'],
      userId: json['user_id'],
      campaignId: json['campaign_id'],
      joinedDate: DateTime.parse(json['joined_date']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'campaign_id': campaignId,
      'joined_date': joinedDate.toIso8601String(),
    };
  }

  UserCampaign copyWith({
    String? id,
    String? userId,
    String? campaignId,
    DateTime? joinedDate,
  }) {
    return UserCampaign(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      campaignId: campaignId ?? this.campaignId,
      joinedDate: joinedDate ?? this.joinedDate,
    );
  }
}
