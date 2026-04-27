
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../complaint_model.dart';
import '../../api_service.dart';
import '../../app_colors.dart';



class EmployeeComplaintDetailScreen extends StatefulWidget {
  final ComplaintModel complaint;

  const EmployeeComplaintDetailScreen({super.key, required this.complaint});

  @override
  State<EmployeeComplaintDetailScreen> createState() => _EmployeeComplaintDetailScreenState();
}

class _EmployeeComplaintDetailScreenState extends State<EmployeeComplaintDetailScreen> {
  late ComplaintModel _complaint;
  final ApiService _apiService =ApiService();
  final ImagePicker _picker =ImagePicker();
  bool _isLoading =false;

 @override
 void initState() {
    // TODO: implement initState
    super.initState();
    _complaint =widget.complaint;
  }

  Future<void>_submitResolutionImage() async{
   try{
    final XFile? image =await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1920,
      maxHeight: 1080,
      imageQuality: 85,
    ) ;
    if(image == null) return;

    setState(() =>_isLoading =true);
    final success =await _apiService.submitResolutionImage(_complaint.id!, File(image.path),);

     if(!mounted) return;

     if(success){
      Navigator.pop(context,true) ;
      ScaffoldMessenger.of(context).showSnackBar(
       const SnackBar(content: Text('Resolution image submitted successfully'),
       backgroundColor: AppColors.resolved,),
      );
     }
   }
   catch(e){
     if(!mounted) return;
     ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error:${e.toString()}'),
     backgroundColor: AppColors.error,),
     );
   }
   finally{
     if(mounted) setState(() => _isLoading =false);
   }

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Complaint Details'),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            if (_complaint.image != null && _complaint.image!.isNotEmpty)
              CachedNetworkImage(
                imageUrl: _complaint.image!,
                width: double.infinity,
                height: 250,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  height: 250,
                  color: AppColors.background,
                  child: const Center(child: CircularProgressIndicator()),
                ),
                errorWidget: (context, url, error) => Container(
                  height: 250,
                  color: AppColors.background,
                  child: Icon(
                    Icons.image_not_supported_outlined,
                    size: 64,
                    color: AppColors.textHint,
                  ),
                ),
              ),


            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  _buildStatusBadge(_complaint.status),
                  const SizedBox(height: 16),

                  Text(
                    _complaint.title,
                    style: const TextStyle(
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
                    'Reported by',
                    _complaint.getUserDisplayName(),
                    Icons.person_outlined,
                  ),


                  _buildInfoSection(
                    'Location',
                    _complaint.locationName,
                    Icons.location_on_outlined,
                  ),


                  _buildInfoSection(
                    'Area Type',
                    _complaint.areaType.toUpperCase(),
                    Icons.landscape_outlined,
                  ),


                  _buildInfoSection(
                    'Submitted',
                    _complaint.getFormattedCreatedAt(),
                    Icons.access_time,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),


      bottomNavigationBar: _complaint.status != 'resolved'
          ? Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          height: 50,
          child: ElevatedButton.icon(
            onPressed: _isLoading ? null : _submitResolutionImage,
            icon: _isLoading
                ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
                : const Icon(Icons.camera_alt),
            label: const Text(
              'Submit Resolution Image',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      )
          : null,
    );
  }


  Widget _buildStatusBadge(String status) {
    final color = AppColors.getStatusColor(status);
    final backgroundColor = AppColors.getStatusBackgroundColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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


  Widget _buildInfoSection(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 24, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

