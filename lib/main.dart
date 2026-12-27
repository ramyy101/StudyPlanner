import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

part 'login.dart';
part 'plan.dart';
part 'schedule_board.dart';
part 'task_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(
    MaterialApp(
      theme: ThemeData(colorSchemeSeed: Colors.deepPurple),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, s) => s.data == null
            ? const Login()
            : Plan(s.data!.uid, key: ValueKey(s.data!.uid)),
      ),
    ),
  );
}

final auth = FirebaseAuth.instance;
