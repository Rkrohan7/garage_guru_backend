import '../../models/models.dart';
import '../../services/storage_service.dart';

/// Repository for cashbook-related data operations.
class CashbookRepository {
  final StorageService _storage;

  CashbookRepository({required StorageService storage}) : _storage = storage;

  Future<List<CashbookEntry>> getCashbook() async {
    final cashbook = await _storage.getCashbook();
    cashbook.sort((a, b) => b.date.compareTo(a.date));
    return cashbook;
  }

  Future<void> addEntry(CashbookEntry entry) async {
    final cashbook = await _storage.getCashbook();
    cashbook.insert(0, entry);
    await _storage.saveCashbook(cashbook);
  }

  Future<void> updateEntry(CashbookEntry entry) async {
    final cashbook = await _storage.getCashbook();
    final index = cashbook.indexWhere((e) => e.id == entry.id);
    if (index != -1) {
      cashbook[index] = entry;
      await _storage.saveCashbook(cashbook);
    }
  }

  Future<void> deleteEntry(String entryId) async {
    final cashbook = await _storage.getCashbook();
    cashbook.removeWhere((e) => e.id == entryId);
    await _storage.saveCashbook(cashbook);
  }

  double calculateTotalCredits(List<CashbookEntry> entries) {
    return entries
        .where((e) => e.type == CashbookEntryType.credit)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  double calculateTotalDebits(List<CashbookEntry> entries) {
    return entries
        .where((e) => e.type == CashbookEntryType.debit)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  double calculateMonthlyCredits(List<CashbookEntry> entries, DateTime month) {
    return entries
        .where((e) =>
            e.type == CashbookEntryType.credit &&
            e.date.month == month.month &&
            e.date.year == month.year)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  double calculateMonthlyDebits(List<CashbookEntry> entries, DateTime month) {
    return entries
        .where((e) =>
            e.type == CashbookEntryType.debit &&
            e.date.month == month.month &&
            e.date.year == month.year)
        .fold(0.0, (sum, e) => sum + e.amount);
  }
}
