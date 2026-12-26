import 'package:auto_market/core/utils/formatters.dart';
import 'package:auto_market/features/cars/car_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Formatters', () {
    test('dual price shows local + USD', () {
      final s = Formatters.dualPrice(118000);
      expect(s, contains('118,000'));
      expect(s, contains('\$'));
    });
    test('km formatting', () => expect(Formatters.km(45000), '45,000 كم'));
    test('relative date today', () => expect(Formatters.relativeDate(DateTime.now()), 'اليوم'));
  });

  group('BodyParts', () {
    test('all original = 100%', () => expect(BodyParts.scorePercent(BodyParts.allOriginal()), 100));
    test('score drops with painted/replaced panels', () {
      final p = {...BodyParts.allOriginal(), 'hood': PartState.painted, 'trunk': PartState.replaced};
      expect(BodyParts.scorePercent(p), 80);
    });
  });

  group('Car model', () {
    test('json round-trip keeps body parts', () {
      final car = Car(
        id: '1', brandId: 'b1', brandName: 'تويوتا', modelId: 'm1', modelName: 'كامري',
        year: 2023, price: 118000, km: 12000, condition: CarCondition.used,
        fuel: 'بنزين', transmission: 'أوتوماتيك', bodyType: 'سيدان',
        city: 'الرياض', color: 'أبيض', images: const ['a.jpg'],
        bodyParts: const {'hood': PartState.painted},
        sellerId: 's1', sellerName: 'معرض',
      );
      final back = Car.fromJson(car.toJson());
      expect(back.bodyParts['hood'], PartState.painted);
      expect(back.price, 118000);
    });
  });
}
