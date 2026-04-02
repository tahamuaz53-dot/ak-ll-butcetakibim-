import 'package:akll_bte_tabikim/app/app_bootstrap.dart';
import 'package:akll_bte_tabikim/data/repositories/account_repository.dart';
import 'package:akll_bte_tabikim/data/repositories/budget_repository.dart';
import 'package:akll_bte_tabikim/data/repositories/category_repository.dart';
import 'package:akll_bte_tabikim/data/repositories/transaction_repository.dart';
import 'package:akll_bte_tabikim/domain/services/spending_insights_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) => TransactionRepository(ref.watch(appDatabaseProvider)));
final categoryRepositoryProvider = Provider<CategoryRepository>((ref) => CategoryRepository(ref.watch(appDatabaseProvider)));
final accountRepositoryProvider = Provider<AccountRepository>((ref) => AccountRepository(ref.watch(appDatabaseProvider)));
final budgetRepositoryProvider = Provider<BudgetRepository>((ref) => BudgetRepository(ref.watch(appDatabaseProvider)));

final spendingInsightsServiceProvider = Provider<SpendingInsightsService>((ref) => SpendingInsightsService());
