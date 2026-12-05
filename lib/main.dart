abstract class Drink {
  final String name;
  final double basePrice;
  final String size;
  final List<String> additives;

  Drink({
    required this.name,
    required this.basePrice,
    required this.size,
    List<String>? additives,
  }) : additives = additives ?? [];

  double get sizeExtra {
    switch (size) {
      case "S":
        return 0.0;
      case "M":
        return 200.0;
      case "L":
        return 400.0;
      default:
        return 0.0;
    }
  }

  double get additivesPrice => additives.length * 150.0;

  double get unitPrice => basePrice + sizeExtra + additivesPrice;

  String get additivesLabel =>
      additives.isEmpty ? "без добавок" : additives.join(", ");

  String describe();
}

class CoffeeDrink extends Drink {
  final bool extraShot;

  CoffeeDrink({
    required super.name,
    required super.basePrice,
    required super.size,
    super.additives,
    this.extraShot = false,
  });

  @override
  double get unitPrice => super.unitPrice + (extraShot ? 250.0 : 0.0);

  @override
  String describe() {
    String shotInfo = extraShot ? ", доп. шот (+250.0 тг)" : "";
    return "Кофе «$name» ($size$shotInfo) — ${unitPrice.toStringAsFixed(1)} тг/шт | добавки: $additivesLabel";
  }
}

class TeaDrink extends Drink {
  final String teaType;

  TeaDrink({
    required super.name,
    required super.basePrice,
    required super.size,
    super.additives,
    this.teaType = "листовой",
  });

  @override
  String describe() {
    return "Чай «$name» ($teaType, $size) — ${unitPrice.toStringAsFixed(1)} тг/шт | добавки: $additivesLabel";
  }
}

class OrderItem {
  final Drink drink;
  int quantity;

  OrderItem({required this.drink, required this.quantity});

  int get freeCups => quantity ~/ 5;

  int get chargeableCups => quantity - freeCups;

  double get subtotal => drink.unitPrice * chargeableCups;
}

class Order {
  final String baristaName;
  final String day;
  final bool hasLoyaltyCard;
  final String? promoCode;
  final List<OrderItem> _items = [];

  static const int maxAdditives = 3;
  static const int maxCupsPerPosition = 20;

  Order({
    required this.baristaName,
    required this.day,
    required this.hasLoyaltyCard,
    this.promoCode,
  });

  List<OrderItem> get items => List.unmodifiable(_items);

  bool addItem(Drink drink, int quantity) {
    if (quantity <= 0) {
      print("Ошибка: количество чашек должно быть больше 0");
      return false;
    }
    if (quantity > maxCupsPerPosition) {
      print("Ошибка: больше $maxCupsPerPosition чашек за раз нельзя");
      return false;
    }
    if (drink.additives.length > maxAdditives) {
      print("Ошибка: максимум $maxAdditives добавки в напитке «${drink.name}»");
      return false;
    }

    _items.add(OrderItem(drink: drink, quantity: quantity));
    return true;
  }

  bool addAdditiveToItem(int itemIndex, String additive) {
    if (itemIndex < 0 || itemIndex >= _items.length) {
      print("Ошибка: позиция заказа не найдена");
      return false;
    }
    List<String> list = _items[itemIndex].drink.additives;
    if (list.contains(additive)) {
      print("Добавка «$additive» уже есть в заказе");
      return false;
    }
    if (list.length >= maxAdditives) {
      print("Нельзя добавить «$additive»: максимум $maxAdditives добавки");
      return false;
    }
    list.add(additive);
    print("Добавлено: $additive");
    return true;
  }

  bool removeAdditiveFromItem(int itemIndex, String additive) {
    if (itemIndex < 0 || itemIndex >= _items.length) {
      print("Ошибка: позиция заказа не найдена");
      return false;
    }
    List<String> list = _items[itemIndex].drink.additives;
    if (!list.contains(additive)) {
      print("Добавки «$additive» нет в заказе, удалять нечего");
      return false;
    }
    list.remove(additive);
    print("Удалено: $additive");
    return true;
  }

  double getRawSum() {
    double total = 0.0;
    for (var item in _items) {
      total += item.subtotal;
    }
    return total;
  }

  int getDiscountPercent() {
    double sum = getRawSum();
    int cardOrSumDiscount = 0;
    if (hasLoyaltyCard) {
      cardOrSumDiscount = 10;
    } else if (sum >= 5000) {
      cardOrSumDiscount = 5;
    }

    int promoDiscount = 0;
    String? code = promoCode?.trim().toUpperCase();
    if (code == "COFFEE10") {
      promoDiscount = 10;
    } else if (code == "SMART5") {
      promoDiscount = 5;
    }

    int result = cardOrSumDiscount + promoDiscount;
    return result > 25 ? 25 : result;
  }

  double getDiscountAmount() {
    return getRawSum() * getDiscountPercent() / 100;
  }

  double getTotal() {
    double raw = getRawSum();
    double total = raw - getDiscountAmount();
    return total < 0 ? 0.0 : total;
  }

  int getBonusPoints() {
    return hasLoyaltyCard ? (getTotal() * 0.05).round() : 0;
  }

  String getDayGift() {
    switch (day) {
      case "Понедельник":
        return "Тяжёлый день! Дополнительный шот эспрессо бесплатно";
      case "Среда":
        return "Середина недели! Печенье в подарок";
      case "Пятница":
        return "Ура, пятница! Круассан в подарок";
      case "Суббота":
      case "Воскресенье":
        return "Выходные! Маршмеллоу в подарок";
      default:
        return "Сегодня подарка нет";
    }
  }

