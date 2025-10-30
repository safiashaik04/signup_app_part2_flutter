import 'package:flutter/material.dart';
import '../widgets/progress_tracker.dart';
import '../utils/password_utils.dart';
import 'success_screen.dart';

// A small helper enum to identify fields for shake animation
enum FieldType { name, email, dob, password }

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isPasswordVisible = false;
  bool _isLoading = false;

  // Avatar selection - indices 0..4
  int? _selectedAvatarIndex;

  // Progress
  double _progress = 0.0;
  String _progressMessage = 'Let\'s begin!';

  // Password strength
  int _pwdScore = 0;

  // Shake animation controllers mapped to fields
  late final Map<FieldType, AnimationController> _shakeControllers;
  late final Map<FieldType, Animation<double>> _shakeAnimations;

  // Bounce animation for valid input (scale)
  late final AnimationController _bounceController;
  late final Animation<double> _bounceAnimation;
  final Set<FieldType> _validFields = {};

  @override
  void initState() {
    super.initState();

    _shakeControllers = {
      for (var t in FieldType.values)
        t: AnimationController(vsync: this, duration: const Duration(milliseconds: 400))
    };
    _shakeAnimations = {
      for (var t in FieldType.values)
        t: Tween<double>(begin: 0, end: 8).chain(CurveTween(curve: Curves.elasticIn)).animate(_shakeControllers[t]!)
    };

    _bounceController = AnimationController(vsync: this, duration: const Duration(milliseconds: 350));
    _bounceAnimation = Tween<double>(begin: 1.0, end: 1.06).animate(CurvedAnimation(parent: _bounceController, curve: Curves.elasticOut));

    // Listen to text fields to update progress and strength
    _nameController.addListener(_updateState);
    _emailController.addListener(_updateState);
    _dobController.addListener(_updateState);
    _passwordController.addListener(() {
      _pwdScore = passwordStrength(_passwordController.text);
      _updateState();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _dobController.dispose();
    _passwordController.dispose();
    for (var c in _shakeControllers.values) c.dispose();
    _bounceController.dispose();
    super.dispose();
  }

  void _updateState() {
    int filled = 0;
    if (_nameController.text.trim().isNotEmpty) filled++;
    if (_emailController.text.trim().isNotEmpty) filled++;
    if (_dobController.text.trim().isNotEmpty) filled++;
    if (_passwordController.text.trim().isNotEmpty) filled++;
    if (_selectedAvatarIndex != null) filled++;

    final int total = 5;
    setState(() {
      _progress = filled / total;
      _progressMessage = _milestoneMessage(_progress);
    });

    // trigger milestone celebratory animations on certain percentages
    _maybeCelebrateMilestone();
    // mark valid fields for bounce
    _validFields.clear();
    if (_nameController.text.trim().isNotEmpty) _validFields.add(FieldType.name);
    if (_emailController.text.trim().isNotEmpty && _emailController.text.contains('@')) _validFields.add(FieldType.email);
    if (_dobController.text.trim().isNotEmpty) _validFields.add(FieldType.dob);
    if (_passwordController.text.trim().length >= 6) _validFields.add(FieldType.password);

    // small bounce when a field becomes valid
    if (_validFields.isNotEmpty) {
      _bounceController.forward(from: 0).then((_) => _bounceController.reverse());
    }
  }

  String _milestoneMessage(double percent) {
    final int p = (percent * 100).toInt();
    if (p >= 100) return 'Ready for adventure!';
    if (p >= 75) return 'Almost done!';
    if (p >= 50) return 'Halfway there!';
    if (p >= 25) return 'Great start!';
    return 'Let\'s go!';
  }

  void _maybeCelebrateMilestone() {
    final int p = (_progress * 100).toInt();
    // For simplicity: small in-app pop up messages at 25/50/75/100
    if (p == 25 || p == 50 || p == 75 || p == 100) {
      final snack = SnackBar(
        content: Text(_milestoneMessage(_progress)),
        duration: const Duration(milliseconds: 900),
        behavior: SnackBarBehavior.floating,
      );
      ScaffoldMessenger.of(context).showSnackBar(snack);
    }
  }

  Future<void> _selectDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(1995, 1, 1),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      _dobController.text = "${picked.day}/${picked.month}/${picked.year}";
      _updateState();
    }
  }

  void _triggerShake(FieldType t) {
    final c = _shakeControllers[t]!;
    c.forward(from: 0);
  }

  void _submitForm() {
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) {
      // determine which fields invalid and shake them
      if (_nameController.text.trim().isEmpty) _triggerShake(FieldType.name);
      if (_emailController.text.trim().isEmpty || !_emailController.text.contains('@')) _triggerShake(FieldType.email);
      if (_dobController.text.trim().isEmpty) _triggerShake(FieldType.dob);
      if (_passwordController.text.trim().length < 6) _triggerShake(FieldType.password);
      if (_selectedAvatarIndex == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pick an avatar to continue!')));
      }
      return;
    }

    if (_selectedAvatarIndex == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pick an avatar to continue!')));
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // Simulate API call
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });

      // Determine badges
      final bool strongPassword = _pwdScore >= 4;
      final bool earlyBird = DateTime.now().hour < 12;
      final bool profileComplete = (_progress >= 1.0);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => SuccessScreen(
            userName: _nameController.text.trim(),
            avatarIndex: _selectedAvatarIndex!,
            badges: {
              'Strong Password Master': strongPassword,
              'The Early Bird Special': earlyBird,
              'Profile Completer': profileComplete,
            },
          ),
        ),
      );
    });
  }

  Widget _buildShakeWrapper({required FieldType type, required Widget child}) {
    return AnimatedBuilder(
      animation: _shakeControllers[type]!,
      builder: (context, w) {
        final anim = _shakeAnimations[type]!;
        final offset = anim.value * (1 - _shakeControllers[type]!.value);
        return Transform.translate(
          offset: Offset(offset * ( (_shakeControllers[type]!.status == AnimationStatus.forward) ? 1 : 0), 0),
          child: w,
        );
      },
      child: child,
    );
  }

  Widget _avatarChoice(int index, IconData icon, Color bg) {
    final bool selected = _selectedAvatarIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedAvatarIndex = index;
          _updateState();
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          border: selected ? Border.all(color: Colors.deepPurple, width: 3) : null,
          shape: BoxShape.circle,
        ),
        child: CircleAvatar(
          radius: selected ? 30 : 26,
          backgroundColor: bg,
          child: Icon(icon, color: Colors.white, size: selected ? 28 : 24),
        ),
      ),
    );
  }

  Color _strengthColor(int score) {
    if (score <= 1) return Colors.red;
    if (score == 2) return Colors.orange;
    if (score == 3) return Colors.amber;
    if (score == 4) return Colors.lightGreen;
    return Colors.green;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Your Account 🎉'),
        backgroundColor: Colors.deepPurple,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(18.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              ProgressTracker(percent: _progress, message: _progressMessage),
              const SizedBox(height: 18),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Name
                    _buildShakeWrapper(
                      type: FieldType.name,
                      child: ScaleTransition(
                        scale: _validFields.contains(FieldType.name) ? _bounceAnimation : const AlwaysStoppedAnimation(1.0),
                        child: TextFormField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            labelText: 'Adventure Name',
                            prefixIcon: const Icon(Icons.person, color: Colors.deepPurple),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            filled: true,
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return 'What should we call you on this adventure?';
                            return null;
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Email
                    _buildShakeWrapper(
                      type: FieldType.email,
                      child: ScaleTransition(
                        scale: _validFields.contains(FieldType.email) ? _bounceAnimation : const AlwaysStoppedAnimation(1.0),
                        child: TextFormField(
                          controller: _emailController,
                          decoration: InputDecoration(
                            labelText: 'Email Address',
                            prefixIcon: const Icon(Icons.email, color: Colors.deepPurple),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            filled: true,
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return 'We need your email for adventure updates!';
                            if (!v.contains('@') || !v.contains('.')) return 'Oops! That doesn\'t look like a valid email';
                            return null;
                          },
                          keyboardType: TextInputType.emailAddress,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // DOB
                    _buildShakeWrapper(
                      type: FieldType.dob,
                      child: ScaleTransition(
                        scale: _validFields.contains(FieldType.dob) ? _bounceAnimation : const AlwaysStoppedAnimation(1.0),
                        child: TextFormField(
                          controller: _dobController,
                          readOnly: true,
                          onTap: _selectDate,
                          decoration: InputDecoration(
                            labelText: 'Date of Birth',
                            prefixIcon: const Icon(Icons.calendar_today, color: Colors.deepPurple),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            filled: true,
                            suffixIcon: IconButton(icon: const Icon(Icons.date_range), onPressed: _selectDate),
                          ),
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'When did your adventure begin?';
                            return null;
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Password + strength meter
                    _buildShakeWrapper(
                      type: FieldType.password,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ScaleTransition(
                            scale: _validFields.contains(FieldType.password) ? _bounceAnimation : const AlwaysStoppedAnimation(1.0),
                            child: TextFormField(
                              controller: _passwordController,
                              obscureText: !_isPasswordVisible,
                              decoration: InputDecoration(
                                labelText: 'Secret Password',
                                prefixIcon: const Icon(Icons.lock, color: Colors.deepPurple),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                filled: true,
                                suffixIcon: IconButton(
                                  icon: Icon(_isPasswordVisible ? Icons.visibility : Icons.visibility_off, color: Colors.deepPurple),
                                  onPressed: () {
                                    setState(() {
                                      _isPasswordVisible = !_isPasswordVisible;
                                    });
                                  },
                                ),
                              ),
                              validator: (v) {
                                if (v == null || v.isEmpty) return 'Every adventurer needs a secret password!';
                                if (v.length < 6) return 'Make it stronger! At least 6 characters';
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Strength meter
                          Row(
                            children: [
                              Expanded(
                                flex: _pwdScore,
                                child: Container(height: 8, decoration: BoxDecoration(color: _strengthColor(_pwdScore), borderRadius: BorderRadius.circular(8))),
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                flex: 5 - _pwdScore,
                                child: Container(height: 8, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(8))),
                              ),
                              const SizedBox(width: 8),
                              Text(strengthLabel(_pwdScore), style: const TextStyle(fontSize: 12)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Avatar selection
                    Align(alignment: Alignment.centerLeft, child: Text('Choose an Avatar', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey[800]))),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _avatarChoice(0, Icons.engineering, Colors.purple),
                        _avatarChoice(1, Icons.face_retouching_natural, Colors.blue),
                        _avatarChoice(2, Icons.travel_explore, Colors.teal),
                        _avatarChoice(3, Icons.star, Colors.orange),
                        _avatarChoice(4, Icons.local_florist, Colors.green),
                      ],
                    ),
                    const SizedBox(height: 28),

                    // Submit
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: _isLoading ? 60 : double.infinity,
                      height: 56,
                      child: _isLoading
                          ? const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.deepPurple)))
                          : ElevatedButton(
                              onPressed: _submitForm,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.deepPurple,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                padding: const EdgeInsets.symmetric(vertical: 14),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text('Start My Adventure', style: TextStyle(fontSize: 16, color: Colors.white)),
                                  SizedBox(width: 8),
                                  Icon(Icons.rocket_launch, color: Colors.white),
                                ],
                              ),
                            ),
                    ),
                    const SizedBox(height: 18),
                    const Text('Fun validations and animations included ✓', style: TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
