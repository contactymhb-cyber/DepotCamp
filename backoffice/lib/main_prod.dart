import 'package:depotcamp_backoffice/environment.dart';
import 'package:depotcamp_backoffice/main.dart';

Future<void> main() async {
  await app(Environment.prod);
}
