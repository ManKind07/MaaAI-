import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

// ---------------------------------------------------------------------------
// 1. APP ENTRY POINT & THEME CONFIGURATION
// ---------------------------------------------------------------------------

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => UserDataProvider()),
      ],
      child: const MaaApp(),
    ),
  );
}

class MaaApp extends StatelessWidget {
  const MaaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Maa Financial',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(
          0xFFF9F7F2,
        ), // Cream/Off-white background
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE07A5F), // Terracotta (Maa's warmth)
          primary: const Color(0xFFE07A5F),
          secondary: const Color(0xFF2A9D8F), // Emerald Green (Money)
          surface: const Color(0xFFFFFFFF),
          onSurface: const Color(0xFF264653), // Dark Slate
        ),
        textTheme: GoogleFonts.poppinsTextTheme(Theme.of(context).textTheme),
      ),
      home: const ConsumerWrapper(),
    );
  }
}

// Simple wrapper to handle Onboarding vs Home state
class ConsumerWrapper extends StatelessWidget {
  const ConsumerWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return auth.hasOnboarded ? const HomePage() : const OnboardingScreen();
  }
}

// ---------------------------------------------------------------------------
// 2. STATE MANAGEMENT (MOCK BACKEND FOR DJANGO INTEGRATION)
// ---------------------------------------------------------------------------

class AuthProvider extends ChangeNotifier {
  bool _hasOnboarded = false;
  bool get hasOnboarded => _hasOnboarded;

  void completeOnboarding() {
    _hasOnboarded = true;
    notifyListeners();
  }
}

class UserDataProvider extends ChangeNotifier {
  // This simulates data we will eventually fetch from Django/FastAPI
  double totalBalance = 25000.0;
  double lockedAmount = 18000.0; // Rent, EMI, Utilities
  double dailyLimit = 500.0;
  double todaySpent = 120.0;

  double get freeToSpend => totalBalance - lockedAmount;

  // Maa's Mood Logic
  String get maaMood {
    if (todaySpent > dailyLimit) return "Angry";
    if (todaySpent > (dailyLimit * 0.8)) return "Worried";
    return "Happy";
  }

  String get maaMessage {
    if (todaySpent > dailyLimit) return "Bas kar! No more spending today.";
    if (todaySpent > (dailyLimit * 0.8))
      return "Watch it. You are working for free now.";
    return "I am proud of you beta. Keep saving.";
  }
}

// ---------------------------------------------------------------------------
// 3. ONBOARDING SCREEN
// ---------------------------------------------------------------------------

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  final List<Map<String, String>> _pages = [
    {
      "title": "Instant Payments,\nInstant Regret?",
      "desc":
          "UPI made spending easy. We make sure you don't spend what you don't have.",
      "icon": "💸",
    },
    {
      "title": "Meet Maa,\nYour Financial Guardian",
      "desc":
          "She locks your rent & bills automatically. She scolds you if you overspend.",
      "icon": "👵🏽",
    },
    {
      "title": "Build Wealth,\nNot Just Bills",
      "desc":
          "Turn your impulse money into investments. Make your mother proud.",
      "icon": "📈",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _controller,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  return OnboardingContent(
                    title: _pages[index]["title"]!,
                    desc: _pages[index]["desc"]!,
                    emoji: _pages[index]["icon"]!,
                  );
                },
              ),
            ),
            // Pagination Dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _pages.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  height: 8,
                  width: _currentPage == index ? 24 : 8,
                  decoration: BoxDecoration(
                    color: _currentPage == index
                        ? Theme.of(context).primaryColor
                        : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
            // Action Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 4,
                  ),
                  onPressed: () {
                    if (_currentPage == _pages.length - 1) {
                      Provider.of<AuthProvider>(
                        context,
                        listen: false,
                      ).completeOnboarding();
                    } else {
                      _controller.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    }
                  },
                  child: Text(
                    _currentPage == _pages.length - 1
                        ? "Touch Feet to Start" // Cultural touch
                        : "Next",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OnboardingContent extends StatelessWidget {
  final String title;
  final String desc;
  final String emoji;

  const OnboardingContent({
    super.key,
    required this.title,
    required this.desc,
    required this.emoji,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            emoji,
            style: const TextStyle(fontSize: 100),
          ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
          const SizedBox(height: 40),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF264653),
              height: 1.2,
            ),
          ).animate().fadeIn().slideY(begin: 0.3, end: 0),
          const SizedBox(height: 16),
          Text(
            desc,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
              height: 1.5,
            ),
          ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.3, end: 0),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 4. HOME SCREEN (DASHBOARD)
