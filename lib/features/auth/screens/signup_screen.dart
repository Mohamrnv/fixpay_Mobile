import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fixpay_app/core/constants/app_colors.dart';
import 'package:fixpay_app/providers/auth_provider.dart';
import 'package:fixpay_app/shared/utils/validators.dart';
import 'package:fixpay_app/core/services/api_service.dart';
import 'package:fixpay_app/core/constants/api_constants.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _ssnController = TextEditingController();
  final _bioController = TextEditingController();
  final _dobController = TextEditingController(text: '15-08-1995'); // default
  int _genderValue = 0; // 0 = Male, 1 = Female
  bool _pfpUploaded = false;
  
  List<dynamic> _categories = [];
  String? _selectedCategoryId;
  bool _isLoadingCategories = true;
  String? _categoryLoadError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchCategories();
    });
  }

  Future<void> _fetchCategories() async {
    setState(() {
      _isLoadingCategories = true;
      _categoryLoadError = null;
    });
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
    } catch (e) {
      debugPrint('Failed to fetch categories on signup: $e');
      setState(() {
        _categoryLoadError = e.toString();
        _isLoadingCategories = false;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _ssnController.dispose();
    _bioController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  void _handleSignup() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();

    if (auth.role == 'worker' && !_pfpUploaded) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile picture is mandatory for workers.'),
            backgroundColor: AppColors.errorRed),
      );
      return;
    }

    String rawPhone = _phoneController.text.trim();
    if (rawPhone.startsWith('0')) {
      rawPhone = rawPhone.substring(1);
    }
    final formattedPhone = '+20$rawPhone';

    final nameParts = _nameController.text.trim().split(' ');
    final firstName = nameParts.isNotEmpty ? nameParts.first : 'User';
    final lastName = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : 'Name';
    
    if (auth.role == 'worker' && _selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Specialty Category is required for workers.'),
            backgroundColor: AppColors.errorRed),
      );
      return;
    }

    final success = await auth.register(
      firstName: firstName,
      lastName: lastName,
      userName: _usernameController.text.trim(),
      email: _emailController.text.trim(),
      phone: formattedPhone,
      password: _passwordController.text,
      confirmPassword: _confirmController.text,
      dateOfBirth: _dobController.text.trim(),
      gender: _genderValue,
      ssn: _ssnController.text.trim(),
      categoryId: auth.role == 'worker' ? _selectedCategoryId : null,
    );

    if (!mounted) return;
    if (success) {
      final pendingScreen = auth.role == 'worker' ? '/worker-category-select' : '/home';
      Navigator.pushNamed(context, '/otp', arguments: {
        'pendingScreen': pendingScreen,
        'type': 'signup',
      });
    } else if (auth.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.error!), backgroundColor: AppColors.errorRed),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.secondaryBeige,
      body: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 16,
              left: 24, right: 24, bottom: 24,
            ),
            color: AppColors.primaryGreen,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                RichText(
                  text: const TextSpan(
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                    children: [
                      TextSpan(text: 'FIX', style: TextStyle(color: Colors.white)),
                      TextSpan(text: 'PAY', style: TextStyle(color: AppColors.accentGold)),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Create Account',
                        style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.primaryGreen)),
                    const SizedBox(height: 8),
                    const Text('Join FixPay today',
                        style: TextStyle(fontSize: 20, color: AppColors.primaryGreen)),
                    const SizedBox(height: 24),
                    // Role Selection
                    const Text('I am a:', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.primaryGreen)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => auth.setRole('worker'),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              decoration: BoxDecoration(
                                color: auth.role == 'worker' ? AppColors.primaryGreen : AppColors.accentGold,
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.build, size: 20,
                                      color: auth.role == 'worker' ? Colors.white : AppColors.primaryGreen),
                                  const SizedBox(width: 8),
                                  Text('Worker',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: auth.role == 'worker' ? Colors.white : AppColors.primaryGreen,
                                      )),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => auth.setRole('customer'),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              decoration: BoxDecoration(
                                color: auth.role == 'customer' ? AppColors.primaryGreen : AppColors.accentGold,
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.person, size: 20,
                                      color: auth.role == 'customer' ? Colors.white : AppColors.primaryGreen),
                                  const SizedBox(width: 8),
                                  Text('Customer',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: auth.role == 'customer' ? Colors.white : AppColors.primaryGreen,
                                      )),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(hintText: 'Full Name'),
                      validator: Validators.validateFullName,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _usernameController,
                      decoration: const InputDecoration(hintText: 'Username (alphanumeric & underscore)'),
                      validator: (v) {
                        final err = Validators.validateRequired(v, 'Username');
                        if (err != null) return err;
                        if (v!.length < 5 || v.length > 32) return 'Must be between 5 and 32 characters.';
                        if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(v)) {
                          return 'Letters, numbers, and underscores only.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _dobController,
                      readOnly: true,
                      decoration: const InputDecoration(
                        hintText: 'Select Date of Birth',
                        suffixIcon: Icon(Icons.calendar_today, color: AppColors.primaryGreen),
                      ),
                      onTap: () async {
                        final now = DateTime.now();
                        // Enforce minimum 18 years old default selection area (e.g. 2008 or earlier)
                        final initialYear = now.year - 18;
                        final date = await showDatePicker(
                          context: context,
                          initialDate: DateTime(initialYear, now.month, now.day),
                          firstDate: DateTime(1930),
                          lastDate: DateTime(initialYear, now.month, now.day),
                        );
                        if (date != null) {
                          final dayStr = date.day.toString().padLeft(2, '0');
                          final monthStr = date.month.toString().padLeft(2, '0');
                          _dobController.text = '$dayStr-$monthStr-${date.year}';
                        }
                      },
                      validator: (v) {
                        return Validators.validateRequired(v, 'Date of birth');
                      },
                    ),
                    const SizedBox(height: 16),
                    const Text('Gender', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.primaryGreen)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text('Male')),
                            selected: _genderValue == 0,
                            selectedColor: AppColors.primaryGreen,
                            backgroundColor: AppColors.accentGold,
                            labelStyle: TextStyle(color: _genderValue == 0 ? Colors.white : AppColors.primaryGreen, fontWeight: FontWeight.bold),
                            onSelected: (selected) {
                              if (selected) setState(() => _genderValue = 0);
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text('Female')),
                            selected: _genderValue == 1,
                            selectedColor: AppColors.primaryGreen,
                            backgroundColor: AppColors.accentGold,
                            labelStyle: TextStyle(color: _genderValue == 1 ? Colors.white : AppColors.primaryGreen, fontWeight: FontWeight.bold),
                            onSelected: (selected) {
                              if (selected) setState(() => _genderValue = 1);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(hintText: 'Email Address'),
                      validator: Validators.validateEmail,
                    ),
                    const SizedBox(height: 16),
                    // Phone with +20 prefix
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                            decoration: const BoxDecoration(
                              color: AppColors.darkerBeige,
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(16),
                                bottomLeft: Radius.circular(16),
                              ),
                            ),
                            child: const Text('🇪🇬 +20',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.primaryGreen)),
                          ),
                          Expanded(
                            child: TextFormField(
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(
                                hintText: 'Phone Number',
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(horizontal: 16),
                              ),
                              validator: Validators.validatePhone,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(hintText: 'Password'),
                      validator: Validators.validatePassword,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _confirmController,
                      obscureText: true,
                      decoration: const InputDecoration(hintText: 'Confirm Password'),
                      validator: (v) => Validators.validateConfirmPassword(v, _passwordController.text),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _ssnController,
                      keyboardType: TextInputType.number,
                      maxLength: 14,
                      decoration: const InputDecoration(hintText: '14-digit National ID', counterText: ''),
                      validator: Validators.validateSSN,
                    ),
                    // Worker-specific fields
                    if (auth.role == 'worker') ...[
                      const SizedBox(height: 16),
                      const Text('Specialty Category (Required)',
                          style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.primaryGreen)),
                      const SizedBox(height: 8),
                      _isLoadingCategories
                          ? const Center(child: Padding(padding: EdgeInsets.all(8.0), child: CircularProgressIndicator(color: AppColors.primaryGreen)))
                          : _categoryLoadError != null
                              ? Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Error: $_categoryLoadError', style: const TextStyle(color: AppColors.errorRed, fontSize: 13)),
                                    const SizedBox(height: 8),
                                    ElevatedButton(
                                      onPressed: _fetchCategories,
                                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryGreen),
                                      child: const Text('Retry Fetching Categories'),
                                    ),
                                  ],
                                )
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
                      const Text('Profile Picture (Mandatory)',
                          style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.primaryGreen)),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () => setState(() => _pfpUploaded = true),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: _pfpUploaded ? AppColors.successGreen : AppColors.errorRed,
                              width: 2,
                            ),
                            color: _pfpUploaded ? const Color(0xFFE8F5E9) : const Color(0xFFFFEBEE),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(_pfpUploaded ? Icons.check : Icons.upload,
                                  color: _pfpUploaded ? AppColors.successGreen : AppColors.errorRed),
                              const SizedBox(width: 8),
                              Text(_pfpUploaded ? 'Photo Uploaded' : 'Upload Profile Photo',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: _pfpUploaded ? AppColors.successGreen : AppColors.errorRed,
                                  )),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _bioController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          hintText: 'Short Bio (Optional)',
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: auth.isLoading ? null : _handleSignup,
                        child: auth.isLoading
                            ? const SizedBox(width: 20, height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : const Text('Continue'),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('Already have an account? ', style: TextStyle(color: AppColors.primaryGreen)),
                          GestureDetector(
                            onTap: () => Navigator.pushReplacementNamed(context, '/login'),
                            child: const Text('Log in',
                                style: TextStyle(color: AppColors.primaryGreen, fontWeight: FontWeight.bold)),
                          ),
                        ],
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
