import 'package:flutter/material.dart';
import '../database/subscriber_dao.dart';
import '../models/subscriber_model.dart';
import '../services/firestore_service.dart';

class EditSubscriberScreen extends StatefulWidget {
  final Subscriber subscriber;

  const EditSubscriberScreen({
    super.key,
    required this.subscriber,
  });

  @override
  State<EditSubscriberScreen> createState() => _EditSubscriberScreenState();
}

class _EditSubscriberScreenState extends State<EditSubscriberScreen> {
  final _formKey = GlobalKey<FormState>();
  final SubscriberDao dao = SubscriberDao();
  final FirestoreService firestoreService = FirestoreService();

  late TextEditingController nameController;
  late TextEditingController phoneController;
  late TextEditingController addressController;
  late TextEditingController packageController;
  late TextEditingController priceController;
  late TextEditingController startDateController;
  late TextEditingController endDateController;
  late TextEditingController notesController;

  late String paymentStatus;
  bool isUpdating = false;

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(text: widget.subscriber.name);
    phoneController = TextEditingController(text: widget.subscriber.phone);
    addressController = TextEditingController(text: widget.subscriber.address);
    packageController =
        TextEditingController(text: widget.subscriber.packageName);
    priceController = TextEditingController(
      text: widget.subscriber.monthlyPrice.toString(),
    );
    startDateController =
        TextEditingController(text: widget.subscriber.startDate);
    endDateController = TextEditingController(text: widget.subscriber.endDate);
    notesController = TextEditingController(text: widget.subscriber.notes);

    paymentStatus = widget.subscriber.paymentStatus;
  }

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

  Future<void> updateSubscriber() async {
    if (_formKey.currentState!.validate()) {
      setState(() => isUpdating = true);

      final updatedSubscriber = Subscriber(
        id: widget.subscriber.id,
        name: nameController.text,
        phone: phoneController.text,
        address: addressController.text,
        packageName: packageController.text,
        monthlyPrice: double.parse(priceController.text),
        startDate: startDateController.text,
        endDate: endDateController.text,
        paymentStatus: paymentStatus,
        notes: notesController.text,
        isSynced: 1,
      );

      try {
        await dao.updateSubscriber(updatedSubscriber);
        await firestoreService.updateSubscriberInFirestore(updatedSubscriber);

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Subscriber Updated and Synced Successfully'),
          ),
        );

        Navigator.pop(context, true);
      } catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Update Failed: $e')),
        );
      }

      if (!mounted) return;
      setState(() => isUpdating = false);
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
        title: const Text('Edit Subscriber'),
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
                      Icons.edit,
                      size: 38,
                      color: primaryColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Edit Subscriber',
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
                      onPressed: isUpdating ? null : updateSubscriber,
                      child: isUpdating
                          ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                          : const Text(
                        'Update Subscriber',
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