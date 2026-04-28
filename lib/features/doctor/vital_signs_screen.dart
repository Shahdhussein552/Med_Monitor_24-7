import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:math';

// موديل البيانات للتحكم في الأيام
class DayItem {
  final DateTime date;
  final bool isSelected;
  const DayItem({required this.date, this.isSelected = false});
}

class VitalCell {
  final String time;
  final int value;
  const VitalCell({required this.time, required this.value});
}

class VitalRowData {
  final String label;
  final List<VitalCell> cells;
  const VitalRowData({required this.label, required this.cells});
}

class VitalSignsScreen extends StatefulWidget {
  const VitalSignsScreen({super.key});

  @override
  State<VitalSignsScreen> createState() => _VitalSignsScreenState();
}

class _VitalSignsScreenState extends State<VitalSignsScreen> {
  // التاريخ المختار حالياً
  DateTime _selectedDate = DateTime.now();

  // توليد قائمة بـ 14 يوم (أسبوعين) كما في كود الـ Tasks
  List<DateTime> _days = List.generate(
      14, (index) => DateTime.now().add(Duration(days: index)));

  List<VitalRowData> _currentRows = [];

  // الألوان المستخدمة لضمان تطابق التصميم
  static const Color _primaryThemeBlue = Color(0xFF7CA1FF); // اللون الفاتح للأزرار والهيدر
  static const Color _accentDarkBlue = Color(0xFF3B5BB5);    // اللون الغامق المختار
  static const Color _bgColor = Color(0xFFE9EEF6);           // لون الخلفية الهادئ

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  void _loadInitialData() {
    _currentRows = [
      _createSampleRow('Heart', 75),
      _createSampleRow('Beat', 72),
      _createSampleRow('Pressure', 120),
      _createSampleRow('Oxygen', 98),
      _createSampleRow('Diabetes', 110)
    ];
  }

  VitalRowData _createSampleRow(String label, int baseValue) {
    List<VitalCell> cells = [];
    for (int i = 1; i <= 24; i++) {
      String period = i < 12 || i == 24 ? 'AM' : 'PM';
      int hour = i > 12 ? i - 12 : i;
      if (i == 24) hour = 12;
      cells.add(VitalCell(
          time: '$hour $period', value: baseValue + Random().nextInt(10)));
    }
    return VitalRowData(label: label, cells: cells);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: Column(
        children: [
          _buildHeader(context),
          const SizedBox(height: 20),
          _buildCalendarStrip(), // الشريط المعدل
          const SizedBox(height: 20),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _currentRows.length,
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildVitalRow(_currentRows[index]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // الهيدر بنفس ستايل Tasks (مقوس من الأسفل)
  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 10, bottom: 20),
      decoration: const BoxDecoration(
        color: _primaryThemeBlue,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
              onPressed: () => Navigator.pop(context),
            ),
            const Expanded(
              child: Text(
                'Vital Signs',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 48), // لموازنة السهم
          ],
        ),
      ),
    );
  }

  // شريط التقويم (نفس تصميم Tasks بالظبط)
  Widget _buildCalendarStrip() {
    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        itemCount: _days.length,
        itemBuilder: (context, index) {
          DateTime dayDate = _days[index];
          // التحقق من الاختيار باليوم والشهر والسنة
          bool isSelected = dayDate.day == _selectedDate.day &&
              dayDate.month == _selectedDate.month &&
              dayDate.year == _selectedDate.year;

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedDate = dayDate;
              });
            },
            child: _buildCalendarDayTile(
              DateFormat('MMM').format(dayDate),
              dayDate.day.toString(),
              DateFormat('E').format(dayDate).toUpperCase(),
              isSelected: isSelected,
            ),
          );
        },
      ),
    );
  }

  // بناء كارت اليوم الواحد (التصميم المطلوب)
  Widget _buildCalendarDayTile(String month, String day, String weekday,
      {bool isSelected = false}) {
    return Container(
      width: 65,
      margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
      decoration: BoxDecoration(
        color: isSelected ? _accentDarkBlue : Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow:
        isSelected ? [BoxShadow(color: Colors.black12, blurRadius: 5)] : [],
        border: isSelected ? null : Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(month,
              style: TextStyle(
                  color: isSelected ? Colors.white70 : Colors.grey,
                  fontSize: 12)),
          const SizedBox(height: 4),
          Text(day,
              style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black,
                  fontSize: 20,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(weekday,
              style: TextStyle(
                  color: isSelected ? Colors.white70 : Colors.grey,
                  fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildVitalRow(VitalRowData row) {
    return Row(
      children: [
        // المربع الجانبي لعنوان العلامة الحيوية
        Container(
          width: 80,
          height: 85,
          decoration: BoxDecoration(
            color: _accentDarkBlue,
            borderRadius: BorderRadius.circular(15),
          ),
          alignment: Alignment.center,
          child: Text(
            row.label,
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(width: 10),
        // القراءات الأفقية
        Expanded(
          child: SizedBox(
            height: 85,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: row.cells.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) => _buildDataCell(row.cells[index]),
            ),
          ),
        )
      ],
    );
  }

  Widget _buildDataCell(VitalCell cell) {
    return Container(
      width: 60,
      decoration: BoxDecoration(
        color: _primaryThemeBlue,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(cell.time,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold)),
          Divider(color: Colors.white.withOpacity(0.3), indent: 10, endIndent: 10),
          Text('${cell.value}',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}