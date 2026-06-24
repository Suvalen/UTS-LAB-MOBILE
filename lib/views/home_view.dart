import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/weather_provider.dart';
import '../utils/exceptions.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/filter_chips_row.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/shimmer_loader.dart';
import '../widgets/weather_card.dart';

class HomeView extends ConsumerWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(weatherListProvider);
    final filtered = ref.watch(filteredWeatherProvider);
    final query = ref.watch(searchQueryProvider);
    final online = ref.watch(connectivityStatusProvider).value ?? true;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () =>
                ref.read(weatherListProvider.notifier).refresh(),
          ),
        ],
      ),
      body: Column(
        children: [
          if (!online)
            Container(
              width: double.infinity,
              color: Colors.orange.shade100,
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
              child: Row(
                children: [
                  Icon(Icons.cloud_off, size: 16, color: Colors.orange.shade900),
                  const SizedBox(width: 6),
                  Text(
                    'Mode offline — menampilkan data tersimpan',
                    style: TextStyle(
                      color: Colors.orange.shade900,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          const SearchBarWidget(),
          const FilterChipsRow(),
          const SizedBox(height: 4),
          Expanded(
            child: async.when(
              loading: () => const ShimmerLoader(),
              error: (err, _) => _buildError(context, ref, err),
              data: (_) {
                if (filtered.isEmpty) {
                  if (query.isNotEmpty) {
                    return EmptyStateView.noResults(query);
                  }
                  return const EmptyStateView(
                    icon: Icons.filter_list_off,
                    title: 'Tidak ada data',
                    message: 'Tidak ada kota yang cocok dengan filter.',
                  );
                }
                return RefreshIndicator(
                  onRefresh: () =>
                      ref.read(weatherListProvider.notifier).refresh(),
                  child: ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (_, i) => WeatherCard(weather: filtered[i]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context, WidgetRef ref, Object err) {
    final retry = () => ref.read(weatherListProvider.notifier).refresh();

    if (err is NoInternetException) {
      return EmptyStateView.offline(onRetry: retry);
    }
    if (err is AppException) {
      return EmptyStateView.error(message: err.message, onRetry: retry);
    }
    return EmptyStateView.error(
      message: 'Terjadi kesalahan: ${err.toString()}',
      onRetry: retry,
    );
  }
}
