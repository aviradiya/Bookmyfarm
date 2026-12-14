import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../constants/app_colors.dart';
import '../../constants/surat_areas.dart';
import '../../models/farm_model.dart';
import '../../services/farm_management_service.dart';

class OwnerDashboardScreen extends StatefulWidget {
  const OwnerDashboardScreen({super.key, required this.ownerId});
  final String ownerId;

  @override
  State<OwnerDashboardScreen> createState() => _OwnerDashboardScreenState();
}

class _OwnerDashboardScreenState extends State<OwnerDashboardScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Farm owner dashboard')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.royalMaroon,
        foregroundColor: Colors.white,
        onPressed: () => _openFarmForm(),
        icon: const Icon(Icons.add),
        label: const Text('Add farm'),
      ),
      body: StreamBuilder<List<FarmModel>>(
        stream: FarmManagementService.instance.watchOwnerFarms(widget.ownerId),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text('Unable to load your farms. Check Firestore permissions.'));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final farms = snapshot.data!;
          if (farms.isEmpty) return const Center(child: Text('No farm profile yet. Tap Add farm to get started.'));
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
            itemCount: farms.length,
            itemBuilder: (context, index) {
              final farm = farms[index];
              return Card(
                child: ListTile(
                  title: Text(farm.farmName, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${farm.area} · ${farm.isApproved ? 'Approved' : 'Waiting for approval'}\nSubscription: ${farm.hasActiveSubscription ? 'Active' : 'Not active'}'),
                  isThreeLine: true,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => _FarmCalendarScreen(farm: farm))),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _openFarmForm() async {
    final formKey = GlobalKey<FormState>();
    final name = TextEditingController();
    final address = TextEditingController();
    final description = TextEditingController();
    final ownerName = TextEditingController();
    final phone = TextEditingController();
    final whatsapp = TextEditingController();
    final guests = TextEditingController();
    final rooms = TextEditingController(text: '0');
    final parking = TextEditingController(text: '0');
    String area = SuratAreas.all.first;
    bool catering = false;
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add farm profile'),
          content: SizedBox(
            width: 440,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _field(name, 'Farm / party plot name', required: true),
                    DropdownButtonFormField<String>(
                      value: area,
                      decoration: const InputDecoration(labelText: 'Area'),
                      items: SuratAreas.all.map((a) => DropdownMenuItem(value: a, child: Text(a))).toList(),
                      onChanged: (v) { if (v != null) setDialogState(() => area = v); },
                    ),
                    _field(address, 'Full address', required: true),
                    _field(description, 'Description', maxLines: 3),
                    _field(ownerName, 'Owner name', required: true),
                    _field(phone, 'Contact phone', required: true, keyboard: TextInputType.phone),
                    _field(whatsapp, 'WhatsApp number', keyboard: TextInputType.phone),
                    _field(guests, 'Guest capacity', required: true, keyboard: TextInputType.number),
                    _field(rooms, 'Number of AC rooms', keyboard: TextInputType.number),
                    _field(parking, 'Parking capacity', keyboard: TextInputType.number),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Outside catering allowed'),
                      value: catering,
                      onChanged: (v) => setDialogState(() => catering = v),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                await FarmManagementService.instance.createFarm(FarmModel(
                  id: '',
                  ownerId: widget.ownerId,
                  farmName: name.text.trim(),
                  area: area,
                  address: address.text.trim(),
                  description: description.text.trim(),
                  ownerName: ownerName.text.trim(),
                  ownerPhone: phone.text.trim(),
                  whatsappNumber: whatsapp.text.trim(),
                  guestCapacity: int.tryParse(guests.text) ?? 0,
                  acRooms: int.tryParse(rooms.text) ?? 0,
                  parkingCapacity: int.tryParse(parking.text) ?? 0,
                  outsideCateringAllowed: catering,
                  isApproved: false,
                ));
                if (dialogContext.mounted) Navigator.pop(dialogContext, true);
              },
              child: const Text('Submit for approval'),
            ),
          ],
        ),
      ),
    );
    if (result == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Farm submitted. Admin approval is pending.')));
    }
  }

  Widget _field(TextEditingController controller, String label, {bool required = false, int maxLines = 1, TextInputType? keyboard}) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboard,
        decoration: InputDecoration(labelText: label),
        validator: required ? (v) => v == null || v.trim().isEmpty ? 'Required' : null : null,
      ),
    );
  }
}

class _FarmCalendarScreen extends StatefulWidget {
  const _FarmCalendarScreen({required this.farm});
  final FarmModel farm;

  @override
  State<_FarmCalendarScreen> createState() => _FarmCalendarScreenState();
}

class _FarmCalendarScreenState extends State<_FarmCalendarScreen> {
  late DateTime _focused;
  late Set<String> _booked;

  @override
  void initState() {
    super.initState();
    _focused = DateTime.now();
    _booked = widget.farm.bookedDates.toSet();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.farm.farmName)),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Tap a date to mark it booked or available.'),
        const SizedBox(height: 12),
        Card(
          child: TableCalendar(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2035, 12, 31),
            focusedDay: _focused,
            selectedDayPredicate: (day) => _booked.contains(FarmModel.dateKey(day)),
            onPageChanged: (day) => _focused = day,
            onDaySelected: (selected, focused) async {
              final key = FarmModel.dateKey(selected);
              final next = {..._booked};
              if (!next.add(key)) next.remove(key);
              setState(() { _focused = focused; _booked = next; });
              try {
                await FarmManagementService.instance.updateBookedDates(widget.farm.id, next.toList());
              } catch (_) {
                if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not save calendar. Please try again.')));
                setState(() => _booked = widget.farm.bookedDates.toSet());
              }
            },
            calendarStyle: const CalendarStyle(
              selectedDecoration: BoxDecoration(color: AppColors.royalMaroon, shape: BoxShape.circle),
              todayDecoration: BoxDecoration(color: AppColors.royalGold, shape: BoxShape.circle),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text('${_booked.length} dates marked as booked'),
      ],
    ),
  );
}
