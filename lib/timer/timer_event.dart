part of 'timer_bloc.dart';

sealed class TimerEvent extends Equatable {
  const TimerEvent();
  @override
  List<Object> get props => [];
}

class TimerStarted extends TimerEvent {
  final int duration;
  const TimerStarted({required this.duration});
}

class _TimerTicked extends TimerEvent {
  final int duration;
  const _TimerTicked({required this.duration});
}

class TimerStopped extends TimerEvent {}

class TimerReset extends TimerEvent {}
