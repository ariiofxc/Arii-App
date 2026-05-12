// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:math';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const AriiApp());
}

class AriiApp extends StatelessWidget {
  const AriiApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F5F0),
        primaryColor: const Color(0xFF2D2D2D),
        fontFamily: 'Inter',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2D2D2D),
          background: const Color(0xFFF5F5F0),
        ),
      ),
      home: const AriiSplashScreen(),
    );
  }
}

// Global Firebase Helpers
String get uid => FirebaseAuth.instance.currentUser!.uid;
CollectionReference get userAccounts => FirebaseFirestore.instance.collection('users').doc(uid).collection('accounts');
CollectionReference get userTransactions => FirebaseFirestore.instance.collection('users').doc(uid).collection('transactions');
CollectionReference get userPlans => FirebaseFirestore.instance.collection('users').doc(uid).collection('plans');
DocumentReference get userDoc => FirebaseFirestore.instance.collection('users').doc(uid);

// Financial Insights Generator
class FinancialInsights {
  static String generateContextualAdvice(double netWorth, double monthlyIncome, double monthlyExpense, int goalsCount) {
    List<String> tips = [];
    
    // Savings rate-based advice
    if (monthlyIncome > 0) {
      double savingsRate = ((monthlyIncome - monthlyExpense) / monthlyIncome * 100);
      if (savingsRate < 10) {
        tips.add("Your savings rate is low. Try to increase it to at least 20% of income! 📈");
      } else if (savingsRate < 20) {
        tips.add("You're saving, but aim for 20-30% to accelerate wealth growth! 🚀");
      } else if (savingsRate > 50) {
        tips.add("Wow! 50%+ savings rate is exceptional. You're on track for financial independence! 🌟");
      }
    }
    
    // Net worth-based advice
    if (netWorth < 0) {
      tips.add("Focus on reducing debt. Every payment gets you closer to positive net worth! 💪");
    } else if (netWorth < 100000) {
      tips.add("Build your emergency fund to 3-6 months of expenses for security! 🛡️");
    } else {
      tips.add("Strong net worth! Consider diversifying with investments for growth! 📊");
    }
    
    // Goals-based advice
    if (goalsCount == 0) {
      tips.add("Set specific savings goals. They help turn dreams into reality! 🎯");
    } else if (goalsCount >= 3) {
      tips.add("Great! Multiple goals show you're thinking ahead. Keep tracking progress! 📍");
    }
    
    // Monthly expense advice
    if (monthlyExpense > 0 && monthlyIncome > 0) {
      double expenseRatio = (monthlyExpense / monthlyIncome * 100);
      if (expenseRatio > 80) {
        tips.add("Your expense ratio is high. Audit subscriptions and discretionary spending! 🔍");
      } else if (expenseRatio < 50) {
        tips.add("Excellent expense management! You have room to invest or save more! ✨");
      }
    }
    
    return tips.isEmpty ? "Keep building your financial profile! 🐶" : tips[DateTime.now().millisecond % tips.length];
  }
}

// ---------------------------------------------------------
// 1. SPLASH SCREEN
// ---------------------------------------------------------
class AriiSplashScreen extends StatefulWidget {
  const AriiSplashScreen({super.key});
  @override
  State<AriiSplashScreen> createState() => _AriiSplashScreenState();
}

