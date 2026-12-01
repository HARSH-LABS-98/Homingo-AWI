import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'awi_repository.dart';
import 'models.dart';

/// Repository provider — swap the sample implementation for the live
/// FastAPI-backed one here and every screen updates with it.
final awiRepositoryProvider = Provider<AwiRepository>((ref) => SampleAwiRepository());

final dashboardProvider = FutureProvider.autoDispose((ref) => ref.watch(awiRepositoryProvider).dashboard());
final employeesProvider = FutureProvider.autoDispose((ref) => ref.watch(awiRepositoryProvider).employees());
final employeeProvider = FutureProvider.autoDispose.family<AiEmployee, String>((ref, id) => ref.watch(awiRepositoryProvider).employee(id));
final casesProvider = FutureProvider.autoDispose((ref) => ref.watch(awiRepositoryProvider).cases());
final alertsProvider = FutureProvider.autoDispose((ref) => ref.watch(awiRepositoryProvider).alerts());
final reportProvider = FutureProvider.autoDispose((ref) => ref.watch(awiRepositoryProvider).latestReport());
