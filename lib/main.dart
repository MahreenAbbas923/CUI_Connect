import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}


class BankAccount {
  String accountHolderName;
  String accountNumber;
  double balance;
  String password;
  String accountType;

  BankAccount({
    required this.accountHolderName,
    required this.balance,
    required this.password,
    required this.accountType,
    required this.accountNumber,
  });
}


class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AccountFormScreen(),
    );
  }
}


class AccountFormScreen extends StatefulWidget {
  @override
  _AccountFormScreenState createState() => _AccountFormScreenState();
}

class _AccountFormScreenState extends State<AccountFormScreen> {
  final _formKey = GlobalKey<FormState>();

  TextEditingController nameController = TextEditingController();
  TextEditingController depositController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  String? accountType;

  void resetForm() {
    _formKey.currentState!.reset();
    nameController.clear();
    depositController.clear();
    emailController.clear();
    passwordController.clear();
    setState(() {
      accountType = null;
    });
  }

  void createAccount() {
    if (_formKey.currentState!.validate()) {
      BankAccount account = BankAccount(
        accountHolderName: nameController.text,
        balance: double.parse(depositController.text),
        password: passwordController.text,
        accountType: accountType!,
        accountNumber: "FA23-BSE-050",
      );

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => AccountDetailsScreen(account: account),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Create Bank Account')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Name
              TextFormField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: 'Account Holder Name',
                  hintText: 'Enter your full name',
                ),
                validator: (value) =>
                value!.isEmpty ? 'Name cannot be empty' : null,
              ),

              SizedBox(height: 10),

              // Deposit
              TextFormField(
                controller: depositController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Initial Deposit',
                  hintText: 'Enter amount ≥ 100',
                ),
                validator: (value) {
                  if (value!.isEmpty) return 'Enter deposit';
                  double? amount = double.tryParse(value);
                  if (amount == null || amount < 100) {
                    return 'Minimum deposit is 100';
                  }
                  return null;
                },
              ),

              SizedBox(height: 10),


              TextFormField(
                controller: emailController,
                decoration: InputDecoration(
                  labelText: 'Email (optional)',
                  hintText: 'example@email.com',
                ),
                validator: (value) {
                  if (value!.isEmpty) return null;
                  if (!RegExp(r'\S+@\S+\.\S+').hasMatch(value)) {
                    return 'Enter valid email';
                  }
                  return null;
                },
              ),

              SizedBox(height: 10),

              // Password
              TextFormField(
                controller: passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Password',
                  hintText: 'Enter a secure password',
                ),
                validator: (value) {
                  if (value!.isEmpty) return 'Password required';
                  if (value.length < 6) return 'Min 6 characters';
                  return null;
                },
              ),

              SizedBox(height: 10),

              // Dropdown
              DropdownButtonFormField<String>(
                value: accountType,
                items: ['Savings', 'Current', 'Business']
                    .map((type) => DropdownMenuItem(
                  value: type,
                  child: Text(type),
                ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    accountType = value;
                  });
                },
                decoration: InputDecoration(labelText: 'Account Type'),
                validator: (value) =>
                value == null ? 'Select account type' : null,
              ),

              SizedBox(height: 20),

              // Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: createAccount,
                    child: Text('Create Account'),
                  ),
                  ElevatedButton(
                    onPressed: resetForm,
                    child: Text('Reset'),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class AccountDetailsScreen extends StatelessWidget {
  final BankAccount account;

  AccountDetailsScreen({required this.account});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Account Details')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          "Welcome ${account.accountHolderName}!\n\n"
              "Account Number: ${account.accountNumber}\n"
              "Balance: \$${account.balance.toStringAsFixed(2)}\n"
              "Account Type: ${account.accountType}",
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}