class _AriiSplashScreenState extends State<AriiSplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(seconds: 2));
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _animController, curve: Curves.easeIn));
    _animController.forward();

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const AuthWrapper()));
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFF2D2D2D),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: Colors.black45, blurRadius: 20, offset: const Offset(0, 10)),
                  ],
                ),
                child: const Icon(Icons.pets_rounded, size: 80, color: Color(0xFFD4D4C1)),
              ),
              const SizedBox(height: 32),
              const Text("ARII", style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w400, letterSpacing: 14)),
              const SizedBox(height: 12),
              const Text("YOUR FINANCIAL GUARD DOG", style: TextStyle(color: Colors.white38, fontSize: 10, letterSpacing: 3, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------
// 2. AUTHENTICATION
// ---------------------------------------------------------
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.hasData) return const AriiMainNavigation();
        return const AuthScreen();
      },
    );
  }
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool isLogin = true;
  bool _obscure = true;

  final List<Map<String, String>> instructions = [
    {"title": "1. Get Started", "desc": "Sign up or log in to access your personal dashboard."},
    {"title": "2. Create Wallets", "desc": "Add wallets to organize your finances (e.g., Bank, Cash)."},
    {"title": "3. Track Transactions", "desc": "Add income or expenses to each wallet for accurate tracking."},
    {"title": "4. Set Goals", "desc": "Create savings goals and allocate income towards them."},
    {"title": "5. Monitor Progress", "desc": "View logs, net worth, and goal progress in the Overview."},
    {"title": "6. Get Tips", "desc": "Check your Profile for personalized financial advice from Arii."},
  ];

  void _showInstructions(int index) {
    if (index >= instructions.length) {
      Navigator.pop(context);
      return;
    }
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(instructions[index]["title"]!, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20)),
        content: Text(instructions[index]["desc"]!, style: const TextStyle(fontSize: 15, height: 1.4, color: Colors.black87)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Skip All", style: TextStyle(color: Colors.black54))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2D2D2D), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            onPressed: () {
              Navigator.pop(context);
              _showInstructions(index + 1);
            },
            child: Text(index == instructions.length - 1 ? "Done" : "Next", style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showStatus(String title, String msg, bool isError) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(title, style: TextStyle(color: isError ? Colors.red : Colors.green, fontWeight: FontWeight.bold)),
        content: Text(msg),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("OK", style: TextStyle(color: Colors.black87)))],
      ),
    );
  }

  void _showForgotPasswordDialog() {
    final resetEmailC = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text("Reset Password", style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Enter your email to receive a password reset link.", style: TextStyle(fontSize: 14, color: Colors.black54)),
            const SizedBox(height: 20),
            TextField(
              controller: resetEmailC,
              decoration: InputDecoration(
                hintText: "Enter your email",
                hintStyle: const TextStyle(color: Colors.black26),
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel", style: TextStyle(color: Colors.black54))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2D2D2D), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await FirebaseAuth.instance.sendPasswordResetEmail(email: resetEmailC.text.trim());
                if (!mounted) return;
                _showStatus("Success", "Password reset link sent to ${resetEmailC.text.trim()}", false);
              } on FirebaseAuthException catch (e) {
                if (!mounted) return;
                _showStatus("Error", e.message ?? "Failed to send reset link", true);
              }
            },
            child: const Text("Send Link", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 80),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: const Color(0xFF2D2D2D), borderRadius: BorderRadius.circular(20)),
              child: const Icon(Icons.pets_rounded, color: Color(0xFFD4D4C1), size: 40),
            ),
            const SizedBox(height: 30),
            Text(isLogin ? "Welcome\nBack" : "Register\nAccount", style: const TextStyle(color: Colors.white, fontSize: 42, fontWeight: FontWeight.w800, height: 1.1)),
            const SizedBox(height: 50),
            TextField(
              controller: _email, 
              style: const TextStyle(color: Colors.white), 
              decoration: InputDecoration(
                hintText: "Email Address", 
                hintStyle: const TextStyle(color: Colors.white38),
                filled: true,
                fillColor: const Color(0xFF2D2D2D),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                prefixIcon: const Icon(Icons.email_outlined, color: Colors.white38),
              )
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _pass, 
              obscureText: _obscure, 
              style: const TextStyle(color: Colors.white), 
              decoration: InputDecoration(
                hintText: "Password", 
                hintStyle: const TextStyle(color: Colors.white38),
                filled: true,
                fillColor: const Color(0xFF2D2D2D),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                prefixIcon: const Icon(Icons.lock_outline, color: Colors.white38),
                suffixIcon: IconButton(
                  icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility, color: Colors.white38),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (isLogin)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _showForgotPasswordDialog,
                  child: const Text("Forgot Password?", style: TextStyle(color: Color(0xFFD4D4C1), fontSize: 13, fontWeight: FontWeight.w600)),
                ),
              ),
            SizedBox(height: isLogin ? 30 : 60),
            ElevatedButton(
              onPressed: () async {
                try {
                  if (isLogin) {
                    final messenger = ScaffoldMessenger.of(context);
                    await FirebaseAuth.instance.signInWithEmailAndPassword(email: _email.text.trim(), password: _pass.text.trim());
                    if (!mounted) return;
                    messenger.showSnackBar(
                      SnackBar(
                        content: const Text("Login successful! 🐶", style: TextStyle(fontWeight: FontWeight.bold)),
                        backgroundColor: Colors.green.shade700,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  } else {
                    await FirebaseAuth.instance.createUserWithEmailAndPassword(email: _email.text.trim(), password: _pass.text.trim());
                    await userDoc.set({'name': 'New User'});
                    if (!mounted) return;
                    _showInstructions(0);
                  }
                } on FirebaseAuthException catch (e) {
                  if (!mounted) return;
                  _showStatus("Auth Error", e.message ?? "Failed", true);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD4D4C1), 
                minimumSize: const Size(double.infinity, 65), 
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))
              ),
              child: Text(isLogin ? "LOGIN" : "SIGN UP", style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w800, fontSize: 16, letterSpacing: 1.5)),
            ),
            const SizedBox(height: 20),
            Center(
              child: TextButton(
                onPressed: () => setState(() => isLogin = !isLogin), 
                child: Text(isLogin ? "Don't have an account? Register" : "Already have an account? Login", style: const TextStyle(color: Colors.white54, fontWeight: FontWeight.w500))
              )
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------
// 3. MAIN NAVIGATION
// ---------------------------------------------------------
class AriiMainNavigation extends StatefulWidget {
  const AriiMainNavigation({super.key});
  @override
  State<AriiMainNavigation> createState() => _AriiMainNavigationState();
}

class _AriiMainNavigationState extends State<AriiMainNavigation> {
  int _currentIndex = 0;
  final PageController _pageController = PageController();
  final List<Widget> _pages = [const OverviewPage(), const WalletPage(), const HistoryPage(), const PlansPage(), const AboutPage(), const ProfilePage()];
  bool _budgetDialogShown = false;
  bool _hasGoalReached = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkBudgetSetup());
    _monitorGoals();
  }

  void _monitorGoals() {
    userPlans.snapshots().listen((snapshot) {
      bool hasReached = false;
      for (var doc in snapshot.docs) {
        final current = (doc['current'] as num).toDouble();
        final target = (doc['target'] as num).toDouble();
        if (current >= target) {
          hasReached = true;
          break;
        }
      }
      if (mounted) {
        setState(() => _hasGoalReached = hasReached);
      }
    });
  }

  Future<void> _checkBudgetSetup() async {
    if (_budgetDialogShown) return;
    _budgetDialogShown = true;
    try {
      final doc = await userDoc.get();
      final data = doc.data() as Map<String, dynamic>?;
      if (doc.exists && (data == null || data['monthlyBudget'] == null)) {
        if (mounted) _showBudgetSetupDialog();
      }
    } catch (_) {}
  }

  void _showBudgetSetupDialog() {
    final budgetC = TextEditingController();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text("Monthly Budget Setup", style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Set a monthly budget to keep your spending on track. You can update this anytime.",
              style: TextStyle(color: Colors.black54, fontSize: 14),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: budgetC,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: "Enter amount",
                prefixText: "₱ ",
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Skip", style: TextStyle(color: Colors.black54))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2D2D2D), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            onPressed: () async {
              final value = double.tryParse(budgetC.text.replaceAll(',', '').trim());
              if (value != null) {
                await userDoc.set({'monthlyBudget': value}, SetOptions(merge: true));
              }
              if (mounted) Navigator.of(context).pop();
            },
            child: const Text("Save", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: PageView(
        controller: _pageController,
        physics: const BouncingScrollPhysics(),
        children: _pages,
        onPageChanged: (index) => setState(() => _currentIndex = index),
      ),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        height: 75,
        decoration: BoxDecoration(
          color: const Color(0xFF2D2D2D), 
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 20, offset: const Offset(0, 10))
          ]
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _navItem(Icons.grid_view_rounded, "Home", 0),
            _navItem(Icons.account_balance_wallet, "Wallet", 1),
            _navItem(Icons.history_rounded, "Logs", 2),
            _navItem(Icons.track_changes_rounded, "Plans", 3),
            _navItem(Icons.info_outline_rounded, "About", 4),
            _navItem(Icons.person_outline_rounded, "Me", 5),
          ],
        ),
      ),
    );
  }

  Widget _navItem(IconData icon, String label, int index) {
    bool active = _currentIndex == index;
    bool showNotification = index == 3 && _hasGoalReached;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _pageController.animateToPage(index, duration: const Duration(milliseconds: 300), curve: Curves.easeOutCubic),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center, 
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: active ? const Color(0xFFD4D4C1) : Colors.white38, size: active ? 26 : 24),
                const SizedBox(height: 4),
                if (active) Text(label, style: const TextStyle(color: Color(0xFFD4D4C1), fontSize: 10, fontWeight: FontWeight.bold)),
              ]
            ),
            if (showNotification)
              Positioned(
                right: -4,
                top: -4,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: Colors.redAccent,
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFF2D2D2D), width: 2)
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------
// 4. OVERVIEW
// ---------------------------------------------------------
class OverviewPage extends StatefulWidget {
  const OverviewPage({super.key});
  @override
  State<OverviewPage> createState() => _OverviewPageState();
}

