class ComplaintConstants {

  static const List<String> councils = [
    'MBSA',
    'MBPJ',
    'MBSJ',
    'MPAJ',
    'MPK',
    'MPS',
    'MPKj',
    'MPSepang',
    'MPHS',
    'MDKL',
    'MDSB',
  ];

  static const List<String> categories = [
    'Road',
    'Drainage',
    'Streetlight',
    'Garbage',
    'Infrastructure',
    'Overgrown Grass',
  ];

  static const Map<String, List<String>> subCategories = {
    'Road': ['Pothole', 'Crack', 'Signage Damaged'],
    'Drainage': ['Blocked Drain', 'Flooding'],
    'Streetlight': ['Not Working', 'Flickering'],
    'Garbage': ['Illegal Dumping', 'Uncollected Waste'],
    'Infrastructure': ['Broken Sidewalk', 'Guardrail Damaged'],
    'Overgrown Grass': [
      'Vacant Lot',
      'Encroaching Walkway',
      'Blocking Sightline',
    ],
  };

  static const List<String> priorities = [
    'Urgent',
    'High',
    'Medium',
    'Low',
  ];

  static const List<String> statuses = [
    'Pending',
    'In Progress',
    'Resolved',
  ];
}