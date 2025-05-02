part of 'barcode_scanner_cubit.dart';

enum BarcodeScannerStatus { initializing, ready, found, error }

class BarcodeScannerState extends Equatable {
  final BarcodeScannerStatus status;
  final String? scannedValue;
  final String? errorMessage;

  const BarcodeScannerState({
    this.status = BarcodeScannerStatus.initializing,
    this.scannedValue,
    this.errorMessage,
  });

  BarcodeScannerState copyWith({
    BarcodeScannerStatus? status,
    String? scannedValue,
    String? errorMessage,
  }) {
    return BarcodeScannerState(
      status: status ?? this.status,
      scannedValue: scannedValue ?? this.scannedValue,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, scannedValue, errorMessage];
}