class _OverviewPageState extends State<OverviewPage> {
  final List<String> dogQuotes = [
    "Arf! Build an emergency fund covering 3-6 months of expenses! 🦴",
    "Woof! Try the 50/30/20 rule: 50% Needs, 30% Wants, 20% Savings!",
    "Bark! Pay off high-interest debt using the avalanche method!",
    "Arii says: Track every peso. Small leaks sink great ships! 🐶",
    "Arf! Automate your savings so you never forget to pay yourself first!",
    "Woof! Avoid lifestyle inflation when your income increases! 📈",
    "Bark! Diversify your income. Don't put all your bones in one hole!",
    "Arii: Wait 24 hours before making impulse purchases! 🐾",
    "Arf! Invest early to let compound interest work its magic!",
    "Woof! Review your monthly subscriptions. Cancel what you don't use!",
    "💡 Create a debt payoff plan: List debts by interest rate and attack highest first!",
    "🎯 Set SMART goals: Specific, Measurable, Achievable, Relevant, Time-bound!",
    "📊 Calculate your debt-to-income ratio monthly. Keep it below 36% for financial health!",
    "💰 The latte factor: Save ₱50/day = ₱18,250/year = ₱1.825M in 100 years!",
    "🔄 Use the pay-yourself-first method: Allocate savings BEFORE spending!",
    "🛡️ Protect your wealth: Get health insurance, life insurance, and emergency fund!",
    "📈 Compound interest is your best friend: Start investing early, even small amounts!",
    "🏠 Housing should be 25-30% of income max. Don't overextend on mortgages!",
    "💳 Credit card hack: Pay full balance monthly to avoid 20%+ interest charges!",
    "📱 Unsubscribe from unused services today! Small subscriptions leak hundreds yearly!",
    "🎓 Invest in yourself through education and skills. ROI is always highest on knowledge!",
    "🐕 Remember: Wealth is built slowly. The goal is financial peace, not overnight riches!"
  ];
  late String currentQuote;
  bool _showNetWorth = true;
  double netWorthChange = 0.0;

  @override
  void initState() {
    super.initState();
    currentQuote = dogQuotes[Random().nextInt(dogQuotes.length)];
    _calculateNetWorthChange();
  }

