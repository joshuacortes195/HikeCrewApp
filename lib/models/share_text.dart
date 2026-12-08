import 'date_text.dart';
import 'hike.dart';

// week 4: the plain text that goes out when you tap share on hike details
String shareText(Hike hike) {
  final lines = [
    hike.title,
    '${longDate(hike.dateTime)} at ${timeText(hike.dateTime)}',
    'Meet at ${hike.spotName}',
    if (hike.formattedAddress.isNotEmpty) hike.formattedAddress,
    '${hike.milesText} mi · ${hike.elevationGainFeet} ft gain',
    'Join the crew on HikeCrew.',
  ];
  return lines.join('\n');
}
