import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../complaint_model.dart';
import '../../api_service.dart';
import '../../app_colors.dart';
import 'employee_complaint_detail_screen.dart';

class EmployeeMapViewScreen extends StatefulWidget {
  const EmployeeMapViewScreen({super.key});

  @override
  State<EmployeeMapViewScreen> createState() => _EmployeeMapViewScreenState();
}

class _EmployeeMapViewScreenState extends State<EmployeeMapViewScreen> {
  final ApiService _apiService = ApiService();
  GoogleMapController? _mapController;
  List<ComplaintModel> _complaints =[];
  Set<Marker> _markers ={};
  bool _isLoading = true;
  ComplaintModel? _selectedComplaint;

  @override
  void initState() {

    super.initState();
    _loadComplaints();
  }

  Future <void> _loadComplaints() async{
    setState(() => _isLoading =true);

    try{
      final complaints =await _apiService.getAssignedComplaints();
      if(mounted){
        setState(() {
          _complaints =complaints;
          _createMarkers();
          _isLoading =false;
        });
  }
  }
    catch(e){
      if(mounted){
        setState(() => _isLoading =false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}'),
  backgroundColor: AppColors.error,),);
  }
  }
}
void _createMarkers(){
    _markers = _complaints.map((complaint){
      return Marker(
        markerId: MarkerId(complaint.id!),
        position: LatLng(complaint.latitude, complaint.longitude),
        infoWindow: InfoWindow(
          title: complaint.title,
          snippet: complaint.status,
          onTap: (){
            setState(() {
              _selectedComplaint =complaint;
            }
            );
          },
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(
          _getMarkerColor(complaint.status),
        ),
        onTap: (){
          setState(() {
            _selectedComplaint =complaint;
          });
        },
      );
    }).toSet();
}
  double _getMarkerColor(String status){
    switch(status){
      case 'assigned':
        return BitmapDescriptor.hueBlue;
      case 'in_progress':
        return BitmapDescriptor.hueViolet;
      case 'resolved' :
        return BitmapDescriptor.hueGreen;
      default:
        return BitmapDescriptor.hueOrange;
    }

}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Complaint Map'),
        actions: [
          IconButton(onPressed: _loadComplaints, icon: const Icon(Icons.refresh),tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoading
      ? const Center(child: CircularProgressIndicator())
      : Stack(
        children: [
          GoogleMap(initialCameraPosition: CameraPosition(target: _complaints.isNotEmpty
          ? LatLng(_complaints.first.latitude, _complaints.first.longitude)
          : const LatLng(31.5204,74.3587),
          zoom: 12),
          markers: _markers,
          onMapCreated: (controller){
            _mapController=controller;
          },
          myLocationEnabled: true,
          myLocationButtonEnabled: true,
          zoomControlsEnabled: false,
          mapType: MapType.normal,),

          if(_selectedComplaint != null)
            Positioned(
              bottom: 0,
                left: 0,
                right: 0,
                child: _buildComplaintCard(_selectedComplaint!),),

          Positioned(
            top: 16,
            right: 16,
            child: _buildLegend(),),
        ],
      ),
    );
  }

 Widget _buildComplaintCard(ComplaintModel complaint){
    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(child: Text(
                complaint.title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),),
              IconButton(onPressed: (){
                setState(() {
                  _selectedComplaint=null;
                });
              }, icon: const Icon(Icons.close),),

            ],
          ),
          const SizedBox(height: 8),
           Container(
             padding: const EdgeInsets.symmetric(horizontal: 12,vertical: 6),
             decoration: BoxDecoration(
               color: AppColors.getStatusBackgroundColor(complaint.status),
               borderRadius: BorderRadius.circular(12),
             ),
             child: Text(
               complaint.status.replaceAll('_', '').toUpperCase(),
               style: TextStyle(
                 fontSize: 11,
                 fontWeight: FontWeight.bold,
                 color: AppColors.getStatusColor(complaint.status),
               ),
             ),
           ),
          const SizedBox(height: 8),
          
          Row(
            children: [
              Icon(Icons.location_on, size: 16, color: AppColors.textHint),
              const SizedBox(width: 4,),
              Expanded(child: Text(
                complaint.locationName,
                style: const TextStyle(
                  color: AppColors.textSecondary
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,

              ),),
            ],
          ),
          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(onPressed: (){
              Navigator.push(context, MaterialPageRoute(builder: (_)=>EmployeeComplaintDetailScreen(complaint: complaint),),
              ).then((result){
                if(result == true){
                  _loadComplaints();
                  setState(() {
                    _selectedComplaint =null;
                  });
                }
              });
            }, icon: const Icon(Icons.visibility),
            label: const Text('View Details'),),
          )
        ],
      ),),
    );
  }
   Widget _buildLegend(){
    return Card(
      child: Padding(padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Status',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8,),

          _buildLegendItem('Assigned',AppColors.assigned),
          _buildLegendItem('In Progress', AppColors.inProgress),
          _buildLegendItem('Resolved', AppColors.resolved),
        ],
      ),),
    );
   }
   Widget _buildLegendItem(String label, Color color){
    return Padding(padding: const EdgeInsets.only(bottom:4),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6,),
        Text(label,
        style: const TextStyle(fontSize: 11),)
      ],
    ),);

   }
   @override
   void dispose(){
    _mapController?.dispose();
    super.dispose();
   }

}


