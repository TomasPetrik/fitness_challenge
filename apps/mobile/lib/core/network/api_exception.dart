class ApiRejected implements Exception {
  const ApiRejected([this.detail]);

  final String? detail;

  @override
  String toString() => detail ?? 'ApiRejected';
}