  Future<void> _calculateNetWorthChange() async {
    final userId = FirebaseAuth.instance.currentUser!.uid;
    final now = DateTime.now();
    final thirtyDaysAgo = now.subtract(const Duration(days: 30));
    
    try {
      final transactionsSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('transactions')
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(thirtyDaysAgo))
          .get();
      
      double change = 0.0;
      final walletsSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('accounts')
          .get();
      
      final walletTypes = <String, String>{};
      for (var wallet in walletsSnapshot.docs) {
        walletTypes[wallet['name'] as String] = wallet['type'] as String? ?? 'Asset';
      }
      
      for (var transDoc in transactionsSnapshot.docs) {
        final data = transDoc.data();
        final amount = (data['amount'] as num).toDouble();
        final type = data['type'] as String;
        final walletName = data['wallet'] as String?;
        
        if (walletName == null) continue;
        
        final walletType = walletTypes[walletName] ?? 'Asset';
        
        if (walletType == 'Asset') {
          if (type == 'Income' || type == 'Goal Contrib') {
            change += amount;
          } else if (type == 'Expense') {
            change -= amount;
          }
        } else if (walletType == 'Liability') {
          if (type == 'Income') {
            change -= amount;
          } else if (type == 'Expense') {
            change += amount;
          }
        }
      }
      
      if (mounted) {
        setState(() {
          netWorthChange = change;
        });
      }
    } catch (e) {
      // Silent error handling for net worth calculation
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(left: 24, right: 24, top: 30, bottom: 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Good day,", style: TextStyle(color: Colors.black45, fontSize: 16, fontWeight: FontWeight.w600)),
            StreamBuilder<DocumentSnapshot>(
              stream: userDoc.snapshots(),
              builder: (context, snapshot) {
                final userData = snapshot.hasData && snapshot.data!.exists ? snapshot.data!.data() as Map<String, dynamic>? : null;
                String name = userData?['name'] ?? 'User';
                final monthlyBudget = userData?['monthlyBudget'] as num?;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                    if (monthlyBudget != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))]
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.pie_chart_outline, size: 16, color: Colors.blueAccent),
                            const SizedBox(width: 8),
                            Text(
                              "Budget: ₱${NumberFormat("#,##0.00").format(monthlyBudget)}",
                              style: const TextStyle(color: Colors.black87, fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(width: 12),
                            GestureDetector(
                              onTap: () {
                                final budgetC = TextEditingController(text: monthlyBudget.toString());
                                showDialog(
                                  context: context,
                                  builder: (ctx) => BudgetEditDialog(
                                    budgetC: budgetC,
                                    onSave: () async {
                                      final value = double.tryParse(budgetC.text.replaceAll(',', '').trim());
                                      if (value != null) {
                                        await userDoc.set({'monthlyBudget': value}, SetOptions(merge: true));
                                      }
                                    }
                                  )
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(color: Colors.grey[200], shape: BoxShape.circle),
                                child: const Icon(Icons.edit, size: 12, color: Colors.black54)
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
            const SizedBox(height: 30),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF2D2D2D), Color(0xFF1A1A1A)], begin: Alignment.topLeft, end: Alignment.bottomRight), 
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(color: const Color(0xFF2D2D2D).withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 10)),
                  BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2))
                ]
              ),
              child: Row(children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white.withValues(alpha: 0.2), width: 2)
                  ),
                  child: const Text("🐶", style: TextStyle(fontSize: 28))
                ),
                const SizedBox(width: 16),
                Expanded(child: Text(currentQuote, style: TextStyle(fontStyle: FontStyle.italic, color: Colors.white.withValues(alpha: 0.9), fontWeight: FontWeight.w500, height: 1.5, fontSize: 13))),
              ]),
            ),
            const SizedBox(height: 35),
            StreamBuilder<QuerySnapshot>(
              stream: userAccounts.snapshots(),
              builder: (context, snapshot) {
                double totalAssets = 0;
                double totalLiabilities = 0;
                if (snapshot.hasData) {
                  for (var d in snapshot.data!.docs) {
                    final balance = (d['balance'] as num).toDouble();
                    final type = (d['type'] as String?)?.toLowerCase() ?? 'asset';
                    if (type == 'liability') {
                      totalLiabilities += balance;
                    } else {
                      totalAssets += balance;
                    }
                  }
                }
                final netWorth = totalAssets - totalLiabilities;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("FINANCIAL OVERVIEW", style: TextStyle(color: Colors.black45, fontSize: 12, letterSpacing: 1.5, fontWeight: FontWeight.bold)),
                        IconButton(
                          onPressed: () => setState(() => _showNetWorth = !_showNetWorth),
                          icon: Icon(_showNetWorth ? Icons.visibility_rounded : Icons.visibility_off_rounded, color: Colors.black54, size: 20),
                          tooltip: _showNetWorth ? "Hide net worth" : "Show net worth",
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Colors.green.withValues(alpha: 0.08), Colors.white],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight
                              ),
                              color: Colors.white, 
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: Colors.green.withValues(alpha: 0.2), width: 1),
                              boxShadow: [
                                BoxShadow(color: Colors.green.withValues(alpha: 0.08), blurRadius: 15, offset: const Offset(0, 6)),
                                BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 2))
                              ]
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(color: Colors.green.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8)),
                                  child: const Text("ASSETS", style: TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.0))
                                ),
                                const SizedBox(height: 12),
                                Text(_showNetWorth ? "₱${NumberFormat("#,##0").format(totalAssets)}" : "₱ •••", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.green)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Colors.red.withValues(alpha: 0.08), Colors.white],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight
                              ),
                              color: Colors.white, 
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: Colors.red.withValues(alpha: 0.2), width: 1),
                              boxShadow: [
                                BoxShadow(color: Colors.red.withValues(alpha: 0.08), blurRadius: 15, offset: const Offset(0, 6)),
                                BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 2))
                              ]
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(color: Colors.red.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8)),
                                  child: const Text("LIABILITIES", style: TextStyle(color: Colors.red, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.0))
                                ),
                                const SizedBox(height: 12),
                                Text(_showNetWorth ? "₱${NumberFormat("#,##0").format(totalLiabilities)}" : "₱ •••", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.red)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 400),
                      child: Container(
                        key: ValueKey<bool>(_showNetWorth),
                        width: double.infinity,
                        padding: const EdgeInsets.all(30),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [Color(0xFF2D2D2D), Color(0xFF1A1A1A)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [BoxShadow(color: const Color(0xFF2D2D2D).withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 10))]
                        ),
                        child: Column(children: [
                          const Text("TOTAL NET WORTH", style: TextStyle(color: Colors.white54, fontSize: 12, letterSpacing: 3, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 12),
                          Text(
                            _showNetWorth ? "₱${NumberFormat("#,##0.00").format(netWorth)}" : "₱ ••• •••",
                            style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: -1),
                          ),
                        ]),
                      ),
                    ),
                    if (_showNetWorth) ...[
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white, 
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: Colors.grey.withValues(alpha: 0.15), width: 1),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 20, offset: const Offset(0, 8)),
                            BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 2))
                          ]
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("30-DAY TREND", style: TextStyle(color: Colors.black45, fontSize: 12, letterSpacing: 1.5, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 16),
                            if (netWorthChange != 0) ...[
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(color: netWorthChange > 0 ? Colors.green.withValues(alpha: 0.1) : Colors.red.withValues(alpha: 0.1), shape: BoxShape.circle),
                                    child: Icon(netWorthChange > 0 ? Icons.trending_up_rounded : Icons.trending_down_rounded, color: netWorthChange > 0 ? Colors.green : Colors.red, size: 24)
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "${netWorthChange > 0 ? '+' : ''}₱${NumberFormat("#,##0").format(netWorthChange)}",
                                          style: TextStyle(color: netWorthChange > 0 ? Colors.green.shade700 : Colors.red.shade700, fontSize: 20, fontWeight: FontWeight.w800),
                                        ),
                                        Text(
                                          "${netWorthChange > 0 ? '+' : ''}${(netWorth - netWorthChange != 0 ? (netWorthChange / (netWorth - netWorthChange) * 100) : 0).toStringAsFixed(1)}% compared to last month",
                                          style: const TextStyle(color: Colors.black45, fontSize: 12),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ] else ...[
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(color: Colors.grey.withValues(alpha: 0.1), shape: BoxShape.circle),
                                    child: const Icon(Icons.trending_flat_rounded, color: Colors.grey, size: 24)
                                  ),
                                  const SizedBox(width: 16),
                                  const Text("No change in net worth", style: TextStyle(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.w600)),
                                ],
                              )
                            ],
                            const SizedBox(height: 24),
                            SizedBox(
                              height: 120,
                              child: LineChart(
                                LineChartData(
                                  gridData: FlGridData(show: true, drawVerticalLine: false, horizontalInterval: max(1, (netWorth.abs() / 2)), getDrawingHorizontalLine: (value) => FlLine(color: Colors.grey.withValues(alpha: 0.1), strokeWidth: 1)),
                                  titlesData: FlTitlesData(show: false),
                                  borderData: FlBorderData(show: false),
                                  lineBarsData: [
                                    LineChartBarData(
                                      spots: [
                                        FlSpot(0, max(0, netWorth - netWorthChange)),
                                        FlSpot(1, max(0, netWorth)),
                                      ],
                                      isCurved: true,
                                      color: netWorthChange >= 0 ? (netWorthChange == 0 ? Colors.grey : Colors.green) : Colors.red,
                                      barWidth: 4,
                                      isStrokeCapRound: true,
                                      dotData: FlDotData(show: true, getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(radius: 6, color: Colors.white, strokeWidth: 3, strokeColor: barData.color ?? Colors.blue)),
                                      belowBarData: BarAreaData(
                                        show: true,
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter, end: Alignment.bottomCenter,
                                          colors: [
                                            (netWorthChange >= 0 ? (netWorthChange == 0 ? Colors.grey : Colors.green) : Colors.red).withValues(alpha: 0.3),
                                            (netWorthChange >= 0 ? (netWorthChange == 0 ? Colors.grey : Colors.green) : Colors.red).withValues(alpha: 0.0),
                                          ]
                                        )
                                      ),
                                    ),
                                  ],
                                  minY: 0,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------
// 5. WALLET
// ---------------------------------------------------------
class WalletPage extends StatelessWidget {
  const WalletPage({super.key});

  static const List<Color> _walletColors = [
    Color(0xFF2E3192), // Deep Blue
    Color(0xFF009245), // Emerald Green
    Color(0xFFFBB03B), // Orange Gold
    Color(0xFFD4145A), // Ruby Red
    Color(0xFF662D8C), // Purple
    Color(0xFF1A1A1A), // Pure Dark
  ];

  void _addWallet(BuildContext context) {
    final nameC = TextEditingController();
    final balC = TextEditingController();
    String type = "Asset";
    bool isMonthly = false;
    int selectedColor = 0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Container(
          decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 30, right: 30, top: 30),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text("New Account", style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
            const SizedBox(height: 24),
            TextField(
              controller: nameC, 
              decoration: InputDecoration(
                labelText: "Account Name",
                filled: true, fillColor: Colors.grey[100],
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none)
              )
            ),
            const SizedBox(height: 16),
            TextField(
              controller: balC, 
              decoration: InputDecoration(
                labelText: "Initial Balance", prefixText: "₱ ",
                filled: true, fillColor: Colors.grey[100],
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none)
              ), 
              keyboardType: TextInputType.number
            ),
            const SizedBox(height: 24),
            const Text("Account Type", style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => type = "Asset"),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: type == "Asset" ? const Color(0xFF2D2D2D) : Colors.grey[200],
                      borderRadius: BorderRadius.circular(16)
                    ),
                    alignment: Alignment.center,
                    child: Text("Asset", style: TextStyle(color: type == "Asset" ? Colors.white : Colors.black54, fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => type = "Liability"),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: type == "Liability" ? const Color(0xFF2D2D2D) : Colors.grey[200],
                      borderRadius: BorderRadius.circular(16)
                    ),
                    alignment: Alignment.center,
                    child: Text("Liability", style: TextStyle(color: type == "Liability" ? Colors.white : Colors.black54, fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
            ]),
            if (type == "Liability") ...[
              const SizedBox(height: 20),
              Container(
                decoration: BoxDecoration(color: Colors.red.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(16)),
                child: CheckboxListTile(
                  title: const Text("Monthly recurring liability", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                  value: isMonthly, 
                  activeColor: Colors.red,
                  onChanged: (value) => setState(() => isMonthly = value ?? false)
                ),
              ),
            ],
            const SizedBox(height: 24),
            const Text("Card Color", style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              children: List.generate(_walletColors.length, (index) {
                final color = _walletColors[index];
                final isSelected = selectedColor == index;
                return GestureDetector(
                  onTap: () => setState(() => selectedColor = index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [color.withValues(alpha: 0.7), color], begin: Alignment.topLeft, end: Alignment.bottomRight),
                      shape: BoxShape.circle,
                      border: isSelected ? Border.all(color: Colors.black, width: 4) : null,
                      boxShadow: isSelected ? [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 8, offset: const Offset(0, 4))] : [],
                    ),
                    child: isSelected ? const Icon(Icons.check, color: Colors.white, size: 24) : null,
                  ),
                );
              }),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () async {
                final name = nameC.text.trim();
                final balance = double.tryParse(balC.text.replaceAll(',', '').trim()) ?? 0.0;
                if (name.isEmpty) return;
                await userAccounts.add({
                  'name': name,
                  'balance': balance,
                  'type': type,
                  'monthly': type == 'Liability' ? isMonthly : false,
                  'color': _walletColors[selectedColor].toARGB32(),
                });
                if (!context.mounted) return;
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2D2D2D), minimumSize: const Size(double.infinity, 60), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
              child: const Text("Save Account", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 30),
          ]),
        ),
      ),
    );
  }

  void _changeWalletColor(BuildContext context, DocumentSnapshot doc) {
    int selectedColor = _walletColors.indexWhere((color) => color.toARGB32() == (doc['color'] as int? ?? _walletColors[0].toARGB32()));
    if (selectedColor == -1) selectedColor = 0;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text("Card Appearance", style: TextStyle(fontWeight: FontWeight.bold)),
          content: Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: List.generate(_walletColors.length, (index) {
              final color = _walletColors[index];
              final isSelected = selectedColor == index;
              return GestureDetector(
                onTap: () => setState(() => selectedColor = index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [color.withValues(alpha: 0.7), color], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    shape: BoxShape.circle,
                    border: isSelected ? Border.all(color: Colors.black, width: 4) : null,
                  ),
                  child: isSelected ? const Icon(Icons.check, color: Colors.white) : null,
                ),
              );
            }),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel", style: TextStyle(color: Colors.black54))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2D2D2D), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              onPressed: () async {
                await doc.reference.update({'color': _walletColors[selectedColor].toARGB32()});
                if (!context.mounted) return;
                Navigator.pop(ctx);
              },
              child: const Text("Save", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void _showActions(BuildContext context, DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final isLiability = data['type'] == 'Liability';

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 24),
            Text(data['name'], style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ListTile(
              leading: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.green.withValues(alpha: 0.1), shape: BoxShape.circle), child: const Icon(Icons.add_rounded, color: Colors.green)),
              title: Text(isLiability ? "Record Payment" : "Add Income", style: const TextStyle(fontWeight: FontWeight.w600)),
              onTap: () => _transact(context, doc, "Income"),
            ),
            ListTile(
              leading: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.red.withValues(alpha: 0.1), shape: BoxShape.circle), child: const Icon(Icons.remove_rounded, color: Colors.red)),
              title: Text(isLiability ? "Add Borrowed Amount" : "Record Expense", style: const TextStyle(fontWeight: FontWeight.w600)),
              onTap: () => _transact(context, doc, "Expense"),
            ),
            ListTile(
              leading: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.blue.withValues(alpha: 0.1), shape: BoxShape.circle), child: const Icon(Icons.color_lens_rounded, color: Colors.blue)),
              title: const Text("Customize Card Color", style: TextStyle(fontWeight: FontWeight.w600)),
              onTap: () {
                Navigator.pop(context);
                _changeWalletColor(context, doc);
              },
            ),
            ListTile(
              leading: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.grey.withValues(alpha: 0.1), shape: BoxShape.circle), child: const Icon(Icons.delete_outline_rounded, color: Colors.black54)),
              title: const Text("Delete Account", style: TextStyle(fontWeight: FontWeight.w600, color: Colors.redAccent)),
              onTap: () async {
                await doc.reference.delete();
                if (!context.mounted) return;
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _transact(BuildContext context, DocumentSnapshot doc, String type) {
    final amtC = TextEditingController();
    final data = doc.data() as Map<String, dynamic>;
    final walletType = data['type'];
    final isIncome = type == "Income";

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            Icon(isIncome ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded, color: isIncome ? Colors.green : Colors.red),
            const SizedBox(width: 8),
            Text(isIncome ? "Add Funds" : "Deduct Funds", style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: TextField(
          controller: amtC,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: "Enter amount",
            prefixText: "₱ ",
            filled: true,
            fillColor: Colors.grey[100],
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none)
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel", style: TextStyle(color: Colors.black54))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: isIncome ? Colors.green : Colors.red, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            onPressed: () async {
              final amt = double.tryParse(amtC.text.replaceAll(',', '').trim()) ?? 0.0;
              if (amt <= 0) return;

              if (walletType == "Asset") {
                if (isIncome) {
                  _showGoalAllocation(context, doc, amt);
                  return;
                } else {
                  await doc.reference.update({'balance': doc['balance'] - amt});
                }
              } else {
                if (isIncome) {
                  await doc.reference.update({'balance': doc['balance'] - amt});
                } else {
                  await doc.reference.update({'balance': doc['balance'] + amt});
                }
              }

              await userTransactions.add({
                'type': type,
                'amount': amt,
                'wallet': doc['name'],
                'date': DateTime.now(),
              });

              if (!context.mounted) return;
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text("Save", style: TextStyle(color: Colors.white)),
          )
        ],
      ),
    );
  }

  void _showGoalAllocation(BuildContext context, DocumentSnapshot walletDoc, double amount) {
    showDialog(
      context: context,
      builder: (ctx) => StreamBuilder<QuerySnapshot>(
        stream: userPlans.snapshots(),
        builder: (context, snapshot) {
          return AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            title: const Text("Allocate to Goal?", style: TextStyle(fontWeight: FontWeight.bold)),
            content: SizedBox(
              width: double.maxFinite,
              child: ListView(
                shrinkWrap: true,
                children: [
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: const Icon(Icons.account_balance_wallet, color: Colors.black54),
                      title: const Text("Wallet Only", style: TextStyle(fontWeight: FontWeight.w600)),
                      onTap: () async {
                        await walletDoc.reference.update({'balance': walletDoc['balance'] + amount});
                        await userTransactions.add({'type': 'Income', 'amount': amount, 'wallet': walletDoc['name'], 'date': DateTime.now()});
                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);
                        Navigator.pop(context);
                        Navigator.pop(context);
                      }
                    ),
                  ),
                  if (snapshot.hasData)
                    ...snapshot.data!.docs.map((plan) => Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(color: const Color(0xFFD4D4C1).withValues(alpha: 0.3), borderRadius: BorderRadius.circular(12)),
                          child: ListTile(
                            leading: const Icon(Icons.flag_rounded, color: Color(0xFF2D2D2D)),
                            title: Text("Contribute to ${plan['title']}", style: const TextStyle(fontWeight: FontWeight.w600)),
                            onTap: () async {
                              await walletDoc.reference.update({'balance': walletDoc['balance'] + amount});
                              await plan.reference.update({'current': plan['current'] + amount});
                              await userTransactions.add({'type': 'Goal Contrib', 'amount': amount, 'wallet': walletDoc['name'], 'date': DateTime.now()});
                              if (!ctx.mounted) return;
                              Navigator.pop(ctx);
                              Navigator.pop(context);
                              Navigator.pop(context);
                            },
                          ),
                        )),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 100.0, right: 8),
        child: FloatingActionButton(
          elevation: 6,
          backgroundColor: const Color(0xFF2D2D2D),
          onPressed: () => _addWallet(context),
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 32),
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(padding: EdgeInsets.fromLTRB(24, 30, 24, 10), child: Text("My Accounts", style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: -0.5))),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: userAccounts.snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: Color(0xFF2D2D2D)));
                  if (snapshot.data!.docs.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.credit_card_rounded, size: 80, color: Colors.grey[300]),
                          const SizedBox(height: 24),
                          const Text("No accounts yet", style: TextStyle(fontSize: 20, color: Colors.black54, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          const Text("Tap the + button to add your first wallet", style: TextStyle(fontSize: 14, color: Colors.black38)),
                        ],
                      ),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(24, 10, 24, 120),
                    itemCount: snapshot.data!.docs.length,
                    itemBuilder: (context, i) {
                      var doc = snapshot.data!.docs[i];
                      final data = doc.data() as Map<String, dynamic>;
                      final balance = (data['balance'] as num).toDouble();
                      final type = (data['type'] as String?) ?? 'Asset';
                      final color = Color(data['color'] as int? ?? _walletColors[0].toARGB32());
                      final monthly = data['monthly'] as bool? ?? false;
                      return GestureDetector(
                        onTap: () => _showActions(context, doc),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.only(bottom: 16),
                          height: 140,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: [color.withValues(alpha: 0.8), color], begin: Alignment.topLeft, end: Alignment.bottomRight),
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 15, offset: const Offset(0, 8))],
                          ),
                          child: Stack(
                            children: [
                              Positioned(
                                right: -20, top: -20,
                                child: Icon(Icons.account_balance_wallet, size: 100, color: Colors.white.withValues(alpha: 0.1)),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(data['name'].toString().toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: 2, fontSize: 14)),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(alpha: 0.2),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(type, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
                                            if (monthly && type == 'Liability') ...[
                                              const SizedBox(width: 4),
                                              const Icon(Icons.autorenew_rounded, size: 12, color: Colors.white),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text("₱${NumberFormat("#,##0.00").format(balance)}", style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: -1)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------
// 6. HISTORY
// ---------------------------------------------------------
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  void _clearAllLogs(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text("Clear All Logs?", style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text("This will permanently delete all your transaction history. Are you sure? 🐶", style: TextStyle(height: 1.4)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel", style: TextStyle(color: Colors.black54))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            onPressed: () async {
              var snapshots = await userTransactions.get();
              for (var doc in snapshots.docs) {
                await doc.reference.delete();
              }
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: const Text("All logs cleared!"),
                backgroundColor: const Color(0xFF2D2D2D),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ));
            },
            child: const Text("Clear All", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 30, 16, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Transaction Logs", style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                  IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: Colors.red.withValues(alpha: 0.1), shape: BoxShape.circle),
                      child: const Icon(Icons.delete_sweep_rounded, color: Colors.redAccent, size: 22)
                    ),
                    onPressed: () => _clearAllLogs(context),
                    tooltip: "Clear All Logs",
                  ),
                ],
              ),
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: userTransactions.orderBy('date', descending: true).snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: Color(0xFF2D2D2D)));
                  if (snapshot.data!.docs.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.receipt_long_rounded, size: 80, color: Colors.grey[300]),
                          const SizedBox(height: 24),
                          const Text("No transactions yet.", style: TextStyle(color: Colors.black54, fontSize: 18, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    );
                  }
                  
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(24, 10, 24, 120),
                    itemCount: snapshot.data!.docs.length,
                    itemBuilder: (context, i) {
                      var doc = snapshot.data!.docs[i];
                      bool isPositive = doc['type'] == 'Income' || doc['type'] == 'Goal Contrib';
                      String txType = doc['type'] ?? 'Expense';
                      
                      // Category icon selection
                      IconData categoryIcon = Icons.attach_money_rounded;
                      Color categoryColor = Colors.grey;
                      if (txType == 'Income') {
                        categoryIcon = Icons.trending_up_rounded;
                        categoryColor = Colors.green;
                      } else if (txType == 'Expense') {
                        categoryIcon = Icons.shopping_cart_rounded;
                        categoryColor = Colors.red;
                      } else if (txType == 'Goal Contrib') {
                        categoryIcon = Icons.flag_rounded;
                        categoryColor = Colors.blue;
                      }
                      
                      return Dismissible(
                        key: Key(doc.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(20)),
                          alignment: Alignment.centerRight, 
                          padding: const EdgeInsets.only(right: 24), 
                          child: const Icon(Icons.delete_rounded, color: Colors.white, size: 28),
                        ),
                        onDismissed: (_) => doc.reference.delete(),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: categoryColor.withValues(alpha: 0.1), width: 1),
                            boxShadow: [
                              BoxShadow(color: categoryColor.withValues(alpha: 0.08), blurRadius: 12, offset: const Offset(0, 4)),
                              BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 6, offset: const Offset(0, 1))
                            ]
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                            leading: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(color: categoryColor.withValues(alpha: 0.15), shape: BoxShape.circle, border: Border.all(color: categoryColor.withValues(alpha: 0.2), width: 1)),
                              child: Icon(
                                categoryIcon,
                                size: 20,
                                color: categoryColor,
                              ),
                            ),
                            title: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(doc['wallet'], style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Text(txType, style: TextStyle(fontSize: 11, color: categoryColor, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
                                ),
                              ],
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 6.0),
                              child: Text(DateFormat('MMM dd, yyyy • hh:mm a').format((doc['date'] as Timestamp).toDate()), style: const TextStyle(fontSize: 11, color: Colors.black38)),
                            ),
                            trailing: Text(
                              "${isPositive ? '+' : '-'}₱${NumberFormat("#,##0").format(doc['amount'])}", 
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: isPositive ? Colors.green.shade700 : Colors.red.shade700,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------
// 7. PLANS
// ---------------------------------------------------------
class PlansPage extends StatelessWidget {
  const PlansPage({super.key});

  void _addGoal(BuildContext context) {
    final tC = TextEditingController();
    final aC = TextEditingController();
    showDialog(context: context, builder: (context) => AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: const Text("New Savings Goal", style: TextStyle(fontWeight: FontWeight.bold)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(
          controller: tC, 
          decoration: InputDecoration(
            labelText: "Goal Title", 
            filled: true, fillColor: Colors.grey[100], 
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none)
          )
        ),
        const SizedBox(height: 16),
        TextField(
          controller: aC, 
          decoration: InputDecoration(
            labelText: "Target Amount", prefixText: "₱ ", 
            filled: true, fillColor: Colors.grey[100], 
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none)
          ), 
          keyboardType: TextInputType.number
        ),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel", style: TextStyle(color: Colors.black54))),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2D2D2D), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          onPressed: () async {
            final targetAmt = double.tryParse(aC.text.replaceAll(',', ''));
            if (tC.text.isNotEmpty && targetAmt != null) {
              await userPlans.add({'title': tC.text, 'target': targetAmt, 'current': 0.0});
              if (!context.mounted) return;
              Navigator.pop(context);
            }
          }, 
          child: const Text("Save", style: TextStyle(color: Colors.white))
        )
      ],
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 100.0, right: 8),
        child: FloatingActionButton(
          elevation: 6,
          backgroundColor: const Color(0xFF2D2D2D),
          onPressed: () => _addGoal(context),
          child: const Icon(Icons.flag_rounded, color: Colors.white, size: 32),
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(padding: EdgeInsets.fromLTRB(24, 30, 24, 10), child: Text("Savings Goals", style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: -0.5))),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: userPlans.snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: Color(0xFF2D2D2D)));
                  if (snapshot.data!.docs.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.track_changes_rounded, size: 80, color: Colors.grey[300]),
                          const SizedBox(height: 24),
                          const Text("No savings goals set", style: TextStyle(fontSize: 20, color: Colors.black54, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          const Text("Tap the flag button to plan for your future", style: TextStyle(fontSize: 14, color: Colors.black38)),
                        ],
                      ),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(24, 10, 24, 120),
                    itemCount: snapshot.data!.docs.length,
                    itemBuilder: (context, i) {
                      var doc = snapshot.data!.docs[i];
                      double prog = (doc['current'] as num) / (doc['target'] as num);
                      String statusLabel = '';
                      Color statusColor = Colors.black45;
                      if (prog >= 1.0) {
                        statusLabel = '🎉 Goal Reached!';
                        statusColor = Colors.green;
                      } else if (prog >= 0.75) {
                        statusLabel = '✨ Almost There!';
                        statusColor = Colors.orange;
                      }
                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.white, Colors.blue.withValues(alpha: 0.03)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight
                          ),
                          color: Colors.white, 
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: Colors.blue.withValues(alpha: 0.15), width: 1),
                          boxShadow: [
                            BoxShadow(color: Colors.blue.withValues(alpha: 0.1), blurRadius: 16, offset: const Offset(0, 6)),
                            BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 2))
                          ]
                        ),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                            Expanded(child: Text(doc['title'], style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: Colors.black87))),
                            GestureDetector(
                              onTap: () => doc.reference.delete(),
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(color: Colors.red.withValues(alpha: 0.1), shape: BoxShape.circle, border: Border.all(color: Colors.red.withValues(alpha: 0.2), width: 1)),
                                child: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 18)
                              ),
                            ),
                          ]),
                          const SizedBox(height: 20),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: prog.clamp(0.0, 1.0), 
                              backgroundColor: Colors.grey[200],
                              color: prog >= 1.0 ? Colors.green : Colors.blue, 
                              minHeight: 14
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("Progress", style: const TextStyle(fontSize: 12, color: Colors.black45, fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 2),
                                  Text("₱${NumberFormat("#,##0").format(doc['current'])} / ₱${NumberFormat("#,##0").format(doc['target'])}", style: const TextStyle(fontSize: 15, color: Colors.black87, fontWeight: FontWeight.w700)),
                                  const SizedBox(height: 4),
                                  Text("${(prog * 100).toStringAsFixed(1)}% complete", style: TextStyle(fontSize: 11, color: Colors.blue.shade600, fontWeight: FontWeight.w600)),
                                ],
                              ),
                              if (statusLabel.isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10), border: Border.all(color: statusColor.withValues(alpha: 0.3), width: 1)),
                                  child: Text(statusLabel, style: TextStyle(fontSize: 11, color: statusColor, fontWeight: FontWeight.bold, letterSpacing: 0.3))
                                ),
                            ],
                          ),
                        ]),
                      );
                    },
                  );
                },
              ),
            ),
          ]),
      ),
    );
  }
}

