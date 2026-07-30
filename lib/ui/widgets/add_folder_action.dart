import 'package:declar_ui/declar_ui.dart';
import 'package:file_picker/file_picker.dart';

import '../../i18n/strings.g.dart';
import '../../platform/storage_access.dart';
import '../screens/add_folder_screen.dart';

Future<void> addFolderFlow(BuildContext context) async {
  if (!await ensureStorageAccess()) {
    if (context.mounted) context.showSnackBar(context.t.folders.storageDenied);
    return;
  }
  final path = await FilePicker.platform.getDirectoryPath();
  if (path != null && context.mounted) {
    await showAddFolderFlow(context, resolveAndroidDirectory(path));
  }
}
