import 'package:flutter/material.dart';

class OnboardingItem {
  final IconData icon;
  final String title;
  final String description;

  const OnboardingItem({
    required this.icon,
    required this.title,
    required this.description,
  });
}

const List<OnboardingItem> onboardingItems = [
  OnboardingItem(
    icon: Icons.bloodtype,
    title: 'Be a Donor',
    description: 'Your blood can give someone a second chance at life.',
  ),
  OnboardingItem(
    icon: Icons.location_on,
    title: 'Find Nearest Donors',
    description: 'We match patients with verified donors near their location in real-time.',
  ),
  OnboardingItem(
    icon: Icons.favorite,
    title: 'Save Lives Together',
    description: 'Be the reason someone gets a second chance.',
  ),
];