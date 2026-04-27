import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../complaint_model.dart';
import '../api_service.dart';
import '../app_colors.dart';

class ResolveComplaintScreen extends StatefulWidget {
  final ComplaintModel complaint;
  const ResolveComplaintScreen({super.key, required this.complaint});

  @override
  State<ResolveComplaintScreen> createState() => _ResolveComplaintScreenState();
}

class _ResolveComplaintScreenState extends State<ResolveComplaintScreen> {
  late ComplaintModel _complaint;
  final ApiService _apiService= ApiService();
  final ImagePicker _picker =ImagePicker();

  bool _isSubmitting = false;
  File? _resolutionImage;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _complaint = widget.complaint;
  }
   Future<void>_pickResolutionImage(ImageSource source) async{
    try{
      final XFile? image =await _picker.pickImage(
     source: source,
     maxHeight: 1080,
     maxWidth: 1920,
     imageQuality: 85,
     );
      if(image != null){
        setState(() {
          _resolutionImage =File(image.path);

        });
      }


    }
    catch(e){
      if(!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(
          'Error picking image: ${e.toString()}'
        ),
        backgroundColor: AppColors.error,)
      );
    }

  }
   Future<void>_submitResolution() async{
    if(_resolutionImage == null){
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Please take a resolution image first'),
      backgroundColor: AppColors.error,),);
      return;
    }
    final confirm = await showDialog<bool>(context: context, builder: (context)=> AlertDialog(
      title: const Text('Submit Resolution'),
      content: const Text('Are sure you want to submit this resolution image?'
      'This action will mark the complaint as resolved.',),
      actions: [
        TextButton(onPressed: ()=>Navigator.pop(context,false), child: const Text('Cancel'),),
        ElevatedButton(onPressed: ()=> Navigator.pop(context,true), child: const Text('Submit'),),
      ],
    ),);
    if(confirm != true) return;
    setState(() => _isSubmitting =true);

    try{
      final success = await _apiService.submitResolutionImage(_complaint.id!, _resolutionImage!);

      if(!mounted) return;

      if(success){
        Navigator.pop(context,true);
        ScaffoldMessenger.of(context).showSnackBar( const SnackBar(content: Text('Resolution submitted successfully!'),
        backgroundColor: AppColors.resolved,
        duration: Duration(seconds: 3),),);

      }
      else{
        throw Exception('Failed to submit resolution');
      }
    }
    catch(e){
      if(!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error:${e.toString()}'),
        backgroundColor: AppColors.error,),
      );
    }
    finally{
      if(mounted){
        setState(()=> _isSubmitting= false);
      }
    }

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Resolve Complaint'),
      ),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            if (_complaint.image != null && _complaint.image!.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'Original Complaint Image',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  CachedNetworkImage(
                    imageUrl: _complaint.image!,
                    width: double.infinity,
                    height: 200,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      height: 200,
                      color: AppColors.background,
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                    errorWidget: (context, url, error) => Container(
                      height: 200,
                      color: AppColors.background,
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        size: 48,
                        color: AppColors.textHint,
                      ),
                    ),
                  ),
                ],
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
                  const SizedBox(height: 8),
                  Text(
                    _complaint.description,
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 20),

                  const Divider(),
                  const SizedBox(height: 20),


                  const Text(
                    'Resolution Image',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Take a photo showing the complaint has been resolved',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 16),


                  if (_resolutionImage != null)
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            _resolutionImage!,
                            width: double.infinity,
                            height: 250,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: CircleAvatar(
                            backgroundColor: Colors.black54,
                            child: IconButton(
                              icon: const Icon(Icons.close, color: Colors.white),
                              onPressed: () {
                                setState(() => _resolutionImage = null);
                              },
                            ),
                          ),
                        ),
                      ],
                    )
                  else
                    Container(
                      width: double.infinity,
                      height: 200,
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.divider,
                          width: 2,
                          style: BorderStyle.solid,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_a_photo,
                            size: 64,
                            color: AppColors.textHint,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No image selected',
                            style: TextStyle(
                              color: AppColors.textHint,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 16),


                  if (_resolutionImage == null)
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _pickResolutionImage(ImageSource.camera),
                            icon: const Icon(Icons.camera_alt),
                            label: const Text('Take Photo'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _pickResolutionImage(ImageSource.gallery),
                            icon: const Icon(Icons.photo_library),
                            label: const Text('From Gallery'),
                          ),
                        ),
                      ],
                    ),

                  const SizedBox(height: 24),


                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: _isSubmitting ? null : _submitResolution,
                      icon: _isSubmitting
                          ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                          : const Icon(Icons.check_circle),
                      label: Text(
                        _isSubmitting ? 'Submitting...' : 'Submit Resolution',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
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
}
