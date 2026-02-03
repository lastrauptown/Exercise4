import 'package:dialog_flowtter/dialog_flowtter.dart';

class DialogFlowService {
  late DialogFlowtter _dialogFlowtter;

  Future<void> init() async {
    _dialogFlowtter = await DialogFlowtter.fromFile(
      path: 'assets/dialogflow_auth.json',
      sessionId: 'user-123', // You might want to generate a unique ID per user/session
    );
  }

  Future<DetectIntentResponse?> sendMessage(String text) async {
    QueryInput queryInput = QueryInput(text: TextInput(text: text, languageCode: "en"));
    return await _dialogFlowtter.detectIntent(queryInput: queryInput);
  }

  void dispose() {
    _dialogFlowtter.dispose();
  }
}
