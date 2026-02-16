import 'package:flutter/material.dart';

class SubscriptionPlan {
  final String title;
  final String price;
  final List<String> includedFeatures;
  final List<String> excludedFeatures;
  final Color buttonColor;
  final bool isFeatured;

  SubscriptionPlan({
    required this.title,
    required this.price,
    required this.includedFeatures,
    required this.excludedFeatures,
    required this.buttonColor,
    this.isFeatured = false,
  });
}

class SubscriptionPage extends StatefulWidget {
  const SubscriptionPage({super.key});

  @override
  State<SubscriptionPage> createState() => _SubscriptionPageState();
}

class _SubscriptionPageState extends State<SubscriptionPage> {
  final List<SubscriptionPlan> _plans = [
    SubscriptionPlan(
      title: 'Free',
      price: '0',
      includedFeatures: [
        'Limite de 3 instrumentales par jours',
        'Personnalisation de la vitrine',
        'Créer des licences de ventes',
        'Contrats Français générés automatiquement',
      ],
      excludedFeatures: [
        'Analytics, statistiques et performances',
        '10 thèmes de vitrine supplémentaires',
        'Exclusivités négociables',
        'Console sponsorisation',
        'Sponsorisation payante',
        'Motifs de refus et conseils d\'amélioration',
      ],
      buttonColor: Colors.grey.shade700,
    ),
    SubscriptionPlan(
      title: 'PRO',
      price: '6.99',
      includedFeatures: [
        'Limite de 10 instrumentales par jours',
        'Personnalisation de la vitrine',
        'Créer des licences de ventes',
        'Contrats Français générés automatiquement',
        'Analytics, statistiques et performances',
        '10 thèmes de vitrine supplémentaires',
        'Exclusivités négociables',
        'Console sponsorisation',
        '1x sponsorisation offerte (5 jours)',
        'Motifs de refus et conseils d\'amélioration',
      ],
      excludedFeatures: [],
      buttonColor: Colors.blue,
      isFeatured: true,
    ),
    SubscriptionPlan(
      title: 'PRO+',
      price: '11.99',
      includedFeatures: [
        'Aucune limite de publication',
        'Personnalisation de la vitrine',
        'Créer des licences de ventes',
        'Contrats Français générés automatiquement',
        'Analytics, statistiques et performances',
        '10 thèmes de vitrine supplémentaires',
        'Exclusivités négociables',
        'Console sponsorisation',
        '1x sponsorisation offerte (5 jours)',
        '1x sponsorisation offerte (30 jours)',
        'Motifs de refus et conseils d\'amélioration',
      ],
      excludedFeatures: [],
      buttonColor: Colors.red,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('Abonnements'),
        centerTitle: true,
        backgroundColor: const Color(0xFF121212),
        elevation: 0,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1.0),
          child: Text('Renouvellement automatique', style: TextStyle(color: Colors.white70)),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.all(24.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: _plans.map((plan) => _buildPlanCard(plan)).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildPlanCard(SubscriptionPlan plan) {
    return Container(
      width: 300,
      height: 600, // Give a fixed height to the card
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.grey.shade900.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: plan.isFeatured ? plan.buttonColor : Colors.grey.shade800,
          width: 2,
        ),
      ),
      child: Column(
        children: [
          Text(plan.title, style: TextStyle(color: plan.buttonColor, fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              const Text('€', style: TextStyle(color: Colors.white, fontSize: 24)),
              Text(plan.price, style: const TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.bold)),
              const Text('/mois', style: TextStyle(color: Colors.white70, fontSize: 16)),
            ],
          ),
          const SizedBox(height: 24),
          const Divider(color: Colors.white24),
          const SizedBox(height: 24),
          Expanded(
            child: ListView(
              shrinkWrap: true,
              children: [
                ...plan.includedFeatures.map((feature) => _buildFeatureRow(feature, true)),
                ...plan.excludedFeatures.map((feature) => _buildFeatureRow(feature, false)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: plan.buttonColor,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text('Devenir ${plan.title}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureRow(String text, bool included) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Icon(
            included ? Icons.check_circle : Icons.cancel,
            color: included ? Colors.green : Colors.grey.shade600,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: TextStyle(color: included ? Colors.white : Colors.grey.shade600, fontSize: 14))),
        ],
      ),
    );
  }
}
