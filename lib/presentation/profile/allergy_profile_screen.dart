import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../common/providers.dart';
import '../widgets/app_bottom_nav.dart';

const _suggestedAllergens = [
  'süt',
  'yumurta',
  'gluten',
  'fındık',
  'fıstık',
  'soya',
  'balık',
  'lateks',
  'parfüm',
];

/// Çocuğun yaşının ve bilinen alerjenlerinin yönetildiği profil ekranı
class AllergyProfileScreen extends ConsumerStatefulWidget {
  const AllergyProfileScreen({super.key});

  @override
  ConsumerState<AllergyProfileScreen> createState() => _AllergyProfileScreenState();
}

class _AllergyProfileScreenState extends ConsumerState<AllergyProfileScreen> {
  final _controller = TextEditingController();

  void _addAllergy(String value) {
    final trimmed = value.trim().toLowerCase();
    if (trimmed.isEmpty) return;
    final current = ref.read(allergyProfileProvider);
    if (current.contains(trimmed)) return;
    ref.read(allergyProfileProvider.notifier).setAllergies([...current, trimmed]);
    _controller.clear();
  }

  void _removeAllergy(String value) {
    final current = ref.read(allergyProfileProvider);
    ref
        .read(allergyProfileProvider.notifier)
        .setAllergies(current.where((a) => a != value).toList());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final allergies = ref.watch(allergyProfileProvider);
    final childAge = ref.watch(childAgeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Çocuk Profili')),
      bottomNavigationBar: const AppBottomNav(currentIndex: 2),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Çocuğunuzun yaşı',
              style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          const Text(
            'Yaş seçilirse raporlardaki tüm değerlendirmeler bu yaşa göre '
            'kişiselleştirilir.',
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var age = 0; age <= 7; age++)
                ChoiceChip(
                  label: Text(age == 0 ? '0-1 yaş' : '$age yaş'),
                  selected: childAge == age,
                  onSelected: (selected) => ref
                      .read(childAgeProvider.notifier)
                      .setAge(selected ? age : null),
                ),
            ],
          ),
          const Divider(height: 32),
          const Text(
            'Çocuğunuzun bilinen alerjenlerini ekleyin. Bir ürün analiz '
            'edildiğinde, bu alerjenlerden biri tespit edilirse raporda '
            'özel olarak uyarılırsınız.',
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  decoration: const InputDecoration(
                    hintText: 'Alerjen ekle (örn. fındık)',
                    border: OutlineInputBorder(),
                  ),
                  onSubmitted: _addAllergy,
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.add_circle),
                onPressed: () => _addAllergy(_controller.text),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (allergies.isNotEmpty) ...[
            const Text('Kayıtlı alerjenler', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: allergies
                  .map((a) => Chip(
                        label: Text(a),
                        onDeleted: () => _removeAllergy(a),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 20),
          ],
          const Text('Sık görülen alerjenler', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _suggestedAllergens
                .where((a) => !allergies.contains(a))
                .map((a) => ActionChip(
                      label: Text(a),
                      avatar: const Icon(Icons.add, size: 16),
                      onPressed: () => _addAllergy(a),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }
}
