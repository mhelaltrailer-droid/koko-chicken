import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import 'package:koko_chicken/UI/app.dart';
import 'package:koko_chicken/core/app_config.dart';
import 'package:koko_chicken/data/api/api_client.dart';
import 'package:koko_chicken/data/local_json/local_json_service.dart';
import 'package:koko_chicken/features/app_state.dart';
import 'package:koko_chicken/services/location_service.dart';
import 'package:koko_chicken/services/shop_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
  final repo = ShopRepository(
    api: ApiClient(AppConfig.apiBase),
    local: LocalJsonService(),
  );
  await state.init(repo, LocationService());
  runApp(ChangeNotifierProvider.value(value: state, child: const KokoApp()));
}
