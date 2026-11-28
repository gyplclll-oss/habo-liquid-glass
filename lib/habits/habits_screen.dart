import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';
import 'package:habo/constants.dart';
import 'package:habo/generated/l10n.dart';
import 'package:habo/notifications.dart';
import 'package:provider/provider.dart';
import 'package:habo/habits/calendar_column.dart';
import 'package:habo/habits/habits_manager.dart';
import 'package:habo/settings/settings_manager.dart';
import 'package:habo/navigation/navigation.dart';
import 'package:habo/widgets/sync_status_indicator.dart';
import 'package:habo/widgets/habo_glass_background.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

class HabitsScreen extends StatefulWidget {
  static MaterialPage page() {
    return MaterialPage(
      name: Routes.habitsPath,
      key: ValueKey(Routes.habitsPath),
      child: const HabitsScreen(),
    );
  }

  const HabitsScreen({super.key});

  @override
  State<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends State<HabitsScreen> {
  @override
  void initState() {
    super.initState();
    if (platformSupportsNotifications()) {
      Future.delayed(const Duration(seconds: 0), () async {
        if (!mounted) return;
        showNotificationDialog(context);
      });
    }
  }

  void _showArchivedHabitsDialog(BuildContext context) {
    final habitsManager = Provider.of<HabitsManager>(context, listen: false);
    final archivedHabits = habitsManager.archivedHabits;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: GlassContainer.card(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: SizedBox(
              width: double.maxFinite,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    S.of(context).archivedHabits,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 300,
                    child: archivedHabits.isEmpty
                        ? Center(
                            child: Text(
                              S.of(context).noArchivedHabits,
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),
                          )
                        : ListView.builder(
                            itemCount: archivedHabits.length,
                            itemBuilder: (context, index) {
                              final habit = archivedHabits[index];
                              return ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(habit.habitData.title),
                                trailing: GlassIconButton(
                                  size: 36,
                                  iconSize: 20,
                                  icon: const Icon(Icons.unarchive),
                                  onPressed: () {
                                    habitsManager.unarchiveHabit(
                                      habit.habitData.id!,
                                    );
                                    Navigator.of(context).pop();
                                  },
                                ),
                                onTap: () {
                                  Navigator.of(context).pop();
                                  Provider.of<AppStateManager>(
                                    context,
                                    listen: false,
                                  ).goEditHabit(habit.habitData);
                                },
                              );
                            },
                          ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(S.of(context).close),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppStateManager>(
      builder: (context, appStateManager, child) {
        final iconColor = Theme.of(context).colorScheme.onSurfaceVariant;
        return GlassScaffold(
          extendBody: false,
          background: const HaboGlassBackground(),
          appBar: GlassAppBar(
            title: const Text(
              'Habo',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            actions: <Widget>[
              const SyncStatusIndicator(),
              GlassIconButton(
                size: 38,
                iconSize: 20,
                icon: Icon(
                  Icons.archive,
                  semanticLabel: S.of(context).archivedHabits,
                  color: iconColor,
                ),
                onPressed: () {
                  Provider.of<HabitsManager>(
                    context,
                    listen: false,
                  ).hideSnackBar();
                  _showArchivedHabitsDialog(context);
                },
              ),
              GlassIconButton(
                size: 38,
                iconSize: 20,
                icon: Icon(
                  Icons.bar_chart,
                  semanticLabel: S.of(context).statistics,
                  color: iconColor,
                ),
                onPressed: () {
                  Provider.of<HabitsManager>(
                    context,
                    listen: false,
                  ).hideSnackBar();
                  Provider.of<AppStateManager>(
                    context,
                    listen: false,
                  ).goStatistics(true);
                },
              ),
              GlassIconButton(
                size: 38,
                iconSize: 20,
                icon: Icon(
                  Icons.settings,
                  semanticLabel: S.of(context).settings,
                  color: iconColor,
                ),
                onPressed: () {
                  Provider.of<AppStateManager>(
                    context,
                    listen: false,
                  ).goSettings(true);
                  Provider.of<HabitsManager>(
                    context,
                    listen: false,
                  ).hideSnackBar();
                },
              ),
            ],
          ),
          body: const CalendarColumn(),
          bodyOverlays: [
            Positioned(
              right: 20,
              bottom: MediaQuery.paddingOf(context).bottom + 24,
              child: GlassButton(
                onTap: () {
                  Provider.of<AppStateManager>(
                    context,
                    listen: false,
                  ).goCreateHabit(true);
                  Provider.of<HabitsManager>(
                    context,
                    listen: false,
                  ).hideSnackBar();
                },
                icon: Icon(
                  Icons.add,
                  color: HaboColors.primary,
                  semanticLabel: S.of(context).add,
                  size: 32,
                ),
                width: 62,
                height: 62,
                iconSize: 32,
              ),
            ),
          ],
        );
      },
    );
  }

  void showNotificationDialog(BuildContext context) {
    AwesomeNotifications().isNotificationAllowed().then((isAllowed) {
      if (!isAllowed) {
        if (!context.mounted) return;
        showRestoreDialog(context);
      } else {
        resetNotifications();
      }
    });
  }

  void showRestoreDialog(BuildContext context) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.info,
      headerAnimationLoop: false,
      animType: AnimType.bottomSlide,
      title: S.of(context).notifications,
      desc: S.of(context).haboNeedsPermission,
      btnOkText: S.of(context).allow,
      btnCancelText: S.of(context).cancel,
      btnCancelColor: Colors.grey,
      btnOkColor: HaboColors.primary,
      btnCancelOnPress: () {},
      btnOkOnPress: () {
        AwesomeNotifications().requestPermissionToSendNotifications().then((
          value,
        ) {
          resetNotifications();
        });
      },
    ).show();
  }

  void resetNotifications() {
    Provider.of<SettingsManager>(context, listen: false).resetAppNotification();
    Provider.of<HabitsManager>(
      context,
      listen: false,
    ).resetHabitsNotifications();
  }
}
