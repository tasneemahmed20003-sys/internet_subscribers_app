import 'package:flutter/material.dart';
import '../database/subscriber_dao.dart';
import '../models/subscriber_model.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final SubscriberDao dao = SubscriberDao();

  int totalSubscribers = 0;
  int paidSubscribers = 0;
  int unpaidSubscribers = 0;
  double totalIncome = 0;

  @override
  void initState() {
    super.initState();
    loadStatistics();
  }

  Future<void> loadStatistics() async {
    List<Subscriber> subscribers = await dao.getSubscribers();

    totalSubscribers = subscribers.length;
    paidSubscribers =
        subscribers.where((subscriber) => subscriber.paymentStatus == 'Paid').length;
    unpaidSubscribers =
        subscribers.where((subscriber) => subscriber.paymentStatus == 'Unpaid').length;

    totalIncome = subscribers.fold(
      0,
          (sum, subscriber) => sum + subscriber.monthlyPrice,
    );

    setState(() {});
  }

  Widget statCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 6,
      shadowColor: Colors.black12,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              height: 58,
              width: 58,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(
                icon,
                color: color,
                size: 32,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Color(0xff64748B),
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    value,
                    style: const TextStyle(
                      color: Color(0xff1E293B),
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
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

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xff2563EB);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
      ),
      body: RefreshIndicator(
        onRefresh: loadStatistics,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    primaryColor,
                    Color(0xff1D4ED8),
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.insights,
                    color: Colors.white,
                    size: 40,
                  ),
                  SizedBox(height: 14),
                  Text(
                    'Subscribers Overview',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Summary of subscriber payments and monthly income',
                    style: TextStyle(
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            statCard(
              title: 'Total Subscribers',
              value: totalSubscribers.toString(),
              icon: Icons.people_alt_outlined,
              color: primaryColor,
            ),
            statCard(
              title: 'Paid Subscribers',
              value: paidSubscribers.toString(),
              icon: Icons.check_circle_outline,
              color: Colors.green,
            ),
            statCard(
              title: 'Unpaid Subscribers',
              value: unpaidSubscribers.toString(),
              icon: Icons.warning_amber_outlined,
              color: Colors.red,
            ),
            statCard(
              title: 'Total Monthly Income',
              value: '\$${totalIncome.toStringAsFixed(2)}',
              icon: Icons.attach_money,
              color: Colors.orange,
            ),
          ],
        ),
      ),
    );
  }
}