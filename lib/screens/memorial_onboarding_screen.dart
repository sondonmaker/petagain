import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../models/messenger_corgi.dart';
import '../models/corgi_animation_config.dart';
import '../models/dog_state.dart';
import '../services/pet_controller.dart';
import '../widgets/sprite_sheet_animation.dart';

class MemorialOnboardingScreen extends StatefulWidget {
  const MemorialOnboardingScreen({
    super.key,
    required this.controller,
    required this.onComplete,
  });

  final PetController controller;
  final VoidCallback onComplete;

  @override
  State<MemorialOnboardingScreen> createState() => _MemorialOnboardingScreenState();
}

class _MemorialOnboardingScreenState extends State<MemorialOnboardingScreen> {
  final _pageController = PageController();
  final _nameController = TextEditingController();
  final _storyController = TextEditingController();
  final _snackController = TextEditingController();
  final _walkController = TextEditingController();
  final _picker = ImagePicker();

  int _step = 0;
  DateTime? _birthDate;
  DateTime? _passedDate;
  String? _photoPath;
  CorgiVariant _variant = CorgiVariant.withTail;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _nameController.addListener(_onFormChanged);
  }

  void _onFormChanged() {
    if (_step == 1) setState(() {});
  }

  @override
  void dispose() {
    _nameController.removeListener(_onFormChanged);
    _pageController.dispose();
    _nameController.dispose();
    _storyController.dispose();
    _snackController.dispose();
    _walkController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isBirth}) async {
    final initial = isBirth
        ? DateTime.now().subtract(const Duration(days: 365 * 3))
        : DateTime.now().subtract(const Duration(days: 30));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1990),
      lastDate: DateTime.now(),
      helpText: isBirth ? '태어난 날' : '떠난 날',
    );
    if (picked == null) return;
    setState(() {
      if (isBirth) {
        _birthDate = picked;
      } else {
        _passedDate = picked;
      }
    });
  }

  Future<void> _pickPhoto() async {
    final file = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 800);
    if (file == null) return;
    setState(() => _photoPath = file.path);
  }

  bool get _canProceed {
    switch (_step) {
      case 0:
        return true;
      case 1:
        return _nameController.text.trim().isNotEmpty;
      case 2:
        return _birthDate != null && _passedDate != null;
      case 3:
        return true;
      case 4:
        return true;
      default:
        return false;
    }
  }

  void _next() {
    if (_step < 4) {
      setState(() => _step++);
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } else {
      _finish();
    }
  }

  Future<void> _finish() async {
    if (_submitting || _birthDate == null || _passedDate == null) return;
    setState(() => _submitting = true);
    HapticFeedback.mediumImpact();
    await widget.controller.completeMemorialOnboarding(
      petName: _nameController.text,
      birthDate: _birthDate!,
      passedDate: _passedDate!,
      memorialStory: _storyController.text.trim().isEmpty ? null : _storyController.text,
      photoPath: _photoPath,
      favoriteSnack: _snackController.text.trim().isEmpty ? null : _snackController.text,
      favoriteWalkSpot: _walkController.text.trim().isEmpty ? null : _walkController.text,
      variant: _variant,
    );
    if (!mounted) return;
    widget.onComplete();
  }

  @override
  Widget build(BuildContext context) {
    final idleConfig = CorgiAnimationConfig.forState(DogState.idle);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1A237E), Color(0xFF5C6BC0), Color(0xFFFFB74D)],
            stops: [0.0, 0.55, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    if (_step > 0)
                      IconButton(
                        onPressed: () {
                          setState(() => _step--);
                          _pageController.previousPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOut,
                          );
                        },
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                      ),
                    Expanded(
                      child: LinearProgressIndicator(
                        value: (_step + 1) / 5,
                        backgroundColor: Colors.white24,
                        color: const Color(0xFFFFCC80),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _WelcomeStep(),
                    _NameStep(controller: _nameController),
                    _DatesStep(
                      birthDate: _birthDate,
                      passedDate: _passedDate,
                      onPickBirth: () => _pickDate(isBirth: true),
                      onPickPassed: () => _pickDate(isBirth: false),
                    ),
                    _PhotoStoryStep(
                      photoPath: _photoPath,
                      storyController: _storyController,
                      snackController: _snackController,
                      walkController: _walkController,
                      onPickPhoto: _pickPhoto,
                    ),
                    _AvatarStep(
                      variant: _variant,
                      idleConfig: idleConfig,
                      onVariantChanged: (v) => setState(() => _variant = v),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _canProceed && !_submitting ? _next : null,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFFF8A65),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      _submitting
                          ? '준비 중…'
                          : _step == 4
                              ? '함께 시작하기'
                              : '다음',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WelcomeStep extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🌈', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 20),
          const Text(
            'Pet Again',
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            MessengerCorgi.tagline,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '떠난 아이를 기억하고\n마음을 천천히 정리하는 공간',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              height: 1.6,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(height: 28),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              '전달 코기 ${MessengerCorgi.name}이\n사랑과 편지를 무지개다리 너머로 전해 드려요',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white.withValues(alpha: 0.85), height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _NameStep extends StatelessWidget {
  const _NameStep({required this.controller});
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('🐾', style: TextStyle(fontSize: 40)),
          const SizedBox(height: 16),
          const Text(
            '아이의 이름을\n알려주세요',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(
            '무지개다리 너머에서도 불러줄 이름이에요',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.8)),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: controller,
            maxLength: 12,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            decoration: InputDecoration(
              counterText: '',
              filled: true,
              fillColor: Colors.white,
              hintText: '이름',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DatesStep extends StatelessWidget {
  const _DatesStep({
    required this.birthDate,
    required this.passedDate,
    required this.onPickBirth,
    required this.onPickPassed,
  });

  final DateTime? birthDate;
  final DateTime? passedDate;
  final VoidCallback onPickBirth;
  final VoidCallback onPickPassed;

  String _fmt(DateTime? d) =>
      d == null ? '날짜 선택' : '${d.year}년 ${d.month}월 ${d.day}일';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '함께한 시간',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(
            '태어난 날과 떠난 날을 기억해요',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.8)),
          ),
          const SizedBox(height: 24),
          _DateButton(label: '태어난 날 🎂', value: _fmt(birthDate), onTap: onPickBirth),
          const SizedBox(height: 12),
          _DateButton(label: '떠난 날 🕯️', value: _fmt(passedDate), onTap: onPickPassed),
        ],
      ),
    );
  }
}

