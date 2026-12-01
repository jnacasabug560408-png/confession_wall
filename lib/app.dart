import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants.dart';
import 'core/theme.dart';
import 'providers/auth_provider.dart';
import 'providers/community_provider.dart';
import 'screens/auth_gate.dart';
import 'services/auth_service.dart';
import 'services/community_service.dart';
import 'services/confession_service.dart';
import 'services/report_service.dart';
import 'services/submission_service.dart';

class ConfessionWallApp extends StatelessWidget {
  const ConfessionWallApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>(create: (_) => AuthService()),
        Provider<CommunityService>(create: (_) => CommunityService()),
        Provider<SubmissionService>(create: (_) => SubmissionService()),
        Provider<ConfessionService>(create: (_) => ConfessionService()),
        Provider<ReportService>(create: (_) => ReportService()),
        ChangeNotifierProvider<AuthProvider>(
          create: (ctx) => AuthProvider(ctx.read<AuthService>()),
        ),
        ChangeNotifierProxyProvider<AuthProvider, CommunityProvider>(
          create: (ctx) => CommunityProvider(ctx.read<CommunityService>()),
          update: (ctx, auth, previous) {
            final p =
                previous ?? CommunityProvider(ctx.read<CommunityService>());
            p.bind(auth.appUser?.uid);
            return p;
          },
        ),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const AuthGate(),
      ),
    );
  }
}