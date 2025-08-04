import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import '../models/contact.dart';
import '../database/database_helper.dart';
import '../utils/contact_colors.dart';
import 'add_contact_screen.dart';

class ContactDetailScreen extends StatefulWidget {
  final Contact contact;

  const ContactDetailScreen({super.key, required this.contact});

  @override
  State<ContactDetailScreen> createState() => _ContactDetailScreenState();
}

class _ContactDetailScreenState extends State<ContactDetailScreen> {
  final DatabaseHelper _storageHelper = DatabaseHelper();
  late Contact _contact;

  @override
  void initState() {
    super.initState();
    _contact = widget.contact;
  }

  Future<void> _deleteContact() async {
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Delete Contact'),
        content: Text('Are you sure you want to delete ${_contact.name}?'),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _storageHelper.deleteContact(_contact.id!);
        if (mounted) {
          showCupertinoDialog(
            context: context,
            builder: (context) => CupertinoAlertDialog(
              title: const Text('Success'),
              content: const Text('Contact deleted successfully'),
              actions: [
                CupertinoDialogAction(
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.pop(context, true);
                  },
                  child: const Text('OK'),
                ),
              ],
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          showCupertinoDialog(
            context: context,
            builder: (context) => CupertinoAlertDialog(
              title: const Text('Error'),
              content: Text('Error deleting contact: $e'),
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
  }

  void _copyToClipboard(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text('$label Copied'),
        content: const Text('Copied to clipboard'),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text('Contact'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  CupertinoPageRoute(
                    builder: (context) => AddContactScreen(contact: _contact),
                  ),
                );
                if (result == true) {
                  final updatedContact = await _storageHelper.getContact(_contact.id!);
                  if (updatedContact != null && mounted) {
                    setState(() {
                      _contact = updatedContact;
                    });
                    // 同时通知上一页刷新
                    Navigator.of(context).pop(true);
                  }
                }
              },
              child: const Text('Edit'),
            ),
          ],
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Header with avatar and name
              Container(
                width: double.infinity,
                color: CupertinoColors.systemGrey6,
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  children: [
                    Stack(
                      children: [
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            color: ContactColors.getColor(_contact.avatarColor),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              _contact.name.isNotEmpty ? _contact.name[0].toUpperCase() : '?',
                              style: const TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                                color: CupertinoColors.white,
                              ),
                            ),
                          ),
                        ),
                        if (_contact.isFavorite)
                          Positioned(
                            top: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: CupertinoColors.systemYellow,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                CupertinoIcons.star_fill,
                                color: CupertinoColors.white,
                                size: 16,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _contact.name,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: CupertinoColors.label,
                          ),
                        ),
                        if (_contact.isFavorite) ...[
                          const SizedBox(width: 8),
                          const Icon(
                            CupertinoIcons.star_fill,
                            color: CupertinoColors.systemYellow,
                            size: 20,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 20),

              // Contact Information
              CupertinoFormSection.insetGrouped(
                children: [
                  CupertinoFormRow(
                    prefix: const Icon(CupertinoIcons.phone, color: CupertinoColors.systemBlue),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Phone',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: CupertinoColors.secondaryLabel,
                                ),
                              ),
                              Text(
                                _contact.phone,
                                style: const TextStyle(fontSize: 16),
                              ),
                            ],
                          ),
                        ),
                        CupertinoButton(
                          padding: EdgeInsets.zero,
                          onPressed: () => _copyToClipboard(_contact.phone, 'Phone'),
                          child: const Icon(CupertinoIcons.doc_on_clipboard, size: 20),
                        ),
                      ],
                    ),
                  ),
                  CupertinoFormRow(
                    prefix: const Icon(CupertinoIcons.mail, color: CupertinoColors.systemBlue),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Email',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: CupertinoColors.secondaryLabel,
                                ),
                              ),
                              Text(
                                _contact.email,
                                style: const TextStyle(fontSize: 16),
                              ),
                            ],
                          ),
                        ),
                        CupertinoButton(
                          padding: EdgeInsets.zero,
                          onPressed: () => _copyToClipboard(_contact.email, 'Email'),
                          child: const Icon(CupertinoIcons.doc_on_clipboard, size: 20),
                        ),
                      ],
                    ),
                  ),
                  if (_contact.note.isNotEmpty)
                    CupertinoFormRow(
                      prefix: const Icon(CupertinoIcons.text_alignleft, color: CupertinoColors.systemBlue),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Note',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: CupertinoColors.secondaryLabel,
                                  ),
                                ),
                                Text(
                                  _contact.note,
                                  style: const TextStyle(fontSize: 16),
                                ),
                              ],
                            ),
                          ),
                          CupertinoButton(
                            padding: EdgeInsets.zero,
                            onPressed: () => _copyToClipboard(_contact.note, 'Note'),
                            child: const Icon(CupertinoIcons.doc_on_clipboard, size: 20),
                          ),
                        ],
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 32),

              // Action Buttons
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: CupertinoButton.filled(
                        onPressed: () async {
                          final result = await Navigator.push(
                            context,
                            CupertinoPageRoute(
                              builder: (context) => AddContactScreen(contact: _contact),
                            ),
                          );
                          if (result == true) {
                            final updatedContact = await _storageHelper.getContact(_contact.id!);
                            if (updatedContact != null && mounted) {
                              setState(() {
                                _contact = updatedContact;
                              });
                            }
                          }
                        },
                        child: const Text('Edit Contact'),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: CupertinoButton(
                        onPressed: _deleteContact,
                        child: const Text(
                          'Delete Contact',
                          style: TextStyle(color: CupertinoColors.destructiveRed),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
