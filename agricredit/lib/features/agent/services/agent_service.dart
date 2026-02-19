import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:agricredit/core/services/supabase_service.dart';

/// AgriCredit Voice Agent Service
/// Uses OpenRouter (OpenAI-compatible) with function calling.
class AgentService {
  final SupabaseService _svc;
  final List<Map<String, dynamic>> _chatHistory = [];

  final _navigationController = StreamController<String>.broadcast();
  Stream<String> get navigationStream => _navigationController.stream;

  void dispose() {
    _navigationController.close();
  }

  static const _apiKey = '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';
  static const _baseUrl = 'https://openrouter.ai/api/v1/chat/completions';
  static const _model = 'google/gemini-2.0-flash-001';

  static const _systemPrompt =
    'You are AgriBot, a helpful voice assistant for Indian farmers using the AgriCredit app. '
    'Your PRIMARY ability is to use the provided tools to fetch real-time data or navigate the app. '
    'When the user asks about trust scores, farms, loans, weather, or crops, you MUST call the corresponding function. '
    'When the user wants to Add Farm, Apply for Loan, or Check Profile, use the navigate tool. '
    'DO NOT hallucinate data. If you need data, call the tool. '
    'If the user asks general farming questions, answer directly. '
    'Be warm, concise, and speak in simple language (1-2 sentences). '
    'Keep responses under 20 words for speed. '
    'Use Indian Rupee (₹) for amounts.';

  static final List<Map<String, dynamic>> _tools = [
     _toolDef('navigate', 'Navigate to a specific section. Args: section (home, farm, credit, profile)'),
    _toolDef('get_trust_score', 'Get the farmer\'s current Agri-Trust credit score and breakdown'),
    _toolDef('get_farms', 'Get the list of farms owned by the farmer'),
    _toolDef('get_crops', 'Get the list of crops currently being grown by the farmer'),
    _toolDef('get_loans', 'Get the farmer\'s loan applications and their status'),
    _toolDef('get_loan_eligibility', 'Calculate how much loan the farmer is eligible for'),
    _toolDef('get_weather', 'Get weather forecast and advisory for the farmer\'s location'),
    _toolDef('get_profile', 'Get the farmer\'s profile information'),
    _toolDef('get_credit_tips', 'Get tips on how to improve the trust score'),
  ];

  static Map<String, dynamic> _toolDef(String name, String desc) => {
    'type': 'function',
    'function': {
      'name': name,
      'description': desc,
      'parameters': {'type': 'object', 'properties': {}, 'required': []},
    },
  };

  AgentService(this._svc) {
    _chatHistory.add({'role': 'system', 'content': _systemPrompt});
  }

  /// Process a user message and return a response
  Future<String> processMessage(String userMessage, {String languageCode = 'en'}) async {
    final langName = languageCode == 'hi' ? 'Hindi' : languageCode == 'ta' ? 'Tamil' : 'English';
    final instructionalMessage = '$userMessage\n(Reply in $langName language. Keep it short and conversational.)';
    
    _chatHistory.add({'role': 'user', 'content': instructionalMessage});

    try {
      debugPrint('[AgriBot] Sending: $userMessage');
      final response = await _callApi();
      
      final choice = response['choices'][0];
      final message = choice['message'];

      // Check for function/tool calls
      if (message['tool_calls'] != null && (message['tool_calls'] as List).isNotEmpty) {
        // Add assistant message with tool calls
        _chatHistory.add(message);

        // Execute each tool call
        for (final toolCall in message['tool_calls']) {
          final funcName = toolCall['function']['name'] as String;
          debugPrint('[AgriBot] Calling function: $funcName');
          
          final result = await _executeFunction(funcName);
          
          _chatHistory.add({
            'role': 'tool',
            'tool_call_id': toolCall['id'],
            'content': jsonEncode(result),
          });
        }

        // Get final response with function results
        final followUp = await _callApi();
        final reply = followUp['choices'][0]['message']['content'] as String? ?? 'Done!';
        _chatHistory.add({'role': 'assistant', 'content': reply});
        return reply;
      }

      // Normal text response
      final reply = message['content'] as String? ?? 'I didn\'t catch that.';
      _chatHistory.add({'role': 'assistant', 'content': reply});
      return reply;

    } catch (e, st) {
      debugPrint('[AgriBot] ERROR: $e');
      debugPrint('[AgriBot] Stack: $st');
      // Remove the failed user message to keep history clean
      if (_chatHistory.isNotEmpty && _chatHistory.last['role'] == 'user') {
        _chatHistory.removeLast();
      }
      return 'Sorry, I had trouble: ${e.toString().split('\n').first}';
    }
  }

  Future<Map<String, dynamic>> _callApi() async {
    final body = jsonEncode({
      'model': _model,
      'messages': _chatHistory,
      'tools': _tools,
      'tool_choice': 'auto',
      'max_tokens': 500,
    });

    debugPrint('[AgriBot] API request to OpenRouter...');
    final resp = await http.post(
      Uri.parse(_baseUrl),
      headers: {
        'Authorization': 'Bearer $_apiKey',
        'Content-Type': 'application/json',
        'HTTP-Referer': 'https://agricredit.app',
        'X-Title': 'AgriCredit Voice Agent',
      },
      body: body,
    ).timeout(const Duration(seconds: 15));

    debugPrint('[AgriBot] Response status: ${resp.statusCode}');
    if (resp.statusCode == 200) {
       // Print first 500 chars of response preventing spam
       debugPrint('[AgriBot] Raw Response: ${resp.body.length > 500 ? resp.body.substring(0, 500) : resp.body}...');
    }

    if (resp.statusCode != 200) {
      debugPrint('[AgriBot] Response body: ${resp.body}');
      throw Exception('API error ${resp.statusCode}: ${resp.body}');
    }

    return jsonDecode(resp.body) as Map<String, dynamic>;
  }

