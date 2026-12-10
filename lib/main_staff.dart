import 'package:eventhub/app_widget.dart';
import 'package:eventhub/bootstrap.dart';
import 'package:eventhub/core/config/app_flavor.dart';

/// Entry point of the Ethio Events Staff app.
void main() {
  AppFlavor.role = AppRole.staff;
  bootstrap(() => const AppWidget());
}
