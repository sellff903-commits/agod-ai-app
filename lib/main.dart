import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.deepPurple, brightness: Brightness.dark),
      home: HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // 🔑 API KEYS SET (As per your request)
  final String geminiKey = "AIzaSyDx7aiEkvmvbHWkGOItIWiL7iCeqPkG-1I"; // 1st Priority
  final String openRouterKey = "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"; // 2nd Priority
  final String deepAiKey = "01f90308-55b0-4e23-8bb4-401d0f93013c"; // 3rd (Image)
  final String huggingFaceKey = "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"; // 4th (Emergency)
  final String poeKey = "sk-poe-cFck7fV0tDv6YnztSNp-PQ_-YCyaTxPr35x4PzOrHX4"; // 5th (Extra)

  TextEditingController controller = TextEditingController();
  String result = "Type something and click Text AI";
  String imageUrl = "";
  bool isLoading = false;

  // 🔥 HIGH QUALITY TEXT GENERATION (Multi-Backend)
  Future<void> generateText() async {
    setState(() { isLoading = true; result = "AI is thinking..."; });
    
    try {
      // 1. Trying Gemini (Main)
      final res = await http.post(
        Uri.parse("https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent?key=$geminiKey"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"contents": [{"parts": [{"text": controller.text}]}]}),
      );

      if (res.statusCode == 200) {
        var data = jsonDecode(res.body);
        setState(() { result = data["candidates"][0]["content"]["parts"][0]["text"]; isLoading = false; });
      } else {
        throw Exception("Gemini Failed");
      }
    } catch (e) {
      // 2. Fallback to OpenRouter (Backend)
      try {
        final res = await http.post(
          Uri.parse("https://openrouter.ai/api/v1/chat/completions"),
          headers: {"Authorization": "Bearer $openRouterKey", "Content-Type": "application/json"},
          body: jsonEncode({
            "model": "mistralai/mistral-7b-instruct",
            "messages": [{"role": "user", "content": controller.text}]
          }),
        );
        var data = jsonDecode(res.body);
        setState(() { result = data["choices"][0]["message"]["content"]; isLoading = false; });
      } catch (err) {
        setState(() { result = "Error: All AI Backends failed. Check API Keys."; isLoading = false; });
      }
    }
  }

  // 🖼 IMAGE GENERATION
  Future<void> generateImage() async {
    setState(() { isLoading = true; imageUrl = ""; });
    try {
      final res = await http.post(
        Uri.parse("https://api.deepai.org/api/text2img"),
        headers: {"api-key": deepAiKey},
        body: {"text": controller.text},
      );
      var data = jsonDecode(res.body);
      setState(() { imageUrl = data["output_url"]; isLoading = false; });
    } catch (e) {
      setState(() { result = "Image AI Failed."; isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("AGOD AI Creator")),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(15),
        child: Column(
          children: [
            TextField(
              controller: controller,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: "Enter your prompt here...",
                border: OutlineInputBorder(),
                filled: true,
              ),
            ),
            SizedBox(height: 15),
            if (isLoading) CircularProgressIndicator(),
            Row(
              children: [
                Expanded(child: ElevatedButton(onPressed: generateText, child: Text("Text AI"))),
                SizedBox(width: 10),
                Expanded(child: ElevatedButton(onPressed: generateImage, child: Text("Image AI"))),
              ],
            ),
            SizedBox(height: 20),
            if (imageUrl.isNotEmpty) Image.network(imageUrl),
            SizedBox(height: 20),
            Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(color: Colors.grey[900], borderRadius: BorderRadius.circular(10)),
              child: SelectableText(result),
            ),
          ],
        ),
      ),
    );
  }
}

