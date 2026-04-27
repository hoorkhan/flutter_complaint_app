import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_complaint_app/complaint_model.dart';
import 'package:flutter_complaint_app/app_colors.dart';

class ComplaintCard extends StatelessWidget {
  final ComplaintModel complaint;
  final VoidCallback? onTap;

  const ComplaintCard({
    super.key,
    required this.complaint,
    this.onTap
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom:12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Text(
                  complaint.title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),),
                const SizedBox(width: 8),
                _buildStatusBadge(complaint.status),
              ],

            ),
            const SizedBox(height: 8),
            Text(
              complaint.description,
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Icon(Icons.category_outlined,
                size: 16,
                color: AppColors.textHint,),
                const SizedBox(width: 4),
                Text(
                  complaint.getCategoryDisplayName(),
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 16),
                Icon(Icons.location_on_outlined,
                size: 16,
                color: AppColors.textHint,),
                const SizedBox(width: 4),
                Expanded(child: Text(
                  complaint.locationName,
                  style: TextStyle(
                    fontSize: 12,
                    color:  AppColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,

                ))

              ],

            ),
            const SizedBox(height: 12),
            
            if(complaint.image!=null && complaint.image!.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CachedNetworkImage(imageUrl: complaint.image!,
                height: 150,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (context, url)=> Container(
                  height: 150,
                  color: AppColors.background,
                  child: const Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
                errorWidget: (context, url,error)=>Container(
                  height: 150,
                  color: AppColors.background,
                  child: Icon(Icons.image_not_supported_outlined,
                  size: 48,
                  color: AppColors.textHint
                  ),

                ),
                ),
              ),
            if(complaint.image!=null && complaint.image!.isNotEmpty)
              const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.access_time,
                size: 14,
                color: AppColors.textHint,),
                const SizedBox(width: 4),
                Text(complaint.getFormattedCreatedAt(),
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textHint
                ),)
              ],
            )

          ],
        ),),

      )
    );
  }
  Widget _buildStatusBadge(String status){
   final color =AppColors.getStatusColor(status);
   final backgroundColor= AppColors.getStatusBackgroundColor(status);

   return Container(
     padding: const EdgeInsets.symmetric(horizontal: 10,vertical: 4),
     decoration: BoxDecoration(
       color: backgroundColor,
       borderRadius: BorderRadius.circular(12),
     ),
     child: Text(
       status.replaceAll('_', '').toUpperCase(),
       style: TextStyle(
         fontSize: 11,
         fontWeight: FontWeight.w600,
         color: color,
       ),
     ),
   );
  }

}
