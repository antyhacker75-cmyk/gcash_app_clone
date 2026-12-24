import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gcash_app_clone/core/common/app_color.dart';

/// An offline-only Send experience for the independent prototype.
/// It never connects to a payment network or moves real funds.
class SendFlowScreen extends StatefulWidget {
  const SendFlowScreen({Key? key}) : super(key: key);

  @override
  State<SendFlowScreen> createState() => _SendFlowScreenState();
}

class _SendFlowScreenState extends State<SendFlowScreen> {
  final TextEditingController _recipientController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  int _step = 0;
  bool _obscureRecipient = false;
  String _reference = '';

  // Fictional demo balance. This is deliberately not connected to a wallet.
  static const double _demoBalance = 3020621.10;
  static const Color _pageBackground = Color(0xFFEEF5FA);

  @override
  void dispose() {
    _recipientController.dispose();
    _amountController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  double get _amount =>
      double.tryParse(_amountController.text.replaceAll(',', '').trim()) ?? 0;

  String _money(double value) =>
      '₱ ' + value.toStringAsFixed(2).replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (match) => ',',
      );

  void _showExpressSend() {
    setState(() => _step = 1);
  }

  void _continueToReview() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _step = 2);
  }

  void _confirmDemoSend() {
    // Simulates a local demo receipt only; no network request is made.
    setState(() {
      _reference = 'DEMO${DateTime.now().millisecondsSinceEpoch}';
      _step = 3;
    });
  }

  void _resetFlow() {
    _recipientController.clear();
    _amountController.clear();
    _messageController.clear();
    setState(() {
      _reference = '';
      _step = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _step == 0 ? _pageBackground : Colors.white,
      appBar: AppBar(
        backgroundColor: AppColor.primaryColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (_step == 0 || _step == 3) {
              Navigator.pop(context);
            } else {
              setState(() => _step = _step - 1);
            }
          },
        ),
        title: Text(
          _step == 0
              ? 'Send'
              : _step == 1
                  ? 'Express Send'
                  : _step == 2
                      ? 'Review transfer'
                      : 'Demo receipt',
          style: const TextStyle(fontWeight: FontWeight.w400),
        ),
        actions: [
          if (_step != 3)
            IconButton(
              icon: const Icon(Icons.info_outline),
              onPressed: _showDemoInfo,
            ),
        ],
      ),
      body: SafeArea(
        child: _step == 0
            ? _buildSendHome()
            : _step == 1
                ? _buildExpressSend()
                : _step == 2
                    ? _buildReview()
                    : _buildSuccess(),
      ),
    );
  }

  void _showDemoInfo() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Independent demo'),
        content: const Text(
          'This screen demonstrates a Send user experience only. '
          'It does not connect to GCash, contact a bank, or transfer money. '
          'Use fictional recipient details.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  Widget _buildDemoNotice() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F2FF),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFB8D7FF)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: AppColor.primaryDarkerColor),
          SizedBox(width: 9),
          Expanded(
            child: Text(
              'Prototype mode · Transfers are simulated. No real money moves.',
              style: TextStyle(color: Color(0xFF174A85), fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSendHome() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        _buildDemoNotice(),
        const SizedBox(height: 30),
        const Text(
          'Send to any GCash account',
          style: TextStyle(fontSize: 21, color: Color(0xFF243F60)),
        ),
        const SizedBox(height: 18),
        _sendOption(
          icon: Icons.send_rounded,
          title: 'Express Send',
          subtitle: 'Try a simulated send using a mobile number',
          onTap: _showExpressSend,
        ),
        const SizedBox(height: 18),
        _sendOption(
          icon: Icons.qr_code_2,
          title: 'Request money',
          subtitle: 'QR requests are not enabled in this demo',
          onTap: () => _showUnavailable('QR money requests'),
        ),
        const SizedBox(height: 28),
        const Text(
          'How this demo works',
          style: TextStyle(fontSize: 17, color: Color(0xFF243F60)),
        ),
        const SizedBox(height: 8),
        const Text(
          'Enter a fictional recipient and amount, review the details, '
          'then create a local demo receipt. No account login, MPIN, OTP, '
          'or payment credentials are requested.',
          style: TextStyle(color: Colors.blueGrey, height: 1.5),
        ),
      ],
    );
  }

  Widget _sendOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5F5FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AppColor.primaryColor, size: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(
                      fontSize: 17, color: Color(0xFF243F60),
                      fontWeight: FontWeight.w600,
                    )),
                    const SizedBox(height: 5),
                    Text(subtitle, style: const TextStyle(
                      color: Colors.blueGrey, fontSize: 13,
                    )),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.blueGrey),
            ],
          ),
        ),
      ),
    );
  }

  void _showUnavailable(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$feature is not included in this demo yet.')),
    );
  }

  Widget _buildExpressSend() {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 30),
        children: [
          _buildDemoNotice(),
          const SizedBox(height: 28),
          const Text('Send to', style: TextStyle(
            fontSize: 18, color: Color(0xFF243F60),
          )),
          const SizedBox(height: 10),
          TextFormField(
            controller: _recipientController,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9+]')),
              LengthLimitingTextInputFormatter(13),
            ],
            decoration: InputDecoration(
              hintText: '09XX XXX XXXX (fictional number)',
              prefixIcon: const Icon(Icons.phone_android),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            validator: (value) {
              final number = (value ?? '').replaceAll(' ', '');
              final valid = RegExp(r'^(09\d{9}|\+639\d{9})$');
              if (!valid.hasMatch(number)) {
                return 'Enter a valid demo PH mobile number (09XXXXXXXXX).';
              }
              return null;
            },
          ),
          const SizedBox(height: 24),
          const Text('Amount', style: TextStyle(
            fontSize: 18, color: Color(0xFF243F60),
          )),
          const SizedBox(height: 10),
          TextFormField(
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            ],
            decoration: InputDecoration(
              hintText: '0.00',
              prefixText: '₱ ',
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            validator: (value) {
              final amount = double.tryParse((value ?? '').trim());
              if (amount == null || amount <= 0) {
                return 'Enter an amount greater than zero.';
              }
              if (amount > _demoBalance) {
                return 'Amount exceeds the fictional demo balance.';
              }
              if (amount > 50000) {
                return 'Demo limit is ₱50,000 per transfer.';
              }
              return null;
            },
          ),
          const SizedBox(height: 8),
          Text(
            'Available demo balance: ${_money(_demoBalance)}',
            style: const TextStyle(color: Colors.blueGrey, fontSize: 13),
          ),
          const SizedBox(height: 24),
          const Text('Message (optional)', style: TextStyle(
            fontSize: 16, color: Color(0xFF243F60),
          )),
          const SizedBox(height: 10),
          TextField(
            controller: _messageController,
            maxLength: 60,
            decoration: InputDecoration(
              hintText: 'What is this for?',
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: _continueToReview,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Continue', style: TextStyle(fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.blueGrey)),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: const Color(0xFF243F60),
                fontWeight: bold ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReview() {
    final recipient = _recipientController.text.trim();
    final message = _messageController.text.trim();
    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        _buildDemoNotice(),
        const SizedBox(height: 28),
        const Text('Confirm demo transfer', style: TextStyle(
          fontSize: 21, color: Color(0xFF243F60),
          fontWeight: FontWeight.w600,
        )),
        const SizedBox(height: 8),
        const Text(
          'Check the details below before creating the simulated receipt.',
          style: TextStyle(color: Colors.blueGrey),
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2EAF2)),
          ),
          child: Column(
            children: [
              _detailRow('Recipient number', recipient),
              const Divider(),
              _detailRow('Amount', _money(_amount), bold: true),
              const Divider(),
              _detailRow('Demo fee', '₱ 0.00'),
              const Divider(),
              _detailRow('Total', _money(_amount), bold: true),
              if (message.isNotEmpty) ...[
                const Divider(),
                _detailRow('Message', message),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'This is a local simulation. It will not send funds, notify a recipient, '
          'or create a real transaction record.',
          style: TextStyle(color: Colors.blueGrey, height: 1.5, fontSize: 13),
        ),
        const SizedBox(height: 24),
        SizedBox(
          height: 52,
          child: ElevatedButton(
            onPressed: _confirmDemoSend,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColor.primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Confirm demo send'),
          ),
        ),
        TextButton(
          onPressed: () => setState(() => _step = 1),
          child: const Text('Edit details'),
        ),
      ],
    );
  }

  Widget _buildSuccess() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.check_circle, color: Color(0xFF20A36A), size: 76),
            const SizedBox(height: 18),
            const Text(
              'Demo transfer completed',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 23, color: Color(0xFF243F60),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _money(_amount),
              style: const TextStyle(
                fontSize: 30, color: AppColor.primaryDarkerColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 18),
            _buildDemoNotice(),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  _detailRow('Recipient', _recipientController.text.trim()),
                  const Divider(),
                  _detailRow('Demo reference', _reference),
                  const Divider(),
                  _detailRow('Status', 'SIMULATED'),
                  const Divider(),
                  _detailRow('Date', DateTime.now().toString().substring(0, 16)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _resetFlow,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColor.primaryColor,
                ),
                child: const Text('Make another demo transfer'),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Back to home'),
            ),
          ],
        ),
      ),
    );
  }
}