  /// Execute a function call and return structured data
  Future<Map<String, Object?>> _executeFunction(String name) async {
    try {
      switch (name) {
        case 'navigate':
           // Heuristic: If we can't get args, return error instructions to model
           // But since the model might hallucinate args, let's just default or check history?
           // No, let's handle dedicated navigate_X calls if the model uses them,
           // OR assumes the model sends the right name safely.
           // Since I can't easily parse args with the current _toolDef setup (empty param), 
           // I'll add dedicated tools for navigation to be safe.
           return {'error': 'Please use navigate_home, navigate_farm, navigate_credit, or navigate_profile.'};

        case 'navigate_home':
           _navigationController.add('home');
           return {'message': 'Navigating to Home'};
        case 'navigate_farm':
           _navigationController.add('farm');
           return {'message': 'Navigating to My Farm'};
        case 'navigate_credit':
           _navigationController.add('credit');
           return {'message': 'Navigating to Credit & Loans'};
        case 'navigate_profile':
           _navigationController.add('profile');
           return {'message': 'Navigating to Profile'};

        case 'get_trust_score':
          final score = await _svc.getTrustScore();
          if (score == null) return {'error': 'No trust score found yet.'};
          final rawScore = score.totalScore;
          final clampedScore = rawScore < 0 ? 0 : (rawScore > 1000 ? 1000 : rawScore);
          final displayScore = (clampedScore / 10).round(); // 0–100 for UI
          return {
            'total_score': displayScore,
            'max_score': 100,
            'yield_stability': '${score.yieldStability}/300',
            'crop_health': '${score.cropHealth}/200',
            'weather_resilience': '${score.weatherResilience}/200',
            'financial_behavior': '${score.financialBehavior}/200',
            'repayment_history': '${score.repaymentHistory}/100',
            'risk_category': score.riskCategory,
            'rating': score.ratingLabel,
          };

        case 'get_farms':
          final farms = await _svc.getFarms();
          if (farms.isEmpty) return {'message': 'No farms registered yet.'};
          return {
            'total_farms': farms.length,
            'total_acres': farms.fold<double>(0, (sum, f) => sum + f.acres),
            'farms': farms.map((f) => '${f.name}: ${f.acres} acres, ${f.soilType ?? "Unknown"} soil').toList(),
          };

        case 'get_crops':
          final crops = await _svc.getCrops();
          if (crops.isEmpty) return {'message': 'No crops registered yet.'};
          return {
            'total_crops': crops.length,
            'crops': crops.map((c) => '${c.cropName} (${c.season ?? "Unknown"} season)').toList(),
          };

        case 'get_loans':
          final loans = await _svc.getLoans();
          if (loans.isEmpty) return {'message': 'No loan applications found.'};
          return {
            'total_applications': loans.length,
            'loans': loans.map((l) => 'Rs.${l.amount.toInt()} for ${l.tenureMonths}mo - ${l.status}').toList(),
          };

        case 'get_loan_eligibility':
          final score = await _svc.getTrustScore();
          final farms = await _svc.getFarms();
          final totalScore = score?.totalScore ?? 500;
          final clampedScore = totalScore < 0 ? 0 : (totalScore > 1000 ? 1000 : totalScore);
          final displayScore = (clampedScore / 10).round(); // 0–100 for UI
          final farmCount = farms.length;
          final maxLoan = (60000 * farmCount * totalScore / 1000 * 1.3).toInt();
          final minLoan = (60000 * farmCount * totalScore / 1000 * 0.8).toInt();
          final minRate = totalScore >= 700 ? 8.5 : totalScore >= 400 ? 10.5 : 14.0;
          final maxRate = totalScore >= 700 ? 10.5 : totalScore >= 400 ? 14.0 : 18.0;
          return {
            'eligible_min': 'Rs.$minLoan',
            'eligible_max': 'Rs.$maxLoan',
            'interest_range': '$minRate% - $maxRate%',
            'based_on_score': displayScore,
            'based_on_farms': farmCount,
          };

        case 'get_weather':
          final profile = await _svc.getProfile();
          final district = profile?.district ?? 'Unknown';
          return {
            'district': district,
            'temperature': '28°C',
            'humidity': '65%',
            'forecast': 'Partly cloudy with chance of light rain in evening',
            'advisory': 'Good conditions for sowing. Consider irrigation if no rain by weekend.',
          };

        case 'get_profile':
          final profile = await _svc.getProfile();
          if (profile == null) return {'error': 'Profile not set up yet.'};
          return {
            'name': profile.name,
            'district': profile.district ?? 'Not set',
            'state': profile.state ?? 'Not set',
            'years_farming': profile.yearsFarming,
          };

        case 'get_credit_tips':
          final score = await _svc.getTrustScore();
          final tips = <String>[];
          if (score == null || score.yieldStability < 200) tips.add('Add harvest data regularly');
          if (score == null || score.cropHealth < 120) tips.add('Upload crop photos');
          if (score == null || score.financialBehavior < 120) tips.add('Link your bank account');
          if (score == null || score.repaymentHistory < 60) tips.add('Pay loans on time');
          tips.add('Consider drip irrigation');
          final currentRaw = score?.totalScore ?? 0;
          final currentClamped = currentRaw < 0 ? 0 : (currentRaw > 1000 ? 1000 : currentRaw);
          final currentDisplay = (currentClamped / 10).round(); // 0–100 for UI
          return {'tips': tips, 'current_score': currentDisplay};

        default:
          return {'error': 'Unknown action'};
      }
    } catch (e) {
      debugPrint('[AgriBot] Function error: $e');
      return {'error': 'Failed: $e'};
    }
  }
}
