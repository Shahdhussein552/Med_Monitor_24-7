import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'add_task_screen.dart';

class AppColors {
  static const Color primaryBlue = Color(0xFF7CA1FF);
  static const Color darkBlue = Color(0xFF3B5BB5);
  static const Color scaffoldBg = Color(0xFFE9EEF6);
  static const Color cardBg = Color(0xFF3B5BB5);
}

class TasksScreen extends StatefulWidget {
  final Map<String, String>? newTask;

  const TasksScreen({Key? key, this.newTask}) : super(key: key);

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  DateTime selectedDate = DateTime.now();
  List<Map<String, String>> allTasks = [];
  late List<DateTime> days;
  String userRole = "doctor"; // يمكن تغييرها من SharedPreferences لاحقاً

  @override
  void initState() {
    super.initState();
    _generateDays();
    _loadAndSyncTasks();
  }

  void _generateDays() {
    // توليد 14 يوم بدلاً من 7 لزيادة نطاق التقويم
    days = List.generate(14, (index) => DateTime.now().add(Duration(days: index)));
  }

  Future<void> _loadAndSyncTasks() async {
    final prefs = await SharedPreferences.getInstance();

    // تحميل الدور الوظيفي (اختياري)
    setState(() {
      userRole = prefs.getString('role') ?? "doctor";
    });

    final String? tasksJson = prefs.getString('tasks');
    List<Map<String, String>> loadedTasks = [];

    if (tasksJson != null) {
      final List<dynamic> decoded = jsonDecode(tasksJson);
      loadedTasks = decoded.map((e) => Map<String, String>.from(e)).toList();
    }

    // منطق إضافة المهمة الجديدة بدقة (التأكد من عدم التكرار)
    if (widget.newTask != null) {
      bool isDuplicate = loadedTasks.any((t) =>
      t['name'] == widget.newTask!['name'] &&
          t['date'] == widget.newTask!['date'] &&
          t['startTime'] == widget.newTask!['startTime']);

      if (!isDuplicate) {
        loadedTasks.add(widget.newTask!);
        await prefs.setString('tasks', jsonEncode(loadedTasks));
      }
    }

    setState(() {
      allTasks = loadedTasks;
    });
  }

  Future<void> _deleteTask(Map<String, String> task) async {
    setState(() {
      allTasks.remove(task);
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('tasks', jsonEncode(allTasks));
  }

  void _showDeleteConfirmation(Map<String, String> task) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text("Confirm Delete"),
        content: const Text("Are you sure you want to delete this task?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteTask(task);
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // منطق الفلترة بناءً على التاريخ المختار
    String selectedDateStr = DateFormat('yyyy-MM-dd').format(selectedDate);
    List<Map<String, String>> filteredTasks =
    allTasks.where((task) => task['date'] == selectedDateStr).toList();

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: AppColors.primaryBlue,
        elevation: 0,
        centerTitle: true,
        title: const Text("Tasks", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(20))),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          _buildHeaderRow(),
          const SizedBox(height: 20),
          _buildCalendarStrip(),
          const SizedBox(height: 20),
          Expanded(
            child: filteredTasks.isEmpty ? _buildEmptyState() : _buildTasksList(filteredTasks),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(DateFormat('MMMM d, yyyy').format(DateTime.now()), style: const TextStyle(fontSize: 16, color: Colors.grey)),
              const Text("Today", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.darkBlue)),
            ],
          ),
          if (userRole == "doctor")
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddTaskScreen())),
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text("Add Task", style: TextStyle(color: Colors.white)),
            ),
        ],
      ),
    );
  }

  Widget _buildCalendarStrip() {
    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        itemCount: days.length,
        itemBuilder: (context, index) {
          DateTime dayDate = days[index];
          bool isSelected = DateFormat('yyyy-MM-dd').format(dayDate) == DateFormat('yyyy-MM-dd').format(selectedDate);

          return GestureDetector(
            onTap: () => setState(() => selectedDate = dayDate),
            child: Container(
              width: 65,
              margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.darkBlue : Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: isSelected ? [const BoxShadow(color: Colors.black12, blurRadius: 5)] : [],
                border: isSelected ? null : Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(DateFormat('MMM').format(dayDate), style: TextStyle(color: isSelected ? Colors.white70 : Colors.grey, fontSize: 12)),
                  const SizedBox(height: 4),
                  Text(dayDate.day.toString(), style: TextStyle(color: isSelected ? Colors.white : Colors.black, fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(DateFormat('E').format(dayDate).toUpperCase(), style: TextStyle(color: isSelected ? Colors.white70 : Colors.grey, fontSize: 12)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTasksList(List<Map<String, String>> tasks) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 15),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(task['name'] ?? "", style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(Icons.access_time, color: Colors.white70, size: 16),
                        const SizedBox(width: 5),
                        Text('${task['startTime']} - ${task['endTime']}', style: const TextStyle(color: Colors.white70)),
                      ],
                    ),
                    if (task['note'] != null && task['note']!.isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Text(task['note']!, style: const TextStyle(color: Colors.white60, fontSize: 13, fontStyle: FontStyle.italic)),
                    ]
                  ],
                ),
              ),
              // أيقونة الحذف تظهر حسب الرغبة (هنا مفعّلة للكل لتسهيل الاختبار)
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.white, size: 28),
                onPressed: () => _showDeleteConfirmation(task),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 80,
            backgroundColor: Colors.white.withOpacity(0.5),
            backgroundImage: const AssetImage("assets/images/task.jpg"),
          ),
          const SizedBox(height: 20),
          Text(
            "No tasks for ${DateFormat('EEEE').format(selectedDate)} !",
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.darkBlue),
          ),
        ],
      ),
    );
  }
}