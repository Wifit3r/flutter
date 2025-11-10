import 'package:flutter/material.dart';

void main() {
  runApp(const StudentDirectoryApp());
}

// Модель даних студента
class Student {
  final String id;
  final String lastName;
  final String firstName;
  final String patronymic;
  final DateTime lastDutyDate;
  final String gender;
  final String address;

  Student({
    required this.id,
    required this.lastName,
    required this.firstName,
    required this.patronymic,
    required this.lastDutyDate,
    required this.gender,
    required this.address,
  });

  String get fullName => '$lastName $firstName $patronymic';
}

// Головний додаток
class StudentDirectoryApp extends StatelessWidget {
  const StudentDirectoryApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Довідник старости',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const StudentListPage(),
        '/add': (context) => const AddStudentPage(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/details') {
          final student = settings.arguments as Student;
          return MaterialPageRoute(
            builder: (context) => StudentDetailsPage(student: student),
          );
        }
        return null;
      },
    );
  }
}

// Сторінка зі списком студентів
class StudentListPage extends StatefulWidget {
  const StudentListPage({Key? key}) : super(key: key);

  @override
  State<StudentListPage> createState() => _StudentListPageState();
}

class _StudentListPageState extends State<StudentListPage> {
  List<Student> students = [
    Student(
      id: '1',
      lastName: 'Іваненко',
      firstName: 'Іван',
      patronymic: 'Іванович',
      lastDutyDate: DateTime(2024, 10, 15),
      gender: 'Чоловіча',
      address: 'вул. Хрещатик, 1, Київ',
    ),
    Student(
      id: '2',
      lastName: 'Петренко',
      firstName: 'Марія',
      patronymic: 'Олександрівна',
      lastDutyDate: DateTime(2024, 10, 22),
      gender: 'Жіноча',
      address: 'вул. Сагайдачного, 15, Київ',
    ),
    Student(
      id: '3',
      lastName: 'Коваленко',
      firstName: 'Олексій',
      patronymic: 'Петрович',
      lastDutyDate: DateTime(2024, 10, 29),
      gender: 'Чоловіча',
      address: 'пр. Перемоги, 45, Київ',
    ),
    Student(
      id: '4',
      lastName: 'Шевченко',
      firstName: 'Анна',
      patronymic: 'Михайлівна',
      lastDutyDate: DateTime(2024, 11, 5),
      gender: 'Жіноча',
      address: 'вул. Лесі Українки, 8, Київ',
    ),
  ];

  List<Student> filteredStudents = [];
  String searchQuery = '';
  String? genderFilter;

  @override
  void initState() {
    super.initState();
    filteredStudents = students;
  }

  void _filterStudents() {
    setState(() {
      filteredStudents = students.where((student) {
        final matchesSearch = searchQuery.isEmpty ||
            student.fullName.toLowerCase().contains(searchQuery.toLowerCase()) ||
            student.address.toLowerCase().contains(searchQuery.toLowerCase());
        
        final matchesGender = genderFilter == null || student.gender == genderFilter;
        
        return matchesSearch && matchesGender;
      }).toList();
    });
  }

