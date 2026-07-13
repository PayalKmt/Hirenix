import 'package:flutter/material.dart';

class RoutinePickupDemoScreen extends StatefulWidget {
  const RoutinePickupDemoScreen({super.key});

  @override
  State<RoutinePickupDemoScreen> createState() =>
      _RoutinePickupDemoScreenState();
}

class _RoutinePickupDemoScreenState
    extends State<RoutinePickupDemoScreen> {
  String pickupType = 'one-time';

  String routineType = 'weekly';

  DateTime? startDate;
  DateTime? endDate;

  String selectedWeekDay = 'Monday';

  String monthlyPattern = 'same-date';

  final List<String> weekDays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  final List<String> fullWeekDays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  Future<void> pickDate({
    required bool isStart,
  }) async {
    DateTime initialDate = DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2035),
    );

    if (picked != null) {
      setState(() {
        if (isStart) {
          startDate = picked;
        } else {
          endDate = picked;
        }
      });
    }
  }

  String formatDate(DateTime? date) {
    if (date == null) return 'Select Date';

    return "${date.day}/${date.month}/${date.year}";
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget dateCard({
    required String title,
    required DateTime? date,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 10),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_month),
                const SizedBox(width: 12),
                Text(
                  formatDate(date),
                  style: const TextStyle(fontSize: 15),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget weeklyUI() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        sectionTitle("Weekly Schedule"),

        dateCard(
          title: "Start Date",
          date: startDate,
          onTap: () => pickDate(isStart: true),
        ),

        const SizedBox(height: 18),

        dateCard(
          title: "End Date",
          date: endDate,
          onTap: () => pickDate(isStart: false),
        ),

        const SizedBox(height: 24),

        const Text(
          "Select Day",
          style: TextStyle(
            fontWeight: FontWeight.w500,
          ),
        ),

        const SizedBox(height: 12),

        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: List.generate(
            weekDays.length,
            (index) {
              bool isSelected =
                  selectedWeekDay ==
                  fullWeekDays[index];

              return ChoiceChip(
                label: Text(weekDays[index]),
                selected: isSelected,
                onSelected: (_) {
                  setState(() {
                    selectedWeekDay =
                        fullWeekDays[index];
                  });
                },
              );
            },
          ),
        ),

        const SizedBox(height: 26),

        previewCard(
          title: "Weekly Routine",
          subtitle:
              "Pickup every $selectedWeekDay",
        ),
      ],
    );
  }

  Widget monthlyUI() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        sectionTitle("Monthly Schedule"),

        dateCard(
          title: "Start Date",
          date: startDate,
          onTap: () => pickDate(isStart: true),
        ),

        const SizedBox(height: 18),

        dateCard(
          title: "End Date",
          date: endDate,
          onTap: () => pickDate(isStart: false),
        ),

        const SizedBox(height: 24),

        const Text(
          "Monthly Pattern",
          style: TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 12),

        RadioListTile(
          value: 'same-date',
          groupValue: monthlyPattern,
          title: const Text(
            "Same Date Every Month",
          ),
          subtitle: const Text(
            "Example: 1st of every month",
          ),
          onChanged: (value) {
            setState(() {
              monthlyPattern = value!;
            });
          },
        ),

        // RadioListTile(
        //   value: 'same-weekday',
        //   groupValue: monthlyPattern,
        //   title: const Text(
        //     "Same Weekday Pattern",
        //   ),
        //   subtitle: const Text(
        //     "Example: First Monday",
        //   ),
        //   onChanged: (value) {
        //     setState(() {
        //       monthlyPattern = value!;
        //     });
        //   },
        // ),

        const SizedBox(height: 26),

        previewCard(
          title: "Monthly Routine",
          subtitle: monthlyPattern ==
                  'same-date'
              ? "Pickup on same date every month"
              : "Pickup on same weekday every month",
        ),
      ],
    );
  }

  Widget previewCard({
    required String title,
    required String subtitle,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.green.shade50,
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          const Text(
            "Preview",
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(subtitle),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Schedule Pickup"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            sectionTitle("Pickup Type"),

            Row(
              children: [
                ChoiceChip(
                  label: const Text("One-time"),
                  selected:
                      pickupType == 'one-time',
                  onSelected: (_) {
                    setState(() {
                      pickupType = 'one-time';
                    });
                  },
                ),

                const SizedBox(width: 12),

                ChoiceChip(
                  label: const Text("Routine"),
                  selected:
                      pickupType == 'routine',
                  onSelected: (_) {
                    setState(() {
                      pickupType = 'routine';
                    });
                  },
                ),
              ],
            ),

            const SizedBox(height: 28),

            if (pickupType == 'routine') ...[
              sectionTitle("Routine Type"),

              RadioListTile(
                value: 'weekly',
                groupValue: routineType,
                title: const Text("Weekly"),
                onChanged: (value) {
                  setState(() {
                    routineType = value!;
                  });
                },
              ),

              RadioListTile(
                value: 'monthly',
                groupValue: routineType,
                title: const Text("Monthly"),
                onChanged: (value) {
                  setState(() {
                    routineType = value!;
                  });
                },
              ),

              const SizedBox(height: 24),

              if (routineType == 'weekly')
                weeklyUI(),

              if (routineType == 'monthly')
                monthlyUI(),
            ],

            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: () {},
                child: const Text(
                  "Confirm Pickup",
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}