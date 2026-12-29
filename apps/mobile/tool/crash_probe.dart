import 'dart:io';

import 'package:sqlite3/sqlite3.dart';

Future<void> main(List<String> args) async {
  final database = sqlite3.open(args[1]);
  database.execute("PRAGMA cipher = 'chacha20'");
  database.execute("PRAGMA key = 'oneflock-synthetic-crash-probe'");
  database.execute('PRAGMA synchronous = FULL');
  if (args[0] == 'write') {
    database.execute('CREATE TABLE probe (message TEXT NOT NULL)');
    database.execute("INSERT INTO probe VALUES ('committed entry')");
    database.execute('BEGIN IMMEDIATE');
    database.execute("INSERT INTO probe VALUES ('uncommitted entry')");
    stdout.writeln('READY');
    await stdout.flush();
    await stdin.drain<void>();
  } else {
    final rows = database.select('SELECT message FROM probe');
    if (rows.length != 1 || rows.first['message'] != 'committed entry') {
      throw StateError('Unexpected recovery state.');
    }
    stdout.writeln(
      'Recovered one committed entry and discarded the uncommitted entry.',
    );
  }
  database.close();
}
