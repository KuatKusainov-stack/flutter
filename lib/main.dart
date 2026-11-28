Map<String, double> menu = {
  "Эспрессо": 800.0,
  "Американо": 900.0,
  "Капучино": 1150.0,
  "Латте": 1200.5,
  "Раф": 1400.0,
};

double additivePrice = 150.0;
int maxAdditives = 3;

void main() {
  String baristaName = "Нурбек";
  int cupCount = 5;
  List<String> additives = ["карамель", "миндальное молоко"];
  bool hasLoyaltyCard = true;

  String drink = "Латте";
  String size = "M";
  String paymentType = "qr";
  String day = "Пятница";

  print("В меню ${menu.length} напитков: ${menu.keys.join(', ')}");
  print("");

  printMenuWithFor();
  printExpensiveDrinks(1000.0);
  print("");

  addAdditive(additives, "корица");
  addAdditive(additives, "карамель");
  addAdditive(additives, "ванильный сироп");
  removeAdditive(additives, "миндальное молоко");
  removeAdditive(additives, "шоколад");

  print("");
  print(
    "Надбавка S: if = ${sizeExtraIf("S")}, switch = ${sizeExtraSwitch("S")}",
  );
  print(
    "Надбавка M: if = ${sizeExtraIf("M")}, switch = ${sizeExtraSwitch("M")}",
  );
  print(
    "Надбавка L: if = ${sizeExtraIf("L")}, switch = ${sizeExtraSwitch("L")}",
  );

  if (checkOrder(drink, cupCount)) {
    prepareCupsWithWhile(drink, cupCount);
    printReceipt(
      baristaName,
      drink,
      size,
      cupCount,
      additives,
      hasLoyaltyCard,
      paymentType,
      day,
    );
  } else {
    print("Чек не может быть напечатан!");
  }

  print("");
  print("--- Проверка ошибок ---");
  checkOrder("Мокко", 2);
  checkOrder("Латте", 0);
  checkOrder("Эспрессо", 25);
}

void printMenuWithFor() {
  List<String> drinkNames = menu.keys.toList();
  print("Каталог меню:");
  for (int i = 0; i < drinkNames.length; i++) {
    String name = drinkNames[i];
    double price = menu[name]!;
    print("${i + 1}. $name — ${formatPrice(price)}");
  }
}

void printExpensiveDrinks(double minPrice) {
  var expensiveEntries = menu.entries.where((entry) => entry.value > minPrice);
  print("Напитки дороже ${formatPrice(minPrice)}:");
  expensiveEntries.forEach((entry) {
    print("- ${entry.key}: ${formatPrice(entry.value)}");
  });
}

void prepareCupsWithWhile(String drink, int cupCount) {
  int currentCup = 1;
  while (currentCup <= cupCount) {
    print("Готовим $drink: чашка №$currentCup");
    currentCup++;
  }
}

double getDrinkPrice(String drink) {
  if (menu.containsKey(drink)) {
    return menu[drink]!;
  } else {
    print("$drink — Нет в меню");
    return 0.0;
  }
}

void addAdditive(List<String> additives, String name) {
  if (additives.contains(name)) {
    print("Добавка «$name» уже есть в заказе");
  } else if (additives.length >= maxAdditives) {
    print("Нельзя добавить «$name»: максимум $maxAdditives добавки");
  } else {
    additives.add(name);
    print("Добавлено: $name");
  }
}

void removeAdditive(List<String> additives, String name) {
  if (additives.contains(name)) {
    additives.remove(name);
    print("Удалено: $name");
  } else {
    print("Добавки «$name» нет в заказе, удалять нечего");
  }
}

double additivesCost(List<String> additives) {
  var calcExtras = (List<String> items) => items.length * additivePrice;
  return calcExtras(additives);
}

String additivesText(List<String> additives) {
  return additives.isEmpty ? "без добавок" : additives.join(", ");
}

double sizeExtraIf(String size) {
  double extra = 0;
  if (size == "S") {
    extra = 0;
  } else if (size == "M") {
    extra = 200;
  } else if (size == "L") {
    extra = 400;
  } else {
    print("Неизвестный размер $size, считаем как S");
    extra = 0;
  }
  return extra;
}

