import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}



class BankAccount {
  String accountHolderName;
  double balance;

  BankAccount(this.accountHolderName, this.balance);

  void deposit(double amount) {
    balance += amount;
  }

  void withdraw(double amount) {
    if (balance >= amount) {
      balance -= amount;
    }
  }
}



class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: BankScreen(),
    );
  }
}



class BankScreen extends StatefulWidget {
  @override
  _BankScreenState createState() => _BankScreenState();
}

class _BankScreenState extends State<BankScreen> {


  BankAccount account = BankAccount("Mahreen", 1000);

  void depositMoney() {
    setState(() {
      account.deposit(100);
    });
  }

  void withdrawMoney() {
    setState(() {
      account.withdraw(50);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Simple Banking App"),
        centerTitle: true,
      ),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [


            Text(
              "Welcome ${account.accountHolderName}",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            SizedBox(height: 20),


            Text(
              "Current Balance: \$${account.balance}",
              style: TextStyle(fontSize: 22),
            ),

            SizedBox(height: 30),


            ElevatedButton(
              onPressed: depositMoney,
              child: Text("Deposit 100"),
            ),

            SizedBox(height: 10),


            ElevatedButton(
              onPressed: withdrawMoney,
              child: Text("Withdraw 50"),
            ),
          ],
        ),
      ),
    );
  }
}