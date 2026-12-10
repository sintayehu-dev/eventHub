import 'package:eventhub/app_widget.dart';
import 'package:eventhub/bootstrap.dart';
import 'package:eventhub/core/config/app_flavor.dart';

/// Entry point of the Ethio Events Organizer app.
void main() {
  AppFlavor.role = AppRole.organizer;
  bootstrap(() => const AppWidget());
}
