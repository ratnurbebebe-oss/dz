import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

class CalendarPage extends StatefulWidget {
  final VoidCallback onToggleLaunguage;

  CalendarPage({super.key, required this.onToggleLaunguage});
  @override
  State<CalendarPage> createState() => _CAlendarPageState();
}

class _CAlendarPageState extends State<CalendarPage> {
  DateTime _selectedDay = DateTime.now();
  DateTime _focusedDay = DateTime.now();
  final Map<DateTime, List<String>> _events = {};
  List<String> _getEventsForDay(DateTime day) {
    final Key = DateTime(day.year, day.month, day.day);
    return _events[Key] ?? [];
  }

  void _addEvents() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Новое событие'),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(hintText: 'Название события'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                final key = DateTime(
                  _selectedDay.year,
                  _selectedDay.month,
                  _selectedDay.day,
                );
                setState(() {
                  _events.putIfAbsent(key, () => []);
                  _events[key]!.add(controller.text);
                });
              }
              Navigator.pop(context);
            },
            child: Text('Добавить'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final events = _getEventsForDay(_selectedDay);
    return Scaffold(
      appBar: AppBar(
        title: Text('Календарь'),
        actions: [
          IconButton(
            onPressed: widget.onToggleLaunguage,
            icon: Icon(Icons.language),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addEvents,
        child: Icon(Icons.add),
      ),
      body: Column(
        children: [
          TableCalendar(
            locale: Localizations.localeOf(context).languageCode,
            firstDay: DateTime.utc(2020),
            lastDay: DateTime.utc(2030),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) {
              return isSameDay(day, _selectedDay);
            },
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
            },
            eventLoader: _getEventsForDay,
            calendarStyle: CalendarStyle(
              todayDecoration: BoxDecoration(
                color: Colors.blueAccent,
                shape: BoxShape.circle,
              ),
              selectedDecoration: BoxDecoration(
                color: Colors.deepPurple,
                shape: BoxShape.circle,
              ),
              markerDecoration: BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
            ),
          ),
          SizedBox(height: 12),
          Text(
            Localizations.localeOf(context).languageCode == 'ru'
                ? 'Выбрано: ${_selectedDay.day}.${_selectedDay.month}.${_selectedDay.year}'
                : 'Selected: ${_selectedDay.day}.${_selectedDay.month}.${_selectedDay.year}',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 12),
          Expanded(
            child: _events.isEmpty
                ? Center(
                    child: Text(
                      Localizations.localeOf(context).languageCode == 'ru'
                          ? 'Событие нет'
                          : 'No events',
                    ),
                  )
                : ListView.builder(
                    itemCount: events.length,
                    itemBuilder: (_, index) => Card(
                      child: ListTile(
                        leading: Icon(Icons.event),
                        title: Text(events[index]),
                        onLongPress: () {
                          final Key=DateTime(
                            _selectedDay.year,
                            _selectedDay.month,
                            _selectedDay.day,
                          );
                          showDialog(context: context, 
                          builder: (_)=> AlertDialog(
                            title: const Text('Удаление события?'),
                            content: Text(events[index]),
                            actions: [
                              TextButton(onPressed: ()=>Navigator.pop(context)
                              , child: const Text('отмена'),),
                              ElevatedButton(onPressed: (){
                                setState(() {
                                  _events[Key]!.removeAt(index);
                                  if(_events[Key]!.isEmpty){
                                    _events.remove(Key);
                                  }
                                });
                                Navigator.pop(context);
                              }, child: const Text('Удалить'),)
                            ],
                          ));
                        },
                        onTap: () {
                          final controller=TextEditingController(text: events[index]);
                          showDialog(context: context,
                           builder: (_)=>AlertDialog(
                            title: const Text('Редактировать'),
                            content: TextField(controller: controller,),
                            actions: [
                              TextButton(onPressed: ()=>Navigator.pop(context),
                               child: const Text('Отмена'),),
                               ElevatedButton(onPressed: (){
                                if (controller.text.isNotEmpty){
                                  final Key =DateTime(
                                    _selectedDay.year,
                                    _selectedDay.month,
                                    _selectedDay.day,
                                  );
                                  setState(() {
                                    _events[Key]![index]=controller.text;
                                  });
                                }
                                Navigator.pop(context);
                               }, child: const Text('сохранить'))
                            ],
                           ));
                        },
                      
                      ),
                    
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