class _DateButton extends StatelessWidget {
  const _DateButton({required this.label, required this.value, required this.onTap});
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
              const Spacer(),
              Text(value, style: TextStyle(color: Colors.brown.shade500)),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

class _PhotoStoryStep extends StatelessWidget {
  const _PhotoStoryStep({
    required this.photoPath,
    required this.storyController,
    required this.snackController,
    required this.walkController,
    required this.onPickPhoto,
  });

  final String? photoPath;
  final TextEditingController storyController;
  final TextEditingController snackController;
  final TextEditingController walkController;
  final VoidCallback onPickPhoto;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '소중한 추억',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(
            '사진과 기억 한 줄을 남겨보세요 (선택)',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.8)),
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: onPickPhoto,
            child: Container(
              width: double.infinity,
              height: 160,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(16),
              ),
              child: photoPath != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.file(File(photoPath!), fit: BoxFit.cover),
                    )
                  : const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_a_photo, size: 40, color: Color(0xFFFF8A65)),
                        SizedBox(height: 8),
                        Text('사진 추가'),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: snackController,
            decoration: InputDecoration(
              hintText: '좋아하던 간식 (예: 닭가슴살, 고구마)',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: walkController,
            decoration: InputDecoration(
              hintText: '좋아하던 산책 코스 (선택)',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: storyController,
            maxLines: 3,
            maxLength: 120,
            decoration: InputDecoration(
              hintText: '가장 기억에 남는 순간을 적어주세요…',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AvatarStep extends StatelessWidget {
  const _AvatarStep({
    required this.variant,
    required this.idleConfig,
    required this.onVariantChanged,
  });

  final CorgiVariant variant;
  final CorgiAnimationConfig idleConfig;
  final ValueChanged<CorgiVariant> onVariantChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            '전달 코기 만나기',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(
            '${MessengerCorgi.name}은 천국에 사는 전달 코기예요.\n'
            '당신의 사랑과 편지를 무지개다리 너머 아이에게 전해 줘요.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.8), height: 1.5),
          ),
          const SizedBox(height: 24),
          CorgiSprite(
            key: ValueKey(variant),
            config: idleConfig,
            variant: variant,
            scale: 5,
          ),
          const SizedBox(height: 20),
          SegmentedButton<CorgiVariant>(
            segments: const [
              ButtonSegment(value: CorgiVariant.withTail, label: Text('꼬리 O')),
              ButtonSegment(value: CorgiVariant.noTail, label: Text('꼬리 X')),
            ],
            selected: {variant},
            onSelectionChanged: (s) => onVariantChanged(s.first),
          ),
        ],
      ),
    );
  }
}
