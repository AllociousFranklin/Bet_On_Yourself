import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:bet_on_yourself/ranking/leaderboard_repository.dart';

part 'wallet_event.dart';
part 'wallet_state.dart';

class WalletBloc extends HydratedBloc<WalletEvent, WalletState> {
  final LeaderboardRepository _repository;

  WalletBloc({LeaderboardRepository? repository})
      : _repository = repository ?? LeaderboardRepository(),
        super(WalletState.initial()) {
    on<UpdateBalance>((event, emit) {
      final newPoints = state.points + event.amount;
      emit(WalletState(points: newPoints));

      // Sync to Cloud
      _repository.saveScore(newPoints);
      _repository.logTransaction(event.amount, event.reason, newPoints);
    });
  }

  @override
  WalletState? fromJson(Map<String, dynamic> json) {
    return WalletState.fromJson(json);
  }

  @override
  Map<String, dynamic>? toJson(WalletState state) {
    return state.toJson();
  }
}
