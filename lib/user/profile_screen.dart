import 'package:flutter/material.dart';
import '../../session_manager.dart';
import '../../app_colors.dart';
import '../login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final SessionManager _sessionManager = SessionManager();


  Future<void>_logout() async{
    final confirm = await showDialog<bool>
      (context: context, builder: (context)=>AlertDialog(
      title: const Text('logout'),
      content: const Text('Are you sure you want to logout?'),
      actions: [
        TextButton(onPressed: ()=> Navigator.pop(context,false), 
            child: const Text('Cancel'),),
        TextButton(onPressed: ()=> Navigator.pop(context,true),
            child: const Text('Logout', style: TextStyle(color: AppColors.error)),
        ),
      ],
    ),);
if(confirm ==true){
  await _sessionManager.logout();
  if(!mounted) return;
  Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_)=> const LoginScreen()),(route)=>false,
  );
}
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: AppColors.primary..withOpacity(0.1),
                  child: Text(
                    _sessionManager.getUserName()?.substring(0,1).toUpperCase()??'U',
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary
                    ),
                  ),
                ),
                const SizedBox(height: 16,),
                Text(
                  _sessionManager.getUserName()??'User',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(
                  height: 4,
                ),
                Text(
                  _sessionManager.getUserEmail()?? '',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                  ),

                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12,vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text(
                    'User Account',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600
                    ),
                  ),
                ),
              ],
            ),),
          ),
          const SizedBox(height: 16),
          const Text(
            'Setting',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary
            ),
          ),
          const SizedBox(height: 12),

          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: const Text('Edit Profile'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: (){
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Feature coming soon')),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.lock_outline),
                  title: const Text('Change Password'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: (){
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Feature coming soon')),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.notifications_outlined),
                  title: const Text('Notification Settings'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: (){
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Feature coming soon')),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          const Text(
            'About',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),

          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.help_outline),
                  title: const Text('Help and Support'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: (){
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Feature coming soon')),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('About App'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: (){
                    showAboutDialog(
                        context: context,
                      applicationName: 'Complaint App',
                      applicationVersion: '1.0.0',
                      applicationIcon: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.feedback_outlined,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text('Privacy Policy'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: (){
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Feature coming soon')),
                    );
                  },
                )
              ],
            ),
          ),
          const SizedBox(height: 24),

          SizedBox(
            height: 50,
            child: ElevatedButton.icon(onPressed: _logout,icon: const Icon(Icons.logout), label:const Text('Logout'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),),
          ),
          const SizedBox(height: 24),
          Center(
            child: Text(
              "Version 1.0.0",
              style: TextStyle(
                color: AppColors.textHint,
                fontSize: 12,
              ),
            ),
          )
        ],
      ),
    );
  }
}
