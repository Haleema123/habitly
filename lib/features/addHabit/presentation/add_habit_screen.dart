import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:habitly/core/constants/app_colors.dart';
import 'package:habitly/core/constants/fonts.dart';
import 'package:habitly/core/widgets/app_bar_widget.dart';
import 'package:habitly/core/widgets/my_button_widget.dart';
import 'package:habitly/core/widgets/my_text_field_widget.dart';
import 'package:habitly/core/widgets/my_text_widget.dart';
import 'package:habitly/features/addHabit/presentation/widgets/color_picker.dart';
import 'package:habitly/features/addHabit/presentation/widgets/reminder_card.dart';
import 'package:habitly/features/home/cubit/habits_cubit.dart';
import 'package:habitly/features/home/data/model/habits.dart';
import 'package:habitly/core/services/reminder_service.dart';
import 'package:habitly/core/widgets/app_snackbar_widget.dart';
import 'package:material_ui/material_ui.dart';

class AddHabitScreen extends StatefulWidget {
  const AddHabitScreen({super.key, this.habitId});

  /// When set, the screen edits this habit instead of creating a new one.
  final String? habitId;

  @override
  State<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends State<AddHabitScreen> {
  final _nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  Habit? _existing;
  int _colorIndex = 0;
  int _repeatIndex = 0; // 0 = Daily, 1 = Weekly
  int _initialRepeat = 0;
  TimeOfDay? _reminder = const TimeOfDay(hour: 8, minute: 0);

  bool get _isEditing => _existing != null;

  @override
  void initState() {
    super.initState();
    final id = widget.habitId;
    if (id == null) return;

    final habit = context
        .read<HabitsCubit>()
        .state
        .habits
        .where((h) => h.id == id)
        .firstOrNull;
    if (habit == null) return;

    _existing = habit;
    _nameController.text = habit.name;
    final colorIndex = HabitColors.all.indexOf(habit.color);
    _colorIndex = colorIndex < 0 ? 0 : colorIndex;
    _repeatIndex = habit.detail == 'Weekly' ? 1 : 0;
    _initialRepeat = _repeatIndex;
    _reminder = habit.reminder;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_reminder != null) {
      final allowed = await ReminderService.instance.requestPermission();
      if (!mounted) return;
      if (!allowed) {
        AppSnackBar.show(
          context,
          'Your habit is saved, but notifications are blocked for Habitly. '
          'You can allow them in your phone settings.',
          type: SnackType.info,
        );
      }
    }
    final cubit = context.read<HabitsCubit>();
    final repeatLabel = _repeatIndex == 0 ? 'Daily' : 'Weekly';
    final name = _nameController.text.trim();
    final existing = _existing;

    if (existing == null) {
      cubit.add(
        Habit(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          name: name,
          detail: repeatLabel,
          icon: Icons.auto_awesome_outlined,
          color: HabitColors.all[_colorIndex],
          reminder: _reminder,
        ),
      );
    } else {
      // Read the latest copy, so completed dates are never overwritten.
      final latest =
          cubit.state.habits.where((h) => h.id == existing.id).firstOrNull ??
          existing;
      cubit.update(
        latest.copyWith(
          name: name,
          // Keep goals like "8 glasses" unless the user changed the repeat.
          detail: _repeatIndex == _initialRepeat ? latest.detail : repeatLabel,
          color: HabitColors.all[_colorIndex],
          reminder: _reminder,
          clearReminder: _reminder == null,
        ),
      );
    }
    context.pop();
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: MyText(
      text: text,
      style: TextStyle(
        fontSize: 13,
        fontFamily: Appfonts.interFont,
        color: AppColors.muted,
        fontWeight: FontWeight.w600,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MyAppBar(backLabel: 'Cancel'),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        MyText(
                          text: _isEditing ? 'Edit habit' : 'New habit',
                          style: TextStyle(
                            fontSize: 32,
                            fontFamily: Appfonts.playFairFont,
                            color: AppColors.ivory,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 24),
                        MyTextField(
                          label: 'Name',
                          hint: 'For example, Morning walk',
                          controller: _nameController,
                          isFloating: false,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Give your habit a name'
                              : null,
                        ),
                        _label('Color'),
                        ColorPicker(
                          selectedIndex: _colorIndex,
                          onChanged: (i) => setState(() => _colorIndex = i),
                        ),
                        const SizedBox(height: 24),
                        // _label('Repeat'),
                        // SegmentedPill(
                        //   options: const ['Daily', 'Weekly'],
                        //   selectedIndex: _repeatIndex,
                        //   onChanged: (i) => setState(() => _repeatIndex = i),
                        // ),
                        // const SizedBox(height: 24),
                        ReminderRow(
                          time: _reminder,
                          onChanged: (t) => setState(() => _reminder = t),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              AppButton(
                text: _isEditing ? 'Save changes' : 'Save habit',
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
