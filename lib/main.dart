import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/routes/app_router.dart';
import 'app/theme/app_theme.dart';
import 'features/predictions/presentation/providers/settlement_service_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const ProviderScope(child: Fanaticos360App()));
}

class Fanaticos360App extends ConsumerWidget {
  const Fanaticos360App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(settlementServiceProvider);
    return MaterialApp.router(
      title: 'Fanáticos 360',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: AppRouter.router,
    );
  }
}
