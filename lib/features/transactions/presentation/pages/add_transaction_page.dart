import 'package:coinkeeper/core/database/providers.dart';
import 'package:coinkeeper/core/theme/app_text_styles.dart';
import 'package:coinkeeper/features/transactions/domain/entities/transaction.dart';
import 'package:coinkeeper/features/transactions/domain/usecases/add_transaction_usecase.dart';
import 'package:coinkeeper/features/transactions/domain/usecases/update_transaction_usecase.dart';
import 'package:coinkeeper/features/transactions/presentation/notifiers/add_transaction_notifier.dart';
import 'package:coinkeeper/features/transactions/presentation/widgets/custom_amount_input.dart';
import 'package:coinkeeper/features/transactions/presentation/widgets/enhanced_category_selector.dart';
import 'package:coinkeeper/features/transactions/presentation/widgets/enhanced_date_picker.dart';
import 'package:coinkeeper/features/transactions/presentation/widgets/enhanced_tags_selector.dart';
import 'package:coinkeeper/features/transactions/presentation/widgets/enhanced_payment_method_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AddTransactionPage extends ConsumerStatefulWidget {
  const AddTransactionPage({super.key, this.editing});

  final TransactionEntity? editing;

  @override
  ConsumerState<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends ConsumerState<AddTransactionPage>
    with TickerProviderStateMixin {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  int? _selectedCategoryId;
  bool _isExpense = true;
  String? _selectedPaymentMethod;
  List<String> _selectedTags = [];
  bool _isRecurring = false;
  double? _amount;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // Payment methods
  static const List<String> _paymentMethods = [
    'Tiền mặt',
    'Thẻ tín dụng',
    'Thẻ ghi nợ',
    'Chuyển khoản',
    'Ví điện tử',
    'Khác',
  ];

  @override
  void initState() {
    super.initState();
    _setupAnimations();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.2, 1.0, curve: Curves.easeOutCubic),
    ));

    _animationController.forward();
  }

  void _prefillFormIfEditing() {
    if (widget.editing != null) {
      final e = widget.editing!;
      _titleController.text = e.title;
      _amount = e.amount;
      _descriptionController.text = e.description ?? '';
      _locationController.text = e.location ?? '';
      _isExpense = e.isExpense;
      _selectedDate = e.date;
      _selectedCategoryId = e.category.id;
      _selectedPaymentMethod = e.paymentMethod ?? _paymentMethods.first;
      _selectedTags = e.tags ?? [];
      _isRecurring = e.isRecurring;
    } else {
      _selectedPaymentMethod = _paymentMethods.first;
    }
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: AppTextStyles.sectionTitle(context).copyWith(
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }



  @override
  void dispose() {
    _animationController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final addState = ref.watch(addTransactionNotifierProvider);
    final categoryDao = ref.watch(categoryDaoProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.editing == null ? 'Thêm giao dịch' : 'Sửa giao dịch',
          style: AppTextStyles.appBarTitle(context),
        ),
        elevation: 0,
      ),
      body: FutureBuilder(
        future: categoryDao.getAllCategories(),
        builder: (context, snapshot) {
          final categories = snapshot.data ?? [];

          // Initialize form data
          if (widget.editing != null && _titleController.text.isEmpty) {
            _prefillFormIfEditing();
          } else if (widget.editing == null) {
            _selectedCategoryId ??= categories.isNotEmpty ? categories.first.id : null;
            _selectedPaymentMethod ??= _paymentMethods.first;
          }

          return AnimatedBuilder(
            animation: _fadeAnimation,
            builder: (context, child) {
              return FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: Form(
                    key: _formKey,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final isTablet = constraints.maxWidth > 600;
                        return ListView(
                          padding: EdgeInsets.all(isTablet ? 24 : 16),
                          children: [
                // Basic Information Section
                _buildSectionHeader('Thông tin cơ bản'),
                SizedBox(height: isTablet ? 16 : 12),

                // Title Field
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Tên giao dịch *',
                    hintText: 'VD: Mua sắm, Ăn trưa...',
                    prefixIcon: Icon(Icons.title),
                  ),
                  textInputAction: TextInputAction.next,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Vui lòng nhập tên giao dịch' : null,
                ),
                SizedBox(height: isTablet ? 20 : 16),

                // Amount Input
                CustomAmountInput(
                  onAmountChanged: (amount) => setState(() => _amount = amount),
                  initialAmount: _amount,
                  isExpense: _isExpense,
                ),
                const SizedBox(height: 16),
                // Transaction Type
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment<bool>(
                      value: true,
                      label: Text('Chi tiêu'),
                      icon: Icon(Icons.remove_circle_outline),
                    ),
                    ButtonSegment<bool>(
                      value: false,
                      label: Text('Thu nhập'),
                      icon: Icon(Icons.add_circle_outline),
                    ),
                  ],
                  selected: {_isExpense},
                  onSelectionChanged: (Set<bool> selection) {
                    setState(() => _isExpense = selection.first);
                  },
                ),
                const SizedBox(height: 24),

                // Description Field
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Mô tả',
                    hintText: 'Thêm ghi chú chi tiết...',
                    prefixIcon: Icon(Icons.description),
                  ),
                  maxLines: 3,
                  textInputAction: TextInputAction.newline,
                ),
                const SizedBox(height: 16),
                // Date Picker
                EnhancedDatePicker(
                  selectedDate: _selectedDate,
                  onDateChanged: (date) => setState(() => _selectedDate = date),
                ),
                const SizedBox(height: 16),
                // Category Selector
                EnhancedCategorySelector(
                  selectedCategoryId: _selectedCategoryId,
                  onCategorySelected: (categoryId) => setState(() => _selectedCategoryId = categoryId),
                  isExpense: _isExpense,
                ),
                const SizedBox(height: 24),

                // Additional Information Section
                _buildSectionHeader('Thông tin bổ sung'),
                const SizedBox(height: 12),

                // Payment Method
                EnhancedPaymentMethodSelector(
                  selectedMethod: _selectedPaymentMethod,
                  onMethodChanged: (method) => setState(() => _selectedPaymentMethod = method),
                ),
                const SizedBox(height: 16),

                // Location Field
                TextFormField(
                  controller: _locationController,
                  decoration: const InputDecoration(
                    labelText: 'Vị trí',
                    hintText: 'VD: Siêu thị, Nhà hàng...',
                    prefixIcon: Icon(Icons.location_on),
                  ),
                  textInputAction: TextInputAction.next,
                ),
                // Tags Section
                EnhancedTagsSelector(
                  selectedTags: _selectedTags,
                  onTagsChanged: (tags) => setState(() => _selectedTags = tags),
                ),
                const SizedBox(height: 16),

                // Recurring Checkbox
                CheckboxListTile(
                  title: const Text('Giao dịch định kỳ'),
                  subtitle: const Text('Đánh dấu nếu đây là giao dịch lặp lại'),
                  value: _isRecurring,
                  onChanged: (value) => setState(() => _isRecurring = value ?? false),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
                const SizedBox(height: 32),

                // Save Button
                FilledButton.icon(
                  onPressed: addState.submitting
                      ? null
                      : () async {
                          if (!_formKey.currentState!.validate()) return;
                          if (_selectedCategoryId == null) return;
                          if (_amount == null || _amount! <= 0) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Vui lòng nhập số tiền hợp lệ')),
                            );
                            return;
                          }
                          if (widget.editing == null) {
                            final params = AddTransactionParams(
                              title: _titleController.text.trim(),
                              amount: _amount!,
                              isExpense: _isExpense,
                              date: _selectedDate,
                              categoryId: _selectedCategoryId!,
                              description: _descriptionController.text.trim().isEmpty
                                  ? null
                                  : _descriptionController.text.trim(),
                              paymentMethod: _selectedPaymentMethod,
                              location: _locationController.text.trim().isEmpty
                                  ? null
                                  : _locationController.text.trim(),
                              tags: _selectedTags.isEmpty ? null : _selectedTags,
                              isRecurring: _isRecurring,
                            );
                            await ref
                                .read(addTransactionNotifierProvider.notifier)
                                .submit(params);
                          } else {
                            final params = UpdateTransactionParams(
                              id: widget.editing!.id,
                              title: _titleController.text.trim(),
                              amount: _amount!,
                              isExpense: _isExpense,
                              date: _selectedDate,
                              categoryId: _selectedCategoryId!,
                              description: _descriptionController.text.trim().isEmpty
                                  ? null
                                  : _descriptionController.text.trim(),
                              paymentMethod: _selectedPaymentMethod,
                              location: _locationController.text.trim().isEmpty
                                  ? null
                                  : _locationController.text.trim(),
                              tags: _selectedTags.isEmpty ? null : _selectedTags,
                              isRecurring: _isRecurring,
                            );
                            await ref
                                .read(addTransactionNotifierProvider.notifier)
                                .update(params);
                          }
                          if (context.mounted) {
                            // Reset the add transaction state for next time
                            ref.read(addTransactionNotifierProvider.notifier).resetState();
                            Navigator.of(context).pop();
                          }
                        },
                  icon: addState.submitting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save),
                  label: Text(widget.editing == null ? 'Lưu' : 'Cập nhật'),
                ),
              ],
                        );
                      },
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}


