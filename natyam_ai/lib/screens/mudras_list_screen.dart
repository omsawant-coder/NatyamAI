import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/mudra.dart';
import '../providers/language_provider.dart';
import '../services/mudra_storage_service.dart';
import 'mudra_detail_screen.dart';

class MudrasListScreen extends StatefulWidget {
  const MudrasListScreen({super.key});

  @override
  State<MudrasListScreen> createState() => _MudrasListScreenState();
}

class _MudrasListScreenState extends State<MudrasListScreen> {
  List<Mudra> _filteredMudras = [];
  String _lastLanguageCode = '';
  Set<String> _completedMudras = {};
  int _totalCompleted = 0;

  @override
  void initState() {
    super.initState();
    _loadCompletionStatus();
  }

  Future<void> _loadCompletionStatus() async {
    final completed = await MudraStorageService.getCompletedMudras();
    setState(() {
      _completedMudras = completed.toSet();
      _totalCompleted = completed.length;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reload completion status when returning from practice screen
    _loadCompletionStatus();
  }

  void _filterMudras(String query, List<Mudra> allMudras) {
    setState(() {
      if (query.isEmpty) {
        _filteredMudras = allMudras;
      } else {
        _filteredMudras = allMudras
            .where((mudra) =>
                mudra.name.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  void _showLanguageSelector(BuildContext context) {
    final languageProvider =
        Provider.of<LanguageProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            languageProvider.languageData?.selectLanguage ?? 'Select Language',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildLanguageOption(context, 'en', 'English'),
                _buildLanguageOption(context, 'hi', 'हिंदी (Hindi)'),
                _buildLanguageOption(context, 'mr', 'मराठी (Marathi)'),
                _buildLanguageOption(context, 'te', 'తెలుగు (Telugu)'),
                _buildLanguageOption(context, 'ta', 'தமிழ் (Tamil)'),
                _buildLanguageOption(context, 'sa', 'संस्कृतम् (Sanskrit)'),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLanguageOption(
      BuildContext context, String code, String name) {
    final languageProvider =
        Provider.of<LanguageProvider>(context, listen: false);
    final isSelected = languageProvider.currentLanguageCode == code;

    return ListTile(
      leading: Icon(
        isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
        color: isSelected ? Colors.deepOrange : Colors.grey,
      ),
      title: Text(
        name,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? Colors.deepOrange : Colors.black87,
        ),
      ),
      onTap: () async {
        Navigator.pop(context);
        await languageProvider.changeLanguage(code);
        setState(() {
          _filteredMudras = languageProvider.languageData?.mudras ?? [];
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, languageProvider, child) {
        if (languageProvider.isLoading) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                color: Colors.deepOrange,
              ),
            ),
          );
        }

        final languageData = languageProvider.languageData;
        if (languageData == null) {
          return const Scaffold(
            body: Center(
              child: Text('Error loading language data'),
            ),
          );
        }

        // Reset filtered mudras when language changes
        if (_lastLanguageCode != languageProvider.currentLanguageCode) {
          _filteredMudras = languageData.mudras;
          _lastLanguageCode = languageProvider.currentLanguageCode;
        } else if (_filteredMudras.isEmpty) {
          _filteredMudras = languageData.mudras;
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(
              languageData.appTitle,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            backgroundColor: Colors.deepOrange,
            elevation: 0,
            actions: [
              IconButton(
                icon: const Icon(Icons.language, color: Colors.white),
                tooltip: languageData.language,
                onPressed: () => _showLanguageSelector(context),
              ),
            ],
          ),
          body: Column(
            children: [
              Container(
                decoration: const BoxDecoration(
                  color: Colors.deepOrange,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatItem(
                            Icons.emoji_events,
                            '${_totalCompleted * 10}',
                            'Points',
                          ),
                          Container(
                            width: 1,
                            height: 30,
                            color: Colors.grey[300],
                          ),
                          _buildStatItem(
                            Icons.check_circle,
                            '$_totalCompleted/${languageData.mudras.length}',
                            'Completed',
                          ),
                        ],
                      ),
                    ),
                    TextField(
                      onChanged: (query) =>
                          _filterMudras(query, languageData.mudras),
                      decoration: InputDecoration(
                        hintText: languageData.searchHint,
                        prefixIcon:
                            const Icon(Icons.search, color: Colors.deepOrange),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _filteredMudras.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.search_off,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              languageData.noMudrasFound,
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _filteredMudras.length,
                        itemBuilder: (context, index) {
                          final mudra = _filteredMudras[index];
                          final isCompleted = _completedMudras.contains(mudra.name);
                          return Card(
                                elevation: 2,
                                margin: const EdgeInsets.only(bottom: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  side: isCompleted 
                                    ? const BorderSide(color: Colors.green, width: 2)
                                    : BorderSide.none,
                                ),
                                child: InkWell(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            MudraDetailScreen(mudra: mudra),
                                      ),
                                    );
                                  },
                                  borderRadius: BorderRadius.circular(16),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Row(
                                      children: [
                                        Stack(
                                          children: [
                                            Container(
                                              width: 60,
                                              height: 60,
                                              decoration: BoxDecoration(
                                                color: isCompleted 
                                                  ? Colors.green.shade50
                                                  : Colors.deepOrange.shade50,
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              child: Icon(
                                                Icons.sign_language,
                                                color: isCompleted 
                                                  ? Colors.green
                                                  : Colors.deepOrange,
                                                size: 32,
                                              ),
                                            ),
                                            if (isCompleted)
                                              Positioned(
                                                right: 0,
                                                top: 0,
                                                child: Container(
                                                  padding: const EdgeInsets.all(2),
                                                  decoration: const BoxDecoration(
                                                    color: Colors.green,
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: const Icon(
                                                    Icons.check,
                                                    color: Colors.white,
                                                    size: 16,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      mudra.name,
                                                      style: const TextStyle(
                                                        fontSize: 18,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                    ),
                                                  ),
                                                  if (isCompleted)
                                                    Container(
                                                      padding: const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                        vertical: 4,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: Colors.green,
                                                        borderRadius: BorderRadius.circular(12),
                                                      ),
                                                      child: const Text(
                                                        'Completed',
                                                        style: TextStyle(
                                                          color: Colors.white,
                                                          fontSize: 10,
                                                          fontWeight: FontWeight.bold,
                                                        ),
                                                      ),
                                                    ),
                                                ],
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                mudra.meaning,
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  color: Colors.grey[600],
                                                ),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ],
                                          ),
                                        ),
                                        Icon(
                                          Icons.chevron_right,
                                          color: Colors.grey[400],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.deepOrange, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.deepOrange,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
}
