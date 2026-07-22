import 'package:flutter/material.dart';
import 'history.dart';

class RatingAndReview extends StatefulWidget {
  const RatingAndReview({super.key});

  @override
  State<RatingAndReview> createState() => _RatingAndReviewState();
}

class _RatingAndReviewState extends State<RatingAndReview> {
  int rating = 0;
  final TextEditingController reviewController = TextEditingController();

  @override
  void dispose() {
    reviewController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Rating and Review',
          style: TextStyle(
            color: Color(0xff3C3C3C),
            fontWeight: FontWeight.w500,
            fontSize: 16,
          ),
        ),
        elevation: 4,
        shadowColor: Colors.black26,
        backgroundColor: const Color(0xffFEFEFE),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Center(
                child: Image.asset(
                  "assets/cuate1.png",
                  width: 181.2,
                  height: 166,
                ),
              ),
              const SizedBox(height: 20),
              const Center(
                child: Text(
                  "How's your order this time?",
                  style: TextStyle(
                    color: Color(0xFF5D4037),
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 30),
              const Text(
                "Rating",
                style: TextStyle(
                  color: Color(0xFF5D4037),
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  return GestureDetector(
                    onTap: () => setState(() => rating = index + 1),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          const Icon(Icons.star, size: 48, color: Color(0xFF8D6E63)),
                          Icon(
                            Icons.star,
                            size: 34,
                            color: index < rating ? const Color(0xFFFFD232) : Colors.white,
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 15),
              const Text(
                "Review",
                style: TextStyle(
                  color: Color(0xFF5D4037),
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                height: 103,
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: const Color(0xFF8D6E63), width: 0.5),
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.all(10),
                child: TextField(
                  controller: reviewController,
                  maxLines: null,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: "Tell us about your order experience",
                    hintStyle: TextStyle(color: Color(0xFF5D4037), fontSize: 13),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                "Reviews will be visible to the public",
                style: TextStyle(
                  color: Color(0xFF5D4037),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 97),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => History(
                          reviewText: reviewController.text,
                          rating: rating, // ← بعتنا الـ rating
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff5D4037),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 55),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text("Send a review"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}