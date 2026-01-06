import 'package:flutter/material.dart';
import '../models/era_model.dart';

class EraSelector extends StatelessWidget {
  final Era? selectedEra;
  final Function(Era) onEraSelected;

  const EraSelector({
    Key? key,
    required this.selectedEra,
    required this.onEraSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final eras = Era.getAllEras();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 12),
          child: Text(
            'SELECT ERA',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
              color: Colors.grey,
            ),
          ),
        ),
        ...eras.map((era) => _buildEraCard(era)).toList(),
      ],
    );
  }

  Widget _buildEraCard(Era era) {
    final isSelected = selectedEra?.id == era.id;
    final color = _getColor(era.color);

    return GestureDetector(
      onTap: () => onEraSelected(era),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  colors: [
                    color.withOpacity(0.3),
                    color.withOpacity(0.1),
                  ],
                )
              : null,
          color: isSelected ? null : Colors.black.withOpacity(0.3),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : Colors.grey.withOpacity(0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                _getIcon(era.icon),
                color: color,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    era.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    era.yearRange,
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey[400],
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: color,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }

  IconData _getIcon(EraIcon icon) {
    switch (icon) {
      case EraIcon.telegraph:
        return Icons.flash_on;
      case EraIcon.telephone:
        return Icons.phone;
      case EraIcon.computer:
        return Icons.computer;
      case EraIcon.mobile:
        return Icons.message;
      case EraIcon.smartphone:
        return Icons.smartphone;
    }
  }

  Color _getColor(EraColor color) {
    switch (color) {
      case EraColor.amber:
        return Colors.amber;
      case EraColor.green:
        return Colors.green;
      case EraColor.blue:
        return Colors.blue;
      case EraColor.purple:
        return Colors.purple;
      case EraColor.pink:
        return Colors.pink;
    }
  }
}