  void _deleteStudent(String id) {
    setState(() {
      students.removeWhere((student) => student.id == id);
      _filterStudents();
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Студента видалено')),
    );
  }

  void _addStudent(Student student) {
    setState(() {
      students.add(student);
      _filterStudents();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Довідник старости'),
        elevation: 2,
      ),
      body: Column(
        children: [
          // Панель фільтрації
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[100],
            child: Column(
              children: [
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Пошук за ПІБ або адресою...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  onChanged: (value) {
                    searchQuery = value;
                    _filterStudents();
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text('Стать: ', style: TextStyle(fontWeight: FontWeight.w500)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: SegmentedButton<String?>(
                        segments: const [
                          ButtonSegment(value: null, label: Text('Всі')),
                          ButtonSegment(value: 'Чоловіча', label: Text('M')),
                          ButtonSegment(value: 'Жіноча', label: Text('W')),
                        ],
                        selected: {genderFilter},
                        onSelectionChanged: (Set<String?> selected) {
                          setState(() {
                            genderFilter = selected.first;
                            _filterStudents();
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Список студентів
          Expanded(
            child: filteredStudents.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text(
                          'Студентів не знайдено',
                          style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  )
                : StudentListView(
                    students: filteredStudents,
                    onDelete: _deleteStudent,
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final newStudent = await Navigator.pushNamed(context, '/add') as Student?;
          if (newStudent != null) {
            _addStudent(newStudent);
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Додати студента'),
      ),
    );
  }
}

// Компонент для відображення списку студентів
class StudentListView extends StatelessWidget {
  final List<Student> students;
  final Function(String) onDelete;

  const StudentListView({
    Key? key,
    required this.students,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: students.length,
      itemBuilder: (context, index) {
        return StudentCard(
          student: students[index],
          onDelete: () => onDelete(students[index].id),
        );
      },
    );
  }
}

// Компонент для відображення одного студента
class StudentCard extends StatelessWidget {
  final Student student;
  final VoidCallback onDelete;

  const StudentCard({
    Key? key,
    required this.student,
    required this.onDelete,
  }) : super(key: key);

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      elevation: 2,
      child: InkWell(
        onTap: () {
          Navigator.pushNamed(
            context,
            '/details',
            arguments: student,
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Аватар
              CircleAvatar(
                radius: 28,
                backgroundColor: student.gender == 'Чоловіча' 
                    ? Colors.blue[100] 
                    : Colors.pink[100],
                child: Icon(
                  student.gender == 'Чоловіча' ? Icons.person : Icons.person_outline,
                  color: student.gender == 'Чоловіча' ? Colors.blue : Colors.pink,
                  size: 32,
                ),
              ),
              const SizedBox(width: 12),
              // Інформація
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      student.fullName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.calendar_today, size: 14, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Text(
                          'Останнє чергування: ${_formatDate(student.lastDutyDate)}',
                          style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(Icons.location_on, size: 14, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            student.address,
                            style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Кнопка видалення
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Підтвердження'),
                      content: Text('Видалити ${student.fullName}?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Скасувати'),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                            onDelete();
                          },
                          child: const Text('Видалити', style: TextStyle(color: Colors.red)),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Сторінка деталей студента
class StudentDetailsPage extends StatelessWidget {
  final Student student;

  const StudentDetailsPage({Key? key, required this.student}) : super(key: key);

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Деталі студента'),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Заголовок з аватаром
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: student.gender == 'Чоловіча'
                      ? [Colors.blue[400]!, Colors.blue[600]!]
                      : [Colors.pink[400]!, Colors.pink[600]!],
                ),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.white,
                    child: Icon(
                      student.gender == 'Чоловіча' ? Icons.person : Icons.person_outline,
                      size: 60,
                      color: student.gender == 'Чоловіча' ? Colors.blue : Colors.pink,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    student.fullName,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            // Інформація
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildInfoCard(
                    icon: Icons.wc,
                    title: 'Стать',
                    value: student.gender,
                  ),
                  _buildInfoCard(
                    icon: Icons.calendar_today,
                    title: 'Останнє чергування',
                    value: _formatDate(student.lastDutyDate),
                  ),
                  _buildInfoCard(
                    icon: Icons.location_on,
                    title: 'Адреса',
                    value: student.address,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Повернутися до списку'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.all(16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, color: Colors.blue, size: 28),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Сторінка додавання студента
class AddStudentPage extends StatefulWidget {
  const AddStudentPage({Key? key}) : super(key: key);

  @override
  State<AddStudentPage> createState() => _AddStudentPageState();
}

class _AddStudentPageState extends State<AddStudentPage> {
  final _formKey = GlobalKey<FormState>();
  final _lastNameController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _patronymicController = TextEditingController();
  final _addressController = TextEditingController();
  DateTime _lastDutyDate = DateTime.now();
  String _gender = 'Чоловіча';

  @override
  void dispose() {
    _lastNameController.dispose();
    _firstNameController.dispose();
    _patronymicController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _lastDutyDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _lastDutyDate) {
      setState(() {
        _lastDutyDate = picked;
      });
    }
  }

  void _saveStudent() {
    if (_formKey.currentState!.validate()) {
      final newStudent = Student(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        lastName: _lastNameController.text,
        firstName: _firstNameController.text,
        patronymic: _patronymicController.text,
        lastDutyDate: _lastDutyDate,
        gender: _gender,
        address: _addressController.text,
      );
      
      Navigator.pop(context, newStudent);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Додати студента'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _lastNameController,
              decoration: const InputDecoration(
                labelText: 'Прізвище',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Введіть прізвище';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _firstNameController,
              decoration: const InputDecoration(
                labelText: 'Ім\'я',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Введіть ім\'я';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _patronymicController,
              decoration: const InputDecoration(
                labelText: 'По-батькові',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person_add),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Введіть по-батькові';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _gender,
              decoration: const InputDecoration(
                labelText: 'Стать',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.wc),
              ),
              items: const [
                DropdownMenuItem(value: 'Чоловіча', child: Text('Чоловіча')),
                DropdownMenuItem(value: 'Жіноча', child: Text('Жіноча')),
              ],
              onChanged: (value) {
                setState(() {
                  _gender = value!;
                });
              },
            ),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('Дата останнього чергування'),
              subtitle: Text(
                '${_lastDutyDate.day.toString().padLeft(2, '0')}.${_lastDutyDate.month.toString().padLeft(2, '0')}.${_lastDutyDate.year}',
              ),
              leading: const Icon(Icons.calendar_today),
              trailing: const Icon(Icons.edit),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
                side: BorderSide(color: Colors.grey[400]!),
              ),
              onTap: () => _selectDate(context),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _addressController,
              decoration: const InputDecoration(
                labelText: 'Адреса',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.location_on),
              ),
              maxLines: 2,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Введіть адресу';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _saveStudent,
              icon: const Icon(Icons.save),
              label: const Text('Зберегти студента'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}