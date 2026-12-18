import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final supabase = Supabase.instance.client;
  final nameController = TextEditingController();

  bool isLoading = false;

  late final Stream<List<Map<String, dynamic>>> profileStream;

  @override
  void initState() {
    super.initState();

    final user = supabase.auth.currentUser;

    nameController.text = user?.userMetadata?['full_name']?.toString() ?? '';

    if (user != null) {
      profileStream = supabase
          .from('profiles')
          .stream(primaryKey: ['id'])
          .eq('id', user.id);
    } else {
      profileStream = const Stream.empty();
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  // UPDATE PROFILE
  Future<void> updateProfile() async {
    final name = nameController.text.trim();
    final user = supabase.auth.currentUser;

    if (user == null) {
      showMessage('Please log in again.');
      return;
    }

    if (name.length < 2 || name.length > 60) {
      showMessage('Name must contain 2 to 60 characters.');
      return;
    }

    setState(() => isLoading = true);

    try {
      // STEP 1: Update Supabase profiles table
      await supabase.from('profiles').upsert({
        'id': user.id,
        'full_name': name,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }, onConflict: 'id');

      // STEP 2: Update Supabase Auth metadata
      await supabase.auth.updateUser(UserAttributes(data: {'full_name': name}));

      if (!mounted) return;

      showMessage('Profile updated successfully!');
    } on PostgrestException catch (error) {
      debugPrint('Database error: ${error.message}');
      showMessage('Database error: ${error.message}');
    } on AuthException catch (error) {
      debugPrint('Authentication error: ${error.message}');
      showMessage('Authentication error: ${error.message}');
    } catch (error) {
      debugPrint('Profile update error: $error');
      showMessage('Unable to update profile.');
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  // LOGOUT
  Future<void> logout() async {
    if (isLoading) return;

    setState(() => isLoading = true);

    try {
      await supabase.auth.signOut();

      if (!mounted) return;
      // AuthState StreamBuilder in main.dart handles returning to LoginScreen.
      Navigator.popUntil(context, (route) => route.isFirst);
    } catch (error) {
      showMessage('Logout failed.');
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('My Profile'), centerTitle: true),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Column(
            children: [
              const SizedBox(height: 20),

              // PROFILE AVATAR
              ClipRRect(
                borderRadius: BorderRadius.circular(50),
                child: Image.asset(
                  'assets/images/love_bank_logo.png',
                  width: 100,
                  height: 100,
                  fit: BoxFit.cover,
                ),
              ),

              const SizedBox(height: 20),

              // PROFILE NAME
              StreamBuilder<List<Map<String, dynamic>>>(
                stream: profileStream,

                builder: (context, snapshot) {
                  final profile = snapshot.data?.isNotEmpty == true
                      ? snapshot.data!.first
                      : null;

                  final name =
                      profile?['full_name'] ??
                      user?.userMetadata?['full_name'] ??
                      'Love Bank User';

                  return Text(
                    name.toString(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                },
              ),

              const SizedBox(height: 8),

              // EMAIL
              Text(
                user?.email ?? 'No email available',
                style: const TextStyle(color: Colors.grey),
              ),

              const SizedBox(height: 35),

              // NAME INPUT
              TextField(
                controller: nameController,
                enabled: !isLoading,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  prefixIcon: Icon(Icons.person_outline),
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 20),

              // SAVE CHANGES BUTTON
              SizedBox(
                width: double.infinity,
                height: 52,

                child: ElevatedButton(
                  onPressed: isLoading ? null : updateProfile,

                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7952B3),
                    foregroundColor: Colors.white,
                  ),

                  child: isLoading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text('Save Changes'),
                ),
              ),

              const SizedBox(height: 35),

              // LOGOUT BUTTON
              SizedBox(
                width: double.infinity,
                height: 52,

                child: ElevatedButton.icon(
                  onPressed: isLoading ? null : logout,

                  icon: const Icon(Icons.logout),

                  label: const Text('Logout'),

                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
