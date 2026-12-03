enum UpdateStatus { none, recommended, required }

class UpdatePolicy {
  const UpdatePolicy({
    required this.status,
    required this.minSupportedBuild,
    required this.latestBuild,
    this.latestVersion = '',
    this.updateUrl = '',
    this.message = '',
  });

  final UpdateStatus status;
  final int minSupportedBuild;
  final int latestBuild;

  /// Store version shown in the app, for example `1.0.2`.
  final String latestVersion;
  final String updateUrl;
  final String message;

  factory UpdatePolicy.fromJson(Map<String, Object?> json) {
    final status = switch (json['status']) {
      'required' => UpdateStatus.required,
      'recommended' => UpdateStatus.recommended,
      _ => UpdateStatus.none,
    };
    return UpdatePolicy(
      status: status,
      minSupportedBuild: _asInt(json['min_supported_build']),
      latestBuild: _asInt(json['latest_build']),
      latestVersion: json['latest_version'] is String
          ? (json['latest_version']! as String).trim()
          : '',
      updateUrl: json['update_url'] is String
          ? json['update_url']! as String
          : '',
      message: json['message'] is String ? json['message']! as String : '',
    );
  }

  Map<String, Object> toJson() {
    return <String, Object>{
      'status': status.name,
      'min_supported_build': minSupportedBuild,
      'latest_build': latestBuild,
      'latest_version': latestVersion,
      'update_url': updateUrl,
      'message': message,
    };
  }
}

int _asInt(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  return 0;
}
