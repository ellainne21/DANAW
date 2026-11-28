import 'package:flutter/material.dart';
import 'data.dart';
import 'screens.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Repo.load();
  runApp(const DanawApp());
}

class DanawApp extends StatelessWidget {
  const DanawApp({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([Repo.textScale, Repo.highContrast]),
        builder: (_, __) {
          final hc = Repo.highContrast.value;
          return MaterialApp(
            title: 'DANAW',
            debugShowCheckedModeBanner: false,
            builder: (c, child) => MediaQuery(
                data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(Repo.textScale.value)), child: child!),
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(seedColor: maroon, contrastLevel: hc ? 1.0 : 0.0),
              scaffoldBackgroundColor: hc ? Colors.white : cream,
              navigationBarTheme: const NavigationBarThemeData(backgroundColor: Colors.white, indicatorColor: Color(0xFFF0DDE0)),
              appBarTheme: AppBarTheme(backgroundColor: hc ? Colors.black : gold, foregroundColor: Colors.white),
            ),
            home: Repo.username == null ? const WelcomePage() : const Shell(),
          );
        },
      );
}
