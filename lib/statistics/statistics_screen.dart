import 'package:flutter/material.dart';
import 'package:habo/constants.dart';
import 'package:habo/generated/l10n.dart';
import 'package:habo/habits/habits_manager.dart';
import 'package:habo/navigation/routes.dart';
import 'package:habo/statistics/empty_statistics_image.dart';
import 'package:habo/statistics/overall_statistics_card.dart';
import 'package:habo/statistics/statistics.dart';
import 'package:habo/statistics/statistics_card.dart';
import 'package:habo/navigation/app_state_manager.dart';
import 'package:habo/widgets/habo_glass_background.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:provider/provider.dart';

class StatisticsScreen extends StatefulWidget {
  static MaterialPage page() {
    return MaterialPage(
      name: Routes.statisticsPath,
      key: ValueKey(Routes.statisticsPath),
      child: const StatisticsScreen(),
    );
  }

  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        Provider.of<AppStateManager>(
          context,
          listen: false,
        ).goStatistics(false);
      },
      child: GlassScaffold(
        extendBody: false,
        background: const HaboGlassBackground(),
        appBar: GlassAppBar(
          title: Text(S.of(context).statistics),
          leading: GlassIconButton(
            size: 38,
            iconSize: 20,
            icon: const Icon(Icons.arrow_back_ios_new),
            onPressed: () {
              Provider.of<AppStateManager>(
                context,
                listen: false,
              ).goStatistics(false);
            },
          ),
        ),
        body: FutureBuilder(
          future: Provider.of<HabitsManager>(context).getFutureStatsData(),
          builder:
              (BuildContext context, AsyncSnapshot<AllStatistics> snapshot) {
                if (snapshot.hasData) {
                  if (snapshot.data!.habitsData.isEmpty) {
                    return const EmptyStatisticsImage();
                  } else {
                    return ListView(
                      scrollDirection: Axis.vertical,
                      physics: const BouncingScrollPhysics(),
                      children: [
                        OverallStatisticsCard(
                          total: snapshot.data!.total,
                          habits: snapshot.data!.habitsData.length,
                        ),
                        ListView(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          children: snapshot.data!.habitsData
                              .map(
                                (index) => Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: StatisticsCard(data: index),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    );
                  }
                } else {
                  return const Center(
                    child: CircularProgressIndicator(color: HaboColors.primary),
                  );
                }
              },
        ),
      ),
    );
  }
}
