import 'package:flutter/material.dart';
import 'package:fixpay_app/core/constants/app_colors.dart';
import 'package:fixpay_app/shared/utils/service_icons.dart';
import 'package:fixpay_app/shared/utils/validators.dart';
import 'package:provider/provider.dart';
import 'package:fixpay_app/providers/task_provider.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:fixpay_app/core/services/api_service.dart';
import 'package:fixpay_app/core/constants/api_constants.dart';

class RequestFormScreen extends StatefulWidget {
  const RequestFormScreen({super.key});
  @override
  State<RequestFormScreen> createState() => _RequestFormScreenState();
}

class _RequestFormScreenState extends State<RequestFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _budgetController = TextEditingController();
  final _locationController = TextEditingController(text: '456 Customer Ave, Apt 1A, use side gate.');
  
  List<dynamic> _categories = [];
  String? _selectedCategoryId;
  bool _isLoadingCategories = true;
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = const TimeOfDay(hour: 10, minute: 0);
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _fetchCategories();
  }

  Future<void> _fetchCategories() async {
    try {
      final api = context.read<ApiService>();
      final response = await api.get(ApiConstants.categories);
      final list = response.data['data']?['categories'] ?? response.data['categories'] ?? [];
      setState(() {
        _categories = list;
        _isLoadingCategories = false;
        if (_categories.isNotEmpty) {
          _selectedCategoryId = _categories.first['_id'];
        }
      });
    } catch (_) {
      setState(() => _isLoadingCategories = false);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _budgetController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
        });
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
    }
  }

  void _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Category is required.'), backgroundColor: AppColors.errorRed),
      );
      return;
    }

    final dateStr = "${_selectedDate.day.toString().padLeft(2, '0')}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.year}";
    final timeStr = "${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}";

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(children: [
          SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
          SizedBox(width: 12),
          Text('Posting job...'),
        ]),
      ),
    );

    final success = await context.read<TaskProvider>().createTask(
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      categoryId: _selectedCategoryId!,
      budget: double.parse(_budgetController.text.trim()),
      location: _locationController.text.trim(),
      scheduledTime: "$dateStr $timeStr",
      imagePaths: _selectedImage != null ? [_selectedImage!.path] : null,
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Job posted successfully!'), backgroundColor: AppColors.successGreen),
      );
      Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to post job. Please check all requirements.'), backgroundColor: AppColors.errorRed),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = ModalRoute.of(context)?.settings.arguments as String? ?? 'Service';

    return Scaffold(
      backgroundColor: AppColors.secondaryBeige,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 12, left: 24, right: 24, bottom: 16),
            color: AppColors.primaryGreen,
            child: Row(children: [
              IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
              const SizedBox(width: 8),
              Expanded(child: Text('$service Request', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white))),
            ]),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      const Text('New Job Details', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primaryGreen)),
                      const SizedBox(width: 8),
                      Icon(ServiceIcons.getIcon(service), size: 24, color: AppColors.accentGold),
                    ]),
                    const SizedBox(height: 8),
                    const Text("Tell us when, where, and what needs fixing.", style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                    const SizedBox(height: 24),
                     const Text('Category (Required)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primaryGreen)),
                     const SizedBox(height: 4),
                     _isLoadingCategories
                         ? const Center(child: Padding(padding: EdgeInsets.all(8.0), child: CircularProgressIndicator(color: AppColors.primaryGreen)))
                         : DropdownButtonFormField<String>(
                             value: _selectedCategoryId,
                             items: _categories.map<DropdownMenuItem<String>>((c) {
                               return DropdownMenuItem<String>(
                                 value: c['_id'],
                                 child: Text(c['name'].toString().toUpperCase()),
                               );
                             }).toList(),
                             onChanged: (val) => setState(() => _selectedCategoryId = val),
                             decoration: const InputDecoration(hintText: 'Select Category'),
                             validator: (v) => v == null ? 'Please select a category' : null,
                           ),
                     const SizedBox(height: 16),
                     const Text('Title of Job (Required)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primaryGreen)),
                     const SizedBox(height: 4),
                     TextFormField(
                       controller: _titleController,
                       decoration: const InputDecoration(hintText: 'e.g. Repair kitchen ceiling leak'),
                       validator: (v) {
                         final err = Validators.validateRequired(v, 'Title');
                         if (err != null) return err;
                         if (v!.length < 5) return 'Title must be at least 5 characters.';
                         return null;
                       },
                     ),
                     const SizedBox(height: 16),
                    // Date & Time
                    Row(children: [
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('Date (Required)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primaryGreen)),
                        const SizedBox(height: 4),
                        GestureDetector(
                          onTap: () async {
                            final d = await showDatePicker(context: context, initialDate: _selectedDate, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 365)));
                            if (d != null) setState(() => _selectedDate = d);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            decoration: BoxDecoration(border: Border.all(color: AppColors.cardBorder), borderRadius: BorderRadius.circular(12), color: Colors.white),
                            child: Text('${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}', style: const TextStyle(fontSize: 16)),
                          ),
                        ),
                      ])),
                      const SizedBox(width: 16),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('Time (Required)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primaryGreen)),
                        const SizedBox(height: 4),
                        GestureDetector(
                          onTap: () async {
                            final t = await showTimePicker(context: context, initialTime: _selectedTime);
                            if (t != null) setState(() => _selectedTime = t);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            decoration: BoxDecoration(border: Border.all(color: AppColors.cardBorder), borderRadius: BorderRadius.circular(12), color: Colors.white),
                            child: Text(_selectedTime.format(context), style: const TextStyle(fontSize: 16)),
                          ),
                        ),
                      ])),
                    ]),
                    const SizedBox(height: 16),
                    // Budget
                    const Text('Proposed Budget (Required)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primaryGreen)),
                    const SizedBox(height: 4),
                    TextFormField(
                      controller: _budgetController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(hintText: 'Max budget (e.g., 150)'),
                      validator: Validators.validateBudget,
                    ),
                    const SizedBox(height: 16),
                    // Description
                    const Text('Description of Job (Required)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primaryGreen)),
                    const SizedBox(height: 4),
                    TextFormField(
                      controller: _descController,
                      maxLines: 3,
                      decoration: const InputDecoration(hintText: 'Describe the issue in detail...'),
                      validator: (v) => Validators.validateRequired(v, 'Description'),
                    ),
                    const SizedBox(height: 16),
                    // Photo Upload
                    const Text('Photo Reference (Optional)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primaryGreen)),
                    const SizedBox(height: 4),
                    _selectedImage != null
                        ? Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.primaryGreen, width: 2), color: AppColors.secondaryBeige),
                            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                              Row(children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.file(_selectedImage!, width: 40, height: 40, fit: BoxFit.cover),
                                ),
                                const SizedBox(width: 8),
                                const Text('Photo Attached', style: TextStyle(fontWeight: FontWeight.w500, color: AppColors.primaryGreen)),
                              ]),
                              GestureDetector(
                                onTap: () => setState(() => _selectedImage = null),
                                child: Container(padding: const EdgeInsets.all(4), decoration: const BoxDecoration(color: AppColors.errorRed, shape: BoxShape.circle), child: const Icon(Icons.delete, size: 16, color: Colors.white)),
                              ),
                            ]),
                          )
                        : GestureDetector(
                            onTap: _pickImage,
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(color: AppColors.accentGold, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.cardBorder)),
                              child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.camera_alt, color: AppColors.primaryGreen), SizedBox(width: 8), Text('Add Photo of Job Site', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.primaryGreen))]),
                            ),
                          ),
                    const SizedBox(height: 16),
                    // Location
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      const Text('Detailed Location (Required)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primaryGreen)),
                      GestureDetector(
                        onTap: () {},
                        child: const Row(children: [Icon(Icons.location_on, size: 14, color: AppColors.primaryGreen), SizedBox(width: 2), Text('Pin on Map', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primaryGreen))]),
                      ),
                    ]),
                    const SizedBox(height: 4),
                    TextFormField(
                      controller: _locationController,
                      maxLines: 2,
                      decoration: const InputDecoration(hintText: 'Full address, apt number, gate code...'),
                      validator: (v) => Validators.validateRequired(v, 'Location'),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity, height: 52,
                      child: ElevatedButton(
                        onPressed: _handleSubmit,
                        child: const Text('Post Job & Find Worker', style: TextStyle(fontSize: 18)),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
