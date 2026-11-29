import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:habitly/core/services/reminder_service.dart';
import 'package:habitly/core/utils/date_helpers.dart';
import 'package:habitly/features/auth/data/auth_repository.dart';
import 'package:habitly/features/home/data/model/habits.dart';
import 'package:habitly/features/home/data/repo/habits_repository.dart';

enum HabitsStatus { loading, ready, failure }

class HabitsState extends Equatable {
  const HabitsState({
    this.habits = const [],
    this.status = HabitsStatus.loading,
    this.message,
  });

  final List<Habit> habits;
  final HabitsStatus status;
  final String? message; // a problem to show the user

  @override
  List<Object?> get props => [habits, status, message];
}

class HabitsCubit extends Cubit<HabitsState> {
  HabitsCubit(AuthRepository auth) : super(const HabitsState()) {
    _authSub = auth.authStateChanges.listen(_onUser);
  }

  late final StreamSubscription<User?> _authSub;
  StreamSubscription<List<Habit>>? _habitsSub;
  HabitsRepository? _repo;

  /// Runs when someone logs in or out.
  void _onUser(User? user) {
    _habitsSub?.cancel();
    _habitsSub = null;

    if (user == null) {
      _repo = null;
      ReminderService.instance.clear();
      emit(const HabitsState(status: HabitsStatus.ready));
      return;
    }

    _repo = HabitsRepository(user.uid);
    emit(const HabitsState()); // loading
    _habitsSub = _repo!.watchHabits().listen(
      (habits) {
        if (!isClosed) {
          emit(HabitsState(habits: habits, status: HabitsStatus.ready));
          ReminderService.instance.sync(habits);
        }
      },
      onError: (_) {
        if (!isClosed) {
          emit(
            const HabitsState(
              status: HabitsStatus.failure,
              message: 'Could not load your habits. Check your connection.',
            ),
          );
        }
      },
    );
  }

  void add(Habit habit) => _write(() => _repo!.add(habit));

  void update(Habit habit) => _write(() => _repo!.update(habit));

  void delete(String id) => _write(() => _repo!.delete(id));

  /// Marks the habit done (or not done) on a day. Defaults to today.
  void toggle(String id, [DateTime? day]) {
    final habit = state.habits.where((h) => h.id == id).firstOrNull;
    if (habit == null) return;
    final date = dateOnly(day ?? DateTime.now());
    _write(
      () =>
          _repo!.setDone(id, date, done: !habit.completedDates.contains(date)),
    );
  }

  /// We do not wait for the write: Firestore updates the local copy at once
  /// and syncs when the phone is online. We only react if it fails.
  void _write(Future<void> Function() action) {
    if (_repo == null) return;
    action().catchError((_) {
      if (!isClosed) {
        emit(
          HabitsState(
            habits: state.habits,
            status: HabitsStatus.ready,
            message: 'Could not save your change. Please try again.',
          ),
        );
      }
    });
  }

  @override
  Future<void> close() {
    _authSub.cancel();
    _habitsSub?.cancel();
    return super.close();
  }
}
