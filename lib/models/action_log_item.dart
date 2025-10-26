// represents a single log entry for an action taken by a user
class ActionLogItem {
  // unique identifier for the log entry
  String id;
  // id of the user who performed the action
  String userId;
  // short title describing the log entry
  String title;
  // detailed description of the log entry
  String description;
  // category under which the action falls
  String category;
  // the action that was performed (added this field)
  String action;
  // amount of co2 saved from this action
  double co2Saved;
  // date and time when the action was logged
  DateTime date;
  // whether the log entry details are currently expanded in the UI
  bool isExpanded;

  // constructor to create an action log item with required info
  ActionLogItem({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.category,
    required this.action,
    required this.co2Saved,
    required this.date,
    this.isExpanded = false,
  });
}