// ---------------------------------------------------------
// 8. PROFILE & ABOUT
// ---------------------------------------------------------
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final nameC = TextEditingController();
  bool _loaded = false;
  String mood = "idle";
  String tip = "Hello! I'm Arii 🐶";

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          tip = getAITip("idle");
        });
      }
    });
  }

  String getAITip(String mood) {
    final tips = {
      "idle": [
        "Track your spending daily to spot trends! 🐶",
        "Aim to save at least 20% of your income! 💰",
        "Avoid unnecessary impulse expenses 👀",
        "Small daily savings turn into massive wealth! 📈",
        "Review your budget at the end of every month! 🗓️",
        "Build an emergency fund of 3-6 months expenses 🦴",
        "Use the 50/30/20 budgeting rule for stability 📊",
        "Pay off high-interest debt first (avalanche method)! 🎯",
        "Automate your savings before you spend 🤖",
        "Wait 24 hours before making big purchases 🤔",
        "Calculate your debt-to-income ratio quarterly 📈",
        "Diversify your income streams for stability 🏢",
        "Invest in your skills—best ROI ever! 🎓",
        "Housing should be 25-30% of your income max 🏠",
        "Cancel subscriptions you don't actively use 📱",
        "Compound interest is your wealth-building superpower ✨",
      ],
      "happy": [
        "Good job! Your finances are looking sharp 🐶🎉",
        "You're a master of your money! 👑",
        "Smart moves! Keep growing your wealth 💰",
        "Your savings discipline is inspiring! 🌟",
        "You're winning at financial freedom! 🏆",
        "Keep up the amazing money habits! 💎",
        "Your future self thanks you! 🚀",
        "Consistency is your superpower! 💪",
      ],
      "sad": [
        "Oops! Let's get back to the budget 😵",
        "Try to limit expenses this week 🐶",
        "Don't worry, every day is a chance to restart 💪",
        "One bad month doesn't define your journey 🌈",
        "Review your spending and adjust—you've got this! 📊",
        "Financial setbacks are temporary, not permanent 🔄",
        "Focus on your 'why' for financial goals 🎯",
        "Small progress is still progress! Take it step by step 🐾",
      ],
    };

    final list = tips[mood]!;
    list.shuffle();
    return list.first;
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF2D2D2D),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _saveName() async {
    try {
      await userDoc.set({'name': nameC.text}, SetOptions(merge: true));
      if (!mounted) return;
      setState(() {
        mood = "happy";
        tip = getAITip("happy");
      });
      _showSnack("Name updated successfully! 🐶");
    } catch (e) {
      setState(() {
        mood = "sad";
        tip = getAITip("sad");
      });
      _showSnack("Failed to update name");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
          child: StreamBuilder<DocumentSnapshot>(
            stream: userDoc.snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasData && snapshot.data!.exists && !_loaded) {
                nameC.text = snapshot.data!['name'] ?? '';
                _loaded = true;
              }
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 500),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text("My Profile", style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                      const SizedBox(height: 40),
                      Column(
                        children: [
                          AriiSpeechBubble(message: tip),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 20, offset: const Offset(0, 10))]),
                            child: AriiReaction(mood: mood)
                          ),
                        ],
                      ),
                      const SizedBox(height: 50),
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))]),
                        child: Column(
                          children: [
                            TextField(
                              controller: nameC,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                              decoration: InputDecoration(
                                labelText: "Display Name",
                                floatingLabelAlignment: FloatingLabelAlignment.center,
                                filled: true, fillColor: Colors.grey[50],
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                              ),
                            ),
                            const SizedBox(height: 20),
                            ElevatedButton(
                              onPressed: _saveName,
                              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2D2D2D), minimumSize: const Size(double.infinity, 55), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                              child: const Text("Update Profile", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 40),
                      TextButton.icon(
                        onPressed: () => FirebaseAuth.instance.signOut(),
                        icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
                        label: const Text("SIGN OUT", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                      ),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class AriiReaction extends StatefulWidget {
  final String mood;
  const AriiReaction({super.key, required this.mood});
  @override
  State<AriiReaction> createState() => _AriiReactionState();
}

class _AriiReactionState extends State<AriiReaction> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _idleAnim;
  late Animation<double> _bounceAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _idleAnim = Tween<double>(begin: -4, end: 4).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _bounceAnim = Tween<double>(begin: 0, end: 18).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));
    _startIdle();
  }

  @override
  void didUpdateWidget(covariant AriiReaction oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mood != widget.mood) {
      if (widget.mood == "happy") {
        _playBounce();
      } else if (widget.mood == "sad") {
        _playShake();
      } else {
        _startIdle();
      }
    }
  }

  void _startIdle() => _controller.repeat(reverse: true, period: const Duration(seconds: 2));

  void _playBounce() {
    _controller.stop();
    _controller.forward(from: 0).then((_) { if (mounted) _startIdle(); });
  }

  void _playShake() {
    _controller.stop();
    _controller.repeat(reverse: true, period: const Duration(milliseconds: 100));
    Future.delayed(const Duration(milliseconds: 600), () { if (mounted) _startIdle(); });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        double offsetY = 0, offsetX = 0, scale = 1;
        if (widget.mood == "idle") {
          offsetY = _idleAnim.value;
          scale = 1 + (_idleAnim.value / 60);
        } else if (widget.mood == "happy") {
          offsetY = -_bounceAnim.value;
        } else if (widget.mood == "sad") {
          offsetX = _idleAnim.value;
        }
        return Transform.translate(offset: Offset(offsetX, offsetY), child: Transform.scale(scale: scale, child: child));
      },
      child: const Icon(Icons.pets_rounded, size: 70, color: Color(0xFF2D2D2D)),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

