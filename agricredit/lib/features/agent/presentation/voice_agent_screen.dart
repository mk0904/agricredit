import 'dart:async';
import 'package:flutter/material.dart';
import 'package:agricredit/core/constants/app_strings.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:agricredit/core/services/supabase_service.dart';
import 'package:agricredit/features/agent/services/agent_service.dart';
import 'package:agricredit/features/agent/services/eleven_labs_service.dart';
import 'package:agricredit/core/theme/app_theme.dart';
import 'package:agricredit/core/providers/language_provider.dart';
import 'package:agricredit/core/providers/home_navigation_provider.dart';
import 'package:agricredit/main.dart';

class VoiceAgentScreen extends ConsumerStatefulWidget {
  const VoiceAgentScreen({super.key});

  @override
  ConsumerState<VoiceAgentScreen> createState() => _VoiceAgentScreenState();
}

class _VoiceAgentScreenState extends ConsumerState<VoiceAgentScreen> with TickerProviderStateMixin {
  final stt.SpeechToText _speech = stt.SpeechToText();
  late AgentService _agentService;
  final ElevenLabsService _tts = ElevenLabsService();
  
  bool _isListening = false;
  bool _isProcessing = false;
  String _userText = '';
  String _agentText = 'Listening...';
  
  // Animation controllers
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  
  // Chat history for the "flip" view
  final List<Map<String, String>> _messages = [];
  bool _showHistory = false;

  @override
  void initState() {
    super.initState();
    // Use the provider directly if defined globally, or instantiate service directly
    // Assuming SupabaseService is a singleton or can be created easily
    final supabaseService = ref.read(supabaseServiceProvider);
    _agentService = AgentService(supabaseService);
    
    // Listen for navigation events
    _agentService.navigationStream.listen((target) {
      if (!mounted) return;
      int? index;
      switch (target) {
        case 'home': index = 0; break;
        case 'farm': index = 1; break;
        case 'credit': index = 3; break;
        case 'profile': index = 4; break;
      }
      
      if (index != null) {
        ref.read(homeNavigationProvider.notifier).setIndex(index);
        // Delay pop slightly to allow TTS to start if any
        Future.delayed(const Duration(milliseconds: 1500), () {
          if (mounted && Navigator.canPop(context)) {
            Navigator.pop(context);
          }
        });
      }
    });

    
    _initSpeech();
    
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    
    // Auto-start listening after a short delay
    Future.delayed(const Duration(milliseconds: 800), _startListening);
  }

  Future<void> _initSpeech() async {
    await _speech.initialize(
      onError: (e) => setState(() {
        _isListening = false;
        final lang = ref.read(languageProvider);
        _agentText = AppStrings.get('didnt_catch', lang.code);
      }),
      onStatus: (status) {
        if (status == 'notListening') {
          setState(() => _isListening = false);
        }
      },
    );
  }

