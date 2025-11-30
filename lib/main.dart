import 'package:evaluacion_sensorial/viewmodels/auth_viewmodel.dart';
import 'package:evaluacion_sensorial/viewmodels/evaluacion_viewmodel.dart';
import 'package:evaluacion_sensorial/viewmodels/plato_viewmodel.dart';
import 'package:evaluacion_sensorial/viewmodels/report_viewmodel.dart';
import 'package:evaluacion_sensorial/views/home_view.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => PlatoViewModel()),
        ChangeNotifierProvider(create: (_) => EvaluacionViewModel()),
        ChangeNotifierProvider(create: (_) => ReportViewModel()),
      ],
      child: MainApp(),
    ),
  );
}


class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Evaluación Sensorial App',
      home: HomeView(),
    );
  }
}
