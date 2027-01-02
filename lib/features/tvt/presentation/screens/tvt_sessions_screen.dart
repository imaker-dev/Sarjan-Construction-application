import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/widgets/app_common_app_bar.dart';
import 'package:sarjan_construction/features/tvt/presentation/constants/tvt_strings.dart';
import 'package:sarjan_construction/features/tvt/presentation/widgets/workforce_tvt_section.dart';

class TvtSessionsScreen extends StatelessWidget {
  final String? siteId;

  const TvtSessionsScreen({super.key, this.siteId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppCommonAppBar(title: TvtStrings.tvtSessions),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: WorkforceTvtSection(siteId: siteId),
      ),
    );
  }
}
