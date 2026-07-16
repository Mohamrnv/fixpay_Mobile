import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fixpay_app/core/constants/app_colors.dart';
import 'package:fixpay_app/providers/task_provider.dart';
import 'package:fixpay_app/core/models/task_models.dart';
import 'package:fixpay_app/shared/utils/service_icons.dart';

class WorkerTaskDetailsScreen extends StatefulWidget {
  const WorkerTaskDetailsScreen({super.key});
  @override
  State<WorkerTaskDetailsScreen> createState() =>
      _WorkerTaskDetailsScreenState();
}

class _WorkerTaskDetailsScreenState extends State<WorkerTaskDetailsScreen> {
  String _taskStatus = 'open';
  Map<String, dynamic>? _customerProfile;
  bool _loadingCustomer = false;
  OfferModel? _myOffer;
  bool _loadingOffer = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final task = context.read<TaskProvider>().selectedTask;
      if (task != null) {
        setState(() => _taskStatus = task.status.toLowerCase());
        _loadCustomerProfile(task);
        _loadMyOffer(task.id);
      }
    });
  }

  Future<void> _loadMyOffer(String taskId) async {
    setState(() => _loadingOffer = true);
    final offer = await context.read<TaskProvider>().fetchMyOfferForTask(taskId);
    if (mounted) {
      setState(() {
        _myOffer = offer;
        _loadingOffer = false;
        if (offer != null) {
          _taskStatus = offer.status.toLowerCase();
        }
      });
    }
  }

  Future<void> _loadCustomerProfile(TaskModel task) async {
    final custId = task.customerId;
    if (custId == null || custId.isEmpty) return;
    setState(() => _loadingCustomer = true);
    final profile = await context.read<TaskProvider>().fetchUserById(custId);
    if (mounted) {
      setState(() {
        _customerProfile = profile;
        _loadingCustomer = false;
      });
    }
  }

  Future<void> _submitOffer(double price, String message) async {
    final task = context.read<TaskProvider>().selectedTask;
    if (task == null) return;
    final error = await context.read<TaskProvider>().submitOffer(
      task.id,
      price,
      message: message,
    );
    if (!mounted) return;
    if (error == null) {
      setState(() => _taskStatus = 'offered');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Offer submitted successfully!'),
          backgroundColor: AppColors.successGreen,
        ),
      );
    } else {
      // If the backend says they already submitted an offer, gracefully handle it
      if (error.toLowerCase().contains('already submitted')) {
        setState(() => _taskStatus = 'offered');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error),
            backgroundColor: AppColors.errorRed,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  // Safely extract name from profile (name may be a Map or a String)
  String _extractName(Map<String, dynamic> profile) {
    final nameRaw = profile['name'];
    if (nameRaw is Map) {
      final first = nameRaw['first'] ?? '';
      final last = nameRaw['last'] ?? '';
      return '$first $last'.trim();
    }
    if (nameRaw is String && nameRaw.isNotEmpty) return nameRaw;
    return profile['userName']?.toString() ?? 'Customer';
  }

  String _getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts[0].isNotEmpty ? parts[0][0].toUpperCase() : 'C';
  }

  @override
  Widget build(BuildContext context) {
    final task = context.watch<TaskProvider>().selectedTask;
    if (task == null) {
      return const Scaffold(body: Center(child: Text('No task selected')));
    }

    // Customer info — prefer fetched full profile, fall back to task's embedded data
    final custName = _customerProfile != null
        ? _extractName(_customerProfile!)
        : task.customerName ?? 'Customer';
    final custPhone = _customerProfile?['phoneNumber']?.toString();
    final custRating = _customerProfile?['rating'] != null
        ? (_customerProfile!['rating'] as num).toDouble()
        : null;
    final initials = _getInitials(custName);

    return Scaffold(
      backgroundColor: AppColors.secondaryBeige,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 12,
              left: 24,
              right: 24,
              bottom: 16,
            ),
            color: AppColors.primaryGreen,
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Task Details',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Task Info Card ──────────────────────────────────
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.cardBorder),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: AppColors.accentGold,
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: Icon(
                                ServiceIcons.getIcon(task.service),
                                size: 24,
                                color: AppColors.primaryGreen,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    task.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
                                      color: AppColors.primaryGreen,
                                    ),
                                  ),
                                  Text(
                                    task.service,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                      color: AppColors.primaryGreen,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 24, color: AppColors.secondaryBeige),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.attach_money,
                                    size: 20, color: AppColors.successGreen),
                                Text(
                                  '${task.budget.toInt()}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 24,
                                    color: AppColors.successGreen,
                                  ),
                                ),
                              ],
                            ),
                            _StatusBadge(status: _taskStatus),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Job Description',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: AppColors.primaryGreen,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          task.description,
                          style: const TextStyle(
                              fontSize: 14, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Location & Timing',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: AppColors.primaryGreen,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(children: [
                          const Icon(Icons.location_on,
                              size: 16, color: AppColors.errorRed),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(task.location,
                                style: const TextStyle(
                                    fontSize: 14,
                                    color: AppColors.textSecondary)),
                          ),
                        ]),
                        const SizedBox(height: 4),
                        Row(children: [
                          const Icon(Icons.calendar_today,
                              size: 16, color: Colors.blue),
                          const SizedBox(width: 8),
                          Text(
                            'Requested: ${task.time ?? 'N/A'}',
                            style: const TextStyle(
                                fontSize: 14, color: AppColors.textSecondary),
                          ),
                        ]),
                        const SizedBox(height: 4),
                        Row(children: [
                          const Icon(Icons.access_time,
                              size: 16, color: Colors.blue),
                          const SizedBox(width: 8),
                          Text(
                            'Posted ${task.posted ?? 'recently'}',
                            style: const TextStyle(
                                fontSize: 14, color: AppColors.textSecondary),
                          ),
                        ]),
                        if (task.images.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          const Text(
                            'Task Photos',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: AppColors.primaryGreen,
                            ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 100,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: task.images.length,
                              itemBuilder: (context, index) {
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8.0),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.network(
                                      task.images[index],
                                      width: 100,
                                      height: 100,
                                      fit: BoxFit.cover,
                                      errorBuilder: (ctx, err, stack) =>
                                          Container(
                                            width: 100,
                                            height: 100,
                                            color: Colors.grey[300],
                                            child: const Icon(Icons.image_not_supported, color: Colors.grey),
                                          ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ── Customer Information Card ───────────────────────
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.cardBorder),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: _loadingCustomer
                        ? const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: AppColors.primaryGreen,
                                strokeWidth: 2,
                              ),
                            ),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Customer Information',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: AppColors.primaryGreen,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(children: [
                                    // Avatar circle with initials
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: AppColors.accentGold,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Center(
                                        child: Text(
                                          initials,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.primaryGreen,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // Real customer name
                                        Text(
                                          custName,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.primaryGreen,
                                          ),
                                        ),
                                        // Real rating or N/A
                                        Row(children: [
                                          const Icon(Icons.star,
                                              size: 14,
                                              color: AppColors.accentGold),
                                          Text(
                                            custRating != null
                                                ? ' ${custRating.toStringAsFixed(1)} Rating'
                                                : ' No rating yet',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors.accentGold,
                                            ),
                                          ),
                                        ]),
                                      ],
                                    ),
                                  ]),
                                  // Message button
                                  ElevatedButton.icon(
                                    onPressed: task.customerId != null
                                        ? () => Navigator.pushNamed(
                                            context, '/chat',
                                            arguments: {
                                              'userId': task.customerId,
                                              'userName': custName,
                                            })
                                        : null,
                                    icon: const Icon(
                                        Icons.chat_bubble_outline,
                                        size: 16),
                                    label: const Text('Message'),
                                    style: ElevatedButton.styleFrom(
                                      minimumSize: const Size(0, 36),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              // Real phone number
                              Row(children: [
                                const Icon(Icons.phone,
                                    size: 16, color: AppColors.primaryGreen),
                                const SizedBox(width: 8),
                                Text(
                                  custPhone ?? 'Phone not available',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: AppColors.primaryGreen,
                                  ),
                                ),
                              ]),
                            ],
                          ),
                  ),

                  const SizedBox(height: 24),

                  // ── Action Buttons ──────────────────────────────────
                  if (_taskStatus == 'open') ...[
                    const Text(
                      'Your Action',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: AppColors.primaryGreen,
                      ),
                    ),
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: ElevatedButton(
                              onPressed: () => _showSubmitOfferModal(context, task.budget),
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryGreen),
                              child: const Text('Custom Offer'),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: ElevatedButton(
                              onPressed: () => _submitOffer(task.budget, "I am ready to start working on your task at your requested budget!"),
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.successGreen),
                              child: Text('Accept (\$${task.budget.toInt()})'),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                              color: AppColors.errorRed, width: 2),
                          foregroundColor: AppColors.errorRed,
                        ),
                        child: const Text('Decline Job'),
                      ),
                    ),
                  ] else if (_taskStatus == 'offered' || _taskStatus == 'pending') ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF8E1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.accentGold),
                      ),
                      child: Row(children: [
                        const Icon(Icons.hourglass_top, color: AppColors.accentGold),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Your offer has been submitted. Waiting for customer response.',
                            style: TextStyle(color: AppColors.primaryGreen, fontWeight: FontWeight.w500),
                          ),
                        ),
                      ]),
                    ),
                  ] else if (_taskStatus == 'countered' && _myOffer != null) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.primaryGreen),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Customer sent a counter offer:',
                            style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryGreen),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.attach_money, color: AppColors.successGreen),
                              Text(
                                '${_myOffer!.price.toInt()} EGP',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.successGreen),
                              ),
                            ],
                          ),
                          if (_myOffer!.message != null && _myOffer!.message!.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text('"${_myOffer!.message!}"', style: const TextStyle(fontStyle: FontStyle.italic, color: AppColors.textSecondary)),
                          ],
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () => _showRespondModal(context, _myOffer!),
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: AppColors.primaryGreen),
                                    foregroundColor: AppColors.primaryGreen,
                                  ),
                                  child: const Text('Counter'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () => _respondToCounter(_myOffer!.price, "I accept your counter offer!"),
                                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.successGreen),
                                  child: const Text('Accept'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    const Text(
                      'Update Status',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: AppColors.primaryGreen,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(children: [
                      _StatusBtn(
                        label: 'Accepted',
                        isActive: _taskStatus == 'assigned',
                        onTap: () => setState(() => _taskStatus = 'assigned'),
                      ),
                      const SizedBox(width: 8),
                      _StatusBtn(
                        label: 'Start Job',
                        isActive: _taskStatus == 'in_progress',
                        onTap: () =>
                            setState(() => _taskStatus = 'in_progress'),
                      ),
                      const SizedBox(width: 8),
                      _StatusBtn(
                        label: 'Complete',
                        isActive: _taskStatus == 'completed',
                        onTap: () => setState(() => _taskStatus = 'completed'),
                      ),
                    ]),
                    const SizedBox(height: 12),
                    Center(
                      child: Text(
                        'Status: ${_taskStatus[0].toUpperCase()}${_taskStatus.substring(1)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryGreen,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSubmitOfferModal(BuildContext context, double originalBudget) {
    final priceController = TextEditingController(text: '${originalBudget.toInt()}');
    final messageController = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Submit Your Offer', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primaryGreen)),
              const SizedBox(height: 8),
              Text("Customer's budget: \$${originalBudget.toInt()}", style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
              const SizedBox(height: 16),
              const Text('Your Price (EGP)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primaryGreen)),
              const SizedBox(height: 4),
              TextField(
                controller: priceController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'Enter your price',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primaryGreen)),
                ),
              ),
              const SizedBox(height: 12),
              const Text('Message to Customer', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primaryGreen)),
              const SizedBox(height: 4),
              TextField(
                controller: messageController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Introduce yourself and explain why you are the best fit...',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primaryGreen)),
                ),
              ),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.accentGold)),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      final price = double.tryParse(priceController.text.trim());
                      final msg = messageController.text.trim();
                      if (price == null || price <= 0) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a valid price')));
                        return;
                      }
                      if (msg.length < 5) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Message must be at least 5 characters')));
                        return;
                      }
                      Navigator.pop(ctx);
                      _submitOffer(price, msg);
                    },
                    child: const Text('Submit'),
                  ),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _respondToCounter(double price, String message) async {
    if (_myOffer == null) return;
    final success = await context.read<TaskProvider>().respondToCounter(
      _myOffer!.id,
      price,
      message: message,
    );
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Response sent!'), backgroundColor: AppColors.successGreen));
      _loadMyOffer(context.read<TaskProvider>().selectedTask!.id);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to respond.'), backgroundColor: AppColors.errorRed));
    }
  }

  void _showRespondModal(BuildContext context, OfferModel offer) {
    final priceController = TextEditingController(text: '${offer.price.toInt()}');
    final messageController = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Counter Offer', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primaryGreen)),
              const SizedBox(height: 8),
              Text("Customer's price: \$${offer.price.toInt()}", style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
              const SizedBox(height: 16),
              const Text('Your Counter Price', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primaryGreen)),
              const SizedBox(height: 4),
              TextField(
                controller: priceController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'Enter your price',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              const Text('Message (optional)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primaryGreen)),
              const SizedBox(height: 4),
              TextField(
                controller: messageController,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: 'Explain your counter offer...',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.accentGold)),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      final price = double.tryParse(priceController.text.trim());
                      if (price == null || price <= 0) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a valid price')));
                        return;
                      }
                      Navigator.pop(ctx);
                      _respondToCounter(price, messageController.text.trim());
                    },
                    child: const Text('Send'),
                  ),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Widgets ────────────────────────────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  Color get _color => switch (status.toLowerCase()) {
        'assigned' || 'accepted' => AppColors.successGreen,
        'completed' => Colors.blue,
        'cancelled' || 'canceled' => AppColors.errorRed,
        _ => Colors.grey.shade600,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: _color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '${status[0].toUpperCase()}${status.substring(1)}',
        style: const TextStyle(
            color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _StatusBtn extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  const _StatusBtn({
    required this.label,
    required this.isActive,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isActive ? AppColors.primaryGreen : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isActive ? AppColors.primaryGreen : Colors.grey.shade300,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isActive ? Colors.white : Colors.grey.shade600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
