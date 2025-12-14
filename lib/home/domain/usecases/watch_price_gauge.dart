import "package:depotcamp/core/domain/usecases/master_usecases.dart";
import "package:depotcamp/home/domain/entities/price_gauge.dart";
import "package:depotcamp/home/domain/repository/home_repository.dart";

class UseCaseWatchPriceGauge implements UseCaseStreamNoParams<PriceGauge?> {
  final HomeRepository _repository;

  UseCaseWatchPriceGauge({required HomeRepository repository})
      : _repository = repository;

  @override
  Stream<PriceGauge?> call() => _repository.watchPriceGauge();
}

