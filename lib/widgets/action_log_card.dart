import 'package:SusTrack/models/action_log_item.dart';
import 'package:flutter/material.dart';

class ActionLogCard extends StatefulWidget {
  final ActionLogItem item;
  final VoidCallback onDelete;
  final VoidCallback? onEdit;
  final VoidCallback? onShare;

  const ActionLogCard({
    Key? key,
    required this.item,
    required this.onDelete,
    this.onEdit,
    this.onShare,
  }) : super(key: key);

  @override
  State<ActionLogCard> createState() => _ActionLogCardState();
}

class _ActionLogCardState extends State<ActionLogCard> {
  late bool _isExpanded;

  @override
  void initState() {
    super.initState();
    // Initialize expansion state from the model
    _isExpanded = widget.item.isExpanded;
  }

  void _toggleExpand() {
    setState(() {
      _isExpanded = !_isExpanded;
      widget.item.isExpanded = _isExpanded; // Keep model in sync
    });
  }

  @override
  Widget build(BuildContext context) {
    final actionIcon = _getActionIcon(widget.item.action);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border(
          left: BorderSide(
            color: const Color(0xFF58C45E),
            width: 4,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Title row with expandable gesture and popup menu
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: _toggleExpand,
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.item.title,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      AnimatedRotation(
                        turns: _isExpanded ? 0.5 : 0.0,
                        duration: const Duration(milliseconds: 200),
                        child: const Icon(Icons.keyboard_arrow_down),
                      ),
                    ],
                  ),
                ),
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_horiz),
                offset: const Offset(0, 40),
                color: const Color(0xFFA0D0A8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                onSelected: (value) {
                  if (value == 'edit' && widget.onEdit != null) {
                    widget.onEdit!();
                  } else if (value == 'delete') {
                    widget.onDelete();
                  } else if (value == 'share' && widget.onShare != null) {
                    widget.onShare!();
                  }
                },
                itemBuilder: (context) => [
                  if (widget.onEdit != null)
                    PopupMenuItem<String>(
                      value: 'edit',
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Text('Edit Action',
                              style:
                                  TextStyle(color: Color.fromARGB(255, 33, 115, 51))),
                          Icon(Icons.edit, color: Color(0xFF0D5127)),
                        ],
                      ),
                    ),
                  const PopupMenuItem<String>(
                    enabled: false,
                    height: 0,
                    child: Divider(color: Color(0xFF0D5127), thickness: 1, height: 1),
                  ),
                  PopupMenuItem<String>(
                    value: 'share',
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Text('Share',
                            style: TextStyle(color: Color.fromARGB(255, 33, 115, 51))),
                        Icon(Icons.share, color: Color(0xFF0D5127)),
                      ],
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'delete',
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Text('Delete',
                            style: TextStyle(color: Color.fromARGB(255, 33, 115, 51))),
                        Icon(Icons.delete, color: Color(0xFF0D5127)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Expanded description area, shown only if expanded & non-empty
          if (_isExpanded && widget.item.description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(widget.item.description,
                style: const TextStyle(fontSize: 14, color: Colors.black87)),
            const SizedBox(height: 12),
          ],

          Container(height: 2, color: const Color(0xFF74CD7C)),
          const SizedBox(height: 12),

          // Row with action icon and name
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                    color: Color(0xFF74CD7C), shape: BoxShape.circle),
                child: actionIcon,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  widget.item.action,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF74CD7C),
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Bottom row with CO2 saved and timestamp
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    const TextSpan(
                      text: 'Estimated CO₂ Saved: ',
                      style: TextStyle(color: Colors.green, fontSize: 14),
                    ),
                    TextSpan(
                      text: '${widget.item.co2Saved.toStringAsFixed(2)} kg',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                widget.item.date.toLocal().toString().split('.')[0],
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ]),
      ),
    );
  }

  // Returns an icon based on the action name (case insensitive)
  Icon _getActionIcon(String actionName) {
    switch (actionName.toLowerCase()) {
      case 'reuse paper':
        return const Icon(Icons.description, color: Colors.white, size: 20);
      case 'showering within 5 minutes':
        return const Icon(Icons.shower, color: Colors.white, size: 20);
      case 'turn off tap while brushing':
        return const Icon(Icons.water_drop, color: Colors.white, size: 20);
      case 'use public transport':
        return const Icon(Icons.directions_bus, color: Colors.white, size: 20);
      case 'unplug devices':
        return const Icon(Icons.power_off, color: Colors.white, size: 20);
      case 'donate unused items':
        return const Icon(Icons.volunteer_activism, color: Colors.white, size: 20);
      default:
        return const Icon(Icons.check_circle, color: Colors.white, size: 20);
    }
  }
}
