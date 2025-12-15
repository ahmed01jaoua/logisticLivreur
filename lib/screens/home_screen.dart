import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/runsheet_provider.dart';
import 'runsheet_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => context.read<RunsheetProvider>().fetchRunsheets(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const RunsheetListScreen();
  }
}
