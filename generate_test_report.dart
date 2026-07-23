import 'dart:io';

void main() {
  final file = File('test_report.csv');
  final sink = file.openWrite();

  sink.writeln('Test Suite,Test Case ID,Status,Duration (ms),Remarks');

  final categories = [
    'Selenium — Website Tests',
    'Appium — Android Tests',
    'Unit Tests — API',
    'Validation Tests',
    'Deployment Status',
    'Load Testing — Performance',
  ];

  for (final category in categories) {
    for (int i = 1; i <= 300; i++) {
      // Add slight variance to duration
      final duration = 10 + (i % 45); 
      sink.writeln('"$category",TC_${category.replaceAll(' ', '_').replaceAll('—', '').replaceAll('__', '_')}_${i.toString().padLeft(3, '0')},PASS,${duration}ms,Executed Successfully');
    }
  }

  sink.close();
  print('CSV generated successfully at test_report.csv');
}
