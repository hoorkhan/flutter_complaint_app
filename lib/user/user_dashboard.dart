
import 'package:flutter/material.dart';
import 'package:flutter_complaint_app/complaint_model.dart';
import 'package:flutter_complaint_app/api_service.dart';
import 'package:flutter_complaint_app/session_manager.dart';
import 'package:flutter_complaint_app/app_colors.dart';
import '../widgets/complaint_card.dart';
import 'package:flutter_complaint_app/login_screen.dart';
import 'package:flutter_complaint_app/create_complaint_screen.dart';
import 'package:flutter_complaint_app/user/complaint_detail_screen.dart';
import 'package:flutter_complaint_app/user/notifications_screen.dart';
import 'package:flutter_complaint_app/user/profile_screen.dart';

class UserDashboard extends StatefulWidget {
  const UserDashboard({super.key});

  @override
  State<UserDashboard> createState() => _UserDashboardState();
}

class _UserDashboardState extends State<UserDashboard> {
  final ApiService _apiService= ApiService();
  final SessionManager _sessionManager=SessionManager();

  List<ComplaintModel> _complaints =[];
  bool _isLoading =true;
  String _selectedFilter = 'all';
  int _selectedIndex = 0;

  @override
  void initState(){
    super.initState();
    _loadComplaints();

  }
  Future<void> _loadComplaints() async{
    setState(() => _isLoading=true);

    try{
      final complaints= await _apiService.getMyComplaints();
      if(mounted){
        setState(() {
          _complaints =complaints;
          _isLoading= false;
        });
      }
    }
    catch(e){
      if(mounted){
        setState(()=>_isLoading=false);
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error loading complaints: ${e.toString()}'),
              backgroundColor: AppColors.error,
            ),
        );
      }
    }
  }
  List<ComplaintModel> get _filteredComplaints{
    if(_selectedFilter == 'all') return _complaints;
    return _complaints.where((c)=> c.status == _selectedFilter).toList();

  }
  Map<String, int> get _statusCounts{
    return{
      'all': _complaints.length,
      'pending': _complaints.where((c)=> c.status == 'pending').length,
      'assigned': _complaints.where((c)=> c.status=='assigned').length,
      'in_progress' : _complaints.where((c)=> c.status == 'in_progress').length,
      'resolved': _complaints.where((c)=> c.status =='resolved').length,
    };
  }

  Future<void> _logout() async{
    final confirm = await showDialog<bool>(
        context: context,
        builder: (context)=>AlertDialog(
          title: const Text('Logout'),
          content: const Text(' Are you sure you want to logout?'),
          actions: [
            TextButton(onPressed: ()=> Navigator.pop(context, false),
                child: const Text('Cancel'),
            ),
            TextButton(onPressed: ()=>Navigator.pop(context, true),
                child: const Text('Logout', style: TextStyle(
                  color: AppColors.error
                ),),
            ),
          ],

        ));
    if(confirm == true){
      await _sessionManager.logout();
      if(!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_)=> const LoginScreen()),
      );
    }
  }
  void _onBottomNavTap(int index){
    if(index == _selectedIndex) return;
    setState(() => _selectedIndex =index);
    
    if(index==1){
      Navigator.push(context, MaterialPageRoute(builder: (_)=>const NotificationsScreen()),
      ).then((_) => setState( ( ) => _selectedIndex =0));
    } else if(index==2){
      Navigator.push(context, MaterialPageRoute(builder: (_)=> const ProfileScreen()),
      ).then((_)=> setState(() =>_selectedIndex= 0));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My Complaints'),
        actions: [
          IconButton(onPressed: _loadComplaints, 
            icon: const Icon(Icons.refresh),
          tooltip: 'Refresh',),
          IconButton(onPressed: _logout, icon: Icon(Icons.logout),
          tooltip: 'Logout',
          ),

        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              gradient:  AppColors.primaryGradient,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24)
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome back',
                  style: TextStyle(
                    fontSize: 14,
                    color:  Colors.white.withOpacity(0.9),
                  ),
                ),
               Text(_sessionManager.getUserName()??"User",
               style: const TextStyle(
                 fontSize: 24,
                 fontWeight: FontWeight.bold,
                 color: Colors.white
               ),),
               const SizedBox(height: 12),
                _buildStatsRow(),
              ],
            ),
          ),
         Container(
           padding: const EdgeInsets.symmetric(horizontal: 16,vertical: 12),
           child: SingleChildScrollView(
             scrollDirection: Axis.horizontal,
             child: Row(
               children: [
                 _buildFilterChip('All', 'all', _statusCounts['all']!),
                 const SizedBox(width: 8),
                 _buildFilterChip('Pending', 'pending', _statusCounts['pending']!),
                 const SizedBox(width: 8),
                 _buildFilterChip('Assigned', 'assigned', _statusCounts['assigned']!),
                 const SizedBox(width: 8),
                 _buildFilterChip('In Progress', 'in_progress', _statusCounts['in_progress']!),
                 const SizedBox(width: 8),
                 _buildFilterChip('Resolved', 'resolved', -_statusCounts['resolved']!),
               ],
               
             ),
           ),
         ),
          Expanded(child: _isLoading
          ? const Center(child: CircularProgressIndicator())
              : _filteredComplaints.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(child: ListView.builder(padding: const EdgeInsets.all(16),
              itemCount: _filteredComplaints.length,

              itemBuilder: (context,index){
                final complaint =_filteredComplaints[index];
                return ComplaintCard(complaint: complaint,
                onTap: () async{
                  final result = await Navigator.push(context, MaterialPageRoute(builder: (_)=> ComplaintDetailScreen(
                    complaint: complaint,
                  ),
                  ),
                  );
                  if(result==true) _loadComplaints();
                },
                );
              }
              ), onRefresh: _loadComplaints)

          ),
        ],
      ),
    floatingActionButton: FloatingActionButton.extended(onPressed: () async{
      final result = await Navigator.push(context,
          MaterialPageRoute(builder: (_)=> const CreateComplaintScreen()),
      );
      if(result==true) _loadComplaints();
    },
      icon: const Icon(Icons.add),
      label: const Text('New Complaint'),
      backgroundColor: AppColors.primary,

    ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
          onTap: _onBottomNavTap,
          selectedItemColor: AppColors.primary,
          items:const[
            BottomNavigationBarItem(
                icon: Icon(Icons.home),
            label: 'Home',),
            BottomNavigationBarItem(
                icon: Icon(Icons.notifications),
            label: 'Notifications',),
            BottomNavigationBarItem(
                icon: Icon(Icons.person),
            label: 'Profile,'
            )
          ]
      ),
    );
  }
  Widget _buildStatsRow(){
   return Row(
     children: [
       _buildStatItem(
         'Total',
         _statusCounts['all'].toString(),
         AppColors.primary,
       ),
       const SizedBox(width: 16),
       _buildStatItem(
         'Pending',
         _statusCounts['pending'].toString(),
         AppColors.pending,
       ),
       const SizedBox(width: 16),
       _buildStatItem(
         'Resolved',
         _statusCounts['resolved'].toString(),
         AppColors.resolved,
       )
     ],
   );
}

