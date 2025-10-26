import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../widgets/category_chip_selector.dart';
import '../widgets/action_item_card.dart';
import '../services/firebase_service.dart';
import '../models/action_item.dart';
import '../models/action_log_item.dart';

// this screen lets the user update an existing action log
class UpdateActionScreen extends StatefulWidget {
  const UpdateActionScreen({Key? key}) : super(key: key);

  @override
  State<UpdateActionScreen> createState() => _UpdateActionScreenState();
}

class _UpdateActionScreenState extends State<UpdateActionScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;
  late TextEditingController _descController;

  late ActionLogItem actionLog;

  String selectedCategory = 'Water';
  int selectedIndex = 0;
  DateTime _selectedDate = DateTime.now();

  final Color backgroundColor = const Color(0xFFD9E5D4);
  final Color primaryColor = const Color(0xFF005B2F);

  // all possible actions the user can choose from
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

  final FirebaseService _firebaseService = FirebaseService();

  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    // set up the controllers
    _titleController = TextEditingController();
    _descController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // load data from arguments if it hasn’t been set yet
    if (!_isInitialized) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is ActionLogItem) {
        actionLog = args;

        _titleController.text = actionLog.title;
        _descController.text = actionLog.description;
        _selectedDate = actionLog.date;
        selectedCategory = actionLog.category;

        // find the index of the selected action in the filtered list (important fix)
        final filteredActions = allActions.where((a) => a.category == selectedCategory).toList();
        final matchedIndex = filteredActions.indexWhere((a) => a.action == actionLog.action);
        if (matchedIndex != -1) {
          selectedIndex = matchedIndex;
        } else {
          selectedIndex = 0; // fallback to 0 if not found
        }

        _isInitialized = true;
      } else {
        // if no valid data, go back to previous screen
        Navigator.pop(context);
      }
    }
  }

  @override
  void dispose() {
    // clean up controllers when done
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  // let the user choose a new date
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  // update the log in the database
  Future<void> _updateAction() async {
    if (_formKey.currentState!.validate()) {
      final filteredActions = allActions.where((a) => a.category == selectedCategory).toList();

      if (selectedIndex < 0 || selectedIndex >= filteredActions.length) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a valid action')),
        );
        return;
      }

      final selectedAction = filteredActions[selectedIndex];

      try {
        await _firebaseService.updateActionLog(
          actionLog.id, // make sure to pass the correct id
          title: _titleController.text.trim(),
          description: _descController.text.trim(),
          category: selectedCategory,
          action: selectedAction.action,
          co2Saved: selectedAction.co2Saved,
          date: _selectedDate,
        );

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Action Log Updated!')),
        );

        Navigator.pushReplacementNamed(context, '/action-logs');
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update log: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // filter actions based on chosen category
    final filteredActions = allActions.where((a) => a.category == selectedCategory).toList();

    final screenWidth = MediaQuery.of(context).size.width;
    final actionCardWidth = screenWidth * 0.75;
    final updateButtonWidth = screenWidth * 0.85;

    final formattedDate = DateFormat.yMMMd().format(_selectedDate);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // top bar with back button and title
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const Center(
                    child: Text(
                      'Update Action Log',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),

            // form for editing title, description and date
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
                    CustomTextField(controller: _titleController, hint: 'Edit Title', maxLength: 50),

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
                    CustomTextField(controller: _descController, hint: 'Edit Description', maxLength: 100, maxLines: null),

                    const SizedBox(height: 12),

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
                        Text(formattedDate, style: const TextStyle(fontSize: 16)),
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
            ),

            // category selection chips
            CategoryChipSelector(
              selectedCategory: selectedCategory,
              onCategorySelected: (category) {
                setState(() {
                  selectedCategory = category;
                  selectedIndex = 0; // reset selection for new category
                });
              },
            ),

            const SizedBox(height: 10),

            // list of possible actions
            Expanded(
              child: ListView.builder(
                itemCount: filteredActions.length,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemBuilder: (context, index) {
                  final item = filteredActions[index];
                  final isSelected = selectedIndex == index;

                  return Center(
                    child: SizedBox(
                      width: actionCardWidth,
                      child: ActionItemCard(
                        action: item.action,
                        icon: item.icon,
                        isSelected: isSelected,
                        onTap: () => setState(() {
                          selectedIndex = index;
                        }),
                      ),
                    ),
                  );
                },
              ),
            ),

            // button to save the changes
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SizedBox(
                width: updateButtonWidth,
                child: ElevatedButton(
                  onPressed: _updateAction,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 22),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  child: const Text(
                    'UPDATE',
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
}

// reusable text field with character counter
class CustomTextField extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final int maxLength;
  final int? maxLines;

  const CustomTextField({
    Key? key,
    required this.controller,
    required this.hint,
    required this.maxLength,
    this.maxLines,
  }) : super(key: key);

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          height: widget.maxLines == null ? 120 : 70,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: TextFormField(
            controller: widget.controller,
            maxLength: widget.maxLength,
            maxLines: widget.maxLines,
            expands: widget.maxLines == null,
            decoration: InputDecoration(
              hintText: widget.hint,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              counterText: '',
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return '${widget.hint} cannot be empty';
              }
              return null;
            },
            onChanged: (_) => setState(() {}),
          ),
        ),
        Positioned(
          bottom: 8,
          right: 20,
          child: Text(
            '${widget.controller.text.length}/${widget.maxLength}',
            style: const TextStyle(color: Colors.grey),
          ),
        ),
      ],
    );
  }
}
