String formatDate(DateTime date) {
  final local = date.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final month = local.month.toString().padLeft(2, '0');
  return '$day/$month/${local.year}';
}

String formatPeriod(DateTime startedAt, DateTime? endedAt) {
  final end = endedAt == null ? 'Sekarang' : formatDate(endedAt);
  return '${formatDate(startedAt)} - $end';
}
