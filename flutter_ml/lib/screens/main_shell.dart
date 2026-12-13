import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/detection_result.dart';
import '../widgets/cherrify_widgets.dart';
import 'history_screen.dart';
import 'home_screen.dart';
import 'loading_screen.dart';
import 'result_screen.dart';

enum HomeFlowStep { input, loading, result }

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedTab = 0; // 0: Beranda, 1: Riwayat
  HomeFlowStep _flowStep = HomeFlowStep.input;
  XFile? _activeImage;
  DetectionResult? _latestResult;
  int _historyRefreshCounter = 0;

  void _startDetection(XFile imageFile) {
    setState(() {
      _activeImage = imageFile;
      _flowStep = HomeFlowStep.loading;
      _selectedTab = 0;
    });
  }

  void _onAnalysisComplete(DetectionResult result) {
    setState(() {
      _latestResult = result;
      _flowStep = HomeFlowStep.result;
    });
  }

  void _resetToHomeInput() {
    setState(() {
      _activeImage = null;
      _latestResult = null;
      _flowStep = HomeFlowStep.input;
      _selectedTab = 0;
    });
  }

  void _onHistorySaved() {
    setState(() {
      _historyRefreshCounter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget bodyContent;

    if (_selectedTab == 1) {
      bodyContent = HistoryScreen(
        key: ValueKey(_historyRefreshCounter),
        onSelectHistoryItem: (item) {
          setState(() {
            _latestResult = item;
            _flowStep = HomeFlowStep.result;
            _selectedTab = 0;
          });
        },
      );
    } else {
      switch (_flowStep) {
        case HomeFlowStep.input:
          bodyContent = HomeScreen(
            initialImage: _activeImage,
            onStartDetection: _startDetection,
          );
          break;
        case HomeFlowStep.loading:
          bodyContent = LoadingScreen(
            imageFile: _activeImage!,
            onCompleted: _onAnalysisComplete,
            onError: (msg) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(msg)));
              _resetToHomeInput();
            },
          );
          break;
        case HomeFlowStep.result:
          bodyContent = ResultScreen(
            result: _latestResult!,
            onSavedToHistory: _onHistorySaved,
            onDetectAgain: _resetToHomeInput,
          );
          break;
      }
    }

    return Scaffold(
      body: bodyContent,
      bottomNavigationBar: CherrifyBottomNavBar(
        currentIndex: _selectedTab,
        onTap: (index) {
          setState(() {
            _selectedTab = index;
            if (index == 0 && _flowStep == HomeFlowStep.result) {
              _flowStep = HomeFlowStep.input;
            }
          });
        },
      ),
    );
  }
}
