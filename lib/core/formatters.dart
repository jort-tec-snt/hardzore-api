import 'package:intl/intl.dart';

final _money = NumberFormat.currency(locale: 'en_US', symbol: 'US\$ ');

String formatMoney(double value) => _money.format(value);
