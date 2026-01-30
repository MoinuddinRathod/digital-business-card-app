import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';

/// Reusable color picker widget with predefined palette
class ColorPickerWidget extends StatelessWidget {
  final Color currentColor;
  final String label;
  final Function(Color) onColorChanged;

  const ColorPickerWidget({
    super.key,
    required this.currentColor,
    required this.label,
    required this.onColorChanged,
  });

  // Predefined color palette
  static const List<Color> colorPalette = [
    Colors.black,
    Colors.white,
    Color(0xFF212121),
    Color(0xFF757575),
    Color(0xFF2196F3),
    Color(0xFF1976D2),
    Color(0xFF0D47A1),
    Color(0xFF4CAF50),
    Color(0xFF8BC34A),
    Color(0xFFCDDC39),
    Color(0xFFF44336),
    Color(0xFFE91E63),
    Color(0xFF9C27B0),
    Color(0xFF673AB7),
    Color(0xFF3F51B5),
    Color(0xFF00BCD4),
    Color(0xFF009688),
    Color(0xFFFF9800),
    Color(0xFFFF5722),
    Color(0xFFFFD700),
    Color(0xFF1A237E),
    Color(0xFF6A1B9A),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () => _showColorPickerDialog(context),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: currentColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _getColorHex(currentColor),
                  style: TextStyle(
                    color: _getContrastColor(currentColor),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Icon(Icons.color_lens, color: _getContrastColor(currentColor)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showColorPickerDialog(BuildContext context) {
    Color tempColor = currentColor;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Pick a color for $label'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Predefined palette
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: colorPalette.map((color) {
                  return GestureDetector(
                    onTap: () {
                      tempColor = color;
                      Navigator.of(context).pop();
                      onColorChanged(color);
                    },
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: currentColor == color
                              ? Colors.black
                              : Colors.grey.shade300,
                          width: currentColor == color ? 3 : 1,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 10),
              const Text(
                'Custom Color',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              // Custom color picker
              BlockPicker(
                pickerColor: currentColor,
                onColorChanged: (color) {
                  tempColor = color;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              onColorChanged(tempColor);
            },
            child: const Text('Select'),
          ),
        ],
      ),
    );
  }

  String _getColorHex(Color color) {
    return '#${color.value.toRadixString(16).substring(2).toUpperCase()}';
  }

  Color _getContrastColor(Color color) {
    // Calculate relative luminance
    double luminance =
        (0.299 * color.red + 0.587 * color.green + 0.114 * color.blue) / 255;
    return luminance > 0.5 ? Colors.black : Colors.white;
  }
}
