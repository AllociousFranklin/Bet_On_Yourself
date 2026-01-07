part of 'wallet_bloc.dart';

sealed class WalletEvent extends Equatable {
  const WalletEvent();

  @override
  List<Object> get props => [];
}

class UpdateBalance extends WalletEvent {
  final int amount;
  final String reason;

  const UpdateBalance(this.amount, {this.reason = 'Transaction'});

  @override
  List<Object> get props => [amount, reason];
}
