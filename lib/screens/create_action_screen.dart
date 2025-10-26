import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/action_item.dart';
import '../widgets/action_item_card.dart';
import '../widgets/category_chip_selector.dart';
import '../services/firebase_service.dart';

// screen for creating a new action log
class CreateActionScreen extends StatefulWidget {
  const CreateActionScreen({Key? key}) : super(key: key);

  @override
  State<CreateActionScreen> createState() => _CreateActionScreenState();
}

class _CreateActionScreenState extends State<CreateActionScreen> {
  // form key to validate inputs
  final _formKey = GlobalKey<FormState>();
  // controller for title input field
  final _titleController = TextEditingController();
  // controller for description input field
  final _descController = TextEditingController();

  // default selected category
  String selectedCategory = 'Water';
  // index of selected action card
  int selectedIndex = 0;

  // selected date for action, defaults to today
  DateTime _selectedDate = DateTime.now();

  // colors used throughout screen
  final Color backgroundColor = const Color(0xFFD9E5D4);
  final Color primaryColor = const Color(0xFF005B2F);
  final Color unselectedNavColor = const Color(0xFF19A650);

  // all available actions with their categories and co2 saved values
  final List<ActionItem> allActions = [
    ActionItem(action: 'Showering Within 5 Minutes', category: 'Water', co2Saved: 0.5, icon: Icons.shower),
    ActionItem(action: 'Turn Off Tap While Brushing', category: 'Water', co2Saved: 0.3, icon: Icons.water_drop),
    ActionItem(action: 'Use a Bucket to Wash Cars', category: 'Water', co2Saved: 0.7, icon: Icons.local_car_wash),
    ActionItem(action: 'Donate Unused Items', category: 'Waste', co2Saved: 0.8, icon: Icons.volunteer_activism),
    ActionItem(action: 'Use Reusable Bag', category: 'Waste', co2Saved: 0.4, icon: Icons.shopping_bag),
    ActionItem(action: 'Reuse Paper', category: 'Waste', co2Saved: 0.5, icon: Icons.recycling),
    ActionItem(action: 'Use Public Transport', category: 'Energy', co2Saved: 1.0, icon: Icons.directions_bus),
    ActionItem(action: 'Unplug Devices', category: 'Energy', co2Saved: 0.6, icon: Icons.power_off),
    ActionItem(action: 'Turn Off Lights When Not Needed', category: 'Energy', co2Saved: 0.4, icon: Icons.lightbulb_outline),
  ];

  // firebase service instance to add new action logs
  final FirebaseService _firebaseService = FirebaseService();

  @override
  void dispose() {
    // dispose controllers when widget is destroyed
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  // method to show date picker and update selected date
  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020), // earliest selectable date
      lastDate: DateTime.now(), // latest selectable date is today
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  // method to validate and submit form data to firebase
  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      // get list of actions filtered by selected category
      final filteredActions = allActions.where((a) => a.category == selectedCategory).toList();

      // check that selected index is valid for filtered list
      if (selectedIndex >= filteredActions.length) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a valid action')),
        );
        return;
      }

      final selectedAction = filteredActions[selectedIndex];

      try {
        // add the new action log to firebase service
        await _firebaseService.addActionLog(
          title: _titleController.text.trim(),
          description: _descController.text.trim(),
          category: selectedCategory,
          action: selectedAction.action,
          co2Saved: selectedAction.co2Saved,
          date: _selectedDate,
        );

        if (!mounted) return;

        // show success message after adding
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Action Log Created!')),
        );

        // navigate back to action logs screen
        Navigator.pushReplacementNamed(context, '/action-logs');
      } catch (e) {
        // show error message on failure
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to create log: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // filter actions by currently selected category
    final filteredActions = allActions.where((a) => a.category == selectedCategory).toList();

    // get screen width to size widgets responsively
    final screenWidth = MediaQuery.of(context).size.width;
    final actionCardWidth = screenWidth * 0.75;
    final createButtonWidth = screenWidth * 0.85;

    // format selected date for display
    final formattedDate = DateFormat.yMMMd().format(_selectedDate);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // top bar with back button and centered title
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => Navigator.pop(context), // go back on press
                    ),
                  ),
                  const Center(
                    child: Text(
                      'Create Action Log',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),

            // form inputs for title and description with labels
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Action Title',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: primaryColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    _buildTextField(_titleController, 'Add Title', 50),
                    const SizedBox(height: 12),

                    Text(
                      'Action Description',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: primaryColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    _buildTextField(_descController, 'Add Description', 100, maxLines: null),
                  ],
                ),
              ),
            ),

            // date picker row with label and button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Action Date',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: primaryColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        formattedDate,
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: _pickDate,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        child: const Text('Select Date'),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // category selector widget, updates selected category on tap
            CategoryChipSelector(
              selectedCategory: selectedCategory,
              onCategorySelected: (category) {
                setState(() {
                  selectedCategory = category;
                  selectedIndex = 0; // reset selected action index on category change
                });
              },
            ),

            const SizedBox(height: 10),

            // list of action cards filtered by selected category
            Expanded(
              child: ListView.builder(
                itemCount: filteredActions.length,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemBuilder: (context, index) {
                  final item = filteredActions[index];
                  final isSelected = selectedIndex == index;

                  return Center(
                    child: Container(
                      width: actionCardWidth,
                      child: ActionItemCard(
                        action: item.action,
                        icon: item.icon,
                        isSelected: isSelected,
                        onTap: () => setState(() => selectedIndex = index), // select action card
                      ),
                    ),
                  );
                },
              ),
            ),

            // create button to submit the form
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SizedBox(
                width: createButtonWidth,
                child: ElevatedButton(
                  onPressed: _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 22),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  child: const Text(
                    '+ CREATE',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // helper widget to build text fields with counter and validation
  Widget _buildTextField(TextEditingController controller, String hint, int maxLength,
      {int? maxLines = 1}) {
    return Stack(
      children: [
        Container(
          height: maxLines == null ? 120 : 70,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: TextFormField(
            controller: controller,
            maxLength: maxLength,
            maxLines: maxLines,
            expands: maxLines == null,
            decoration: InputDecoration(
              hintText: hint,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              counterText: '',
            ),
            // simple validator to check non-empty input
            validator: (value) =>
                value == null || value.trim().isEmpty ? '$hint cannot be empty' : null,
            onChanged: (_) => setState(() {}), // update UI on input change to refresh counter
          ),
        ),
        // character count displayed at bottom right of field
        Positioned(
          bottom: 8,
          right: 20,
          child: Text(
            '${controller.text.length}/$maxLength',
            style: const TextStyle(color: Colors.grey),
          ),
        ),
      ],
    );
  }
}
