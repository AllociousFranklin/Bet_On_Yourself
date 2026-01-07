part of 'wallet_bloc.dart';

class WalletState extends Equatable {
  final int points;

  const WalletState({required this.points});

  factory WalletState.initial() => const WalletState(points: 1000);

  @override
  List<Object> get props => [points];

  Map<String, dynamic> toJson() {
    return {'points': points};
  }

  factory WalletState.fromJson(Map<String, dynamic> json) {
    return WalletState(points: json['points'] as int);
  }
}
