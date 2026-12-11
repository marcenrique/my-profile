
import 'package:flutter/material.dart';

import '../models/profile_info.dart';
import '../models/class_slot.dart';
import '../widgets/info_tile.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  // Personal information
  static const infos = <ProfileInfo>[
    ProfileInfo(
      icon: Icons.school_outlined,
      label: 'Education',
      value: 'BS Information Technology',
    ),
    ProfileInfo(
      icon: Icons.account_balance_outlined,
      label: 'University',
      value: 'West Visayas State University',
    ),
    ProfileInfo(
      icon: Icons.groups_outlined,
      label: 'Year and Section',
      value: 'BSIT 3A',
    ),
    ProfileInfo(
      icon: Icons.code,
      label: 'Technical Skills',
      value: 'HTML, CSS, JavaScript, Java, MySQL',
    ),
    ProfileInfo(
      icon: Icons.work_outline,
      label: 'Career Goal',
      value: 'Future Software Developer',
    ),
  ];

  // At least five hobbies
  static const List<String> hobbies = [
    'Coding',
    'Photography',
    'Reading',
    'UI/UX Design',
    'Exploring Technology',
    'Playing Games',
  ];

  // SAMPLE schedule: replace with your actual class timetable.
static const List<ClassSlot> classSchedule = [
  // MONDAY
  ClassSlot(
    day: 'Monday',
    time: '7:00–9:00 AM',
    subject: 'CIT 213 - Human Computer Interaction 2',
  ),
  ClassSlot(
    day: 'Monday',
    time: '9:00 AM–12:00 PM',
    subject: 'CIT 251 - Security Compliance and Governance',
  ),
  ClassSlot(
    day: 'Monday',
    time: '1:00–3:00 PM',
    subject: 'CIT 210 - Web Systems and Technologies',
  ),
  ClassSlot(
    day: 'Monday',
    time: '3:00–4:00 PM',
    subject: 'CIT 212 - Networking 2',
  ),
  ClassSlot(
    day: 'Monday',
    time: '4:00–5:30 PM',
    subject: 'CC 208 - Methods of Research in Computing',
  ),

  // TUESDAY
  ClassSlot(
    day: 'Tuesday',
    time: '9:00 AM–12:00 PM',
    subject: 'CC 207B - Applications Development and Emerging Technologies',
  ),
  ClassSlot(
    day: 'Tuesday',
    time: '1:00–2:30 PM',
    subject: 'BA 234 - Technopreneurship',
  ),
  ClassSlot(
    day: 'Tuesday',
    time: '4:00–6:00 PM',
    subject: 'CIT 212 - Networking 2',
  ),

  // WEDNESDAY
  ClassSlot(
    day: 'Wednesday',
    time: '7:00–10:00 AM',
    subject: 'CIT 213 - Human Computer Interaction 2',
  ),
  ClassSlot(
    day: 'Wednesday',
    time: '10:00 AM–12:00 PM',
    subject: 'CIT 251 - Security Compliance and Governance',
  ),
  ClassSlot(
    day: 'Wednesday',
    time: '1:00–4:00 PM',
    subject: 'CIT 210 - Web Systems and Technologies',
  ),
  ClassSlot(
    day: 'Wednesday',
    time: '4:00–5:30 PM',
    subject: 'CC 208 - Methods of Research in Computing',
  ),

  // THURSDAY
  ClassSlot(
    day: 'Thursday',
    time: '10:00 AM–12:00 PM',
    subject: 'CC 207B - Applications Development and Emerging Technologies',
  ),
  ClassSlot(
    day: 'Thursday',
    time: '1:00–2:30 PM',
    subject: 'BA 234 - Technopreneurship',
  ),
  ClassSlot(
    day: 'Thursday',
    time: '4:00–6:00 PM',
    subject: 'CIT 212 - Networking 2',
  ),
];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Profile header
                Row(
                  children: [
                    ClipOval(
                      child: Image.asset(
                        'assets/images/profile.jpg',
                        width: 96,
                        height: 96,
                        fit: BoxFit.cover,
                        semanticLabel: 'Photo of Mark Henry Alejandro',
                        errorBuilder: (context, error, stackTrace) =>
                            Container(
                          width: 96,
                          height: 96,
                          color: colors.surfaceContainerHighest,
                          child: const Icon(
                            Icons.person_outline,
                            size: 48,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Mark Henry Alejandro',
                            style: theme.textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Future Software Developer',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                // Personal information
                Text(
                  'Personal Information',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 8),

                Card(
                  child: Column(
                    children: [
                      for (final info in infos)
                        InfoTile(info: info),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Biography
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'My Biography',
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'I am an Information Technology student '
                          'at West Visayas State University. I enjoy '
                          'developing software, designing user interfaces, '
                          'and exploring artificial intelligence and '
                          'new technologies. I want to build useful '
                          'digital solutions while continuing to improve '
                          'my technical and creative skills.',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // My Hobbies
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'My Hobbies',
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final hobby in hobbies)
                              Chip(
                                avatar: const Icon(
                                  Icons.favorite_outline,
                                  size: 18,
                                ),
                                label: Text(hobby),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // My Class Schedule
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'My Class Schedule',
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 14),

                        Table(
                          border: TableBorder.all(
                            color: colors.outlineVariant,
                            width: 1,
                          ),
                          defaultVerticalAlignment:
                              TableCellVerticalAlignment.middle,

                          // Fixed widths for Day and Time.
                          // Subject uses the remaining space.
                          columnWidths: const {
                            0: FixedColumnWidth(76),
                            1: FixedColumnWidth(88),
                            2: FlexColumnWidth(),
                          },

                          children: [
                            // Table header
                            TableRow(
                              decoration: BoxDecoration(
                                color: colors.surfaceContainerHighest,
                              ),
                              children: [
                                _headerCell('Day', theme),
                                _headerCell('Time', theme),
                                _headerCell('Subject', theme),
                              ],
                            ),

                            // Schedule entries
                            for (final slot in classSchedule)
                              TableRow(
                                children: [
                                  _bodyCell(slot.day),
                                  _bodyCell(slot.time),
                                  _bodyCell(slot.subject),
                                ],
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Header cell with bold text
  static Widget _headerCell(String value, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Text(
        value,
        style: theme.textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // Regular table cell
  static Widget _bodyCell(String value) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Text(
        value,
        softWrap: true,
      ),
    );
  }
}
