import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';

class SpecialOffersSection extends StatefulWidget {
  const SpecialOffersSection({super.key});

  @override
  State<SpecialOffersSection> createState() => _SpecialOffersSectionState();
}

class _OfferData {
  final String image;
  final String discount;
  final String description;

  _OfferData({
    required this.image,
    required this.discount,
    required this.description,
  });
}

class _SpecialOffersSectionState extends State<SpecialOffersSection>
    with SingleTickerProviderStateMixin {
  final List<_OfferData> offers = [
    _OfferData(
      image: 'images/special_offer1.jpg',
      discount: '40%',
      description: 'Special discount on bulk fuel\norders this month!',
    ),
    _OfferData(
      image: 'images/special_offer2.png',
      discount: '25%',
      description: 'Get 25% off on your next\nlubricant order!',
    ),
    _OfferData(
      image: 'images/special_offer3.png',
      discount: 'Free Delivery',
      description: 'Enjoy free delivery on all\norders above \$500!',
    ),
  ];

  int _currentIndex = 0;
  int _nextIndex = 0;
  bool _showFirst = true;
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    );
    _fadeController.value = 1.0;
    _startOfferRotation();
  }

  void _startOfferRotation() async {
    while (mounted) {
      await Future.delayed(const Duration(seconds: 3));
      if (!mounted) return;
      setState(() {
        _nextIndex = (_currentIndex + 1) % offers.length;
        _showFirst = !_showFirst;
      });
      await _fadeController.reverse();
      setState(() {
        _currentIndex = _nextIndex;
      });
      await _fadeController.forward();
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  Widget _buildOfferContent(_OfferData offer) {
    return Container(
      height: 120,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        image: DecorationImage(
          image: AssetImage(offer.image),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Colors.black.withOpacity(0.6),
              Colors.transparent,
            ],
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: AppColors.secondary500,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                offer.discount,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              offer.description,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final firstOffer = offers[_currentIndex];
    final secondOffer = offers[_nextIndex];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Special Offers',
          style: AppTextStyles.h5,
        ),
        const SizedBox(height: 28),
        SizedBox(
          height: 120,
          width: double.infinity,
          child: Stack(
            children: [
              // Bottom offer (fading out)
              AnimatedBuilder(
                animation: _fadeAnimation,
                builder: (context, child) {
                  return Opacity(
                    opacity: _showFirst ? _fadeAnimation.value : 1 - _fadeAnimation.value,
                    child: child,
                  );
                },
                child: _buildOfferContent(_showFirst ? firstOffer : secondOffer),
              ),
              // Top offer (fading in)
              AnimatedBuilder(
                animation: _fadeAnimation,
                builder: (context, child) {
                  return Opacity(
                    opacity: _showFirst ? 1 - _fadeAnimation.value : _fadeAnimation.value,
                    child: child,
                  );
                },
                child: _buildOfferContent(_showFirst ? secondOffer : firstOffer),
              ),
            ],
          ),
        ),
      ],
    );
  }
}