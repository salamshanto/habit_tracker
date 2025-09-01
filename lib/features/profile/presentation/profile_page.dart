import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/data/providers.dart';
import '../../auth/domain/app_user.dart';
import '../../../widgets/ui.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  Gender _gender = Gender.unknown;
  final _dob = TextEditingController();
  final _height = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _dob.dispose();
    _height.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) return const Scaffold(body: Center(child: CircularProgressIndicator()));
        final user = AppUser.fromMap(uid, snap.data!.data() ?? {});
        _name.text = user.displayName;
        _gender = user.gender;
        _dob.text = user.dob?.toIso8601String().split('T').first ?? '';
        _height.text = user.height?.toString() ?? '';

        return Scaffold(
          appBar: AppBar(title: const Text('Profile')),
          body: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('Email: ${user.email}'),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'Display Name'),
                  validator: (v) => v == null || v.trim().isEmpty ? 'Name required' : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<Gender>(
                  value: _gender,
                  items: const [
                    DropdownMenuItem(value: Gender.unknown, child: Text('Prefer not to say')),
                    DropdownMenuItem(value: Gender.male, child: Text('Male')),
                    DropdownMenuItem(value: Gender.female, child: Text('Female')),
                    DropdownMenuItem(value: Gender.other, child: Text('Other')),
                  ],
                  onChanged: (g) => setState(() => _gender = g ?? Gender.unknown),
                  decoration: const InputDecoration(labelText: 'Gender'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _dob,
                  readOnly: true,
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: user.dob ?? DateTime.now().subtract(const Duration(days: 365 * 20)),
                      firstDate: DateTime(1900),
                      lastDate: DateTime.now(),
                      helpText: 'Select your date of birth',
                      cancelText: 'Cancel',
                      confirmText: 'Select',
                    );
                    if (date != null) _dob.text = date.toIso8601String().split('T').first;
                  },
                  decoration: const InputDecoration(
                    labelText: 'Date of Birth',
                    suffixIcon: Icon(Icons.calendar_today),
                    hintText: 'Tap to select date',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _height,
                  decoration: const InputDecoration(labelText: 'Height (cm)'),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () async {
                    if (!_formKey.currentState!.validate()) return;
                    final currentContext = context;
                    final updated = user.copyWith(
                      displayName: _name.text.trim(),
                      gender: _gender,
                      dob: _dob.text.isEmpty ? null : DateTime.tryParse(_dob.text),
                      height: _height.text.isEmpty ? null : double.tryParse(_height.text),
                    );
                    try {
                      await ref.read(userRepositoryProvider).updateUser(uid, updated);
                      if (mounted && currentContext.mounted) {
                        showSnack(currentContext, 'Profile updated');
                      }
                    } catch (e) {
                      if (mounted && currentContext.mounted) {
                        showSnack(currentContext, 'Update failed: $e');
                      }
                    }
                  },
                  child: const Text('Save'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
