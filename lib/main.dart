import 'package:flutter/material.dart';

void main() {
  runApp(const SalesTrackerApp());
}

const Color navy = Color(0xFF172B4D);
const Color blue = Color(0xFF3867D6);
const Color background = Color(0xFFF4F6FA);
const Color green = Color(0xFF159A72);
const Color orange = Color(0xFFE99A32);
const Color purple = Color(0xFF8065D8);

class Customer {
  String name;
  String phone;
  double sale;

  Customer({required this.name, required this.phone, required this.sale});
}

class FollowUp {
  String customer;
  String note;
  DateTime date;
  TimeOfDay time;
  bool completed;

  FollowUp({
    required this.customer,
    required this.note,
    required this.date,
    required this.time,
    this.completed = false,
  });
}

class SalesTrackerApp extends StatelessWidget {
  const SalesTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sales Follow-Up Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: blue,
          primary: blue,
          surface: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: navy,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 1,
          shadowColor: navy.withOpacity(0.06),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          margin: EdgeInsets.zero,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF7F8FC),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(color: Color(0xFFE7EAF1)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(color: blue, width: 1.5),
          ),
        ),
      ),
      home: const DashboardScreen(),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int selectedIndex = 0;
  final List<Customer> customers = [];
  final List<FollowUp> followUps = [];
  String customerSearch = '';

  DateTime calendarMonth =
      DateTime(DateTime.now().year, DateTime.now().month);

  DateTime? selectedCalendarDate;

  double get totalSales =>
      customers.fold(0, (sum, customer) => sum + customer.sale);

  int get pendingCount =>
      followUps.where((item) => !item.completed).length;

  int get completedCount =>
      followUps.where((item) => item.completed).length;

  List<FollowUp> get upcomingFollowUps {
    final now = DateTime.now();

    return followUps.where((item) {
      final dateTime = DateTime(
        item.date.year,
        item.date.month,
        item.date.day,
        item.time.hour,
        item.time.minute,
      );

      return !item.completed && !dateTime.isBefore(now);
    }).toList()
      ..sort((a, b) {
        final aDate = DateTime(
          a.date.year,
          a.date.month,
          a.date.day,
          a.time.hour,
          a.time.minute,
        );

        final bDate = DateTime(
          b.date.year,
          b.date.month,
          b.date.day,
          b.time.hour,
          b.time.minute,
        );

        return aDate.compareTo(bDate);
      });
  }

  String get todayLabel {
    final now = DateTime.now();
    return '${_monthName(now.month)} ${now.day}, ${now.year}';
  }

  String _monthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];

    return months[month - 1];
  }

  String _dateText(DateTime date) =>
      '${date.day} ${_monthName(date.month)} ${date.year}';

  String _money(double value) =>
      '\$${value.toStringAsFixed(2)}';

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  // ADD AND EDIT CUSTOMER

  Future<void> _customerDialog({Customer? customer}) async {
    final nameController =
        TextEditingController(text: customer?.name ?? '');

    final phoneController =
        TextEditingController(text: customer?.phone ?? '');

    final saleController =
        TextEditingController(text: customer?.sale.toString() ?? '0');

    final formKey = GlobalKey<FormState>();

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          customer == null ? 'Add customer' : 'Edit customer',
        ),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Customer name',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (value) =>
                      value == null || value.trim().isEmpty
                          ? 'Enter a customer name'
                          : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone number',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: saleController,
                  keyboardType:
                      const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Sale amount (\$)',
                    prefixIcon: Icon(Icons.attach_money),
                  ),
                  validator: (value) {
                    final amount = double.tryParse(value ?? '');

                    if (amount == null || amount < 0) {
                      return 'Enter a valid amount';
                    }

                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogContext, true);
              }
            },
            child: Text(
              customer == null ? 'Add customer' : 'Save changes',
            ),
          ),
        ],
      ),
    );

    if (result == true) {
      setState(() {
        if (customer == null) {
          customers.add(
            Customer(
              name: nameController.text.trim(),
              phone: phoneController.text.trim(),
              sale: double.parse(saleController.text),
            ),
          );
        } else {
          final oldName = customer.name;
          final newName = nameController.text.trim();

          customer
            ..name = newName
            ..phone = phoneController.text.trim()
            ..sale = double.parse(saleController.text);

          for (final followUp in followUps) {
            if (followUp.customer == oldName) {
              followUp.customer = newName;
            }
          }
        }
      });

      _snack(
        customer == null
            ? 'Customer added'
            : 'Customer updated',
      );
    }

    nameController.dispose();
    phoneController.dispose();
    saleController.dispose();
  }

  // DELETE CUSTOMER

  Future<void> _deleteCustomer(Customer customer) async {
    final confirmed = await _confirm(
      'Delete customer?',
      'This will also delete their scheduled follow-ups.',
    );

    if (!confirmed) return;

    setState(() {
      customers.remove(customer);

      followUps.removeWhere(
        (item) => item.customer == customer.name,
      );
    });

    _snack('Customer deleted');
  }

  // CONFIRMATION DIALOG

  Future<bool> _confirm(
    String title,
    String message,
  ) async {
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () =>
                    Navigator.pop(dialogContext, false),
                child: const Text('Cancel'),
              ),
              FilledButton.tonal(
                onPressed: () =>
                    Navigator.pop(dialogContext, true),
                child: const Text('Confirm'),
              ),
            ],
          ),
        ) ??
        false;
  }

  // ADD AND EDIT FOLLOW-UP

  Future<void> _followUpDialog({FollowUp? item}) async {
    if (customers.isEmpty) {
      _snack(
        'Add a customer before scheduling a follow-up.',
      );

      setState(() => selectedIndex = 1);
      return;
    }

    final noteController =
        TextEditingController(text: item?.note ?? '');

    String selectedCustomer =
        item?.customer ?? customers.first.name;

    DateTime selectedDate =
        item?.date ?? DateTime.now();

    TimeOfDay selectedTime =
        item?.time ?? TimeOfDay.now();

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, updateDialog) => AlertDialog(
          title: Text(
            item == null
                ? 'Schedule follow-up'
                : 'Edit follow-up',
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: selectedCustomer,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Customer',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  items: customers
                      .map(
                        (customer) => DropdownMenuItem(
                          value: customer.name,
                          child: Text(customer.name),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      updateDialog(
                        () => selectedCustomer = value,
                      );
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Follow-up notes',
                    hintText: 'Example: Discuss the offer',
                    alignLabelWithHint: true,
                    prefixIcon: Icon(Icons.notes),
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.calendar_month,
                    color: blue,
                  ),
                  title: const Text('Date'),
                  subtitle: Text(_dateText(selectedDate)),
                  trailing: const Icon(
                    Icons.edit_calendar_outlined,
                  ),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: dialogContext,
                      initialDate: selectedDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2035),
                    );

                    if (picked != null) {
                      updateDialog(
                        () => selectedDate = picked,
                      );
                    }
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.access_time,
                    color: blue,
                  ),
                  title: const Text('Time'),
                  subtitle: Text(selectedTime.format(context)),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: dialogContext,
                      initialTime: selectedTime,
                    );

                    if (picked != null) {
                      updateDialog(
                        () => selectedTime = picked,
                      );
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, true),
              child: Text(
                item == null ? 'Schedule' : 'Save changes',
              ),
            ),
          ],
        ),
      ),
    );

    if (result == true) {
      setState(() {
        if (item == null) {
          followUps.add(
            FollowUp(
              customer: selectedCustomer,
              note: noteController.text.trim(),
              date: selectedDate,
              time: selectedTime,
            ),
          );
        } else {
          item
            ..customer = selectedCustomer
            ..note = noteController.text.trim()
            ..date = selectedDate
            ..time = selectedTime;
        }
      });

      _snack(
        item == null
            ? 'Follow-up scheduled'
            : 'Follow-up updated',
      );
    }

    noteController.dispose();
  }

  // DELETE FOLLOW-UP

  Future<void> _deleteFollowUp(FollowUp item) async {
    if (!await _confirm(
      'Delete follow-up?',
      'This action cannot be undone.',
    )) {
      return;
    }

    setState(() => followUps.remove(item));

    _snack('Follow-up deleted');
  }

  // MARK FOLLOW-UP AS COMPLETED OR PENDING

  void _toggleCompleted(FollowUp item) {
    setState(() {
      item.completed = !item.completed;
    });

    _snack(
      item.completed
          ? 'Marked as completed'
          : 'Marked as pending',
    );
  }

  // SECTION TITLE

  Widget _sectionTitle(
    String title, {
    String? action,
    VoidCallback? onTap,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: navy,
          ),
        ),
        if (action != null)
          TextButton(
            onPressed: onTap,
            child: Text(action),
          ),
      ],
    );
  }

  // STATISTICS CARD

  Widget _statCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: navy.withOpacity(0.045),
            blurRadius: 18,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: color,
              size: 21,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: navy,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  // HOME PAGE

  Widget _homePage() {
    final nextItems = upcomingFollowUps.take(3).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                navy,
                Color(0xFF294D82),
                blue,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(23),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'SALES WORKSPACE',
                style: TextStyle(
                  color: Color(0xFFBBD2FF),
                  fontSize: 11,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Welcome back!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 27,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                todayLabel,
                style: const TextStyle(
                  color: Color(0xFFD9E5FA),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(
                          color: Colors.white54,
                        ),
                        padding: const EdgeInsets.symmetric(
                          vertical: 13,
                        ),
                      ),
                      onPressed: () => _customerDialog(),
                      icon: const Icon(
                        Icons.person_add_alt_1,
                      ),
                      label: const Text('Add customer'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: navy,
                        padding: const EdgeInsets.symmetric(
                          vertical: 13,
                        ),
                      ),
                      onPressed: () => _followUpDialog(),
                      icon: const Icon(
                        Icons.calendar_month,
                      ),
                      label: const Text('Schedule'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 23),
        _sectionTitle('Performance overview'),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.42,
          children: [
            _statCard(
              'Customers',
              '${customers.length}',
              Icons.groups_2_outlined,
              blue,
            ),
            _statCard(
              'Total sales',
              _money(totalSales),
              Icons.trending_up,
              green,
            ),
            _statCard(
              'Pending',
              '$pendingCount',
              Icons.pending_actions,
              orange,
            ),
            _statCard(
              'Completed',
              '$completedCount',
              Icons.task_alt,
              purple,
            ),
          ],
        ),
        const SizedBox(height: 24),
        _sectionTitle(
          'Upcoming follow-ups',
          action: 'View all',
          onTap: () => setState(() => selectedIndex = 2),
        ),
        const SizedBox(height: 12),
        if (nextItems.isEmpty)
          _emptyState(
            Icons.event_available_outlined,
            'Nothing scheduled yet',
            'Your upcoming follow-ups will appear here.',
          )
        else
          ...nextItems.map(_followUpCard),
      ],
    );
  }

  // CUSTOMERS PAGE

  Widget _customersPage() {
    final filtered = customers.where((customer) {
      final query = customerSearch.toLowerCase();

      return customer.name.toLowerCase().contains(query) ||
          customer.phone.toLowerCase().contains(query);
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text(
          'Customers',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w800,
            color: navy,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Manage your customer relationships',
          style: TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 17),
        TextField(
          onChanged: (value) {
            setState(() => customerSearch = value);
          },
          decoration: const InputDecoration(
            hintText: 'Search by name or phone',
            prefixIcon: Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => _customerDialog(),
            icon: const Icon(Icons.add),
            label: const Text('Add new customer'),
          ),
        ),
        const SizedBox(height: 17),
        if (filtered.isEmpty)
          _emptyState(
            Icons.people_outline,
            customers.isEmpty
                ? 'No customers yet'
                : 'No results found',
            customers.isEmpty
                ? 'Add your first customer to get started.'
                : 'Try another name or phone number.',
          )
        else
          ...filtered.map(
            (customer) => Padding(
              padding: const EdgeInsets.only(bottom: 11),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: blue.withOpacity(0.12),
                        child: Text(
                          customer.name.isEmpty
                              ? '?'
                              : customer.name[0].toUpperCase(),
                          style: const TextStyle(
                            color: blue,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              customer.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: navy,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              customer.phone.isEmpty
                                  ? 'No phone number'
                                  : customer.phone,
                              style: const TextStyle(
                                color: Colors.black54,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'Sale: ${_money(customer.sale)}',
                              style: const TextStyle(
                                color: green,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'edit') {
                            _customerDialog(customer: customer);
                          } else if (value == 'delete') {
                            _deleteCustomer(customer);
                          }
                        },
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                            value: 'edit',
                            child: Text('Edit customer'),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Text('Delete customer'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  // CALENDAR WIDGET

  Widget _calendarWidget() {
    final firstDay = DateTime(
      calendarMonth.year,
      calendarMonth.month,
      1,
    );

    final daysInMonth = DateTime(
      calendarMonth.year,
      calendarMonth.month + 1,
      0,
    ).day;

    final offset = firstDay.weekday - 1;
    final today = DateTime.now();

    bool hasFollowUp(int day) {
      return followUps.any(
        (item) =>
            item.date.year == calendarMonth.year &&
            item.date.month == calendarMonth.month &&
            item.date.day == day,
      );
    }

    final cells = <Widget>[];

    for (int i = 0; i < offset; i++) {
      cells.add(const SizedBox(height: 42));
    }

    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(
        calendarMonth.year,
        calendarMonth.month,
        day,
      );

      final isSelected = selectedCalendarDate != null &&
          selectedCalendarDate!.year == date.year &&
          selectedCalendarDate!.month == date.month &&
          selectedCalendarDate!.day == date.day;

      final isToday = today.year == date.year &&
          today.month == date.month &&
          today.day == date.day;

      final hasItems = hasFollowUp(day);

      cells.add(
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            setState(() {
              selectedCalendarDate =
                  isSelected ? null : date;
            });
          },
          child: Container(
            height: 42,
            decoration: BoxDecoration(
              color: isSelected
                  ? blue
                  : isToday
                      ? blue.withOpacity(0.09)
                      : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: isToday && !isSelected
                  ? Border.all(
                      color: blue.withOpacity(0.35),
                    )
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$day',
                  style: TextStyle(
                    color: isSelected ? Colors.white : navy,
                    fontWeight: isToday || isSelected
                        ? FontWeight.w800
                        : FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: hasItems
                        ? (isSelected ? Colors.white : orange)
                        : Colors.transparent,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [
            Row(
              children: [
                const Icon(
                  Icons.calendar_month,
                  color: blue,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${_monthName(calendarMonth.month)} ${calendarMonth.year}',
                    style: const TextStyle(
                      color: navy,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () {
                    setState(() {
                      calendarMonth = DateTime(
                        calendarMonth.year,
                        calendarMonth.month - 1,
                      );
                      selectedCalendarDate = null;
                    });
                  },
                  icon: const Icon(Icons.chevron_left),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () {
                    setState(() {
                      calendarMonth = DateTime(
                        calendarMonth.year,
                        calendarMonth.month + 1,
                      );
                      selectedCalendarDate = null;
                    });
                  },
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                  .map(
                    (day) => Expanded(
                      child: Center(
                        child: Text(
                          day,
                          style: const TextStyle(
                            color: Colors.black45,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 7),
            GridView.count(
              crossAxisCount: 7,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 1.12,
              children: cells,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: orange,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                const Text(
                  'Scheduled follow-up',
                  style: TextStyle(
                    color: Colors.black54,
                    fontSize: 11,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    setState(() {
                      selectedCalendarDate = null;
                    });
                  },
                  child: const Text('Show all'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // FOLLOW-UPS PAGE

  Widget _followUpsPage() {
    final sorted = [...followUps]
      ..sort((a, b) {
        final aDate = DateTime(
          a.date.year,
          a.date.month,
          a.date.day,
          a.time.hour,
          a.time.minute,
        );

        final bDate = DateTime(
          b.date.year,
          b.date.month,
          b.date.day,
          b.time.hour,
          b.time.minute,
        );

        return aDate.compareTo(bDate);
      });

    final filtered = sorted.where((item) {
      return selectedCalendarDate == null ||
          (item.date.year == selectedCalendarDate!.year &&
              item.date.month == selectedCalendarDate!.month &&
              item.date.day == selectedCalendarDate!.day);
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text(
          'Follow-ups',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w800,
            color: navy,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Plan conversations and keep track of every task',
          style: TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 17),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => _followUpDialog(),
            icon: const Icon(Icons.add),
            label: const Text('Schedule new follow-up'),
          ),
        ),
        const SizedBox(height: 17),
        Row(
          children: [
            Expanded(
              child: _miniCount(
                'Pending',
                '$pendingCount',
                orange,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _miniCount(
                'Completed',
                '$completedCount',
                green,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        _calendarWidget(),
        const SizedBox(height: 17),
        if (selectedCalendarDate != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              'Follow-ups for ${_dateText(selectedCalendarDate!)}',
              style: const TextStyle(
                color: navy,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        if (filtered.isEmpty)
          _emptyState(
            Icons.calendar_month_outlined,
            selectedCalendarDate == null
                ? 'No follow-ups yet'
                : 'No follow-ups on this date',
            'Choose another date or schedule a new follow-up.',
          )
        else
          ...filtered.map(_followUpCard),
      ],
    );
  }

  // SMALL PENDING / COMPLETED COUNTER

  Widget _miniCount(
    String title,
    String value,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: color.withOpacity(0.09),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 22,
            ),
          ),
          const SizedBox(width: 9),
          Text(
            title,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // FOLLOW-UP CARD

  Widget _followUpCard(FollowUp item) {
    final color = item.completed ? green : orange;

    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 43,
                height: 43,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  item.completed
                      ? Icons.check_circle
                      : Icons.event_note,
                  color: color,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.customer,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: navy,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.note.isEmpty
                          ? 'No notes added'
                          : item.note,
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      '${_dateText(item.date)} • ${item.time.format(context)}',
                      style: const TextStyle(
                        color: blue,
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        item.completed
                            ? 'COMPLETED'
                            : 'PENDING',
                        style: TextStyle(
                          color: color,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') {
                    _followUpDialog(item: item);
                  } else if (value == 'complete') {
                    _toggleCompleted(item);
                  } else if (value == 'delete') {
                    _deleteFollowUp(item);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Text('Edit follow-up'),
                  ),
                  PopupMenuItem(
                    value: 'complete',
                    child: Text(
                      item.completed
                          ? 'Mark as pending'
                          : 'Mark as completed',
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete follow-up'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // REPORTS PAGE

  Widget _reportsPage() {
    final maxSale = customers.isEmpty
        ? 1.0
        : customers
            .map((c) => c.sale)
            .reduce((a, b) => a > b ? a : b);

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text(
          'Sales reports',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w800,
            color: navy,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'A quick view of your sales activity',
          style: TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFF1A936F),
                Color(0xFF36B58D),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'TOTAL SALES',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _money(totalSales),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                '${customers.length} customer records',
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
        const SizedBox(height: 15),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.55,
          children: [
            _statCard(
              'Customers',
              '${customers.length}',
              Icons.people_alt_outlined,
              blue,
            ),
            _statCard(
              'Pending tasks',
              '$pendingCount',
              Icons.pending_actions,
              orange,
            ),
            _statCard(
              'Completed tasks',
              '$completedCount',
              Icons.task_alt,
              green,
            ),
            _statCard(
              'Follow-ups total',
              '${followUps.length}',
              Icons.event_note,
              purple,
            ),
          ],
        ),
        const SizedBox(height: 23),
        _sectionTitle('Customer sales breakdown'),
        const SizedBox(height: 12),
        if (customers.isEmpty)
          _emptyState(
            Icons.bar_chart,
            'No sales data',
            'Add customers and sale amounts to build your report.',
          )
        else
          ...customers.map((customer) {
            final ratio = customer.sale / maxSale;

            return Padding(
              padding: const EdgeInsets.only(bottom: 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          customer.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: navy,
                          ),
                        ),
                      ),
                      Text(
                        _money(customer.sale),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: blue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: LinearProgressIndicator(
                      value: ratio.clamp(0.0, 1.0).toDouble(),
                      minHeight: 9,
                      backgroundColor: const Color(0xFFE6EAF2),
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(blue),
                    ),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }

  // EMPTY STATE

  Widget _emptyState(
    IconData icon,
    String title,
    String message,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 22,
        vertical: 30,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 38,
            color: blue.withOpacity(0.65),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              color: navy,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // MAIN APP SCREEN AND NAVIGATION

  @override
  Widget build(BuildContext context) {
    final pages = [
      _homePage(),
      _customersPage(),
      _followUpsPage(),
      _reportsPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.insights,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Sales Tracker',
              style: TextStyle(
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
      body: IndexedStack(
        index: selectedIndex,
        children: pages,
      ),
      floatingActionButton: selectedIndex == 0
          ? null
          : FloatingActionButton(
              onPressed: selectedIndex == 1
                  ? () => _customerDialog()
                  : selectedIndex == 2
                      ? () => _followUpDialog()
                      : () {
                          setState(() => selectedIndex = 1);
                        },
              backgroundColor: blue,
              foregroundColor: Colors.white,
              child: const Icon(Icons.add),
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        backgroundColor: Colors.white,
        indicatorColor: blue.withOpacity(0.13),
        onDestinationSelected: (index) {
          setState(() => selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Customers',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Follow-ups',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Reports',
          ),
        ],
      ),
    );
  }
}