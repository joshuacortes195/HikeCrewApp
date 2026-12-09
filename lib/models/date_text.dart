import 'package:intl/intl.dart';

// short date like Sat, Nov 7 for the cards
String shortDate(DateTime d) => DateFormat('EEE, MMM d').format(d);

// long date like Saturday, November 7
String longDate(DateTime d) => DateFormat('EEEE, MMMM d').format(d);

// time like 7:00 AM
String timeText(DateTime d) => DateFormat('h:mm a').format(d);
