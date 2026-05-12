import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';

void main() {
  runApp(const CalendarApp());
}

class CalendarApp extends StatelessWidget {
  const CalendarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Health Calendar',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF25C7A0)),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const CalendarScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// --- MODELS ---

enum EventType { personal, public }

class CalendarEntity {
  final String id;
  final String title;
  final EventType eventType;
  final DateTime startTime;
  final DateTime endTime;
  final String? description;
  final String? notes;
  final bool isWholeDay;

  CalendarEntity({
    required this.id,
    required this.title,
    required this.eventType,
    required this.startTime,
    required this.endTime,
    this.description,
    this.notes,
    this.isWholeDay = false,
  });
}

// --- FAKE API ---

class FakeCalendarApi {
  static Future<List<CalendarEntity>> fetchEvents() async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 800));
    
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    return [
      CalendarEntity(
        id: '1',
        title: 'Morning Gym Session',
        eventType: EventType.personal,
        startTime: today.add(const Duration(hours: 8)),
        endTime: today.add(const Duration(hours: 9, minutes: 30)),
        notes: "Leg day - don't skip squats!",
      ),
      CalendarEntity(
        id: '2',
        title: 'Project Sync',
        eventType: EventType.personal,
        startTime: today.add(const Duration(hours: 14)),
        endTime: today.add(const Duration(hours: 15)),
        notes: "Bring the updated Figma designs.",
      ),
      CalendarEntity(
        id: '3',
        title: 'Independence Day',
        eventType: EventType.public,
        startTime: today.add(const Duration(days: 2)),
        endTime: today.add(const Duration(days: 2, hours: 23, minutes: 59)),
        isWholeDay: true,
        description: "National public holiday with fireworks at downtown.",
      ),
      CalendarEntity(
        id: '4',
        title: 'Doctor Appointment',
        eventType: EventType.personal,
        startTime: today.subtract(const Duration(days: 1, hours: -10)),
        endTime: today.subtract(const Duration(days: 1, hours: -11)),
        notes: "Annual checkup",
      ),
      CalendarEntity(
        id: '5',
        title: 'Team Retreat',
        eventType: EventType.public,
        startTime: today.add(const Duration(days: 5, hours: 9)),
        endTime: today.add(const Duration(days: 5, hours: 17)),
        description: "Company wide team building exercise.",
      ),
    ];
  }
}

