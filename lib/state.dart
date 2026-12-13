import 'package:flutter/material.dart';

import 'models.dart';

class OrderLine {
  OrderLine(this.dish, this.upgrades, this.quantity);
  final Dish dish;
  final List<Upgrade> upgrades;
  final int quantity;

  int get total => dish.priceWithUpgrades(upgrades) * quantity;
}

class Booking {
  Booking(this.date, this.time, this.guests, this.seats);
  final DateTime date;
  final TimeOfDay time;
  final int guests;
  final List<String> seats;
}

/// Everything the app remembers while it is running.
class AppState extends ChangeNotifier {
  static const takenSeats = {'A1', 'A2', 'B4', 'B6', 'D1', 'D4'};

  ThemeMode themeMode = ThemeMode.dark;
  String email = 'EvaneaserScrooge@hotmail.com';
  String userName = 'Evan Prodigo';
  int tab = 0;

  final List<OrderLine> order = [];
  final Set<World> saved = {};

  DateTime date = DateUtils.dateOnly(DateTime.now());
  TimeOfDay time = const TimeOfDay(hour: 11, minute: 30);
  int guests = 5;
  final Set<String> seats = {'B1', 'B2', 'C1', 'C2', 'C3'};
  Booking? booking;

  /// Each bottom tab's page history, so any page can open another inside a tab.
  final tabKeys = List.generate(4, (_) => GlobalKey<NavigatorState>());

  /// The demo treats this time as already taken, to show that screen.
  static const unavailableTime = TimeOfDay(hour: 19, minute: 0);
  static const pickupCode = 'TRC-2048';

  DateTime? pickupOrderedAt;
  bool reminderSet = false;

  int get cartCount => order.fold(0, (sum, line) => sum + line.quantity);
  int get orderTotal => order.fold(0, (sum, line) => sum + line.total);

  void setLightMode(bool light) {
    themeMode = light ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  void signIn(String address, {String? name}) {
    email = address;
    if (name != null && name.trim().isNotEmpty) userName = name.trim();
    tab = 0;
    notifyListeners();
  }

  void selectTab(int index) {
    tab = index.clamp(0, 3);
    notifyListeners();
  }

  void addToOrder(OrderLine line) {
    order.add(line);
    notifyListeners();
  }

  void removeLine(OrderLine line) {
    order.remove(line);
    notifyListeners();
  }

  void placeOrder() {
    pickupOrderedAt = DateTime.now();
    order.clear();
    notifyListeners();
  }

  void toggleSaved(World world) {
    if (!saved.remove(world)) saved.add(world);
    notifyListeners();
  }

  void setDate(DateTime value) {
    date = value;
    notifyListeners();
  }

  void setTime(TimeOfDay value) {
    time = value;
    notifyListeners();
  }

  void setGuests(int value) {
    guests = value.clamp(1, 12);
    while (seats.length > guests) {
      seats.remove(seats.last);
    }
    notifyListeners();
  }

  /// Returns false when the seat cannot be picked.
  bool toggleSeat(String seat) {
    if (takenSeats.contains(seat)) return false;
    if (!seats.remove(seat)) {
      if (seats.length >= guests) return false;
      seats.add(seat);
    }
    notifyListeners();
    return true;
  }

  bool get canBook => seats.length == guests;

  bool get timeAvailable => time != unavailableTime;

  void book() {
    if (!canBook || !timeAvailable) return;
    reminderSet = false;
    booking = Booking(date, time, guests, seats.toList()..sort());
    notifyListeners();
  }

  void reschedule() {
    booking = null;
    reminderSet = false;
    notifyListeners();
  }

  /// Cancels the booking and returns what was cancelled.
  Booking? cancelBooking() {
    final cancelled = booking;
    reschedule();
    return cancelled;
  }

  void setReminder() {
    reminderSet = true;
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