class AriiSpeechBubble extends StatelessWidget {
  final String message;
  const AriiSpeechBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF2D2D2D), Color(0xFF1A1A1A)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(color: const Color(0xFF2D2D2D).withValues(alpha: 0.4), blurRadius: 20, offset: const Offset(0, 8)),
              BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 8, offset: const Offset(0, 2))
            ],
            border: Border.all(color: Colors.white.withValues(alpha: 0.1), width: 1)
          ),
          child: Text(message, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600, height: 1.4, letterSpacing: 0.2), textAlign: TextAlign.center),
        ),
        CustomPaint(size: const Size(24, 12), painter: _TrianglePainter()),
      ],
    );
  }
}

class _TrianglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF2D2D2D);
    final path = Path();
    path.moveTo(0, 0);
    path.lineTo(size.width / 2, size.height);
    path.lineTo(size.width, 0);
    path.close();
    canvas.drawPath(path, paint);
  }
  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center, 
              children: [
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 20, offset: const Offset(0, 10))]),
                  child: const Icon(Icons.pets_rounded, size: 70, color: Color(0xFF2D2D2D))
                ),
                const SizedBox(height: 24),
                const Text("ARII", style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: 12)),
                const Text("v1.0.0 Stable Build", style: TextStyle(color: Colors.black45, fontWeight: FontWeight.w600, letterSpacing: 1.5)),
                const SizedBox(height: 40),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))]),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Center(child: Text("FEATURES", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 2, color: Colors.black54))),
                      const SizedBox(height: 24),
                      _featureItem("🔐", "Secure Authentication", "Login and signup with Firebase Auth"),
                      _featureItem("🏠", "Overview Dashboard", "View net worth, 30-day trends, and smart quotes"),
                      _featureItem("💰", "Account Management", "Beautiful gradient cards for Assets & Liabilities"),
                      _featureItem("💳", "Income & Expenses", "Track funds with smart goal allocation routing"),
                      _featureItem("📊", "Transaction Logs", "Track all movements with swipe-to-delete actions"),
                      _featureItem("🎯", "Savings Goals", "Track progress bars and receive reach notifications"),
                      _featureItem("📈", "Monthly Budget", "Set and edit your personalized spending limit"),
                      _featureItem("🐶", "Arii the Guard Dog", "AI companion with mood reactions and advice"),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
                const Text("Developed by Aaron Ocio", style: TextStyle(color: Colors.black45, fontWeight: FontWeight.bold)),
                const SizedBox(height: 100),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _featureItem(String emoji, String title, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Colors.black87)),
                const SizedBox(height: 4),
                Text(desc, style: const TextStyle(color: Colors.black54, fontSize: 13, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------
// MONTHLY BUDGET EDIT DIALOG
// ---------------------------------------------------------
class BudgetEditDialog extends StatelessWidget {
  final TextEditingController budgetC;
  final VoidCallback onSave;

  const BudgetEditDialog({
    super.key,
    required this.budgetC,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: const Text("Edit Budget", style: TextStyle(fontWeight: FontWeight.bold)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            "Update your monthly budget to keep track of your spending limit.",
            style: TextStyle(color: Colors.black54, fontSize: 14),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: budgetC,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: "Enter amount",
              prefixText: "₱ ",
              filled: true,
              fillColor: Colors.grey[100],
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel", style: TextStyle(color: Colors.black54))),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2D2D2D), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          onPressed: () {
            onSave();
            Navigator.pop(context);
          },
          child: const Text("Save", style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}