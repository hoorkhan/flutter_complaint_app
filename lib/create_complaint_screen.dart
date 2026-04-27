import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'models.dart';
import 'api_service.dart';
import 'app_colors.dart';
import 'location_picker_screen.dart';

class CreateComplaintScreen extends StatefulWidget {
  const CreateComplaintScreen({super.key});

  @override
  State<CreateComplaintScreen> createState() => _CreateComplaintScreenState();
}

class _CreateComplaintScreenState extends State<CreateComplaintScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController=TextEditingController();
  final _descriptionController=TextEditingController();
  final _locationController=TextEditingController();

  final ApiService _apiService =ApiService();
  final ImagePicker _picker= ImagePicker();

  bool _isLoading =false;
  bool _isLoadingCategories=true;
  bool _isLoadingZilas=true;
  bool _isLoadingTehsils=true;

  List<CategoryModel> _categories = [];
  List<Zila> _zilas=[];
  List<Tehsil> _tehsils=[];
  List<Tehsil> _filteredTehsils=[];

  String? _selectedCategoryId;
  String? _selectedAreaType= 'City';
  String? _selectedZilaId;
  String? _selectedTehsilId;

  File? _selectedImage;
  double? _latitude;
  double? _longitude;

  @override
  void initState(){
    super.initState();
    _loadFormData();
  }
  Future<void>_loadFormData() async{
    await Future.wait([
      _loadCategories(),
      _loadZilas(),
      _loadTehsils(),
    ]);
  }
  Future<void> _loadCategories()async{
    try{
      final categories =await _apiService.getCategories();
      if(mounted){
        setState(() {
          _categories=categories;
          _isLoadingCategories =false;
        });
      }
    }
    catch(e){
      if(mounted){
        setState(() => _isLoadingCategories=false);
      }
    }

  }
  Future<void>_loadZilas() async{
    try{
      final zilas= await _apiService.getZilas();
      if(mounted){
        setState(() {
          _zilas =zilas;
          _isLoadingZilas=false;
        });
      }
    }
    catch(e){
      if(mounted){
        setState(() => _isLoadingZilas=false);
      }
    }
  }
  Future<void>_loadTehsils() async{
    try{
      final tehsils =await _apiService.getTehsils();
      if(mounted){
        setState(() {
          _tehsils=tehsils;
          _isLoadingTehsils= false;
        });
      }
    }
    catch(e){
      if(mounted){
        setState(() =>_isLoadingTehsils=false);
      }
    }
  }
  void _onZilaChanged(String? zilaId){
    setState(() {
      _selectedZilaId= zilaId;
      _selectedTehsilId=null;

      _filteredTehsils=_tehsils.where((t)=> t.zilaId==zilaId).toList();
    });
  }
  Future<void>_pickImage(ImageSource source) async{
    try{
      final XFile? image = await _picker.pickImage(source: source,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,);
      if(image!=null){
        setState(() {
          _selectedImage =File(image.path);
        });
      }
    }
    catch(e){
      if(!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking image: ${e.toString()}'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }
  Future<void>_pickLocation() async{
    final result =await Navigator.push<Map<String, dynamic>>(context, MaterialPageRoute(builder:(_) =>
        LocationPickerScreen(
          initialLatitude:_latitude,
          initialLongitude:_longitude,

        ),),
    );
    if(result!=null){
      setState(() {
        _latitude=result['latitude'];
        _longitude=result['longitude'];
        _locationController.text = result['address'] ??
            'Lat: ${_latitude!.toStringAsFixed(6)}, Lng:${_longitude!.toStringAsFixed(6)}';
      });
    }
  }
  Future<void> _getCurrentLocation() async{
    try{
      final permission =await Geolocator.checkPermission();
      if(permission == LocationPermission.denied){
        final requested =await Geolocator.requestPermission();
        if(requested==LocationPermission.denied){
          throw Exception('Location permission denied');
        }
      }
      final position = await Geolocator.getCurrentPosition();
      String address ='Current Location';
      try{
        final placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
        if(placemarks.isNotEmpty){
          final place = placemarks.first;
          address= '${place.street},${place.locality},${place.country}';
        }
      }
      catch(e){}
      setState(() {
        _latitude =position.latitude;
        _longitude=position.longitude;
        _locationController.text=address;
      });
    }
    catch(e){
      if(!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content:Text('Error getting location: ${e.toString()}'),
          backgroundColor: AppColors.error,),
      );
    }
  }
  Future<void> _submitComplaint() async{
    if(!_formKey.currentState!.validate()) return;
    if(_latitude==null || _longitude == null){
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a location'),
        backgroundColor: AppColors.error,),);
      return;
    }
    if(_selectedCategoryId == null){
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a category'),
        backgroundColor: AppColors.error,),);
      return;
    }
    if(_selectedTehsilId == null){
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a tehsil'),
        backgroundColor: AppColors.error,),);
      return;
    }
    setState(() => _isLoading =true);
    try{

      String? finalZilaId = _selectedZilaId;
      if (_selectedTehsilId != null) {
        final selectedTehsil = _tehsils.firstWhere(
              (t) => t.id == _selectedTehsilId,
          orElse: () => _tehsils.first,
        );
        finalZilaId = selectedTehsil.zilaId ?? _selectedZilaId;
      }

      final success =await _apiService.createComplaint(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        categoryId: _selectedCategoryId!,
        areaType: _selectedAreaType!,
        zilaId: finalZilaId!,
        tehsilId: _selectedTehsilId,
        locationName: _locationController.text.trim(),
        latitude: _latitude!,
        longitude: _longitude!,
        imageFile: _selectedImage,
      );
      if(!mounted) return;
      if(success){
        Navigator.pop(context,true);
        ScaffoldMessenger.of(context).showSnackBar( const SnackBar(content: Text('Complaint created successfully'),
          backgroundColor: AppColors.error,),
        );
      } else{
        throw Exception('Failed to create complaint');
      }
    }
    catch(e){
      if(!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}'),
        backgroundColor: AppColors.error,));
    }
    finally{
      if(mounted){
        setState(() => _isLoading = false);
      }
    }
  }
  @override
  void dispose(){
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Complaint') ,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Complaint Title *',
                    prefixIcon: Icon(Icons.title),
                    hintText: 'Enter a brief title',
                  ),
                  textCapitalization: TextCapitalization.words,
                  validator: (value){
                    if(value == null || value.trim().isEmpty){
                      return 'Please enter a title';
                    }
                    if(value.trim().length<5){
                      return 'Title must be at least 5 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description *',
                    prefixIcon: Icon(Icons.description),
                    hintText: 'Describe your complaint in detail',
                    alignLabelWithHint: true,

                  ),
                  maxLines: 4,
                  textCapitalization: TextCapitalization.sentences,
                  validator: (value){
                    if(value== null || value.trim().isEmpty){
                      return 'Please enter a description';
                    }
                    if(value.trim().length<20){
                      return 'Description must be at least 20 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                _isLoadingCategories
                    ? const LinearProgressIndicator()
                    :DropdownButtonFormField<String>(
                  value: _selectedCategoryId,
                  decoration: const InputDecoration(
                    labelText: 'Category *',
                    prefixIcon: Icon(Icons.category),
                  ),
                  hint: const Text('Select Category'),
                  items: _categories.map((category){
                    return DropdownMenuItem(
                      value: category.id,
                      child: Text(category.name),);
                  }).toList(),
                  onChanged: (value){
                    setState(() =>_selectedCategoryId =value);
                  },
                  validator: (value){
                    if(value ==null) return 'Please select a category';
                    return null;
                  },),
                const SizedBox(height: 16),

                const Text('Area Type *',
                  style: TextStyle(fontSize: 12,color: AppColors.textSecondary),),
                const SizedBox(height: 8),

                Row(
                  children: [
                    Expanded(child: RadioListTile<String>(
                      title: const Text('City'),
                      value:'City',
                      groupValue: _selectedAreaType,
                      onChanged: (value){
                        setState(() =>_selectedAreaType =value);
                      },
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                    ),),
                    Expanded(
                      child: RadioListTile<String>(
                        title: const Text('Village'),
                        value: 'Village',
                        groupValue: _selectedAreaType,
                        onChanged: (value){
                          setState(() => _selectedAreaType =value);
                        },
                        dense: true,
                        contentPadding: EdgeInsets.zero,)
                      ,),
                  ],
                ),
                const SizedBox(height: 16),

                _isLoadingZilas
                    ? const LinearProgressIndicator()
                    : DropdownButtonFormField<String>(
                  value: _selectedZilaId,
                  decoration: const InputDecoration(
                    labelText: 'District (Zila) *',
                    prefixIcon: Icon(Icons.location_city),
                  ),
                  hint: const Text('Select District'),
                  items: _zilas.map((zila){
                    return DropdownMenuItem(
                      value: zila.id,
                      child: Text(zila.name),
                    );
                  }).toList(),
                  onChanged: _onZilaChanged,
                  validator: (value){

                    return null;
                  },),
                const SizedBox(height: 16),

                _isLoadingTehsils
                    ? const LinearProgressIndicator()
                    : DropdownButtonFormField<String>(
                  key: ValueKey(_selectedZilaId),
                  value: _selectedTehsilId,
                  decoration: const InputDecoration(
                    labelText: 'Tehsil *',
                    prefixIcon: Icon(Icons.map),
                  ),
                  hint: const Text('Select Tehsil'),
                  items: (_selectedZilaId != null ? _filteredTehsils : _tehsils).map((tehsil) {
                    return DropdownMenuItem(
                      value: tehsil.id,
                      child: Text(tehsil.name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => _selectedTehsilId = value);

                    if (value != null && _selectedZilaId == null) {
                      final t = _tehsils.firstWhere((t) => t.id == value, orElse: () => _tehsils.first);
                      setState(() => _selectedZilaId = t.zilaId);
                    }
                  },
                  validator: (value) {
                    if (value == null) return 'Please select a tehsil';
                    return null;
                  },
                ),

                TextFormField(
                  controller: _locationController,
                  decoration: InputDecoration(
                    labelText: 'Location *',
                    prefixIcon: const Icon(Icons.location_on),
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(onPressed: _getCurrentLocation, icon: const Icon(Icons.my_location),
                          tooltip: 'Use Current Location',),
                        IconButton(onPressed: _pickLocation, icon: const Icon(Icons.map),
                          tooltip: 'Pick on map',),
                      ],
                    ),
                  ),
                  readOnly: true,
                  onTap: _pickLocation,
                  validator: (value){
                    if(_latitude == null || _longitude == null){
                      return 'Please select a location';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                const Text('Complaint Image',
                  style: TextStyle(fontSize: 12,
                      color: AppColors.textSecondary),),

                const SizedBox(height: 8),

                if(_selectedImage != null)
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          _selectedImage!,
                          height: 200,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                          top: 8,
                          right: 8,
                          child:  CircleAvatar(
                              backgroundColor: Colors.black54,
                              child: IconButton(onPressed: (){
                                setState(() => _selectedImage= null);
                              }, icon: const Icon(Icons.close,color:Colors.white,),

                              )
                          ) )],
                  )
                else
                  Row(
                    children: [
                      Expanded(
                          child: OutlinedButton.icon(onPressed: ()=>_pickImage(ImageSource.camera),icon: const Icon(Icons.camera_alt), label: const Text('Camera'),)),
                      const SizedBox(width: 12),
                      Expanded(child: OutlinedButton.icon(onPressed: ()=> _pickImage(ImageSource.gallery), icon: const Icon(Icons.photo_library),label: const Text('Gallery'), ),),
                    ],
                  ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 50,
                  child: ElevatedButton(onPressed: _isLoading? null:_submitComplaint,
                    child: _isLoading? const CircularProgressIndicator(color: Colors.white)
                        :const Text('Submit Complaint', style: TextStyle(
                        fontSize: 16,fontWeight: FontWeight.w600),),),
                )
              ],
            ) ),
      ),
    );
  }
}
