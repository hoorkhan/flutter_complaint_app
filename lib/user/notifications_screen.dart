import 'package:flutter/material.dart';
import '../models.dart';
import '../api_service.dart';
import '../app_colors.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final ApiService _apiService =ApiService();
  List<NotificationModel> _notifications = [];
  bool _isLoading = true;

  @override
  void initState(){
    super.initState();
    _loadNotifications();
  }

  Future<void>_loadNotifications() async{
    setState(() => _isLoading=true);

    try{
      final notifications =await _apiService.getUserNotifications();
      if(mounted){
        setState(() {
          _notifications =notifications;
          _isLoading =false;
        });
      }
    }
    catch(e){
      if(mounted){
        setState(() => _isLoading =false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading notifications: ${e.toString()}'),
          backgroundColor: AppColors.error,),
        );
      }
    }

  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          IconButton(onPressed: _loadNotifications, icon: const Icon(Icons.refresh),),

        ],
      ),
      body: _isLoading
      ? const Center(child: CircularProgressIndicator())
          :_notifications.isEmpty
        ? _buildEmptyState()
          : RefreshIndicator(child: ListView.builder(
        padding: const EdgeInsets.all(16),
          itemCount: _notifications.length,
          itemBuilder: (context,index){
          final notification = _notifications[index];
          return _buildNotificationCard(notification);
          }),
          onRefresh: _loadNotifications)

    );
  }


  Widget _buildNotificationCard(NotificationModel notification){
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getNotificationColor(notification.type).withOpacity(0.2),
          child: Icon(
            _getNotificationIcon(notification.type),
            color: _getNotificationColor(notification.type),
          ),
        ),
        title: Text(
          notification.title,
          style: TextStyle(
            fontWeight: notification.isRead? FontWeight.normal :FontWeight.bold,
          ),
        ),

        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(
              height: 4,
            ),
            Text(notification.message),
            const SizedBox(height: 4,),
            Text(
              _formatDate(notification.createdAt),
              style:  const TextStyle(
                fontSize: 12,
                color: AppColors.textHint,
              ),
            )
          ],
        ),
        isThreeLine: true,
      ),
    );
  }

  Color _getNotificationColor(String type){
   switch(type.toLowerCase()) {
     case 'success':
       return AppColors.resolved;
     case 'warning':
       return AppColors.pending;
     case 'error':
       return AppColors.error;
     default:
       return AppColors.primary;
   }
  }

  IconData _getNotificationIcon(String type){
    switch(type.toLowerCase()){
      case 'success':
        return Icons.check_circle;
      case 'warning' :
        return Icons.warning;
      case   'error' :
        return Icons.error;
      default:
        return Icons.notifications;
    }
  }

  String _formatDate(String dateStr){
    try{
      final date =DateTime.parse(dateStr);
      final now =DateTime.now();
      final diff =now.difference(date);

      if(diff.inDays == 0) {
        if (diff.inHours == 0) {
          return '${diff.inMinutes} minutes ago';
        }
        return '${diff.inHours} hours ago';
      }else if(diff.inDays == 1){
        return 'Yesterday';
      } else if(diff.inDays<7){
        return '${diff.inDays} days ago';
      } else{
        return '${date.day}/${date.month}/ ${date.year}';
      }
    }
    catch(e){
      return dateStr;
    }
  }

   Widget _buildEmptyState(){
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.notifications_none,
              size: 80,
            color: AppColors.textHint,
          ),
          SizedBox(
            height: 16,
          ),
          Text('No notifications yet',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),),
          SizedBox(
            height: 8,
          ),
          Text(
            ' We will notify you if something happens',
            style: TextStyle(
              color: AppColors.textHint
            ),
          ),
        ],
      ),
    );
   }
}
