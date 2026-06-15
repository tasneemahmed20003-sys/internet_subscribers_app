import 'package:flutter/material.dart';
import '../database/subscriber_dao.dart';
import '../models/subscriber_model.dart';
import '../services/firestore_service.dart';

class AddSubscriberScreen extends StatefulWidget {
  const AddSubscriberScreen({super.key});

  @override
  State<AddSubscriberScreen> createState() => _AddSubscriberScreenState();
}

class _AddSubscriberScreenState extends State<AddSubscriberScreen> {
  final _formKey = GlobalKey<FormState>();
  final SubscriberDao dao = SubscriberDao();
  final FirestoreService firestoreService = FirestoreService();

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final packageController = TextEditingController();
  final priceController = TextEditingController();
  final startDateController = TextEditingController();
  final endDateController = TextEditingController();
  final notesController = TextEditingController();

  String paymentStatus = 'Unpaid';
  bool isSaving = false;

  Future<void> pickDate(TextEditingController controller) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (pickedDate != null) {
      controller.text =
      '${pickedDate.day}/${pickedDate.month}/${pickedDate.year}';
    }
  }

  Future<void> saveSubscriber() async {
    if (_formKey.currentState!.validate()) {
      setState(() => isSaving = true);

      final subscriber = Subscriber(
        name: nameController.text,
        phone: phoneController.text,
        address: addressController.text,
        packageName: packageController.text,
        monthlyPrice: double.parse(priceController.text),
        startDate: startDateController.text,
        endDate: endDateController.text,
        paymentStatus: paymentStatus,
        notes: notesController.text,
      );

      try {
        await dao.insertSubscriber(subscriber);
        await firestoreService.addSubscriberToFirestore(subscriber);

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Subscriber Added and Synced Successfully'),
          ),
        );

        Navigator.pop(context, true);
      } catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Save Failed: $e')),
        );
      }

      if (!mounted) return;
      setState(() => isSaving = false);
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    packageController.dispose();
    priceController.dispose();
    startDateController.dispose();
    endDateController.dispose();
    notesController.dispose();
    super.dispose();
  }

  Widget buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return '$label is required';
          }
          return null;
        },
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
        ),
      ),
    );
  }

  Widget buildDateField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        readOnly: true,
        onTap: () => pickDate(controller),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return '$label is required';
          }
          return null;
        },
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          suffixIcon: const Icon(Icons.calendar_month),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xff2563EB);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Subscriber'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Card(
          elevation: 8,
          shadowColor: Colors.black12,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Container(
                    height: 74,
                    width: 74,
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person_add,
                      size: 38,
                      color: primaryColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'New Subscriber',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xff1E293B),
                    ),
                  ),
                  const SizedBox(height: 20),
                  buildTextField(
                    controller: nameController,
                    label: 'Name',
                    icon: Icons.person_outline,
                  ),
                  buildTextField(
                    controller: phoneController,
                    label: 'Phone',
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                  ),
                  buildTextField(
                    controller: addressController,
                    label: 'Address',
                    icon: Icons.location_on_outlined,
                  ),
                  buildTextField(
                    controller: packageController,
                    label: 'Package Name',
                    icon: Icons.wifi_outlined,
                  ),
                  buildTextField(
                    controller: priceController,
                    label: 'Monthly Price',
                    icon: Icons.attach_money,
                    keyboardType: TextInputType.number,
                  ),
                  buildDateField(
                    controller: startDateController,
                    label: 'Start Date',
                    icon: Icons.calendar_today_outlined,
                  ),
                  buildDateField(
                    controller: endDateController,
                    label: 'End Date',
                    icon: Icons.event_available_outlined,
                  ),
                  buildTextField(
                    controller: notesController,
                    label: 'Notes',
                    icon: Icons.note_alt_outlined,
                  ),
                  DropdownButtonFormField<String>(
                    value: paymentStatus,
                    decoration: const InputDecoration(
                      labelText: 'Payment Status',
                      prefixIcon: Icon(Icons.payment_outlined),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'Paid', child: Text('Paid')),
                      DropdownMenuItem(value: 'Unpaid', child: Text('Unpaid')),
                    ],
                    onChanged: (value) {
                      setState(() {
                        paymentStatus = value!;
                      });
                    },
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isSaving ? null : saveSubscriber,
                      child: isSaving
                          ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                          : const Text(
                        'Save Subscriber',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}