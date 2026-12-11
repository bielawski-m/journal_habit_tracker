import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/screens/common_widgets/show_error_popup.dart';
import 'package:habit_journal_tracker/services/profiles_screen/profile_create_repository.dart';

class ProfileCreate extends StatefulWidget {
  const ProfileCreate({super.key});

  @override
  State<ProfileCreate> createState() => _ProfileCreateState();
}

class _ProfileCreateState extends State<ProfileCreate> {
  final ProfileCreateRepository _repository = ProfileCreateRepository();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _importJsonController = TextEditingController();
  bool _isPrivate = false;
  bool _useFaceId = false;

  Future<String?> _importProfile() async {
    try {
      await _repository.importProfile(_importJsonController.text);
      return null;
    } on ProfileImportException catch (e) {
      return e.message;
    } catch (e) {
      debugPrint(e.toString());
      return 'could not import profile';
    }
  }

  void _OnProfileCreate() async {
    String name = _nameController.text;
    bool isPrivate = _isPrivate;
    String? password = _passwordController.text;
    bool? useFaceId = _useFaceId;

    if (name.isEmpty) {
      ShowErrorPopup.showError(context, 'Profile name cannot be empty.');
      return;
    }
    if (isPrivate && password.isEmpty) {
      ShowErrorPopup.showError(context, 'Password cannot be empty.');
      return;
    }
    if (isPrivate == false) {
      password = null;
      useFaceId = null;
    }
    try {
      await _repository.createProfile(name, isPrivate, password, useFaceId);
    } catch (_) {
      if (mounted) {
        ShowErrorPopup.showError(context, 'could not create profile');
      }
      return;
    }
    if (mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _passwordController.dispose();
    _importJsonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Profile'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.upload_file),
            tooltip: 'Import Profile',
            onPressed: () {
              _showImportProfilePopup();
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Profile Name',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  hintText: 'Enter profile name',
                  border: OutlineInputBorder(),
                ),
                textInputAction: TextInputAction.done,
              ),
              const SizedBox(height: 24),
              const Text(
                'Private Profile',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_isPrivate ? 'Yes' : 'No'),
                    Switch(
                      value: _isPrivate,
                      onChanged: (value) {
                        setState(() {
                          _isPrivate = value;
                          if (!_isPrivate) {
                            _useFaceId = false;
                          }
                        });
                      },
                    ),
                  ],
                ),
              ),
              if (_isPrivate) ...[
                const SizedBox(height: 24),
                const Text(
                  'Password',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    hintText: 'Enter password',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Use Face ID',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade400),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(_useFaceId ? 'Enabled' : 'Disabled'),
                      Switch(
                        value: _useFaceId,
                        onChanged: (value) {
                          setState(() {
                            _useFaceId = value;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ],
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    _OnProfileCreate();
                  },
                  child: const Text('Create Profile'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showImportProfilePopup() {
    var importing = false;
    String? errorMessage;
    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: const Text('Input JSON'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _importJsonController,
                    maxLines: 8,
                    decoration: const InputDecoration(
                      hintText: 'Paste profile JSON here',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  if (errorMessage != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      errorMessage!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: importing
                      ? null
                      : () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: importing
                      ? null
                      : () async {
                          setDialogState(() {
                            importing = true;
                            errorMessage = null;
                          });
                          final error = await _importProfile();
                          if (!mounted) {
                            return;
                          }
                          if (error != null) {
                            if (dialogContext.mounted) {
                              setDialogState(() {
                                importing = false;
                                errorMessage = error;
                              });
                            }
                            return;
                          }
                          if (!dialogContext.mounted) {
                            return;
                          }
                          final navigator = Navigator.of(dialogContext);
                          navigator.pop();
                          navigator.pop(true);
                        },
                  child: Text(importing ? 'Importing...' : 'Import'),
                ),
              ],
            );
          },
        );
      },
    );
  }}
