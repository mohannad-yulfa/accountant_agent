enum ExportFormat {
  pdf('pdf', 'PDF'),
  csv('csv', 'CSV'),
  png('png', 'PNG');

  final String queryValue;
  final String label;

  const ExportFormat(this.queryValue, this.label);
}
