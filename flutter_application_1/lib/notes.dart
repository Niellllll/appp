// diary_page.dart
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'adddiary.dart';
import 'fullscreen.dart'; // file for FullScreenNotePage

class DiaryEntry {
  final String text;
  final DateTime savedAt;
  DiaryEntry({required this.text, required this.savedAt});
}

class DiaryPage extends StatefulWidget {
  const DiaryPage({super.key});

  @override
  State<DiaryPage> createState() => _DiaryPageState();
}

class _DiaryPageState extends State<DiaryPage> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  final Map<DateTime, List<DiaryEntry>> _diaryEntries = {};

  DateTime _normalize(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  Widget build(BuildContext context) {
    final DateTime? normalizedSelected = _selectedDay != null
        ? _normalize(_selectedDay!)
        : null;
    final entries = normalizedSelected != null
        ? (_diaryEntries[normalizedSelected] ?? [])
        : [];

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            // Calendar
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.black87, Colors.black],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: TableCalendar(
                focusedDay: _focusedDay,
                firstDay: DateTime.utc(2000, 1, 1),
                lastDay: DateTime.utc(2100, 12, 31),
                headerStyle: const HeaderStyle(
                  titleCentered: true,
                  titleTextStyle: TextStyle(color: Colors.white, fontSize: 20),
                  formatButtonVisible: false,
                  leftChevronIcon: Icon(
                    Icons.chevron_left,
                    color: Colors.white,
                  ),
                  rightChevronIcon: Icon(
                    Icons.chevron_right,
                    color: Colors.white,
                  ),
                ),
                daysOfWeekStyle: const DaysOfWeekStyle(
                  weekdayStyle: TextStyle(color: Colors.white),
                  weekendStyle: TextStyle(color: Colors.white),
                ),
                calendarStyle: const CalendarStyle(
                  defaultTextStyle: TextStyle(color: Colors.white),
                  weekendTextStyle: TextStyle(color: Colors.white),
                  todayDecoration: BoxDecoration(
                    color: Colors.grey,
                    shape: BoxShape.circle,
                  ),
                  selectedDecoration: BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  markerDecoration: BoxDecoration(
                    // style for the event marker
                    color: Colors.grey,
                    shape: BoxShape.circle,
                  ),
                ),

                // show dots on days with notes
                eventLoader: (day) {
                  final normalizedDay = _normalize(day);
                  return _diaryEntries[normalizedDay] ?? [];
                },

                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });
                },
              ),
            ),

            const SizedBox(height: 10),

            // Entries area (expandable)
            Expanded(
              child: normalizedSelected == null
                  ? const Center(
                      child: Text(
                        'Select a date to add/view diary notes',
                        style: TextStyle(color: Colors.white),
                      ),
                    )
                  : entries.isEmpty
                  ? const Center(
                      child: Text(
                        'No diary for this day',
                        style: TextStyle(color: Colors.white),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: entries.length,
                      itemBuilder: (context, idx) {
                        final e = entries[idx];
                        // safe to use normalizedSelected! here because we're in the branch where it's not null
                        final DateTime selected = normalizedSelected;
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8.0,
                            vertical: 6,
                          ),
                          child: Stack(
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.grey[300],
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Date box (day)
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.grey[200],
                                        borderRadius: const BorderRadius.only(
                                          topLeft: Radius.circular(10),
                                          bottomLeft: Radius.circular(10),
                                        ),
                                      ),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            selected.day.toString(),
                                            style: const TextStyle(
                                              fontSize: 24,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Text(
                                            _formatTime(e.savedAt),
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Colors.grey,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    // Text
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.all(12.0),
                                        child: Text(
                                          e.text,
                                          style: const TextStyle(fontSize: 16),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Buttons column (delete + fullscreen)
                              Positioned(
                                top: 4,
                                right: 4,
                                child: Column(
                                  children: [
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete,
                                        color: Colors.red,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _diaryEntries[selected]!.removeAt(
                                            idx,
                                          );
                                          if (_diaryEntries[selected]!
                                              .isEmpty) {
                                            _diaryEntries.remove(selected);
                                          }
                                        });
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.fullscreen,
                                        color: Colors.black87,
                                      ),
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => FullScreenNotePage(
                                              noteText: e.text,
                                              savedDate: e.savedAt,
                                              onEdit: () {
                                                Navigator.pop(
                                                  context,
                                                ); // close fullscreen
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (context) => AddDiary(
                                                      initialText: e
                                                          .text, // 👈 preload old note
                                                      onSave: (entryText) {
                                                        setState(() {
                                                          final dateKey =
                                                              _normalize(
                                                                selected,
                                                              );
                                                          _diaryEntries[dateKey]![idx] =
                                                              DiaryEntry(
                                                                text: entryText,
                                                                savedAt:
                                                                    DateTime.now(),
                                                              );
                                                        });
                                                      },
                                                    ),
                                                  ),
                                                );
                                              },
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
                        );
                      },
                    ),
            ),
          ],
        ),
      ),

      // Big center "+" button
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: _selectedDay != null
          ? FloatingActionButton(
              backgroundColor: Colors.white, // changed to white
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddDiary(
                      onSave: (entryText) {
                        setState(() {
                          final dateKey = _normalize(_selectedDay!);
                          final newEntry = DiaryEntry(
                            text: entryText,
                            savedAt: DateTime.now(),
                          );
                          _diaryEntries[dateKey] =
                              (_diaryEntries[dateKey] ?? []) + [newEntry];
                        });
                      },
                    ),
                  ),
                );
              },
              child: const Icon(
                Icons.add,
                size: 40,
                color: Colors.black, // icon color changed for visibility
              ),
            )
          : null,
    );
  }

  // helper to format HH:MM with AM/PM
  static String _two(int n) => n.toString().padLeft(2, '0');
  static String _formatTime(DateTime d) {
    int hour = d.hour % 12 == 0 ? 12 : d.hour % 12; // 12-hour conversion
    String minute = _two(d.minute);
    String period = d.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }
}
