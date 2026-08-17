import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/providers.dart';
import '../../data/repositories/profile_repository.dart';

/// 资料编辑页（头像/昵称/简介/长期目标）
class ProfileEditPage extends ConsumerStatefulWidget {
  const ProfileEditPage({super.key});

  @override
  ConsumerState<ProfileEditPage> createState() => _ProfileEditPageState();
}

class _ProfileEditPageState extends ConsumerState<ProfileEditPage> {
  late final TextEditingController _nickCtrl;
  late final TextEditingController _bioCtrl;
  late final TextEditingController _goalCtrl;
  late String? _avatarPath;

  @override
  void initState() {
    super.initState();
    final profile = ProfileRepository.instance.getOrCreate();
    _nickCtrl = TextEditingController(text: profile.nickname);
    _bioCtrl = TextEditingController(text: profile.bio);
    _goalCtrl = TextEditingController(text: profile.longTermGoal);
    _avatarPath = profile.avatarPath;
  }

  @override
  void dispose() {
    _nickCtrl.dispose();
    _bioCtrl.dispose();
    _goalCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
    );
    if (result == null || result.files.isEmpty || result.files.first.path == null) {
      return;
    }
    // 拷贝到应用目录（避免引用临时文件）
    final src = File(result.files.first.path!);
    final dir = await getApplicationSupportDirectory();
    final dest = File('${dir.path}/avatar_${DateTime.now().millisecondsSinceEpoch}.${src.path.split('.').last}');
    await src.copy(dest.path);
    setState(() => _avatarPath = dest.path);
  }

  void _save() {
    final repo = ProfileRepository.instance;
    final profile = repo.getOrCreate();
    profile.nickname = _nickCtrl.text.trim().isEmpty ? '技能修炼者' : _nickCtrl.text.trim();
    profile.bio = _bioCtrl.text.trim();
    profile.longTermGoal = _goalCtrl.text.trim();
    profile.avatarPath = _avatarPath;
    repo.save(profile);
    ref.read(profileVersionProvider.notifier).state++;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profileEdit),
        centerTitle: true,
        actions: [
          TextButton(onPressed: _save, child: Text(l10n.save)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // 头像
          Center(
            child: GestureDetector(
              onTap: _pickAvatar,
              child: CircleAvatar(
                radius: 52,
                backgroundImage: _avatarPath != null
                    ? FileImage(File(_avatarPath!))
                    : null,
                child: _avatarPath == null
                    ? const Icon(Icons.person, size: 52)
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton.icon(
              onPressed: _pickAvatar,
              icon: const Icon(Icons.photo_library_outlined, size: 18),
              label: const Text('更换头像'),
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _nickCtrl,
            decoration: InputDecoration(
              labelText: l10n.profileNickname,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _bioCtrl,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: l10n.profileBio,
              hintText: l10n.profileBioHint,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _goalCtrl,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: l10n.profileGoal,
              hintText: l10n.profileGoalHint,
              border: const OutlineInputBorder(),
            ),
          ),
        ],
      ),
    );
  }
}
