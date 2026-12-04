class DeviceAccount {
  const DeviceAccount(this.id, this.label);
  final String id, label;
  factory DeviceAccount.fromJson(Map<String, dynamic> json) =>
      DeviceAccount(json['id'] as String, json['label'] as String);
  Map<String, dynamic> toJson() => {'id': id, 'label': label};
}

class AccountSelection {
  const AccountSelection(this.accounts, this.activeId);
  final List<DeviceAccount> accounts;
  final String activeId;
  DeviceAccount get active => accounts.firstWhere((a) => a.id == activeId);
}
