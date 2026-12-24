import 'package:flutter/material.dart';
import 'package:noor/app/noor_app.dart';
import 'package:noor/core/storage/local_store.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final LocalStore localStore = await LocalStore.create();
  runApp(NoorApp(localStore: localStore));
}
