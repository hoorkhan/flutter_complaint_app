import 'package:flutter/material.dart';
import '../../complaint_model.dart';
import '../../models.dart';
import '../../api_service.dart';
import '../../session_manager.dart';
import '../../app_colors.dart';
import '../../widgets/complaint_card.dart';
import '../login_screen.dart';
import 'employee_complaint_detail_screen.dart';
import 'employee_map_view_screen.dart';

class EmployeeDashboard extends StatefulWidget {
  const EmployeeDashboard({super.key});

  @override
  State<EmployeeDashboard> createState() => _EmployeeDashboardState();
}

class _EmployeeDashboardState extends State<EmployeeDashboard> {
  final ApiService _apiService =ApiService();
  final SessionManager _sessionManager =SessionManager();

  List<ComplaintModel> _complaints =[];
  EmployeeStats? _stats;
  bool _isLoading =true;
  bool _isLoadingStats =true;
  String _selectedFilter ='all';
  int _selectedIndex = 0;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadData();
  }
  Future<void> _loadData() async {

    await Future.wait([
      _loadComplaints(),
      _loadStats(),
    ], eagerError: false);
  }
  Future<void>  _loadComplaints() async{
    setState(()=> _isLoading=true);
    try{
      final complaints= await _apiService.getAssignedComplaints();
      if(mounted){
        setState(() {
          _complaints =complaints;
          _isLoading=false;
        });
      }
    }
    catch(e){
      if(mounted){
        setState(()=> _isLoading=false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 6),
          ),
        );
      }
    }
  }


  Future<void>_loadStats() async{
    setState(() => _isLoadingStats= true);

    try{
      final stats =await _apiService.getEmployeeStats();
      if(mounted){
        setState(() {
          _stats= stats;
          _isLoadingStats =false;
        });
      }
    }
    catch(e){
      if(mounted){
        setState(()=>_isLoadingStats =false);
      }
    }
  }

  List<ComplaintModel> get _filteredComplaints{
    if(_selectedFilter == 'all') return _complaints;
    if(_selectedFilter == 'resolved') {
      // API uses 'resolveByEmployee' for employee-resolved complaints
      return _complaints.where((c) => c.status == 'resolved' || c.status == 'resolveByEmployee').toList();
    }
    return _complaints.where((c) => c.status == _selectedFilter).toList();
  }
  Map<String, int> get _statusCounts{
    return{
      'all': _complaints.length,
      'assigned': _complaints.where((c)=> c.status =='assigned').length,
      'in_progress':_complaints.where((c)=> c.status =='in_progress').length,

      'resolveByEmployee': _complaints.where((c)=> c.status=='resolveByEmployee').length,
      'resolved': _complaints.where((c)=> c.status=='resolved' || c.status=='resolveByEmployee').length,
    };
  }

  Future<void> _logout() async{
    final confirm =await showDialog<bool>(context: context, builder: (context)=>AlertDialog(
      title: const Text('Logout'),
      content: const Text('Are you sure you want to logout?'),
      actions: [
        TextButton(onPressed:()=> Navigator.pop(context,false), child: const Text('Cancel'),
        ),
        TextButton(onPressed: ()=> Navigator.pop(context,true), child: const Text('Logout'
            ,style: TextStyle(color: AppColors.error)),
        ),
      ],

    ),
    );
    if(confirm == true){
      await _sessionManager.logout();
      if(!mounted)return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_)=>LoginScreen()),
      );
    }
  }

  void _onBottomNavTap(int index){
    if(index == _selectedIndex) return;
    setState(()=> _selectedIndex =index);

    if(index ==1){
      Navigator.push(context, MaterialPageRoute(builder: (_)=> const EmployeeMapViewScreen()),
      ).then((_)=> setState(() => _selectedIndex =0));
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Employee Dashboard'),
        actions: [
          IconButton(onPressed: _loadData, icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',),
          IconButton(onPressed: _logout, icon: const Icon(Icons.logout),
            tooltip: 'Logout',)
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.engineering, color: Colors.white, size: 32),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome back,',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                          Text(
                            _sessionManager.getUserName() ?? 'Employee',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _isLoadingStats
                    ? const LinearProgressIndicator(
                  backgroundColor: Colors.white24,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                )
                    : _buildStatsRow(),
              ],
            ),
          ),

          // Filter Chips
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('All', 'all', _statusCounts['all']!),
                  const SizedBox(width: 8),
                  _buildFilterChip('Assigned', 'assigned', _statusCounts['assigned']!),
                  const SizedBox(width: 8),
                  _buildFilterChip('In Progress', 'in_progress', _statusCounts['in_progress']!),
                  const SizedBox(width: 8),
                  _buildFilterChip('Resolved', 'resolved', _statusCounts['resolved']!),
                ],
              ),
            ),
          ),

          // Complaints List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredComplaints.isEmpty
                ? _buildEmptyState()
                : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _filteredComplaints.length,
                itemBuilder: (context, index) {
                  final complaint = _filteredComplaints[index];
                  return ComplaintCard(
                    complaint: complaint,
                    onTap: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EmployeeComplaintDetailScreen(
                            complaint: complaint,
                          ),
                        ),
                      );
                      if (result == true) _loadData();
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onBottomNavTap,
        selectedItemColor: AppColors.primary,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.list),
            label: 'Complaints',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: 'Map View',
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    if (_stats == null) return const SizedBox();

    return Row(
      children: [
        _buildStatCard(
          'Assigned',
          _stats!.totalAssigned.toString(),
          Icons.assignment,
          AppColors.assigned,
        ),
        const SizedBox(width: 12),
        _buildStatCard(
          'In Progress',
          _stats!.inProgress.toString(),
          Icons.timelapse,
          AppColors.inProgress,
        ),
        const SizedBox(width: 12),
        _buildStatCard(
          'Resolved',
          _stats!.resolved.toString(),
          Icons.check_circle,
          AppColors.resolved,
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String count, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 24),
            const SizedBox(height: 8),
            Text(
              count,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.white70,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, String value, int count) {
    final isSelected = _selectedFilter == value;
    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label),
          if (count > 0) ...[
            const SizedBox(width: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white : AppColors.primary.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                count.toString(),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? AppColors.primary : AppColors.primary,
                ),
              ),
            ),
          ],
        ],
      ),
      selected: isSelected,
      onSelected: (selected) {
        setState(() => _selectedFilter = value);
      },
      selectedColor: AppColors.primary,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppColors.textPrimary,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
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
                ? 'No complaints assigned'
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
                ? 'New complaints will appear here'
                : 'Try selecting a different filter',
            style: const TextStyle(color: AppColors.textHint),
          ),
        ],
      ),
    );
  }
}
