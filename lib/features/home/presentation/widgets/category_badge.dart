import 'package:flutter/material.dart';

import '../../../categories/domain/entities/category.dart';

/// Ícono de interfaz para cada [CategoryIcon] remoto (S7).
IconData categoryIconData(CategoryIcon icon) => switch (icon) {
      CategoryIcon.food => Icons.restaurant_rounded,
      CategoryIcon.transport => Icons.directions_car_rounded,
      CategoryIcon.entertainment => Icons.sports_esports_rounded,
      CategoryIcon.services => Icons.lightbulb_rounded,
      CategoryIcon.shopping => Icons.shopping_cart_rounded,
      CategoryIcon.health => Icons.favorite_rounded,
      CategoryIcon.education => Icons.school_rounded,
      CategoryIcon.home => Icons.home_rounded,
      CategoryIcon.pets => Icons.pets_rounded,
      CategoryIcon.travel => Icons.flight_rounded,
      CategoryIcon.salary => Icons.work_rounded,
      CategoryIcon.wallet => Icons.account_balance_wallet_rounded,
      CategoryIcon.gift => Icons.card_giftcard_rounded,
      CategoryIcon.other => Icons.more_horiz_rounded,
    };

/// Insignia circular de una categoría tipada con su ícono y color (S6).
class HomeCategoryBadge extends StatelessWidget {
  const HomeCategoryBadge({
    super.key,
    required this.category,
    this.size = 30,
  });

  final Category category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = Color(category.colour);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      child: Icon(
        categoryIconData(category.iconKey),
        size: size * 0.56,
        color: color,
      ),
    );
  }
}
