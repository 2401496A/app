import 'package:SusTrack/widgets/action_log_card.dart';
import 'package:SusTrack/widgets/bottom_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:share_plus/share_plus.dart';

import '../services/firebase_service.dart';
import '../models/action_log_item.dart';

// screen showing list of action logs with filters and sorting
class ActionLogsScreen extends StatefulWidget {
  const ActionLogsScreen({Key? key}) : super(key: key);

  @override
  State<ActionLogsScreen> createState() => _ActionLogsScreenState();
}

class _ActionLogsScreenState extends State<ActionLogsScreen> {
  // firebase service instance injected using get_it
  final FirebaseService fbService = GetIt.instance<FirebaseService>();

  // currently selected categories for filtering
  Set<String> _selectedCategories = {};
  // minimum co2 filter value entered by user
  double? _minCO2Filter;

  // flag for sorting by date descending or ascending
  bool _sortByDateDesc = true;

  // controller for the min co2 text input field
  final TextEditingController _minCO2Controller = TextEditingController();

  @override
  void dispose() {
    // dispose controller when widget is removed
    _minCO2Controller.dispose();
    super.dispose();
  }

  // returns a stream of filtered and sorted action logs based on filters
  Stream<List<ActionLogItem>> get _filteredStream {
    final categories = _selectedCategories.toList();

    // no filters, just get all logs sorted by date
    if (categories.isEmpty && _minCO2Filter == null) {
      return fbService.getActionLogsSortedByDate(_sortByDateDesc);
    }

    // filter by categories only
    if (categories.isNotEmpty && _minCO2Filter == null) {
      return fbService.filterByCategoriesSortedByDate(categories, _sortByDateDesc);
    }

    // filter by single category and min co2
    if (categories.length == 1 && _minCO2Filter != null) {
      return fbService.filterByCategoryAndCO2SortedByDate(categories.first, _minCO2Filter!, _sortByDateDesc);
    }

    // filter by multiple categories and min co2 by filtering results after fetching
    if (categories.length > 1 && _minCO2Filter != null) {
      return fbService
          .filterByCategoriesSortedByDate(categories, _sortByDateDesc)
          .map((list) => list.where((item) => item.co2Saved >= _minCO2Filter!).toList());
    }

    // no category filter but min co2 filter applied, filter results after fetching all logs
    if (categories.isEmpty && _minCO2Filter != null) {
      return fbService.getActionLogsSortedByDate(_sortByDateDesc).map(
            (list) => list.where((item) => item.co2Saved >= _minCO2Filter!).toList(),
          );
    }

    // fallback to all logs sorted by date
    return fbService.getActionLogsSortedByDate(_sortByDateDesc);
  }

  // clear all selected filters and reset input fields
  void _clearFilters() {
    setState(() {
      _selectedCategories.clear();
      _minCO2Filter = null;
      _minCO2Controller.clear();
    });
  }

  // toggle a category selection on or off
  void _toggleCategory(String category) {
    setState(() {
      if (_selectedCategories.contains(category)) {
        _selectedCategories.remove(category);
      } else {
        _selectedCategories.add(category);
      }
    });
  }

