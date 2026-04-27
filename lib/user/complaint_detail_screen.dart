import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_complaint_app/complaint_model.dart';
import 'package:flutter_complaint_app/app_colors.dart';
import 'package:flutter_complaint_app/api_service.dart';

 class ComplaintDetailScreen extends StatefulWidget {
   final ComplaintModel complaint;

   const ComplaintDetailScreen({super.key, required this.complaint});

   @override
   State<ComplaintDetailScreen> createState() => _ComplaintDetailScreenState();
 }

 class _ComplaintDetailScreenState extends State<ComplaintDetailScreen> {
   late ComplaintModel _complaint;
   bool _isDeleting =false;


   @override
   void initState(){
     super.initState();
     _complaint= widget.complaint;
   }

   Future<void>_deleteComplaint() async{
     final confirm = await showDialog<bool>(context: context,
         builder: (context)=> AlertDialog(
           title: const Text('Delete Complaint'),
           content: const Text('Are you sure you want to delete this complaint?'),
           actions: [
             TextButton(onPressed: ()=> Navigator.pop(context,false),
                 child: const Text('Cancel'),),
             TextButton(onPressed: ()=> Navigator.pop(context,true), child: const Text('Delete',style: TextStyle(color: AppColors.error)
             ),),
           ],
         ),);
     if(confirm != true) return;
     setState(()=> _isDeleting=true);

     try{
       final success =await  ApiService().deleteComplaint(_complaint.id!);

       if(!mounted) return;
       if(success){
         Navigator.of(context).pop(true);
         ScaffoldMessenger.of(context).showSnackBar(
             const SnackBar(
               content: Text('Complaint deleted successfully'),
               backgroundColor: AppColors.resolved,
             ),);
       }
     }

catch(e){
       if(!mounted) return;
       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}'),
       backgroundColor: AppColors.error,),);
}
     finally{
       if(mounted) setState(() =>_isDeleting =false);
     }
   }

   @override
   Widget build(BuildContext context) {
     return Scaffold(
       appBar: AppBar(
         title: const Text('Complaint Details'),
         actions: [
           if(_complaint.status =='pending')
             IconButton(onPressed: (){
               ScaffoldMessenger.of(context).showSnackBar( const SnackBar(content: Text('Edit feature coming soon')));
             }, icon: const Icon(Icons.edit)),
           if(_complaint.status =='pending')
             IconButton(onPressed: _isDeleting ? null: _deleteComplaint,
                 icon: _isDeleting
             ? const SizedBox(
                   width: 20,
                   height: 20,
                   child: CircularProgressIndicator(
                     strokeWidth: 2,
                     valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                   ),
                 )
             : const Icon(Icons.delete))
         ],
       ),
       body: SingleChildScrollView(
         child: Column(
           crossAxisAlignment: CrossAxisAlignment.start,
           children: [
             if(_complaint.image != null && _complaint.image!.isNotEmpty)
               CachedNetworkImage(imageUrl: _complaint.image!,
               width: double.infinity,
               height: 250,
               fit: BoxFit.cover,
               placeholder: (context,url)=> Container(
                 height: 250,
                 color: AppColors.background,
                 child: const Center(child: CircularProgressIndicator(),),
               ),
               errorWidget: (context,url,error)=> Container(
                 height: 250,
                 color:  AppColors.background,
                 child: Icon(
                   Icons.image_not_supported_outlined,
                   size: 64,
                   color: AppColors.textHint,
                 ),
               ),),

             Padding(padding: const EdgeInsets.all(16),
             child: Column(
               crossAxisAlignment: CrossAxisAlignment.start,
               children: [

                 _buildStatusBadge(_complaint.status),
                 const SizedBox(height: 16),

                 Text(
                   _complaint.title,
                   style: TextStyle(
                     fontSize: 24,
                     fontWeight: FontWeight.bold,
                     color: AppColors.textPrimary,
                   ),
                 ),

                 const SizedBox(height: 16),

                 _buildInfoSection(
                   'Description',
                   _complaint.description,
                   Icons.description_outlined,
                 ),

                 _buildInfoSection(
                   'Category',
                   _complaint.getCategoryDisplayName(),
                   Icons.category_outlined,
                 ),
                 _buildInfoSection(
                   'Area Type',
                   _complaint.areaType.toUpperCase(),
                   Icons.landscape_outlined
                 ),
                 _buildInfoSection(
                   'Submitted',
                   _complaint.getFormattedCreatedAt(),
                   Icons.access_time
                 ),
               ],
             ),)
           ],
         ),
       ),
     );
   }
   Widget _buildStatusBadge(String status){
     final color =AppColors.getStatusColor(status);
     final backgroundColor=AppColors.getStatusBackgroundColor(status);
     return  Container(
       padding: const EdgeInsets.symmetric(horizontal: 16,vertical: 8),
       decoration: BoxDecoration(
         color: backgroundColor,
         borderRadius: BorderRadius.circular(20),
       ),
       child: Text(
         status.replaceAll('_', ' ').toUpperCase(),
         style: TextStyle(
           fontSize: 12,
           fontWeight: FontWeight.bold,
           color: color,
         ),
       ),
     );
   }
   Widget _buildInfoSection(String label, String value,IconData icon){
     return Padding(padding: const EdgeInsets.only(bottom: 20),
     child: Row(
       crossAxisAlignment: CrossAxisAlignment.start,
       children: [
         Icon(icon,size: 24, color: AppColors.primary,),
       const SizedBox(width: 12),
         Expanded(child: Column(
           crossAxisAlignment: CrossAxisAlignment.start,
           children: [
             Text(label, style: TextStyle(
               fontSize: 12,
               fontWeight: FontWeight.w600,
               color: AppColors.textSecondary
             ),),
             const SizedBox(height: 4),
             Text(value, style: const TextStyle(
               fontSize: 16,
               color: AppColors.primary
             ),)
           ],
         ))

       ],
     ),);
   }
 }