// --- MAIN SCREEN ---

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay = DateTime.now();
  
  Map<DateTime, List<CalendarEntity>> _eventsMap = {};
  List<CalendarEntity> _selectedEvents = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    setState(() => _isLoading = true);
    try {
      final events = await FakeCalendarApi.fetchEvents();
      
      // Group events by day (stripping time)
      final newEventsMap = <DateTime, List<CalendarEntity>>{};
      for (var event in events) {
        final date = DateTime(
          event.startTime.year, 
          event.startTime.month, 
          event.startTime.day
        );
        if (newEventsMap[date] == null) newEventsMap[date] = [];
        newEventsMap[date]!.add(event);
      }
      
      setState(() {
        _eventsMap = newEventsMap;
        _isLoading = false;
        _selectedEvents = _getEventsForDay(_selectedDay ?? _focusedDay);
      });
    } catch (e) {
      setState(() => _isLoading = false);
      // Handle error visually in a real app
    }
  }

  List<CalendarEntity> _getEventsForDay(DateTime day) {
    // Normalize date to compare without time
    final normalizedDay = DateTime(day.year, day.month, day.day);
    return _eventsMap[normalizedDay] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Calendar',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Add Event tapped')),
              );
            },
          )
        ],
      ),
      body: Column(
        children: [
          _buildTableCalendar(),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF2F2F2)),
          const SizedBox(height: 8),
          Expanded(
            child: _isLoading 
                ? const Center(child: CircularProgressIndicator())
                : _buildEventList(),
          ),
        ],
      ),
    );
  }

  Widget _buildTableCalendar() {
    return TableCalendar<CalendarEntity>(
      firstDay: DateTime.utc(2020, 1, 1),
      lastDay: DateTime.utc(2030, 12, 31),
      focusedDay: _focusedDay,
      selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
      availableCalendarFormats: const { CalendarFormat.month: 'Month' },
      eventLoader: _getEventsForDay,
      startingDayOfWeek: StartingDayOfWeek.sunday,
      
      // Styling matching your Compose design
      headerStyle: const HeaderStyle(
        titleCentered: true,
        formatButtonVisible: false,
        titleTextStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        leftChevronIcon: Icon(Icons.chevron_left, color: Colors.black),
        rightChevronIcon: Icon(Icons.chevron_right, color: Colors.black),
      ),
      calendarStyle: CalendarStyle(
        todayDecoration: BoxDecoration(
          color: const Color(0xFFF5F7FD),
          borderRadius: BorderRadius.circular(12),
        ),
        todayTextStyle: const TextStyle(color: Colors.black),
        selectedDecoration: BoxDecoration(
          color: const Color(0xFFE8F6F3),
          borderRadius: BorderRadius.circular(12),
        ),
        selectedTextStyle: const TextStyle(
          color: Color(0xFF1EA183), 
          fontWeight: FontWeight.bold,
        ),
        defaultDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
        ),
        weekendDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
        ),
        outsideDaysVisible: true,
      ),
      
      // Custom markers for Personal (Teal) and Public (Purple) events
      calendarBuilders: CalendarBuilders(
        markerBuilder: (context, date, events) {
          if (events.isEmpty) return const SizedBox();
          
          bool hasPersonal = events.any((e) => e.eventType == EventType.personal);
          bool hasPublic = events.any((e) => e.eventType == EventType.public);
          
          return Positioned(
            bottom: 4,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (hasPersonal) _buildMarkerDot(const Color(0xFF25C7A0)),
                if (hasPersonal && hasPublic) const SizedBox(width: 4),
                if (hasPublic) _buildMarkerDot(const Color(0xFF9C27B0)),
              ],
            ),
          );
        },
      ),
      
      onDaySelected: (selectedDay, focusedDay) {
        if (!isSameDay(_selectedDay, selectedDay)) {
          setState(() {
            _selectedDay = selectedDay;
            _focusedDay = focusedDay;
            _selectedEvents = _getEventsForDay(selectedDay);
          });
        }
      },
      onPageChanged: (focusedDay) {
        _focusedDay = focusedDay;
      },
    );
  }

  Widget _buildMarkerDot(Color color) {
    return Container(
      width: 6,
      height: 6,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _buildEventList() {
    if (_selectedEvents.isEmpty) {
      return Center(
        child: Text(
          "No events for this day",
          style: TextStyle(color: Colors.grey.shade600),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: _selectedEvents.length,
      itemBuilder: (context, index) {
        final event = _selectedEvents[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _EventItemCard(
            event: event,
            onTap: () => _showEventDetailsSheet(event),
          ),
        );
      },
    );
  }

  void _showEventDetailsSheet(CalendarEntity event) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (context) => _EventDetailSheet(event: event),
    );
  }
}

// --- EVENT ITEM WIDGET ---

class _EventItemCard extends StatelessWidget {
  final CalendarEntity event;
  final VoidCallback onTap;

  const _EventItemCard({required this.event, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final dotColor = event.eventType == EventType.personal 
        ? const Color(0xFF25C7A0) 
        : const Color(0xFF9C27B0);
        
    final descriptionText = event.description ?? event.notes ?? "No description";
    final timeFormat = DateFormat('HH:mm');
    final timeLabel = event.isWholeDay 
        ? "All Day" 
        : "${timeFormat.format(event.startTime)} - ${timeFormat.format(event.endTime)}";

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.4),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    style: const TextStyle(
                      fontSize: 16, 
                      fontWeight: FontWeight.bold
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    descriptionText,
                    style: TextStyle(
                      fontSize: 13, 
                      color: Colors.grey.shade700
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              timeLabel,
              style: TextStyle(
                fontSize: 12, 
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- EVENT DETAILS BOTTOM SHEET ---

class _EventDetailSheet extends StatelessWidget {
  final CalendarEntity event;

  const _EventDetailSheet({required this.event});

  @override
  Widget build(BuildContext context) {
    final timeFormat = DateFormat('HH:mm');
    final dateFormat = DateFormat('MMM d, yyyy');

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag Handle
            Center(
              child: Container(
                width: 44,
                height: 5,
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color: const Color(0xFFD9DDE3),
                  borderRadius: BorderRadius.circular(50),
                ),
              ),
            ),
            
            Text(
              event.title,
              style: const TextStyle(
                fontSize: 24, 
                fontWeight: FontWeight.bold
              ),
            ),
            const SizedBox(height: 16),
            
            if (!event.isWholeDay) ...[
              Row(
                children: [
                  const Icon(Icons.schedule, size: 20, color: Colors.grey),
                  const SizedBox(width: 8),
                  Text(
                    "${dateFormat.format(event.startTime)} • ${timeFormat.format(event.startTime)} - ${timeFormat.format(event.endTime)}",
                    style: const TextStyle(fontSize: 16),
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Divider(color: Color(0xFFE0E0E0)),
              ),
            ],

            if (event.eventType == EventType.personal && event.notes != null)
              _DetailRow(label: "Notes", value: event.notes!),
              
            if (event.eventType == EventType.public && event.description != null)
              _DetailRow(label: "Description", value: event.description!),

            const SizedBox(height: 24),
            
            if (event.eventType == EventType.public)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF4E5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: Color(0xFFB26B00), size: 20),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        "This is an official event. View only - editing is not supported.",
                        style: TextStyle(color: Color(0xFFB26B00)),
                      ),
                    ),
                  ],
                ),
              ),
              
            if (event.eventType == EventType.personal) ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                     Navigator.pop(context);
                     // Hook up to Editor Screen
                  },
                  icon: const Icon(Icons.edit, size: 18),
                  label: const Text("Edit"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                    foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.delete, size: 18),
                  label: const Text("Delete"),
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14, 
            color: Colors.grey.shade600
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 16),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}