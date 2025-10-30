import 'dart:math';
import 'package:flutter/material.dart';

class QuotePage extends StatefulWidget {
  const QuotePage({super.key});

  @override
  State<QuotePage> createState() => _QuotePageState();
}

class _QuotePageState extends State<QuotePage> {
  String _currentQuote = "“I'm not lazy, I'm just on energy-saving mode.”";

  final List<String> motivationalQuotes = [
    "“Push yourself, because no one else is going to do it for you.”",
    "“The harder you work for something, the greater you’ll feel when you achieve it.”",
    "“Don’t stop until you’re proud.”",
    "“Success doesn’t come from what you do occasionally, it comes from what you do consistently.”",
  ];

  final List<String> inspirationalQuotes = [
    "“Believe you can and you’re halfway there.”",
    "“Keep your face always toward the sunshine—and shadows will fall behind you.”",
    "“It always seems impossible until it’s done.”",
    "“Start where you are. Use what you have. Do what you can.”",
  ];

  final List<String> funnyQuotes = [
    "“I’m on a seafood diet. I see food and I eat it.”",
    "“I used to think I was indecisive, but now I’m not too sure.”",
    "“I’m not arguing, I’m just explaining why I’m right.”",
    "“I’m on energy-saving mode — forever.”",
  ];

  final List<String> loveQuotes = [
    "“Love is not what you say. Love is what you do.”",
    "“You are my today and all of my tomorrows.”",
    "“I saw that you were perfect, and so I loved you.”",
    "“Every love story is beautiful, but ours is my favorite.”",
  ];

  final Random _random = Random();

  void _changeQuote(List<String> quotes) {
    setState(() {
      _currentQuote = quotes[_random.nextInt(quotes.length)];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey, // same as LoginPage background
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey[800], // dark gray box
              borderRadius: BorderRadius.circular(15),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black,
                  blurRadius: 10,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "Quotes Generator",
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontFamily: 'Merriweather',
                  ),
                ),
                const SizedBox(height: 25),

                // Quote box
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.grey[700], // slightly lighter dark gray
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _currentQuote,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                      fontFamily: 'Merriweather',
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 30),
                const Text(
                  "Select a Quote Category below",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontFamily: 'Merriweather',
                  ),
                ),
                const SizedBox(height: 20),

                QuoteButton(
                  text: "Motivational Quotes",
                  onPressed: () => _changeQuote(motivationalQuotes),
                ),
                QuoteButton(
                  text: "Inspirational Quotes",
                  onPressed: () => _changeQuote(inspirationalQuotes),
                ),
                QuoteButton(
                  text: "Funny Quotes",
                  onPressed: () => _changeQuote(funnyQuotes),
                ),
                QuoteButton(
                  text: "Love Quotes",
                  onPressed: () => _changeQuote(loveQuotes),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class QuoteButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;

  const QuoteButton({super.key, required this.text, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.grey[300], // light gray button
            padding: const EdgeInsets.symmetric(vertical: 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            shadowColor: Colors.black,
            elevation: 5,
          ),
          onPressed: onPressed,
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.black, // darker text for contrast
              fontFamily: 'Merriweather',
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
