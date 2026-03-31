import '../models/decision_result.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter/foundation.dart';

class DecisionService extends ChangeNotifier{

  DecisionResult? currentResult;
  bool isLoading = false;
  String? errorMessage;

  final String _apiKey = '';

  Future<void> analyzeDecision(String decisionPromt) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();


    try {
      final model = GenerativeModel(model: 'gemini-2.5-flash', apiKey: _apiKey);
      final promt = '''
      You are an expert decision-making. The user is trying to make a decision: "$decisionPromt".
      Please provide exactly 3 section of markdown:
      1. ### Pros and Cons
      Provide a detailed pros and cons list.
      2. ### Comparison Table
      If applicable, provide a comparison table comparing the main alternatives.
      3.  SWOT Analysis
      Provide a SWOT (Strengths, Weaknesses, Oppurtunities, Threats) analysis for the decision.
      
      Ensure the markdown is well-formatted and east to read. Do not include extra text outside of the headers.
      ''';

      final response = await model.generateContent([Content.text(promt)]);

      currentResult = _parseResponse(response.text ?? '', decisionPromt);

    } catch(e) {
      errorMessage = 'Failed: $e';
    }finally {
      isLoading = false;
      notifyListeners();
    }
  }

  DecisionResult _parseResponse(String text, String decision) {
    final parts = text.split('###');
    return DecisionResult(
      decision: decision,
      prosAndCons: parts.length > 1 ?parts [1] : text ,
      comparisonTable: parts.length > 2 ? parts[2] : 'No table',
      swotAnalysis: parts.length > 3 ? parts[3] : 'No SWOT',
    );
  }

}