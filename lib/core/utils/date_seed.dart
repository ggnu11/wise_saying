int calculateStartIndex(DateTime date, int total) {
  if (total <= 0) return 0;
  final seed = date.year * 10000 + date.month * 100 + date.day;
  return seed % total;
}
