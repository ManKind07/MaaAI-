  import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../providers/app_providers.dart';
import '../../../widgets/common_widgets.dart';

class MockPaymentPage extends StatefulWidget {
  const MockPaymentPage({super.key});
  @override
  State<MockPaymentPage> createState() => _MockPaymentPageState();
}

class _MockPaymentPageState extends State<MockPaymentPage> {
  final TextEditingController _amountController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Restored Dark Mode Scanner
      appBar: AppBar(backgroundColor: Colors.transparent, iconTheme: const IconThemeData(color: Colors.white), elevation: 0),
      body: Stack(
        children: [
          // Camera Placeholder
          Center(
            child: Container(
              width: 300, height: 300,
              decoration: BoxDecoration(border: Border.all(color: Colors.white.withOpacity(0.5), width: 2), borderRadius: BorderRadius.circular(20)),
              child: const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.qr_code_2, size: 100, color: Colors.white54), SizedBox(height: 10), Text("Align QR Code", style: TextStyle(color: Colors.white54))])),
            ),
          ),
          // Input Sheet
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(color: Color(0xFFF9F7F2), borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text("Enter Amount", style: TextStyle(color: Colors.grey)),
                  TextField(controller: _amountController, keyboardType: TextInputType.number, style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold), decoration: const InputDecoration(prefixText: "₹ ", border: InputBorder.none, hintText: "0")),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF264653), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                    onPressed: () {
                      double val = double.tryParse(_amountController.text) ?? 0;
                      if (Provider.of<UserDataProvider>(context, listen: false).requiresIntervention(val)) {
                         Navigator.push(context, MaaPageRoute(page: InterventionScreen(amount: val, merchant: "Impulse Store")));
                      } else {
                         Provider.of<UserDataProvider>(context, listen: false).executeTransaction(val, "General Store");
                         Navigator.pop(context);
                      }
                    }, 
                    child: const Text("Pay Securely", style: TextStyle(fontSize: 18))
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}

class InterventionScreen extends StatefulWidget {
  final double amount;
  final String merchant;
  const InterventionScreen({super.key, required this.amount, required this.merchant});
  @override
  State<InterventionScreen> createState() => _InterventionScreenState();
}

class _InterventionScreenState extends State<InterventionScreen> with TickerProviderStateMixin {
  int _countdown = 5; 
  bool _canPay = false;
  late AnimationController _breathingController;

  @override
  void initState() {
    super.initState();
    _startTimer();
    _breathingController = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat(reverse: true);
  }

  void _startTimer() async {
    while (_countdown > 0) {
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) setState(() => _countdown--);
    }
    if (mounted) setState(() => _canPay = true);
  }

  @override
  void dispose() {
    _breathingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userData = Provider.of<UserDataProvider>(context);
    double epm = userData.earningsPerMinute == 0 ? 10.0 : userData.earningsPerMinute;
    int minutesOfWork = (widget.amount / epm).round();

    return Scaffold(
      backgroundColor: const Color(0xFF264653),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              const SizedBox(height: 20),
              AnimatedBuilder(
                animation: _breathingController,
                builder: (context, child) => Transform.scale(
                  scale: 1.0 + (_breathingController.value * 0.1),
                  child: const CircleAvatar(radius: 50, backgroundColor: Color(0xFFE07A5F), child: Text("😤", style: TextStyle(fontSize: 50))),
                ),
              ),
              const SizedBox(height: 30),
              Text("Is this worth it?", style: GoogleFonts.poppins(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white24)),
                child: Column(
                  children: [
                    Text("This ${widget.merchant} bill costs:", style: const TextStyle(color: Colors.white70)),
                    Text("$minutesOfWork Minutes", style: const TextStyle(color: Color(0xFFE07A5F), fontSize: 32, fontWeight: FontWeight.bold)),
                    const Text("of your hard work.", style: TextStyle(color: Colors.white, fontSize: 18)),
                  ],
                ),
              ),
              const Spacer(),
              if (!_canPay) ...[
                Text("Maa is counting... $_countdown", style: const TextStyle(color: Colors.white54)),
                LinearProgressIndicator(value: 1 - (_countdown / 5), color: const Color(0xFFE07A5F)),
              ],
              if (_canPay)
                Row(
                  children: [
                    Expanded(child: OutlinedButton(onPressed: (){
                       Provider.of<UserDataProvider>(context, listen: false).executeTransaction(widget.amount, widget.merchant);
                       Navigator.popUntil(context, (r) => r.isFirst);
                    }, child: const Text("Yes, Pay", style: TextStyle(color: Colors.white)))),
                    const SizedBox(width: 10),
                    Expanded(child: ElevatedButton(onPressed: () => Navigator.popUntil(context, (r) => r.isFirst), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE07A5F)), child: const Text("Sorry Maa"))),
                  ],
                )
            ],
          ),
        ),
      ),
    );
  }
}