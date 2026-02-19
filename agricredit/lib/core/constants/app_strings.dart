class AppStrings {
  static String get(String key, String langCode) {
    if (!_data.containsKey(key)) return key;
    return _data[key]?[langCode] ?? _data[key]?['en'] ?? key;
  }

  static const _data = {
    // General
    'welcome_back': {
      'en': 'Welcome back,',
      'hi': 'वापसी पर स्वागत है,',
      'ta': 'நல்வரவு,'
    },
    'good_morning': {
      'en': 'Good Morning',
      'hi': 'सुप्रभात',
      'ta': 'காலை வணக்கம்'
    },
    'good_afternoon': {
      'en': 'Good Afternoon',
      'hi': 'शुभ दोपहर',
      'ta': 'மதிய வணக்கம்'
    },
    'good_evening': {
      'en': 'Good Evening',
      'hi': 'शुभ संध्या',
      'ta': 'மாலை வணக்கம்'
    },

    // Home Tab
    'credit_score': {
      'en': 'Credit Score',
      'hi': 'क्रेडिट स्कोर',
      'ta': 'கடன் மதிப்பீடு'
    },
    'active_loans': {
      'en': 'Active Loans',
      'hi': 'सक्रिय ऋण',
      'ta': 'செயலில் உள்ள கடன்கள்'
    },
    'my_farms': {
      'en': 'My Farms',
      'hi': 'मेरे खेत',
      'ta': 'என் பண்ணைகள்'
    },
    'weather_forecast': {
      'en': 'Weather Forecast',
      'hi': 'मौसम पूर्वानुमान',
      'ta': 'வானிலை முன்னறிவிப்பு'
    },
    'ask_agent': {
      'en': 'Ask AgriBot',
      'hi': 'एग्रीबॉट से पूछें',
      'ta': 'அக்ரிபாட் கேளுங்கள்'
    },
    'tap_to_speak': {
      'en': 'Tap to speak',
      'hi': 'बोलने के लिए टैप करें',
      'ta': 'பேச தட்டவும்'
    },

    // Credit Tab
    'your_trust_score': {
      'en': 'Your Trust Score',
      'hi': 'आपका ट्रस्ट स्कोर',
      'ta': 'உங்கள் நம்பிக்கை மதிப்பெண்'
    },
    'excellent': {
      'en': 'Excellent',
      'hi': 'उत्कृष्ट',
      'ta': 'சிறப்பானது'
    },
    'loan_eligibility': {
      'en': 'Loan Eligibility',
      'hi': 'ऋण पात्रता',
      'ta': 'கடன் தகுதி'
    },
    'apply_new_loan': {
      'en': 'Apply New Loan',
      'hi': 'नया ऋण आवेदन',
      'ta': 'புதிய கடன் விண்ணப்பிக்கவும்'
    },

    // Farm Tab
    'add_farm': {
      'en': 'Add Farm',
      'hi': 'खेत जोड़ें',
      'ta': 'பண்ணை சேர்'
    },
    'total_acres': {
      'en': 'Total Acres',
      'hi': 'कुल एकड़',
      'ta': 'மொத்த ஏக்கர்'
    },

    // Profile Tab
    'profile': {
      'en': 'Profile',
      'hi': 'प्रोफाइल',
      'ta': 'சுயவிவரம்'
    },
    'settings': {
      'en': 'Settings',
      'hi': 'सेटिंग्स',
      'ta': 'அமைப்புகள்'
    },
    'language': {
      'en': 'Language',
      'hi': 'भाषा',
      'ta': 'மொழி'
    },
    'help_support': {
      'en': 'Help & Support',
      'hi': 'सहायता और समर्थन',
      'ta': 'உதவி & ஆதரவு'
    },
    'logout': {
      'en': 'Logout',
      'hi': 'लॉग आउट',
      'ta': 'வெளியேறு'
    },

    // Voice Agent
    'listening': {
      'en': 'Listening...',
      'hi': 'सुन रहा हूँ...',
      'ta': 'கேட்கிறது...'
    },
    'thinking': {
      'en': 'Thinking...',
      'hi': 'सोच रहा हूँ...',
      'ta': 'யோசிக்கிறது...'
    },
    'agribot': {
      'en': 'AgriBot',
      'hi': 'एग्रीबॉट',
      'ta': 'அக்ரிபாட்'
    },
    'didnt_catch': {
      'en': "I didn't catch that. Tap to speak.",
      'hi': "ਮैं समझ नहीं पाया। बोलने के लिए टैप करें।",
      'ta': "என்னால் புரிந்து கொள்ள முடியவில்லை. பேச தட்டவும்."
    },
    'error_occurred': {
      'en': "Sorry, I encountered an error.",
      'hi': "क्षमा करें, कोई त्रुटि हुई।",
      'ta': "மன்னிக்கவும், ஒரு பிழை ஏற்பட்டது."
    },

    // Extra Home Keys
    'acres': {
      'en': 'Acres',
      'hi': 'एकड़',
      'ta': 'ஏக்கர்'
    },
    'crops': {
      'en': 'Crops',
      'hi': 'फसलें',
      'ta': 'பயிர்கள்'
    },
    'weather_today': {
      'en': 'Weather Today',
      'hi': 'आज का मौसम',
      'ta': 'இன்றைய வானிலை'
    },
    'humidity': {
      'en': 'Humidity',
      'hi': 'नमी',
      'ta': 'ஈரப்பதம்'
    },
    'wind': {
      'en': 'Wind',
      'hi': 'हवा',
      'ta': 'காற்று'
    },
    'rain': {
      'en': 'Rain',
      'hi': 'बारिश',
      'ta': 'மழை'
    },
    'min_rate': {
      'en': 'Min Rate',
      'hi': 'न्यूनतम दर',
      'ta': 'குறைந்தபட்ச விகிதம்'
    },
    'max_tenure': {
      'en': 'Max Tenure',
      'hi': 'अधिकतम अवधि',
      'ta': 'அதிகபட்ச காலம்'
    },
    'risk': {
      'en': 'Risk',
      'hi': 'जोखिम',
      'ta': 'ஆபத்து'
    },
    'eligible': {
      'en': 'Eligible',
      'hi': 'योग्य',
      'ta': 'தகுதியானது'
    },
    'kyc_verified': {
      'en': 'KYC Verified',
      'hi': 'KYC सत्यापित',
      'ta': 'KYC சரிபார்க்கப்பட்டது'
    },
    'based_on_score': {
      'en': 'Based on Trust Score & registered farms',
      'hi': 'ट्रस्ट स्कोर और पंजीकृत खेतों के आधार पर',
      'ta': 'நம்பிக்கை மதிப்பீடு மற்றும் பண்ணைகளின் அடிப்படையில்'
    },

    // Farm Tab Extra
    'your_farms': {
      'en': 'Your Farms',
      'hi': 'आपके खेत',
      'ta': 'உங்கள் பண்ணைகள்'
    },
    'location': {
      'en': 'Location',
      'hi': 'स्थान',
      'ta': 'இடம்'
    },
    'view_details': {
      'en': 'View Details',
      'hi': 'विवरण देखें',
      'ta': 'விவரங்களைப் பார்க்க'
    },
    'no_farms': {
      'en': 'No farms added yet.',
      'hi': 'अभी तक कोई खेत नहीं जोड़ा गया।',
      'ta': 'இன்னும் பண்ணைகள் சேர்க்கப்படவில்லை.'
    },

    // Credit Tab Extra
    'loan_details': {
      'en': 'Loan Details',
      'hi': 'ऋण विवरण',
      'ta': 'கடன் விவரங்கள்'
    },
    'amount': {
      'en': 'Amount',
      'hi': 'राशि',
      'ta': 'தொகை'
    },
    'interest_rate': {
      'en': 'Interest Rate',
      'hi': 'ब्याज दर',
      'ta': 'வட்டி விகிதம்'
    },
    'tenure': {
      'en': 'Tenure',
      'hi': 'अवधि',
      'ta': 'காலம்'
    },
    'emi': {
      'en': 'EMI',
      'hi': 'ईएमआई',
      'ta': 'EMI'
    },
    'next_payment': {
      'en': 'Next Payment',
      'hi': 'अगला भुगतान',
      'ta': 'அடுத்த கட்டணம்'
    },
    'pay_now': {
      'en': 'Pay Now',
      'hi': 'अभी भुगतान करें',
      'ta': 'இப்போது செலுத்துங்கள்'
    },
    'no_active_loans': {
      'en': 'No active loans.',
      'hi': 'कोई सक्रिय ऋण नहीं।',
      'ta': 'செயலில் உள்ள கடன்கள் இல்லை.'
    },

    // Profile Tab Extra
    'edit_profile': {
      'en': 'Edit Profile',
      'hi': 'प्रोफाइल संपादित करें',
      'ta': 'சுயவிவரத்தைத் திருத்து'
    },
    'notifications': {
      'en': 'Notifications',
      'hi': 'सूचनाएं',
      'ta': 'அறிவிப்புகள்'
    },
    'privacy_policy': {
      'en': 'Privacy Policy',
      'hi': 'गोपनीयता नीति',
      'ta': 'தனியுரிமைக் கொள்கை'
    },
    'terms_conditions': {
      'en': 'Terms & Conditions',
      'hi': 'नियम और शर्तें',
      'ta': 'விதிமுறைகள் & நிபந்தனைகள்'
    },

    // Loan Process
    'loan_application': {
      'en': 'Loan Application',
      'hi': 'ऋण आवेदन',
      'ta': 'கடன் விண்ணப்பம்'
    },
    'review': {
      'en': 'Review',
      'hi': 'समीक्षा',
      'ta': 'மதிப்பாய்வு'
    },
    'submit': {
      'en': 'Submit',
      'hi': 'जमा करें',
      'ta': 'சமர்ப்பிக்க'
    },
    'select_loan_amount': {
      'en': 'Select Loan Amount',
      'hi': 'ऋण राशि चुनें',
      'ta': 'கடன் தொகையை தேர்வு செய்யவும்'
    },
    'select_tenure': {
      'en': 'Select Tenure',
      'hi': 'अवधि चुनें',
      'ta': 'காலத்தை தேர்வு செய்யவும்'
    },
    'months': {
      'en': 'months',
      'hi': 'महीने',
      'ta': 'மாதங்கள்'
    },
    'monthly_emi': {
      'en': 'Monthly EMI',
      'hi': 'मासिक ईएमआई',
      'ta': 'மாதாந்திர EMI'
    },
    'total_payable': {
      'en': 'Total Payable',
      'hi': 'कुल भुगतान',
      'ta': 'மொத்த கட்டணம்'
    },
    'proceed_to_submit': {
      'en': 'Proceed to Submit',
      'hi': 'जमा करने के लिए आगे बढ़ें',
      'ta': 'சமர்ப்பிக்க தொடரவும்'
    },
    'consent_submit': {
      'en': 'Consent & Submit',
      'hi': 'सहमति और जमा करें',
      'ta': 'அனுமதி & சமர்ப்பிக்க'
    },
    'consent_text': {
      'en': 'By submitting, I consent to share my Agri-Trust Score, farm data, and financial records with lending institutions. I confirm all information is accurate.',
      'hi': 'जमा करके, मैं अपनी एग्री-ट्रस्ट स्कोर, खेत डेटा, और वित्तीय रिकॉर्ड उधार संस्थानों के साथ साझा करने की सहमति देता/देती हूँ। मैं पुष्टि करता/करती हूँ कि सभी जानकारी सटीक है।',
      'ta': 'சமர்ப்பிப்பதன் மூலம், என் Agri-Trust Score, பண்ணை தரவு, மற்றும் நிதி பதிவுகளை கடன் வழங்கும் நிறுவனங்களுடன் பகிர்ந்து கொள்ள நான் சம்மதிக்கிறேன். அனைத்து தகவலும் சரியானது என்பதையும் நான் உறுதிப்படுத்துகிறேன்.'
    },
    'loan_application_submitted': {
      'en': 'Loan Application Submitted!',
      'hi': 'ऋण आवेदन जमा हो गया!',
      'ta': 'கடன் விண்ணப்பம் சமர்ப்பிக்கப்பட்டது!'
    },
    'failed_to_submit': {
      'en': 'Failed to submit application',
      'hi': 'आवेदन जमा करने में विफल',
      'ta': 'விண்ணப்பத்தை சமர்ப்பிக்க முடியவில்லை'
    },
    'submit_application': {
      'en': 'Submit Application',
      'hi': 'आवेदन जमा करें',
      'ta': 'விண்ணப்பத்தை சமர்ப்பிக்க'
    },
    'continue': {
      'en': 'Continue',
      'hi': 'जारी रखें',
      'ta': 'தொடரவும்'
    },

    // Credit and Loan Overview
    'score_breakdown': {
      'en': 'Score Breakdown',
      'hi': 'स्कोर ब्रेकडाउन',
      'ta': 'மதிப்பெண் பிரிவு'
    },
    'yield_stability': {
      'en': 'Yield Stability',
      'hi': 'उपज स्थिरता',
      'ta': 'விளைச்சல் நிலைத்தன்மை'
    },
    'crop_health': {
      'en': 'Crop Health',
      'hi': 'फसल स्वास्थ्य',
      'ta': 'பயிர் நலம்'
    },
    'weather_resilience': {
      'en': 'Weather Resilience',
      'hi': 'मौसम लचीलापन',
      'ta': 'வானிலை தாங்கும் திறன்'
    },
    'financial_behavior': {
      'en': 'Financial Behavior',
      'hi': 'वित्तीय व्यवहार',
      'ta': 'நிதி நடத்தை'
    },
    'repayment_history': {
      'en': 'Repayment History',
      'hi': 'भुगतान इतिहास',
      'ta': 'கட்டணம் செலுத்திய வரலாறு'
    },
    'eligible_range': {
      'en': 'Eligible Range',
      'hi': 'पात्रता सीमा',
      'ta': 'தகுதி வரம்பு'
    },
    'your_eligibility': {
      'en': 'Your Eligibility',
      'hi': 'आपकी पात्रता',
      'ta': 'உங்கள் தகுதி'
    },
    'pre_approved': {
      'en': 'Pre-Approved',
      'hi': 'पूर्व-अनुमोदित',
      'ta': 'முன்-அனுமதிக்கப்பட்டது'
    },
    'loan_access': {
      'en': 'Loan Access',
      'hi': 'ऋण उपलब्धता',
      'ta': 'கடன் அணுகல்'
    },
    'your_applications': {
      'en': 'Your Applications',
      'hi': 'आपके आवेदन',
      'ta': 'உங்கள் விண்ணப்பங்கள்'
    },
    'interest': {
      'en': 'Interest',
      'hi': 'ब्याज',
      'ta': 'வட்டி'
    },
    'tenure_label': {
      'en': 'Tenure',
      'hi': 'अवधि',
      'ta': 'காலம்'
    },
    'farms': {
      'en': 'Farms',
      'hi': 'खेत',
      'ta': 'பண்ணைகள்'
    },
    'not_eligible_min_50k': {
      'en': 'Not Eligible (Min ₹50k)',
      'hi': 'पात्र नहीं (न्यूनतम ₹50k)',
      'ta': 'தகுதி இல்லை (குறைந்தது ₹50k)'
    },
    'registered_farms': {
      'en': 'registered farms',
      'hi': 'पंजीकृत खेत',
      'ta': 'பதிவு செய்யப்பட்ட பண்ணைகள்'
    },
    'sunny': {
      'en': 'Sunny',
      'hi': 'धूप',
      'ta': 'சூரிய இடை'
    },

    // Login / Auth
    'login_tagline': {
      'en': 'Smart Credit for Indian Farmers',
      'hi': 'भारतीय किसानों के लिए स्मार्ट क्रेडिट',
      'ta': 'இந்திய விவசாயிகளுக்கான ஸ்மார்ட் கடன்'
    },
    'login_security_tag': {
      'en': 'RBI Compliant · 256-bit Encrypted',
      'hi': 'RBI अनुरूप · 256-बिट एन्क्रिप्टेड',
      'ta': 'RBI விதிமுறைகளுக்கு ஏற்ப · 256-பிட் மறைகுறியாக்கம்'
    },
    'login_to_account': {
      'en': 'Login to Account',
      'hi': 'खाते में लॉगिन करें',
      'ta': 'கணக்கில் உள்நுழையவும்'
    },
    'create_new_account': {
      'en': 'Create New Account',
      'hi': 'नया खाता बनाएं',
      'ta': 'புதிய கணக்கை உருவாக்கவும்'
    },
    'secure': {
      'en': 'Secure',
      'hi': 'सुरक्षित',
      'ta': 'பாதுகாப்பான'
    },
    'instant': {
      'en': 'Instant',
      'hi': 'तुरंत',
      'ta': 'உடனடி'
    },
    'bank_ready': {
      'en': 'Bank Ready',
      'hi': 'बैंक के लिए तैयार',
      'ta': 'வங்கிக்குத் தயாராக'
    },

    // Profile / Settings
    'select_language': {
      'en': 'Select Language',
      'hi': 'भाषा चुनें',
      'ta': 'மொழியைத் தேர்ந்தெடுக்கவும்'
    },
    'farmer_label': {
      'en': 'Farmer',
      'hi': 'किसान',
      'ta': 'விவசாயி'
    },
    'score': {
      'en': 'Score',
      'hi': 'स्कोर',
      'ta': 'மதிப்பெண்'
    },
    'years': {
      'en': 'Years',
      'hi': 'साल',
      'ta': 'ஆண்டுகள்'
    },
    'aadhaar': {
      'en': 'Aadhaar',
      'hi': 'आधार',
      'ta': 'ஆதார்'
    },
    'kyc_verified_label': {
      'en': 'KYC Verified',
      'hi': 'KYC सत्यापित',
      'ta': 'KYC சரிபார்க்கப்பட்டது'
    },
    'not_linked': {
      'en': 'Not Linked',
      'hi': 'लिंक नहीं है',
      'ta': 'இணைக்கப்படவில்லை'
    },
    'kisan_id': {
      'en': 'Kisan ID',
      'hi': 'किसान आईडी',
      'ta': 'கிசான் ஐடி'
    },
    'active': {
      'en': 'Active',
      'hi': 'सक्रिय',
      'ta': 'செயலில்'
    },
    'bank_account': {
      'en': 'Bank Account',
      'hi': 'बैंक खाता',
      'ta': 'வங்கி கணக்கு'
    },
    'bank': {
      'en': 'Bank',
      'hi': 'बैंक',
      'ta': 'வங்கி'
    },
    'account': {
      'en': 'Account',
      'hi': 'खाता',
      'ta': 'கணக்கு'
    },
    'status': {
      'en': 'Status',
      'hi': 'स्थिति',
      'ta': 'நிலை'
    },
    'verified': {
      'en': 'Verified',
      'hi': 'सत्यापित',
      'ta': 'சரிபார்க்கப்பட்டது'
    },
    'about_agricredit': {
      'en': 'About AgriCredit',
      'hi': 'एग्रीक्रेडिट के बारे में',
      'ta': 'அக்ரிகிரெடிட் பற்றி'
    },

    // Risk labels
    'low': {
      'en': 'Low',
      'hi': 'कम',
      'ta': 'குறைவு'
    },
    'medium': {
      'en': 'Medium',
      'hi': 'मध्यम',
      'ta': 'மிதமான'
    },

    // Farm Add / Edit
    'confirm_location': {
      'en': 'Confirm Location',
      'hi': 'स्थान की पुष्टि करें',
      'ta': 'இடத்தை உறுதிப்படுத்தவும்'
    },
    'farm_details': {
      'en': 'Farm Details',
      'hi': 'फार्म विवरण',
      'ta': 'பண்ணை விவரங்கள்'
    },
    'farm_name': {
      'en': 'Farm Name',
      'hi': 'फार्म का नाम',
      'ta': 'பண்ணை பெயர்'
    },
    'area_acres': {
      'en': 'Area (Acres)',
      'hi': 'क्षेत्र (एकड़)',
      'ta': 'பரப்பு (ஏக்கர்)'
    },
    'soil_type': {
      'en': 'Soil Type',
      'hi': 'मिट्टी का प्रकार',
      'ta': 'மண் வகை'
    },
    'irrigation_type': {
      'en': 'Irrigation Type',
      'hi': 'सिंचाई का प्रकार',
      'ta': 'பாசன வகை'
    },
    'crop': {
      'en': 'Crop',
      'hi': 'फसल',
      'ta': 'பயிர்'
    },
    'season': {
      'en': 'Season',
      'hi': 'सीजन',
      'ta': '஋து'
    },
    'sowing_date': {
      'en': 'Sowing Date',
      'hi': 'बुवाई की तिथि',
      'ta': 'விதைப்பு தேதி'
    },
    'expected_harvest': {
      'en': 'Expected Harvest',
      'hi': 'अनुमानित कटाई',
      'ta': 'எதிர்பார்க்கப்படும் அறுவடை'
    },
    'save_farm': {
      'en': 'Save Farm',
      'hi': 'फार्म सहेजें',
      'ta': 'பண்ணையை சேமிக்கவும்'
    },
    'please_fill_all_fields': {
      'en': 'Please fill all fields',
      'hi': 'कृपया सभी विवरण भरें',
      'ta': 'தயவுசெய்து அனைத்து புலங்களையும் நிரப்பவும்'
    },
    'failed_to_save_farm': {
      'en': 'Failed to save farm',
      'hi': 'फार्म सहेजने में विफल',
      'ta': 'பண்ணையை சேமிக்க முடியவில்லை'
    },
    'edit_farm': {
      'en': 'Edit Farm',
      'hi': 'फार्म संपादित करें',
      'ta': 'பண்ணையைத் திருத்தவும்'
    },
    'edit_location': {
      'en': 'Edit Location',
      'hi': 'स्थान संपादित करें',
      'ta': 'இடத்தைத் திருத்தவும்'
    },
    'use_current': {
      'en': 'Use Current',
      'hi': 'वर्तमान स्थान',
      'ta': 'தற்போதைய இடம்'
    },
    'save_changes': {
      'en': 'Save Changes',
      'hi': 'परिवर्तन सहेजें',
      'ta': 'மாற்றங்களை சேமிக்கவும்'
    },
    'select_date': {
      'en': 'Select date',
      'hi': 'तिथि चुनें',
      'ta': 'தேதியைத் தேர்வு செய்க'
    },
    'size': {
      'en': 'Size',
      'hi': 'आकार',
      'ta': 'அளவு'
    },
    'irrigation': {
      'en': 'Irrigation',
      'hi': 'सिंचाई',
      'ta': 'பாசனம்'
    },
    'soil': {
      'en': 'Soil',
      'hi': 'मिट्टी',
      'ta': 'மண்'
    },
  };
}
