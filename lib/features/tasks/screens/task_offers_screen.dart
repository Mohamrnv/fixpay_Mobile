import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fixpay_app/core/constants/app_colors.dart';
import 'package:fixpay_app/providers/task_provider.dart';
import 'package:fixpay_app/core/models/task_models.dart';

/// Screen shown to the customer to view offers on a specific task and accept/counter them.
class TaskOffersScreen extends StatefulWidget {
  const TaskOffersScreen({super.key});
  @override
  State<TaskOffersScreen> createState() => _TaskOffersScreenState();
}

class _TaskOffersScreenState extends State<TaskOffersScreen> {
  bool _loading = true;
  String? _error;
  String? _taskId;
  String? _taskTitle;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Map) {
        _taskId = args['taskId']?.toString();
        _taskTitle = args['taskTitle']?.toString() ?? 'Task Offers';
      }
      // Try to use selectedTask if no args
      _taskId ??= context.read<TaskProvider>().selectedTask?.id;
      _taskTitle ??= context.read<TaskProvider>().selectedTask?.title ?? 'Offers';
      if (_taskId != null) {
        _load();
      } else {
        setState(() {
          _loading = false;
          _error = 'No task selected.';
        });
      }
    });
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    await context.read<TaskProvider>().fetchTaskOffers(_taskId!);
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _accept(String offerId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Accept Offer', style: TextStyle(color: AppColors.primaryGreen)),
        content: const Text('Are you sure you want to accept this offer? All other offers will be declined.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Accept')),
        ],
      ),
    );
    if (confirmed != true) return;

    final success = await context.read<TaskProvider>().acceptOffer(offerId);
    if (!mounted) return;
    if (success) {
      // Refresh the customer tasks list so the assigned status and Chat button appear
      context.read<TaskProvider>().fetchCustomerTasks();
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Offer accepted! Worker assigned.'), backgroundColor: AppColors.successGreen),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to accept offer. Try again.'), backgroundColor: AppColors.errorRed),
      );
    }
  }

  String _workerInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name.isNotEmpty ? name[0].toUpperCase() : 'W';
  }

  @override
  Widget build(BuildContext context) {
    final offers = context.watch<TaskProvider>().taskOffers;

    return Scaffold(
      backgroundColor: AppColors.secondaryBeige,
      body: Column(children: [
        // Header
        Container(
          width: double.infinity,
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + 12,
            left: 8, right: 24, bottom: 16,
          ),
          color: AppColors.primaryGreen,
          child: Row(children: [
            IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Worker Offers', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                if (_taskTitle != null)
                  Text(_taskTitle!, style: const TextStyle(color: Color(0xFFA5D6A7), fontSize: 13), overflow: TextOverflow.ellipsis),
              ]),
            ),
            IconButton(
              icon: const Icon(Icons.refresh, color: Colors.white),
              onPressed: _load,
            ),
          ]),
        ),

        // Body
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator(color: AppColors.primaryGreen))
              : _error != null
                  ? Center(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Text(_error!, style: const TextStyle(color: AppColors.textSecondary)),
                        const SizedBox(height: 12),
                        ElevatedButton(onPressed: _load, child: const Text('Retry')),
                      ]),
                    )
                  : offers.isEmpty
                      ? Center(
                          child: Column(mainAxisSize: MainAxisSize.min, children: [
                            Icon(Icons.inbox_outlined, size: 64, color: AppColors.primaryGreen.withValues(alpha: 0.4)),
                            const SizedBox(height: 16),
                            const Text('No offers yet.', style: TextStyle(fontSize: 18, color: AppColors.primaryGreen, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 8),
                            const Text('Workers will send offers once they see your task.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary)),
                          ]),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(20),
                          itemCount: offers.length,
                          itemBuilder: (context, index) {
                            final offer = offers[index];
                            final name = offer.workerName ?? 'Worker';
                            final initials = _workerInitials(name);
                            final isPending = offer.status.toLowerCase() == 'pending';

                            return Container(
                              margin: const EdgeInsets.only(bottom: 14),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isPending ? AppColors.primaryGreen : AppColors.cardBorder,
                                  width: isPending ? 1.5 : 1,
                                ),
                                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6, offset: const Offset(0, 2))],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Worker info row
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(children: [
                                        Container(
                                          width: 44, height: 44,
                                          decoration: BoxDecoration(color: AppColors.accentGold, shape: BoxShape.circle),
                                          child: Center(child: Text(initials, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryGreen, fontSize: 16))),
                                        ),
                                        const SizedBox(width: 12),
                                        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                          Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primaryGreen)),
                                          Row(children: [
                                            const Icon(Icons.star, size: 14, color: AppColors.accentGold),
                                            Text(
                                              offer.workerRating != null
                                                  ? ' ${offer.workerRating!.toStringAsFixed(1)}'
                                                  : ' New',
                                              style: const TextStyle(fontSize: 12, color: AppColors.accentGold),
                                            ),
                                          ]),
                                        ]),
                                      ]),
                                      // Status badge
                                      _OfferStatusBadge(status: offer.status),
                                    ],
                                  ),
                                  const Divider(height: 20, color: AppColors.secondaryBeige),

                                  // Price
                                  Row(children: [
                                    const Icon(Icons.attach_money, size: 20, color: AppColors.successGreen),
                                    Text(
                                      '${offer.price.toInt()} EGP',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: AppColors.successGreen),
                                    ),
                                    if (offer.estimatedTime != null) ...[
                                      const SizedBox(width: 16),
                                      const Icon(Icons.access_time, size: 16, color: AppColors.textSecondary),
                                      const SizedBox(width: 4),
                                      Text('~${offer.estimatedTime} min away', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                                    ],
                                  ]),

                                  // Worker message
                                  if (offer.message != null && offer.message!.isNotEmpty) ...[
                                    const SizedBox(height: 10),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: AppColors.secondaryBeige,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                        const Text('Worker says:', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                                        const SizedBox(height: 4),
                                        Text(offer.message!, style: const TextStyle(fontSize: 14, color: AppColors.primaryGreen)),
                                      ]),
                                    ),
                                  ],

                                  // Action buttons (only for pending offers)
                                  if (isPending) ...[
                                    const SizedBox(height: 14),
                                    Row(children: [
                                      Expanded(
                                        child: OutlinedButton(
                                          onPressed: () => _showCounterModal(context, offer),
                                          style: OutlinedButton.styleFrom(
                                            side: const BorderSide(color: AppColors.primaryGreen),
                                            foregroundColor: AppColors.primaryGreen,
                                            padding: EdgeInsets.zero,
                                            minimumSize: const Size(0, 40),
                                          ),
                                          child: const Text('Counter'),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: ElevatedButton.icon(
                                          onPressed: () => Navigator.pushNamed(context, '/chat', arguments: {
                                            'userId': offer.workerId,
                                            'userName': name,
                                          }),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.primaryGreen,
                                            padding: EdgeInsets.zero,
                                            minimumSize: const Size(0, 40),
                                          ),
                                          icon: const Icon(Icons.chat, size: 16),
                                          label: const Text('Message'),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: ElevatedButton(
                                          onPressed: () => _accept(offer.id),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.successGreen,
                                            padding: EdgeInsets.zero,
                                            minimumSize: const Size(0, 40),
                                          ),
                                          child: const Text('Accept'),
                                        ),
                                      ),
                                    ]),
                                  ] else ...[
                                    const SizedBox(height: 14),
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        onPressed: () => Navigator.pushNamed(context, '/chat', arguments: {
                                          'userId': offer.workerId,
                                          'userName': name,
                                        }),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.primaryGreen,
                                          minimumSize: const Size(0, 40),
                                        ),
                                        icon: const Icon(Icons.chat, size: 18),
                                        label: const Text('Message Worker'),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          },
                        ),
        ),
      ]),
    );
  }

  void _showCounterModal(BuildContext context, OfferModel offer) {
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
              Text("Worker's price: \$${offer.price.toInt()}", style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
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
                    onPressed: () async {
                      final price = double.tryParse(priceController.text.trim());
                      if (price == null || price <= 0) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a valid price')));
                        return;
                      }
                      Navigator.pop(ctx);
                      final success = await context.read<TaskProvider>().counterOffer(
                        offer.id,
                        price,
                        message: messageController.text.trim(),
                      );
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(success ? 'Counter offer sent!' : 'Failed to send counter.'),
                          backgroundColor: success ? AppColors.successGreen : AppColors.errorRed,
                        ));
                        if (success) _load();
                      }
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

class _OfferStatusBadge extends StatelessWidget {
  final String status;
  const _OfferStatusBadge({required this.status});

  Color get _bg => switch (status.toLowerCase()) {
        'accepted' => const Color(0xFFE8F5E9),
        'rejected' => const Color(0xFFFFEBEE),
        'countered' => const Color(0xFFFFF8E1),
        _ => const Color(0xFFE3F2FD),
      };

  Color get _fg => switch (status.toLowerCase()) {
        'accepted' => AppColors.successGreen,
        'rejected' => AppColors.errorRed,
        'countered' => const Color(0xFFE65100),
        _ => const Color(0xFF1565C0),
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: _bg, borderRadius: BorderRadius.circular(12), border: Border.all(color: _fg.withValues(alpha: 0.4))),
      child: Text(
        '${status[0].toUpperCase()}${status.substring(1)}',
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _fg),
      ),
    );
  }
}
