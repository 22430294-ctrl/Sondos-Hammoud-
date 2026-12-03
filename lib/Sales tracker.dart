
import 'package:flutter/material.dart';

void main() {
  runApp(const SalesTrackerApp());
}

const navy = Color(0xFF172B4D);
const blue = Color(0xFF3867D6);
const bg = Color(0xFFF4F6FA);

class Customer {
  String name;
  String phone;
  double sale;

  Customer(this.name, this.phone, this.sale);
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
      debugShowCheckedModeBanner: false,
      title: 'Sales Follow-Up Tracker',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: blue),
        scaffoldBackgroundColor: bg,
        useMaterial3: true,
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

  double get totalSales =>
      customers.fold(0, (sum, customer) => sum + customer.sale);

  int get pending =>
      followUps.where((item) => !item.completed).length;

  int get completed =>
      followUps.where((item) => item.completed).length;

  String get dateToday {
    final now = DateTime.now();
    return '${now.day}/${now.month}/${now.year}';
  }

  // ADD CUSTOMER OPERATION
  void showAddCustomer() {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final saleController = TextEditingController(text: '0');

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add New Customer'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Customer Name',
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  prefixIcon: Icon(Icons.phone),
                ),
              ),
              TextField(
                controller: saleController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Sale Amount',
                  prefixIcon: Icon(Icons.attach_money),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.trim().isEmpty) return;

              setState(() {
                customers.add(Customer(
                  nameController.text.trim(),
                  phoneController.text.trim(),
                  double.tryParse(saleController.text) ?? 0,
                ));
              });

              Navigator.pop(dialogContext);
            },
            child: const Text('Save Customer'),
          ),
        ],
      ),
    );
  }

  // SCHEDULE FOLLOW-UP OPERATION
  void showAddFollowUp() {
    if (customers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add a customer first.'),
        ),
      );
      return;
    }

    final noteController = TextEditingController();
    DateTime selectedDate = DateTime.now();
    TimeOfDay selectedTime = TimeOfDay.now();
    String selectedCustomer = customers.first.name;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, updateDialog) {
            return AlertDialog(
              title: const Text('Schedule Follow-up'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      value: selectedCustomer,
                      decoration: const InputDecoration(
                        labelText: 'Select Customer',
                      ),
                      items: customers.map((customer) {
                        return DropdownMenuItem(
                          value: customer.name,
                          child: Text(customer.name),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          updateDialog(() {
                            selectedCustomer = value;
                          });
                        }
                      },
                    ),

                    const SizedBox(height: 15),

                    TextField(
                      controller: noteController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Follow-up Notes',
                        hintText: 'Example: Call about the offer',
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 15),

                    // DATE PICKER
                    ListTile(
                      leading: const Icon(
                        Icons.calendar_month,
                        color: blue,
                      ),
                      title: const Text('Select Date'),
                      subtitle: Text(
                        '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                      ),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: dialogContext,
                          initialDate: selectedDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2035),
                        );

                        if (picked != null) {
                          updateDialog(() {
                            selectedDate = picked;
                          });
                        }
                      },
                    ),

                    // TIME PICKER
                    ListTile(
                      leading: const Icon(
                        Icons.access_time,
                        color: blue,
                      ),
                      title: const Text('Select Time'),
                      subtitle: Text(
                        selectedTime.format(context),
                      ),
                      onTap: () async {
                        final picked = await showTimePicker(
                          context: dialogContext,
                          initialTime: selectedTime,
                        );

                        if (picked != null) {
                          updateDialog(() {
                            selectedTime = picked;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      followUps.add(FollowUp(
                        customer: selectedCustomer,
                        note: noteController.text.trim(),
                        date: selectedDate,
                        time: selectedTime,
                      ));
                    });

                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Schedule'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // HOME DASHBOARD
  Widget homePage() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text(
          'Welcome Back!',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: navy,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          'Today: $dateToday',
          style: const TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 22),

        const Text(
          'Sales Overview',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: statCard(
                'Customers',
                '${customers.length}',
                Icons.people,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: statCard(
                'Total Sales',
                '\$${totalSales.toStringAsFixed(2)}',
                Icons.trending_up,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: statCard(
                'Pending',
                '$pending',
                Icons.pending_actions,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: statCard(
                'Completed',
                '$completed',
                Icons.task_alt,
              ),
            ),
          ],
        ),

        const SizedBox(height: 25),

        const Text(
          "Today's Follow-ups",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),

        ...followUps.where((item) {
          return !item.completed &&
              item.date.year == DateTime.now().year &&
              item.date.month == DateTime.now().month &&
              item.date.day == DateTime.now().day;
        }).map((item) => followUpCard(item)),

        if (!followUps.any((item) =>
            !item.completed &&
            item.date.year == DateTime.now().year &&
            item.date.month == DateTime.now().month &&
            item.date.day == DateTime.now().day))
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text('No follow-ups scheduled for today.'),
            ),
          ),

        const SizedBox(height: 20),

        ElevatedButton.icon(
          onPressed: showAddCustomer,
          icon: const Icon(Icons.person_add),
          label: const Text('Add New Customer'),
        ),

        ElevatedButton.icon(
          onPressed: showAddFollowUp,
          icon: const Icon(Icons.calendar_month),
          label: const Text('Schedule Follow-up'),
        ),
      ],
    );
  }

  // CUSTOMERS TAB
  Widget customersPage() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text(
          'My Customers',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 15),

        ElevatedButton.icon(
          onPressed: showAddCustomer,
          icon: const Icon(Icons.add),
          label: const Text('Add Customer'),
        ),

        const SizedBox(height: 15),

        if (customers.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(30),
              child: Text('No customers yet. Add your first customer!'),
            ),
          ),

        ...customers.map((customer) => Card(
          child: ListTile(
            leading: const CircleAvatar(
              child: Icon(Icons.person),
            ),
            title: Text(customer.name),
            subtitle: Text(
              'Phone: ${customer.phone}\nSale: \$${customer.sale.toStringAsFixed(2)}',
            ),
            isThreeLine: true,
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () {
                setState(() {
                  customers.remove(customer);
                  followUps.removeWhere(
                    (item) => item.customer == customer.name,
                  );
                });
              },
            ),
          ),
        )),
      ],
    );
  }

  // FOLLOW-UPS TAB
  Widget followUpsPage() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text(
          'Follow-ups',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 15),

        ElevatedButton.icon(
          onPressed: showAddFollowUp,
          icon: const Icon(Icons.add),
          label: const Text('Schedule New Follow-up'),
        ),

        const SizedBox(height: 15),

        if (followUps.isEmpty)
          const Padding(
            padding: EdgeInsets.all(30),
            child: Center(
              child: Text('No scheduled follow-ups yet.'),
            ),
          ),

        ...followUps.map((item) => followUpCard(item)),
      ],
    );
  }

  // FOLLOW-UP CARD WITH COMPLETE AND DELETE ACTIONS
  Widget followUpCard(FollowUp item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(
          item.completed ? Icons.check_circle : Icons.event,
          color: item.completed ? Colors.green : blue,
        ),
        title: Text(item.customer),
        subtitle: Text(
          '${item.note.isEmpty ? "No notes" : item.note}\n'
          '${item.date.day}/${item.date.month}/${item.date.year} '
          'at ${item.time.format(context)}\n'
          '${item.completed ? "Completed" : "Pending"}',
        ),
        isThreeLine: true,
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            setState(() {
              if (value == 'complete') {
                item.completed = !item.completed;
              } else if (value == 'delete') {
                followUps.remove(item);
              }
            });
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'complete',
              child: Text(
                item.completed ? 'Mark Pending' : 'Mark Completed',
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Text('Delete'),
            ),
          ],
        ),
      ),
    );
  }

  // REPORTS TAB
  Widget reportsPage() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text(
          'Sales Reports',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),

        reportCard('Total Customers', '${customers.length}'),
        reportCard(
          'Total Sales',
          '\$${totalSales.toStringAsFixed(2)}',
        ),
        reportCard('Pending Follow-ups', '$pending'),
        reportCard('Completed Follow-ups', '$completed'),

        const SizedBox(height: 20),

        const Text(
          'Customer Sales Details',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 10),

        ...customers.map((customer) => Card(
          child: ListTile(
            title: Text(customer.name),
            trailing: Text(
              '\$${customer.sale.toStringAsFixed(2)}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: blue,
              ),
            ),
          ),
        )),
      ],
    );
  }

  Widget statCard(String title, String value, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: blue, size: 27),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: navy,
              ),
            ),
            Text(
              title,
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget reportCard(String title, String value) {
    return Card(
      child: ListTile(
        title: Text(title),
        trailing: Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: blue,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final titles = [
      'Home',
      'Customers',
      'Follow-ups',
      'Reports',
    ];

    final pages = [
      homePage(),
      customersPage(),
      followUpsPage(),
      reportsPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          titles[selectedIndex],
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: navy,
        foregroundColor: Colors.white,
      ),

      body: IndexedStack(
        index: selectedIndex,
        children: pages,
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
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
