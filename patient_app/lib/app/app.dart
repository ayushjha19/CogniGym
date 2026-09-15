import 'package:flutter/material.dart';
import 'routes.dart';
import 'theme.dart';
import '../screens/splash_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/session/session_overview_screen.dart';
import '../screens/session/session_completed_screen.dart';
import '../screens/games/memory_match_screen.dart';
import '../screens/games/remember_recall_screen.dart';
import '../screens/games/routine_recall_screen.dart';
import '../screens/reminders/reminders_screen.dart';
import '../screens/memory_lane/memory_lane_screen.dart';
import '../screens/voice/voice_companion_screen.dart';
import '../screens/progress/progress_screen.dart';

class CogniGymApp extends StatelessWidget {
  const CogniGymApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CogniGym Patient',
      debugShowCheckedModeBanner: false,
      theme: ElderlyTheme.themeData,
      initialRoute: AppRoutes.splash,
      routes: {
        AppRoutes.splash: (context) => const SplashScreen(),
        AppRoutes.login: (context) => const LoginScreen(),
        AppRoutes.home: (context) => const HomeScreen(),
        AppRoutes.sessionOverview: (context) => const SessionOverviewScreen(),
        AppRoutes.sessionCompleted: (context) => const SessionCompletedScreen(),
        AppRoutes.memoryMatch: (context) => const MemoryMatchScreen(),
        AppRoutes.rememberRecall: (context) => const RememberRecallScreen(),
        AppRoutes.routineRecall: (context) => const RoutineRecallScreen(),
        AppRoutes.reminders: (context) => const RemindersScreen(),
        AppRoutes.memoryLane: (context) => const MemoryLaneScreen(),
        AppRoutes.voiceCompanion: (context) => const VoiceCompanionScreen(),
        AppRoutes.progress: (context) => const ProgressScreen(),
      },
    );
  }
}