double sizeExtraSwitch(String size) {
  double extra = 0;
  switch (size) {
    case "S":
      extra = 0;
    case "M":
      extra = 200;
    case "L":
      extra = 400;
    default:
      extra = 0;
  }
  return extra;
}

int discountPercent(bool hasLoyaltyCard, double sum) {
  int percent = 0;
  if (hasLoyaltyCard) {
    percent = 10;
  } else if (sum >= 5000) {
    percent = 5;
  } else {
    percent = 0;
  }
  return percent;
}

String paymentMethod(String type) {
  String result = "";
  switch (type) {
    case "card":
      result = "картой";
    case "cash":
      result = "наличными";
    case "qr":
      result = "по QR-коду";
    default:
      result = "неизвестный способ оплаты";
  }
  return result;
}

String sweetText(List<String> additives) {
  return additives.contains("карамель") ? "Сладкий кофе" : "Обычный кофе";
}

int freeCups(int cupCount) {
  return cupCount ~/ 5;
}

String dayGift(String day) {
  String gift = "";
  switch (day) {
    case "Понедельник":
      gift = "Тяжёлый день! Дополнительный шот эспрессо бесплатно";
    case "Среда":
      gift = "Середина недели! Печенье в подарок";
    case "Пятница":
      gift = "Ура, пятница! Круассан в подарок";
    case "Суббота":
    case "Воскресенье":
      gift = "Выходные! Маршмеллоу в подарок";
    default:
      gift = "Сегодня подарка нет";
  }
  return gift;
}

int bonusPoints(bool hasLoyaltyCard, double total) {
  return hasLoyaltyCard ? (total * 0.05).round() : 0;
}

bool checkOrder(String drink, int cupCount) {
  bool isOk = true;
  if (!menu.containsKey(drink)) {
    print("Ошибка: «$drink» — Нет в меню");
    isOk = false;
  }
  if (cupCount <= 0) {
    print("Ошибка: количество чашек должно быть больше 0");
    isOk = false;
  } else if (cupCount > 20) {
    print("Ошибка: больше 20 чашек за один заказ нельзя");
    isOk = false;
  }
  return isOk;
}

String formatPrice(double price) {
  return "${price.toStringAsFixed(1)} тг";
}

void printReceipt(
  String baristaName,
  String drink,
  String size,
  int cupCount,
  List<String> additives,
  bool hasLoyaltyCard,
  String paymentType,
  String day,
) {
  double drinkPrice = getDrinkPrice(drink);
  double sizeExtra = sizeExtraSwitch(size);
  double extrasCost = additivesCost(additives);

  double cupPrice = drinkPrice + sizeExtra + extrasCost;

  int free = freeCups(cupCount);
  int paidCups = cupCount - free;
  double sum = cupPrice * paidCups;

  int percent = discountPercent(hasLoyaltyCard, sum);
  double discount = sum * percent / 100;
  double total = sum - discount;
  int bonus = bonusPoints(hasLoyaltyCard, total);

  print("");
  print("======= ЧЕК: Coffee Break =======");
  print("Сегодня: $day");
  print("Бариста: $baristaName");
  print("---------------------------------");
  print("Напиток: $drink — ${formatPrice(drinkPrice)}");
  print("Размер: $size (+${formatPrice(sizeExtra)})");
  print(
    "Добавки (${additives.length} шт.): ${additivesText(additives)} (+${formatPrice(extrasCost)})",
  );
  print(sweetText(additives));
  print("Цена за чашку: ${formatPrice(cupPrice)}");
  print("Количество чашек: $cupCount");
  if (free > 0) {
    print("Акция «5-я чашка в подарок»: бесплатно $free шт.");
  }
  print("Сумма: ${formatPrice(sum)}");
  print("---------------------------------");
  print("Карта лояльности: ${hasLoyaltyCard ? "есть" : "нет"}");
  print("Скидка $percent%: -${formatPrice(discount)}");
  print("ИТОГО: ${formatPrice(total)}");
  print("Оплата: ${paymentMethod(paymentType)}");
  if (hasLoyaltyCard) {
    print("Начислено бонусов: $bonus");
  }
  print("Подарок дня: ${dayGift(day)}");
  print("=================================");
  print("Спасибо за покупку!");
}
