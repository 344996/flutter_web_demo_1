import 'package:flutter/cupertino.dart';
import '../models/contact.dart';
import '../database/database_helper.dart';
import '../utils/contact_colors.dart';

class AddContactScreen extends StatefulWidget {
  final Contact? contact;

  const AddContactScreen({super.key, this.contact});

  @override
  State<AddContactScreen> createState() => _AddContactScreenState();
}

class _AddContactScreenState extends State<AddContactScreen> {
  final DatabaseHelper _storageHelper = DatabaseHelper();

  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _noteController;

  String _selectedColor = 'blue';
  bool _isFavorite = false;

  bool _isLoading = false;
  bool get _isEditing => widget.contact != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.contact?.name ?? '');
    _phoneController = TextEditingController(text: widget.contact?.phone ?? '');
    _emailController = TextEditingController(text: widget.contact?.email ?? '');
    _noteController = TextEditingController(text: widget.contact?.note ?? '');
    _selectedColor = widget.contact?.avatarColor ?? 'blue';
    _isFavorite = widget.contact?.isFavorite ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Name is required';
    }
    if (value.trim().length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

  String? _validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }
    // Basic phone validation - allows numbers, spaces, hyphens, parentheses, and plus
    final phoneRegex = RegExp(r'^[\+]?[0-9\s\-\(\)]+$');
    if (!phoneRegex.hasMatch(value.trim())) {
      return 'Invalid phone number format';
    }
    if (value.trim().replaceAll(RegExp(r'[\s\-\(\)\+]'), '').length < 7) {
      return 'Phone number too short';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    final emailRegex = RegExp(r'^[\w\.-]+@[a-zA-Z\d\.-]+\.[a-zA-Z]{2,}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Invalid email format';
    }
    return null;
  }

  void _showColorPicker() {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => Container(
        height: 300,
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: CupertinoColors.systemBackground,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(12),
            topRight: Radius.circular(12),
          ),
        ),
        child: Column(
          children: [
            const Text(
              'Choose Avatar Color',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: ContactColors.colorNames.length,
                itemBuilder: (context, index) {
                  final colorName = ContactColors.colorNames[index];
                  final color = ContactColors.getColor(colorName);
                  final isSelected = _selectedColor == colorName;
                  
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedColor = colorName;
                      });
                      Navigator.pop(context);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: isSelected 
                            ? Border.all(color: CupertinoColors.label, width: 3)
                            : null,
                      ),
                      child: isSelected
                          ? const Icon(
                              CupertinoIcons.checkmark,
                              color: CupertinoColors.white,
                              size: 24,
                            )
                          : null,
                    ),
                  );
                },
              ),
            ),
            CupertinoButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveContact() async {
    // 手动验证所有字段
    final nameError = _validateName(_nameController.text);
    final phoneError = _validatePhone(_phoneController.text);
    final emailError = _validateEmail(_emailController.text);
    
    if (nameError != null || phoneError != null || emailError != null) {
      // 显示验证错误
      showCupertinoDialog(
        context: context,
        builder: (context) => CupertinoAlertDialog(
          title: const Text('Validation Error'),
          content: Text(nameError ?? phoneError ?? emailError ?? ''),
          actions: [
            CupertinoDialogAction(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final contact = Contact(
        id: widget.contact?.id,
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim(),
        note: _noteController.text.trim(),
        avatarColor: _selectedColor,
        isFavorite: _isFavorite,
      );

      if (_isEditing) {
        await _storageHelper.updateContact(contact);
        if (mounted) {
          // 使用 iOS 风格的成功提示
          showCupertinoDialog(
            context: context,
            builder: (context) => CupertinoAlertDialog(
              title: const Text('Success'),
              content: const Text('Contact updated successfully'),
              actions: [
                CupertinoDialogAction(
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).pop(true);
                  },
                  child: const Text('OK'),
                ),
              ],
            ),
          );
        }
      } else {
        await _storageHelper.insertContact(contact);
        if (mounted) {
          // 使用 iOS 风格的成功提示
          showCupertinoDialog(
            context: context,
            builder: (context) => CupertinoAlertDialog(
              title: const Text('Success'),
              content: const Text('Contact added successfully'),
              actions: [
                CupertinoDialogAction(
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).pop(true);
                  },
                  child: const Text('OK'),
                ),
              ],
            ),
          );
        }
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        showCupertinoDialog(
          context: context,
          builder: (context) => CupertinoAlertDialog(
            title: const Text('Error'),
            content: Text('Error saving contact: $e'),
            actions: [
              CupertinoDialogAction(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text(_isEditing ? 'Edit Contact' : 'New Contact'),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: _isLoading ? null : _saveContact,
          child: _isLoading
              ? const CupertinoActivityIndicator()
              : const Text('Save'),
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Profile Picture with Color Selection
              Center(
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _showColorPicker,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: ContactColors.getColor(_selectedColor),
                          border: Border.all(color: CupertinoColors.systemGrey, width: 2),
                        ),
                        child: Center(
                          child: Text(
                            _nameController.text.isNotEmpty 
                                ? _nameController.text[0].toUpperCase() 
                                : '?',
                            style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: CupertinoColors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Tap to change color',
                      style: TextStyle(
                        fontSize: 12,
                        color: CupertinoColors.secondaryLabel,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Form Fields
              CupertinoFormSection.insetGrouped(
                header: const Text('CONTACT INFO'),
                children: [
                  // Name Field
                  CupertinoTextFormFieldRow(
                    controller: _nameController,
                    prefix: const Icon(CupertinoIcons.person),
                    placeholder: 'Name',
                    textCapitalization: TextCapitalization.words,
                  ),
                  
                  // Phone Field
                  CupertinoTextFormFieldRow(
                    controller: _phoneController,
                    prefix: const Icon(CupertinoIcons.phone),
                    placeholder: 'Phone',
                    keyboardType: TextInputType.phone,
                  ),
                  
                  // Email Field
                  CupertinoTextFormFieldRow(
                    controller: _emailController,
                    prefix: const Icon(CupertinoIcons.mail),
                    placeholder: 'Email',
                    keyboardType: TextInputType.emailAddress,
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Note Field
              CupertinoFormSection.insetGrouped(
                header: const Text('NOTES'),
                children: [
                  CupertinoTextFormFieldRow(
                    controller: _noteController,
                    prefix: const Icon(CupertinoIcons.text_alignleft),
                    placeholder: 'Note',
                    maxLines: 3,
                    textCapitalization: TextCapitalization.sentences,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