  // show a confirmation dialog before deleting an action log
  void _showDeleteDialog(BuildContext context, ActionLogItem item) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          backgroundColor: const Color(0xFFA0D0A8),
          contentPadding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Are You Sure You Want to Delete?',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Color(0xFF0D5127),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF7BB290),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    // cancel button closes the dialog
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text('Cancel', style: TextStyle(color: Color(0xFF0D5127))),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0D5127),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    // confirm button deletes the log and closes dialog
                    onPressed: () async {
                      Navigator.of(ctx).pop();
                      await fbService.deleteActionLog(item.id, item.co2Saved);
                    },
                    child: const Text('Confirm', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  // share an action log's details using the share_plus package
  void _shareActionLog(ActionLogItem item) {
    final shareText = '''
Title: ${item.title}
Description: ${item.description}
Category: ${item.category}
Action: ${item.action}
CO₂ Saved: ${item.co2Saved.toStringAsFixed(2)} kg
Date: ${item.date.toLocal().toString().split('.')[0]}
''';
    Share.share(shareText);
  }

  // simple validator to check if input is a valid decimal number
  String? _validateDecimal(String? value) {
    if (value == null || value.isEmpty) return null;
    final regex = RegExp(r'^\d*\.?\d*$');
    if (!regex.hasMatch(value)) {
      return 'Please enter a valid number';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    // fixed categories used for filter chips
    const categories = ['Water', 'Waste', 'Energy'];

    return Scaffold(
      body: Stack(
        children: [
          // background image covering entire screen
          Positioned.fill(
            child: Image.asset(
              'assets/images/background.png',
              fit: BoxFit.cover,
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                // page title at the top
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    'Action Logs',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF006236),
                    ),
                  ),
                ),

                // filter chips for selecting categories
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Wrap(
                    spacing: 12,
                    children: [
                      // create a chip for each category
                      ...categories.map((category) {
                        final selected = _selectedCategories.contains(category);
                        return FilterChip(
                          label: Text(category),
                          selected: selected,
                          onSelected: (_) => _toggleCategory(category),
                          selectedColor: const Color(0xFF74CD7C),
                          checkmarkColor: Colors.white,
                          backgroundColor: Colors.white70,
                          labelStyle: TextStyle(
                            color: selected ? Colors.white : Colors.black87,
                          ),
                        );
                      }),
                      // show clear filters chip only if filters applied
                      if (_selectedCategories.isNotEmpty || _minCO2Filter != null)
                        ActionChip(
                          label: const Text('Clear Filters'),
                          onPressed: _clearFilters,
                          backgroundColor: const Color(0xFF7BB290),
                          labelStyle: const TextStyle(color: Colors.white),
                        ),
                    ],
                  ),
                ),

                // input for minimum co2 saved filter with rounded style
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 600,
                        minWidth: 250,
                      ),
                      child: TextFormField(
                        controller: _minCO2Controller,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(
                          labelText: 'Minimum CO₂ Saved (kg)',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: Colors.white.withOpacity(0.9),
                          prefixIcon: const Icon(Icons.filter_alt, color: Color(0xFF006236)),
                          // show clear button if a min co2 filter is active
                          suffixIcon: _minCO2Filter != null
                              ? IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    setState(() {
                                      _minCO2Filter = null;
                                      _minCO2Controller.clear();
                                    });
                                  },
                                )
                              : null,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                        onChanged: (value) {
                          // update min co2 filter only if input is valid decimal
                          if (_validateDecimal(value) == null) {
                            final parsed = double.tryParse(value);
                            setState(() {
                              _minCO2Filter = parsed;
                            });
                          } else {
                            setState(() {
                              _minCO2Filter = null;
                            });
                          }
                        },
                      ),
                    ),
                  ),
                ),

                // sort option chips for sorting by date ascending or descending
                Padding(
                  padding: const EdgeInsets.only(left: 16, bottom: 12),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 600,
                      minWidth: 250,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        const Text('Sort by Date:'),
                        const SizedBox(width: 12),
                        ChoiceChip(
                          label: const Text('Newest First'),
                          selected: _sortByDateDesc,
                          onSelected: (selected) {
                            setState(() {
                              _sortByDateDesc = true;
                            });
                          },
                        ),
                        const SizedBox(width: 12),
                        ChoiceChip(
                          label: const Text('Oldest First'),
                          selected: !_sortByDateDesc,
                          onSelected: (selected) {
                            setState(() {
                              _sortByDateDesc = false;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                // list of action logs showing cards with swipe to delete
                Expanded(
                  child: StreamBuilder<List<ActionLogItem>>(
                    stream: _filteredStream,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (snapshot.hasError) {
                        return Center(child: Text('Error: ${snapshot.error}'));
                      }
                      if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return const Center(child: Text('No action logs yet.'));
                      }

                      final actionLogs = snapshot.data!;

                      return ListView.builder(
                        itemCount: actionLogs.length,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemBuilder: (context, index) {
                          final item = actionLogs[index];
                          return Dismissible(
                            key: ValueKey(item.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              alignment: Alignment.centerRight,
                              color: Colors.redAccent,
                              child: const Icon(Icons.delete, color: Colors.white),
                            ),
                            // delete the log on swipe
                            onDismissed: (_) async {
                              await fbService.deleteActionLog(item.id, item.co2Saved);
                            },
                            child: Center(
                              child: Container(
                                constraints: const BoxConstraints(maxWidth: 400),
                                child: ActionLogCard(
                                  key: ValueKey(item.id),
                                  item: item,
                                  // show confirmation dialog before delete
                                  onDelete: () => _showDeleteDialog(context, item),
                                  // navigate to edit screen with this item
                                  onEdit: () {
                                    Navigator.pushNamed(
                                      context,
                                      '/update-action',
                                      arguments: item,
                                    );
                                  },
                                  // share action log details
                                  onShare: () => _shareActionLog(item),
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),

                // display total co2 saved across all logs
                FutureBuilder<double>(
                  future: fbService.getTotalCO2Saved(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const SizedBox(height: 50);
                    }
                    if (snapshot.hasError) {
                      return Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Text('Error loading total CO₂ saved: ${snapshot.error}'),
                      );
                    }
                    final totalCO2 = snapshot.data ?? 0;
                    return Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Text(
                        'Total CO₂ Saved: ${totalCO2.toStringAsFixed(2)} kg',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.green,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),

      // bottom nav bar with actions tab active
      bottomNavigationBar: BottomNavigationBarWidget(
        activeTab: BottomNavTab.actions,
      ),

      // floating button to add new action log
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, '/create-action');
        },
        backgroundColor: const Color(0xFF0D5127),
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}