// ---------------------------------------------------------------------------

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final userData = Provider.of<UserDataProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF9F7F2),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(
          children: [
            const CircleAvatar(
              radius: 18,
              backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=11'),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Namaste, Arjun",
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  "Financial Freedom Score: 720",
                  style: Theme.of(
                    context,
                  ).textTheme.labelSmall?.copyWith(color: Colors.green),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.notifications_outlined,
              color: Colors.black87,
            ),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. MAA'S MOOD CARD
              MaaMoodCard(userData: userData),

              const SizedBox(height: 24),

              // 2. FINANCIAL REALITY CARD
              const BalanceCard(),

              const SizedBox(height: 24),

              // 3. QUICK ACTIONS
              const Text(
                "Quick Payments",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              const QuickActionsGrid(),

              const SizedBox(height: 24),

              // 4. RECENT ACTIVITY
              const Text(
                "Recent Spending",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              const TransactionTile(
                merchant: "Starbucks Coffee",
                amount: "- ₹350",
                time: "10:30 AM",
                category: "Sin",
                isNegative: true,
              ),
              const TransactionTile(
                merchant: "Salary Credit",
                amount: "+ ₹80,000",
                time: "Yesterday",
                category: "Income",
                isNegative: false,
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Trigger QR Scan
        },
        backgroundColor: const Color(0xFF264653),
        icon: const Icon(Icons.qr_code_scanner, color: Colors.white),
        label: const Text("Scan to Pay", style: TextStyle(color: Colors.white)),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}

// ---------------------------------------------------------------------------
// 5. CUSTOM WIDGETS
// ---------------------------------------------------------------------------

class MaaMoodCard extends StatelessWidget {
  final UserDataProvider userData;

  const MaaMoodCard({super.key, required this.userData});

  @override
  Widget build(BuildContext context) {
    // Determine visuals based on mood
    Color bg;
    String emoji;

    switch (userData.maaMood) {
      case "Angry":
        bg = const Color(0xFFFFE5E5);
        emoji = "😠";
        break;
      case "Worried":
        bg = const Color(0xFFFFF4E5);
        emoji = "🧐";
        break;
      default: // Happy
        bg = const Color(0xFFE5F9F6);
        emoji = "👵🏽";
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Text(emoji, style: const TextStyle(fontSize: 32)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Maa says:",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  userData.maaMessage,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().scale(duration: 400.ms, curve: Curves.easeOut);
  }
}

class BalanceCard extends StatelessWidget {
  const BalanceCard({super.key});

  @override
  Widget build(BuildContext context) {
    final userData = Provider.of<UserDataProvider>(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF264653), Color(0xFF2A9D8F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2A9D8F).withOpacity(0.4),
            blurRadius: 15,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Spendable Balance",
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 14,
                ),
              ),
              const Icon(Icons.info_outline, color: Colors.white54, size: 20),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            "₹${userData.freeToSpend.toStringAsFixed(0)}",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          // Locked Amount Strip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.lock, color: Color(0xFFE07A5F), size: 18),
                const SizedBox(width: 8),
                Text(
                  "Locked for Bills",
                  style: TextStyle(color: Colors.white.withOpacity(0.9)),
                ),
                const Spacer(),
                Text(
                  "₹${userData.lockedAmount.toStringAsFixed(0)}",
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class QuickActionsGrid extends StatelessWidget {
  const QuickActionsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _actionButton(context, Icons.person, "Contacts"),
        _actionButton(context, Icons.account_balance, "Bank"),
        _actionButton(context, Icons.history, "History"),
        _actionButton(context, Icons.settings, "Manage"),
      ],
    );
  }

  Widget _actionButton(BuildContext context, IconData icon, String label) {
    return Column(
      children: [
        Container(
          height: 60,
          width: 60,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(icon, color: Theme.of(context).primaryColor),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}

class TransactionTile extends StatelessWidget {
  final String merchant;
  final String amount;
  final String time;
  final String category;
  final bool isNegative;

  const TransactionTile({
    super.key,
    required this.merchant,
    required this.amount,
    required this.time,
    required this.category,
    required this.isNegative,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              shape: BoxShape.circle,
            ),
            child: Text(
              isNegative ? "☕" : "💰",
              style: const TextStyle(fontSize: 20),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  merchant,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  time,
                  style: TextStyle(color: Colors.grey[500], fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            amount,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: isNegative ? Colors.black87 : Colors.green,
            ),
          ),
        ],
      ),
    );
  }
}
