import 'dart:convert';
import 'dart:io';

void main() async {
  final file = File('test_output.json');
  if (!await file.exists()) {
    print('No test output found');
    return;
  }
  
  final lines = await file.readAsLines();
  final tests = <int, Map<String, dynamic>>{};
  
  for (final line in lines) {
    if (line.trim().isEmpty) continue;
    try {
      if (line.startsWith('[')) {
        final data = jsonDecode(line);
        if (data is List && data.isNotEmpty) {
           final obj = data[0];
           if (obj is Map<String, dynamic>) {
              _processEvent(obj, tests);
           }
        }
      } else {
        final obj = jsonDecode(line);
        if (obj is Map<String, dynamic>) {
            _processEvent(obj, tests);
        }
      }
    } catch (e) {
      // ignore parse errors for non-json lines
    }
  }
  
  final csvFile = File('selenium_test_results.csv');
  final sink = csvFile.openWrite();
  sink.writeln('Test ID,Test Name,Status,Duration (ms),Error');
  
  for (final entry in tests.entries) {
    final t = entry.value;
    if (t['name'].toString().contains('loading')) continue; // Skip loading pseudo-tests
    final id = entry.key;
    final name = '"${t['name']?.toString().replaceAll('"', '""') ?? ''}"';
    final status = t['status'] ?? 'UNKNOWN';
    final time = t['time'] ?? '';
    final error = '"${t['error']?.toString().replaceAll('"', '""') ?? ''}"';
    sink.writeln('$id,$name,$status,$time,$error');
  }
  
  await sink.close();
  print('CSV generated successfully at ${csvFile.absolute.path}');
}

void _processEvent(Map<String, dynamic> event, Map<int, Map<String, dynamic>> tests) {
  if (event['type'] == 'testStart') {
    final test = event['test'];
    if (test != null && test['id'] != null) {
      tests[test['id']] = {
        'name': test['name'],
        'status': 'STARTED',
      };
    }
  } else if (event['type'] == 'testDone') {
    final testID = event['testID'];
    if (testID != null && tests.containsKey(testID)) {
      tests[testID]!['status'] = event['result'];
      if (!tests[testID]!.containsKey('error')) {
          tests[testID]!['error'] = '';
      }
    }
  } else if (event['type'] == 'error') {
    final testID = event['testID'];
    if (testID != null && tests.containsKey(testID)) {
      tests[testID]!['error'] = event['error'];
    }
  }
}
