import 'package:flutter/material.dart';
import '../database/subscriber_dao.dart';
import '../models/subscriber_model.dart';
import '../services/firestore_service.dart';
import 'add_subscriber_screen.dart';
import 'edit_subscriber_screen.dart';
import 'dashboard_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final SubscriberDao dao = SubscriberDao();
  final FirestoreService firestoreService = FirestoreService();

  List<Subscriber> subscribers = [];
  List<Subscriber> filteredSubscribers = [];

  final searchController = TextEditingController();

  String selectedFilter = 'All';
  bool isSyncing = false;

  @override
  void initState() {
    super.initState();
    loadSubscribers();
  }

  Future<void> loadSubscribers() async {
    subscribers = await dao.getSubscribers();
    applyFilter();
  }

  Future<void> syncToFirebase() async {
    setState(() => isSyncing = true);

    try {
      await firestoreService.syncSubscribers(subscribers);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data Synced to Firebase Successfully')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Sync Failed: $e')),
      );
    }

    if (!mounted) return;
    setState(() => isSyncing = false);
  }

  void applyFilter() {
    final searchText = searchController.text.toLowerCase();

    filteredSubscribers = subscribers.where((subscriber) {
      final matchesSearch =
          subscriber.name.toLowerCase().contains(searchText) ||
              subscriber.phone.toLowerCase().contains(searchText);

      final matchesFilter =
          selectedFilter == 'All' || subscriber.paymentStatus == selectedFilter;

      return matchesSearch && matchesFilter;
    }).toList();

    setState(() {});
  }

  Future<void> openAddScreen() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddSubscriberScreen()),
    );

    if (result == true) {
      loadSubscribers();
    }
  }

  Future<void> openEditScreen(Subscriber subscriber) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditSubscriberScreen(subscriber: subscriber),
      ),
    );

    if (result == true) {
      loadSubscribers();
    }
  }

  Future<void> deleteSubscriber(int id) async {
    try {
      await dao.deleteSubscriber(id);
      await firestoreService.deleteSubscriberFromFirestore(id);

      loadSubscribers();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Subscriber Deleted Successfully')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Delete Failed: $e')),
      );
    }
  }

  void confirmDelete(int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Subscriber'),
        content: const Text(
          'Are you sure you want to delete this subscriber?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              deleteSubscriber(id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Color statusColor(String status) {
    return status == 'Paid' ? Colors.green : Colors.red;
  }

  Widget filterButton(String text) {
    final isSelected = selectedFilter == text;

    return Expanded(
      child: ElevatedButton(
        onPressed: () {
          selectedFilter = text;
          applyFilter();
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: isSelected ? Colors.blue : Colors.white,
          foregroundColor: isSelected ? Colors.white : Colors.blue,
        ),
        child: Text(text),
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF4F7FB),
      appBar: AppBar(
        title: const Text('Internet Subscribers'),
        actions: [
          IconButton(
            icon: isSyncing
                ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            )
                : const Icon(Icons.cloud_upload),
            onPressed: isSyncing ? null : syncToFirebase,
          ),
          IconButton(
            icon: const Icon(Icons.dashboard),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DashboardScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: openAddScreen,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: searchController,
              onChanged: (_) => applyFilter(),
              decoration: InputDecoration(
                hintText: 'Search by name or phone',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                filterButton('All'),
                const SizedBox(width: 8),
                filterButton('Paid'),
                const SizedBox(width: 8),
                filterButton('Unpaid'),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: filteredSubscribers.isEmpty
                ? Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      height: 110,
                      width: 110,
                      decoration: BoxDecoration(
                        color: const Color(0xff2563EB).withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.people_outline,
                        size: 60,
                        color: Color(0xff2563EB),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'No Subscribers Found',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xff1E293B),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Tap the button below to add your first subscriber.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        color: Color(0xff64748B),
                      ),
                    ),
                    const SizedBox(height: 22),
                    ElevatedButton.icon(
                      onPressed: openAddScreen,
                      icon: const Icon(Icons.add),
                      label: const Text('Add Subscriber'),
                    ),
                  ],
                ),
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: filteredSubscribers.length,
              itemBuilder: (context, index) {
                final subscriber = filteredSubscribers[index];

                return Card(
                  elevation: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          subscriber.name,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text('Phone: ${subscriber.phone}'),
                        Text('Package: ${subscriber.packageName}'),
                        Text('Price: ${subscriber.monthlyPrice}'),
                        Text('End Date: ${subscriber.endDate}'),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor(
                              subscriber.paymentStatus,
                            ).withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            subscriber.paymentStatus,
                            style: TextStyle(
                              color: statusColor(
                                subscriber.paymentStatus,
                              ),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const Divider(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton.icon(
                              onPressed: () => openEditScreen(subscriber),
                              icon: const Icon(Icons.edit),
                              label: const Text('Edit'),
                            ),
                            TextButton.icon(
                              onPressed: () =>
                                  confirmDelete(subscriber.id!),
                              icon: const Icon(
                                Icons.delete,
                                color: Colors.red,
                              ),
                              label: const Text(
                                'Delete',
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}