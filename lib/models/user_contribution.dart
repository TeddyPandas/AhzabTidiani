class UserContribution {
  final String id;
  final String userId;
  final String campaignId;
  final String taskId;
  final int amountContributed;
  final DateTime contributionDate;

  UserContribution({
    required this.id,
    required this.userId,
    required this.campaignId,
    required this.taskId,
    required this.amountContributed,
    required this.contributionDate,
  });

  factory UserContribution.fromJson(Map<String, dynamic> json) {
    return UserContribution(
      id: json['id'],
      userId: json['user_id'],
      campaignId: json['campaign_id'],
      taskId: json['task_id'],
      amountContributed: json['amount_contributed'],
      contributionDate: DateTime.parse(json['contribution_date']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'campaign_id': campaignId,
      'task_id': taskId,
      'amount_contributed': amountContributed,
      'contribution_date': contributionDate.toIso8601String(),
    };
  }

  UserContribution copyWith({
    String? id,
    String? userId,
    String? campaignId,
    String? taskId,
    int? amountContributed,
    DateTime? contributionDate,
  }) {
    return UserContribution(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      campaignId: campaignId ?? this.campaignId,
      taskId: taskId ?? this.taskId,
      amountContributed: amountContributed ?? this.amountContributed,
      contributionDate: contributionDate ?? this.contributionDate,
    );
  }
}