  void printPreparationSteps() {
    for (var item in _items) {
      int step = 1;
      while (step <= item.quantity) {
        print("Готовим ${item.drink.name}: чашка №$step");
        step++;
      }
    }
  }

  void printReceipt(Payment payment) {
    print("");
    print("======= ЧЕК: Coffee Break =======");
    print("Сегодня: $day");
    print("Бариста: $baristaName");
    print("---------------------------------");

    for (var item in _items) {
      print(item.drink.describe());
      String sweetness = item.drink.additives.contains("карамель")
          ? "Сладкий напиток"
          : "Обычный напиток";
      print(
        "$sweetness | Кол-во: ${item.quantity} шт. | Сумма позиции: ${item.subtotal.toStringAsFixed(1)} тг",
      );
      if (item.freeCups > 0) {
        print("Акция «5-я чашка в подарок»: бесплатно ${item.freeCups} шт.");
      }
      print("---------------------------------");
    }

    double rawSum = getRawSum();
    int percent = getDiscountPercent();
    double discount = getDiscountAmount();
    double total = getTotal();
    String promoText = promoCode == null || promoCode!.trim().isEmpty
        ? "не указан (без промо-скидки)"
        : promoCode!;

    print("Сумма: ${rawSum.toStringAsFixed(1)} тг");
    print("Карта лояльности: ${hasLoyaltyCard ? "есть" : "нет"}");
    print("Промокод: $promoText");
    print("Скидка $percent%: -${discount.toStringAsFixed(1)} тг");
    print("ИТОГО: ${total.toStringAsFixed(1)} тг");
    payment.pay(total);
    if (hasLoyaltyCard) {
      print("Начислено бонусов: ${getBonusPoints()}");
    }
    print("Подарок дня: ${getDayGift()}");
    print("=================================");
    print("Спасибо за покупку!");
  }
}

abstract class Payment {
  void pay(double amount);
}

class CardPayment extends Payment {
  final String last4Digits;

  CardPayment({this.last4Digits = "4242"});

  @override
  void pay(double amount) {
    print("Оплата картой (*$last4Digits): ${amount.toStringAsFixed(1)} тг");
  }
}

class CashPayment extends Payment {
  final double cashGiven;

  CashPayment({required this.cashGiven});

  @override
  void pay(double amount) {
    if (cashGiven < amount) {
      print(
        "Оплата наличными: внесено ${cashGiven.toStringAsFixed(1)} тг, не хватает ${(amount - cashGiven).toStringAsFixed(1)} тг",
      );
    } else {
      double change = cashGiven - amount;
      print(
        "Оплата наличными: ${amount.toStringAsFixed(1)} тг (сдача: ${change.toStringAsFixed(1)} тг)",
      );
    }
  }
}

class QrPayment extends Payment {
  @override
  void pay(double amount) {
    print("Оплата по QR-коду: ${amount.toStringAsFixed(1)} тг");
  }
}

void main() {
  Map<String, double> baseMenu = {
    "Эспрессо": 800.0,
    "Американо": 900.0,
    "Капучино": 1150.0,
    "Латте": 1200.5,
    "Раф": 1400.0,
    "Матча латте": 1350.0,
    "Улун": 950.0,
  };

  print("В каталоге ${baseMenu.length} позиций:");
  List<String> titles = baseMenu.keys.toList();
  for (int i = 0; i < titles.length; i++) {
    String title = titles[i];
    print("${i + 1}. $title — ${baseMenu[title]!.toStringAsFixed(1)} тг");
  }

  var expensiveMenu = baseMenu.entries.where((entry) => entry.value > 1100.0);
  print("Позиции дороже 1100.0 тг:");
  expensiveMenu.forEach((entry) {
    print("- ${entry.key}: ${entry.value.toStringAsFixed(1)} тг");
  });

  print("");

  Order orderWithPromo = Order(
    baristaName: "Нурбек",
    day: "Пятница",
    hasLoyaltyCard: true,
    promoCode: "SMART5",
  );

  CoffeeDrink latte = CoffeeDrink(
    name: "Латте",
    basePrice: baseMenu["Латте"]!,
    size: "M",
    additives: ["карамель", "миндальное молоко"],
  );

  TeaDrink oolong = TeaDrink(
    name: "Улун",
    basePrice: baseMenu["Улун"]!,
    size: "L",
    teaType: "молочный",
  );

  if (orderWithPromo.addItem(latte, 5)) {
    orderWithPromo.addAdditiveToItem(0, "корица");
    orderWithPromo.addAdditiveToItem(0, "карамель");
    orderWithPromo.addAdditiveToItem(0, "ванильный сироп");
    orderWithPromo.removeAdditiveFromItem(0, "миндальное молоко");
    orderWithPromo.removeAdditiveFromItem(0, "шоколад");
  }

  orderWithPromo.addItem(oolong, 1);

  orderWithPromo.printPreparationSteps();

  Payment payment = CardPayment(last4Digits: "8819");
  orderWithPromo.printReceipt(payment);

  print("");
  print("--- Заказ без промокода (null) и оплата наличными ---");

  Order orderWithoutPromo = Order(
    baristaName: "Нурбек",
    day: "Среда",
    hasLoyaltyCard: false,
    promoCode: null,
  );

  CoffeeDrink espresso = CoffeeDrink(
    name: "Эспрессо",
    basePrice: baseMenu["Эспрессо"]!,
    size: "S",
    extraShot: true,
  );

  orderWithoutPromo.addItem(espresso, 2);
  Payment cash = CashPayment(cashGiven: 3000.0);
  orderWithoutPromo.printReceipt(cash);

  print("");
  print("--- Проверка ошибок ---");
  orderWithoutPromo.addItem(espresso, 0);
  orderWithoutPromo.addItem(espresso, 25);
}
