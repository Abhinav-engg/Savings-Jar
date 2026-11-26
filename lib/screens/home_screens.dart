import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({required this.userName, super.key});

  final String userName;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double currentSavings = 0;
  double goalAmount = 0;
  final TextEditingController _amountController = TextEditingController();

  List<Map<String, dynamic>> transactions = [];


  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;

    List<Map<String, dynamic>> loadedTransactions = [];
    String? savedTransactions = prefs.getString('transactions');
    if (savedTransactions != null) {
      try {
        List<dynamic> decodedList = jsonDecode(savedTransactions);
        loadedTransactions =
            decodedList.map((item) => Map<String, dynamic>.from(item)).toList();
      } catch (_) {
        loadedTransactions = [];
      }
    }

    setState(() {
      currentSavings = prefs.getDouble('currentSavings') ?? 0.0;
      goalAmount = prefs.getDouble('goalAmount') ?? 0.0;
      transactions = loadedTransactions;
    });
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setDouble('currentSavings', currentSavings);
    await prefs.setDouble('goalAmount', goalAmount);

    String encodedTransactions = jsonEncode(transactions);
    await prefs.setString('transactions', encodedTransactions);
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _handleAddMoney() {
    double? amount = double.tryParse(_amountController.text.trim());
    if (amount != null && amount > 0) {
      setState(() {
        currentSavings += amount;
        transactions.insert(0, {
          "title": "Added to jar",
          "amount": amount,
          "date": "Just now",
          "isAddition": true,
        });
        _amountController.clear();
      });
      _saveData();
    }
  }

  void _handleWithdrawMoney() {
    double? amount = double.tryParse(_amountController.text.trim());
    if (amount != null && amount > 0) {
      if (amount > currentSavings) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Insufficient savings')),
        );
        return;
      }

      setState(() {
        currentSavings -= amount;
        transactions.insert(0, {
          "title": "Withdrawn",
          "amount": amount,
          "date": "Just now",
          "isAddition": false,
        });
        _amountController.clear();
      });
      _saveData();
    }
  }

  Future<void> _setGoalDialog() async {
    final double? newGoal = await showDialog<double>(
      context: context,
      builder: (context) => const _SetGoalDialog(),
    );
    if (newGoal != null && newGoal > 0 && mounted) {
      setState(() {
        goalAmount = newGoal;
      });
      _saveData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Welcome, ${widget.userName}!'),
        backgroundColor: AppColors.primaryColor,
        elevation: 0,
      ),
      backgroundColor: AppColors.secondaryColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: IntrinsicHeight(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "CURRENT SAVINGS",
                              style: GoogleFonts.poppins(
                                color: Colors.black,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "₹${currentSavings.toStringAsFixed(0)}",
                              style: GoogleFonts.poppins(
                                color: Colors.black54,
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const VerticalDivider(
                        color: Colors.black,
                        thickness: 1,
                        width: 40,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            Row(
                              children: [
                                Text(
                                  "GOAL",
                                  style: GoogleFonts.poppins(
                                    color: Colors.black,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const Spacer(),
                                SizedBox(
                                  height: 24,
                                  width: 24,
                                  child: IconButton(
                                    padding: EdgeInsets.zero,
                                    icon: const Icon(Icons.edit, size: 16, color: Colors.black54),
                                    onPressed: _setGoalDialog,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "₹${goalAmount.toStringAsFixed(0)}",
                              style: GoogleFonts.poppins(
                                color: Colors.black54,
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),


              Text(
                "Enter Amount",
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.left,
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                style: GoogleFonts.poppins(fontSize: 20, color: Colors.black87),
                decoration: InputDecoration(
                  prefixText: "₹ ",
                  prefixStyle: GoogleFonts.poppins(fontSize: 20, color: Colors.black87),
                  filled: true,
                  fillColor: AppColors.primaryColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _handleAddMoney,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black87,
                        foregroundColor: AppColors.primaryColor,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: Text(
                        "+ Add Money",
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _handleWithdrawMoney,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryColor,
                        foregroundColor: Colors.black87,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: Text(
                        "- Withdraw",
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),


              Text(
                "Transactions",
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),

              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: transactions.length,
                itemBuilder: (context, index) {
                  final tx = transactions[index];
                  bool isAddition = tx["isAddition"] ?? true;

                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primaryColor,
                      child: Icon(
                        isAddition ? Icons.arrow_downward : Icons.arrow_upward,
                        color: isAddition ? Colors.green[700] : Colors.red[700],
                      ),
                    ),
                    title: Text(
                      tx["title"],
                      style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w500, color: Colors.black87),
                    ),
                    subtitle: Text(
                      tx["date"],
                      style: GoogleFonts.poppins(color: Colors.black54),
                    ),
                    trailing: Text(
                      "${isAddition ? '+' : '-'}₹${tx["amount"].toStringAsFixed(0)}",
                      style: GoogleFonts.poppins(
                        color: isAddition ? Colors.green[700] : Colors.red[700],
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  );
                },
              )
            ],
          ),
        ),
      ),
    );
  }
}

class _SetGoalDialog extends StatefulWidget {
  const _SetGoalDialog();

  @override
  State<_SetGoalDialog> createState() => _SetGoalDialogState();
}

class _SetGoalDialogState extends State<_SetGoalDialog> {
  final TextEditingController _goalController = TextEditingController();

  @override
  void dispose() {
    _goalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.secondaryColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        "Set New Goal",
        style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.black87),
      ),
      content: TextField(
        controller: _goalController,
        keyboardType: TextInputType.number,
        style: GoogleFonts.poppins(fontSize: 18, color: Colors.black87),
        decoration: InputDecoration(
          hintText: "Enter new target",
          prefixText: "₹ ",
          prefixStyle: GoogleFonts.poppins(fontSize: 18, color: Colors.black87),
          filled: true,
          fillColor: AppColors.primaryColor,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text("Cancel", style: GoogleFonts.poppins(color: Colors.black54)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.black87,
            foregroundColor: AppColors.primaryColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onPressed: () {
            double? newGoal = double.tryParse(_goalController.text.trim());
            if (newGoal != null && newGoal > 0) {
              Navigator.pop(context, newGoal);
            }
          },
          child: Text("Save", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }
}