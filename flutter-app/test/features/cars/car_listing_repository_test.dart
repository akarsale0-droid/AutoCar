import 'package:auto_market/features/cars/car_listing_repository.dart';
import 'package:auto_market/features/cars/car_model.dart';
import 'package:auto_market/core/providers.dart' show MockData;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  final repository = const CarListingRepository();
  final owned = MockData.cars.firstWhere((car) => car.sellerId == 's1');
  final other = MockData.cars.firstWhere((car) => car.sellerId != 's1');

  test('updates and persists an owned demo listing', () async {
    await repository.update(owned, owned.copyWith(price: 1234567));

    final saved = await loadDemoOwnedCars();
    expect(saved, hasLength(1));
    expect(saved.single.id, owned.id);
    expect(saved.single.price, 1234567);
  });

  test('rejects updates to another seller listing', () async {
    await expectLater(
      repository.update(other, other.copyWith(price: 1)),
      throwsStateError,
    );
    expect((await loadDemoOwnedCars()).single.id, owned.id);
  });

  test('deletes and persists an owned demo listing', () async {
    await repository.delete(owned);

    expect(await loadDemoOwnedCars(), isEmpty);
  });

  test('rejects deletion of another seller listing', () async {
    await expectLater(repository.delete(other), throwsStateError);
    expect((await loadDemoOwnedCars()).single.id, owned.id);
  });
}