Widget _buildStatItem( String label,String count, Color color){
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12,vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,style: const TextStyle(
            fontSize: 12,
            color: Colors.white70,
          ),),
          Text(
            count,style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          )
        ],
      ),
    );

}

Widget _buildFilterChip( String label, String value, int count){
    final isSelected =_selectedFilter ==value;
    return FilterChip(label: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label),
        if(count>0)...[
          const SizedBox(width: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6,vertical: 2),
            decoration: BoxDecoration(
              color: isSelected? Colors.white : AppColors.primary.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              count.toString(),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: isSelected? AppColors.primary: AppColors.primary,
              ),
            ),
          )
        ]
      ],
    ),
      selected: isSelected,
      onSelected: (selected){
      setState(() => _selectedFilter=value);

      },
      selectedColor: AppColors.primary,
      labelStyle: TextStyle(
        color: isSelected? Colors.white : AppColors.textPrimary,
        fontWeight: isSelected? FontWeight.w600: FontWeight.normal,
      ),
    );

}

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _selectedFilter == 'all'
                ? Icons.inbox_outlined
                : Icons.search_off_outlined,
            size: 80,
            color: AppColors.textHint,
          ),
          const SizedBox(height: 16),
          Text(
            _selectedFilter == 'all'
                ? 'No complaints yet'
                : 'No ${_selectedFilter.replaceAll('_', ' ')} complaints',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _selectedFilter == 'all'
                ? 'Tap the + button below to create one'
                : 'Try selecting a different filter',
            style: const TextStyle(color: AppColors.textHint),
          ),
        ],
      ),
    );
  }

}
