import 'package:flutter/material.dart';

class CategoryChipSelector extends StatelessWidget {
  // The currently selected category string (e.g., 'Water', 'Waste', 'Energy')
  final String selectedCategory;

  // Callback invoked when a category chip is selected, passing the selected category
  final ValueChanged<String> onCategorySelected;

  const CategoryChipSelector({
    Key? key,
    required this.selectedCategory,
    required this.onCategorySelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Primary green color used when chip is selected
    final primaryColor = const Color(0xFF005B2F);

    // Slightly lighter green color used for unselected chips
    final unselectedNavColor = const Color(0xFF19A650);

    return SingleChildScrollView(
      // Allows horizontal scrolling when chips overflow screen width
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),

      child: Row(
        // Generate a ChoiceChip widget for each category in the list
        children: ['Water', 'Waste', 'Energy'].map(
          (category) {
            return Padding(
              // Horizontal padding between chips for spacing
              padding: const EdgeInsets.symmetric(horizontal: 20.0),

              child: ChoiceChip(
                showCheckmark: false, // Hide default checkmark for cleaner look

                label: SizedBox(
                  width: 70, // Fixed width for consistent chip size
                  child: Center(
                    child: Text(
                      category,
                      style: const TextStyle(
                        color: Colors.white, // Text color white for contrast
                        fontWeight: FontWeight.bold, // Bold text style
                      ),
                    ),
                  ),
                ),

                // Rounded pill-shaped chips with radius 20
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),

                // Highlight chip if it matches the selectedCategory
                selected: selectedCategory == category,

                // Chip color when selected
                selectedColor: primaryColor,

                // Chip color when unselected
                backgroundColor: unselectedNavColor,

                // When the chip is tapped, call the callback with the category
                onSelected: (_) => onCategorySelected(category),
              ),
            );
          },
        ).toList(),
      ),
    );
  }
}