  void _startListening() async {
    if (!_speech.isAvailable) await _initSpeech();
    
    await _tts.stop(); // Stop any current speech
    
    setState(() {
      _isListening = true;
      _userText = '';
      final lang = ref.read(languageProvider);
      _agentText = AppStrings.get('listening', lang.code);
    });

    _speech.listen(
      onResult: (result) {
        setState(() {
          _userText = result.recognizedWords;
        });
        
        if (result.finalResult) {
          _processQuery(result.recognizedWords);
        }
      },
      localeId: 'en_IN',
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 2),
    );
  }

  Future<void> _processQuery(String text) async {
    if (text.isEmpty) return;

    setState(() {
      _isListening = false;
      _isProcessing = true;
      _messages.add({'role': 'user', 'content': text});
    });

    try {
      final lang = ref.read(languageProvider);
      final response = await _agentService.processMessage(text, languageCode: lang.code);
      
      if (mounted) {
        setState(() {
          _isProcessing = false;
          _agentText = response;
          _messages.add({'role': 'agent', 'content': response});
        });
        
        await _tts.speak(response);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isProcessing = false;
          final lang = ref.read(languageProvider);
          _agentText = AppStrings.get('error_occurred', lang.code);
        });
      }
    }
  }

  void _stopListening() {
    _speech.stop();
    setState(() => _isListening = false);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _speech.cancel();
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background Gradient
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF1B5E20), Colors.black],
                  stops: [0.0, 0.6],
                ),
              ),
            ),
          ),
          
          SafeArea(
            child: Column(
              children: [
                // Top Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white70, size: 32),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.record_voice_over_rounded, color: Colors.greenAccent, size: 16),
                            const SizedBox(width: 8),
                            Text(
                              _isListening 
                                  ? AppStrings.get('listening', ref.watch(languageProvider).code)
                                  : _isProcessing 
                                      ? AppStrings.get('thinking', ref.watch(languageProvider).code)
                                      : AppStrings.get('agribot', ref.watch(languageProvider).code),
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(_showHistory ? Icons.call : Icons.message_rounded, color: Colors.white70),
                        onPressed: () => setState(() => _showHistory = !_showHistory),
                      ),
                    ],
                  ),
                ),
                
                Expanded(
                  child: _showHistory ? _buildHistoryView() : _buildCallView(),
                ),

                // Controls
                if (!_showHistory)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 40),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _ControlButton(
                          icon: Icons.keyboard_rounded,
                          onTap: () {
                             setState(() => _showHistory = true);
                          },
                        ),
                        GestureDetector(
                          onTap: _isListening ? _stopListening : _startListening,
                          child: AnimatedBuilder(
                            animation: _pulseAnimation,
                            builder: (context, child) {
                              return Container(
                                height: 72, width: 72,
                                decoration: BoxDecoration(
                                  color: _isListening ? Colors.redAccent : AppTheme.primaryGreen,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: (_isListening ? Colors.redAccent : AppTheme.primaryGreen).withOpacity(0.4),
                                      blurRadius: 20 * (_isListening ? _pulseAnimation.value : 1.0),
                                      spreadRadius: 5 * (_isListening ? _pulseAnimation.value : 1.0),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  _isListening ? Icons.stop_rounded : Icons.mic_rounded,
                                  color: Colors.white,
                                  size: 32,
                                ),
                              );
                            },
                          ),
                        ),
                        _ControlButton(
                          icon: Icons.close_rounded,
                          color: Colors.redAccent.withOpacity(0.2),
                          iconColor: Colors.redAccent,
                          onTap: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCallView() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Spacer(),
        // Center Avatar
        Stack(
          alignment: Alignment.center,
          children: [
            if (_isProcessing)
              const SizedBox(
                height: 160, width: 160,
                child: CircularProgressIndicator(color: Colors.white12, strokeWidth: 2),
              ),
            Container(
              height: 140, width: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white24, width: 2),
                color: Colors.white.withOpacity(0.05), // Fallback background
              ),
              child: const Center(child: Icon(Icons.eco, size: 64, color: Colors.greenAccent)),
            ),
          ],
        ),
        const Spacer(),
        
        // Captions
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            children: [
              if (_userText.isNotEmpty)
                Text(
                  '"$_userText"',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 18, fontStyle: FontStyle.italic),
                ),
              const SizedBox(height: 20),
              Text(
                _agentText,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w600, height: 1.3),
              ),
            ],
          ),
        ),
        const Spacer(),
      ],
    );
  }

  Widget _buildHistoryView() {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: _messages.length,
      itemBuilder: (context, index) {
        final msg = _messages[index];
        final isUser = msg['role'] == 'user';
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Align(
            alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.all(16),
              constraints: const BoxConstraints(maxWidth: 280),
              decoration: BoxDecoration(
                color: isUser ? AppTheme.primaryGreen : Colors.white10,
                borderRadius: BorderRadius.circular(20).copyWith(
                  bottomRight: isUser ? Radius.zero : null,
                  bottomLeft: !isUser ? Radius.zero : null,
                ),
              ),
              child: Text(
                msg['content']!,
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color? color;
  final Color? iconColor;

  const _ControlButton({
    required this.icon,
    required this.onTap,
    this.color,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 56, width: 56,
        decoration: BoxDecoration(
          color: color ?? Colors.white.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: iconColor ?? Colors.white, size: 26),
      ),
    );
  }
}
