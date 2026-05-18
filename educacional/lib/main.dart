import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/app_router.dart';
import 'config/supabase_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SupabaseConfig.initialize();

  runApp(const StreamingAcademicoApp());
}

class StreamingAcademicoApp extends StatelessWidget {
  const StreamingAcademicoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Streaming Acadêmico',
      theme: ThemeData(
        primaryColor: Colors.green.shade700,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.light,
          primary: Colors.green.shade700,
          secondary: Colors.green.shade300,
        ),
        scaffoldBackgroundColor: Colors.green.shade50,
        useMaterial3: true,
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.green.shade50,
          foregroundColor: Colors.green.shade700,
          elevation: 0,
        ),
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          backgroundColor: Colors.white,
          selectedItemColor: Colors.green.shade700,
          unselectedItemColor: Colors.grey.shade600,
        ),
      ),
      routerConfig: AppRouter.router,
    );
  }
}
