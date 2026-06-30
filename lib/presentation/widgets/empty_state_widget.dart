import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';

/// Hiç aktif alışkanlık olmadığında gösterilen boş durum ekranı.
class EmptyStateWidget extends StatelessWidget {
  const EmptyStateWidget({super.key, required this.onAddTapped});

  final VoidCallback onAddTapped;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingXL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // ── İllüstrasyon ───────────────────────────────────────────────
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.link_rounded,
                size: 56,
                color: cs.primary,
              ),
            ),

            const SizedBox(height: AppConstants.paddingL),

            // ── Başlık ─────────────────────────────────────────────────────
            Text(
              'Henüz ilmek yok',
              style: tt.headlineMedium?.copyWith(color: cs.onSurface),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: AppConstants.paddingS),

            // ── Açıklama ───────────────────────────────────────────────────
            Text(
              'İlk alışkanlığını ekleyerek\nzinciri örmeye başla.',
              style: tt.bodyLarge?.copyWith(
                color: cs.onSurface.withAlpha(140),
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: AppConstants.paddingXL),

            // ── CTA Butonu ─────────────────────────────────────────────────
            FilledButton.icon(
              onPressed: onAddTapped,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Alışkanlık Ekle'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(200, 52),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
