import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucidbite_fe/core/network/backend_health_service.dart';

final backendHealthProvider = FutureProvider<bool>((ref) => BackendHealthService().isHealthy());
