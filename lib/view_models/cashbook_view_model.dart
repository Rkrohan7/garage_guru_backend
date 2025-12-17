import 'package:uuid/uuid.dart';
import '../core/base/base_view_model.dart';
import '../core/locator.dart';
import '../models/models.dart';

/// ViewModel for the Cashbook screen.
class CashbookViewModel extends BaseViewModel {
  final _cashbookRepo = locator.cashbookRepository;
  final _uuid = const Uuid();

  // State
  List<CashbookEntry> _entries = [];
  DateTime _selectedMonth = DateTime.now();

  // Getters
  List<CashbookEntry> get entries => _entries;
  DateTime get selectedMonth => _selectedMonth;

  List<CashbookEntry> get filteredEntries {
    return _entries.where((e) {
      return e.date.month == _selectedMonth.month &&
          e.date.year == _selectedMonth.year;
    }).toList();
  }

  double get totalCredits => _cashbookRepo.calculateTotalCredits(filteredEntries);
  double get totalDebits => _cashbookRepo.calculateTotalDebits(filteredEntries);
  double get netBalance => totalCredits - totalDebits;

  double get allTimeCredits => _cashbookRepo.calculateTotalCredits(_entries);
  double get allTimeDebits => _cashbookRepo.calculateTotalDebits(_entries);
  double get allTimeBalance => allTimeCredits - allTimeDebits;

  @override
  Future<void> init() async {
    await loadCashbook();
  }

  @override
  Future<void> refresh() async {
    await loadCashbook();
  }

  Future<void> loadCashbook() async {
    await runBusyFuture(() async {
      _entries = await _cashbookRepo.getCashbook();
    });
  }

  void setSelectedMonth(DateTime month) {
    _selectedMonth = month;
    notifyListeners();
  }

  void previousMonth() {
    _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1);
    notifyListeners();
  }

  void nextMonth() {
    _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1);
    notifyListeners();
  }

  Future<bool> addEntry({
    required CashbookEntryType type,
    required double amount,
    required String category,
    String? description,
    DateTime? date,
    String? linkedJobId,
  }) async {
    final entry = CashbookEntry(
      id: _uuid.v4(),
      type: type,
      amount: amount,
      category: category,
      description: description,
      date: date ?? DateTime.now(),
      linkedJobId: linkedJobId,
    );

    final result = await runBusyFuture(() async {
      await _cashbookRepo.addEntry(entry);
      _entries = await _cashbookRepo.getCashbook();
      return true;
    });
    return result ?? false;
  }

  Future<bool> updateEntry(CashbookEntry entry) async {
    final result = await runBusyFuture(() async {
      await _cashbookRepo.updateEntry(entry);
      _entries = await _cashbookRepo.getCashbook();
      return true;
    });
    return result ?? false;
  }

  Future<bool> deleteEntry(String entryId) async {
    final result = await runBusyFuture(() async {
      await _cashbookRepo.deleteEntry(entryId);
      _entries.removeWhere((e) => e.id == entryId);
      return true;
    });
    return result ?? false;
  }
}
