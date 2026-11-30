import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const PickPlayApp());
}

// 피그마 시안 기반 컬러 팔레트
class AppColors {
  static const bg = Color(0xFF111315);
  static const card = Color(0xFF1C1F24);
  static const chipBg = Color(0xFF252830);
  static const green = Color(0xFF00E676);
  static const greenDark = Color(0xFF0F3824);
  static const purple = Color(0xFF8B5CF6);
  static const purpleDark = Color(0xFF271F3D);
  static const textSub = Color(0xFF9CA3AF);
}

class PickPlayApp extends StatelessWidget {
  const PickPlayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PickPlay',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: AppColors.bg,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.bg,
          elevation: 0,
        ),
      ),
      home: const MainNavigationScreen(),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  void _changeTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      const HomeScreen(),
      FilterScreen(onApply: () => _changeTab(0)),
      const AiCuratorScreen(),
      const Center(
        child: Text('보관함 (준비 중)', style: TextStyle(color: AppColors.textSub)),
      ),
    ];

    return Scaffold(
      body: SafeArea(child: screens[_currentIndex]),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xFF22252A), width: 1)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _changeTab,
          backgroundColor: AppColors.bg,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: AppColors.green,
          unselectedItemColor: AppColors.textSub,
          selectedFontSize: 12,
          unselectedFontSize: 12,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: '홈',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.explore_outlined),
              activeIcon: Icon(Icons.explore),
              label: '탐색',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.auto_awesome_outlined),
              activeIcon: Icon(Icons.auto_awesome),
              label: 'AI 추천',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bookmark_border),
              activeIcon: Icon(Icons.bookmark),
              label: '보관함',
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// 01. 실시간 동접 & 인기 홈 화면
// ==========================================
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedTab = 0; // 0: 실시간 동접, 1: 인기 급상승

  final List<Map<String, String>> _games = [
    {
      'rank': '01',
      'title': 'Counter-Strike 2',
      'price': '무료 플레이',
      'players': '1,037,103명',
      'color': '0xFF3B4252',
    },
    {
      'rank': '02',
      'title': 'Dota 2',
      'price': '무료 플레이',
      'players': '773,207명',
      'color': '0xFF4C1D24',
    },
    {
      'rank': '03',
      'title': 'PUBG: BATTLEGROUNDS',
      'price': '무료 플레이',
      'players': '585,724명',
      'color': '0xFF3F3B2C',
    },
    {
      'rank': '04',
      'title': 'ROB RUN',
      'price': '무료 플레이',
      'players': '380,725명',
      'color': '0xFF2B3A4A',
    },
    {
      'rank': '05',
      'title': 'Phantom Blade Zero',
      'price': '₩ 69,800',
      'players': '260,734명',
      'color': '0xFF2E2E38',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          // 상단 로고 & LIVE 뱃지
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'PickPlay',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.greenDark,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.circle, size: 8, color: AppColors.green),
                    SizedBox(width: 6),
                    Text(
                      'LIVE',
                      style: TextStyle(
                        color: AppColors.green,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // 검색창
          TextField(
            decoration: InputDecoration(
              hintText: '어떤 게임을 찾고 있나요?',
              hintStyle: const TextStyle(
                color: AppColors.textSub,
                fontSize: 14,
              ),
              prefixIcon: const Icon(Icons.search, color: AppColors.textSub),
              filled: true,
              fillColor: AppColors.card,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 16),
          // 탭 메뉴 (실시간 동접 / 인기 급상승)
          Row(
            children: [_buildTabItem('실시간 동접', 0), _buildTabItem('인기 급상승', 1)],
          ),
          const Divider(height: 1, color: Color(0xFF252830)),
          const SizedBox(height: 14),
          // 플랫폼 드롭다운 & TOP 5 라벨
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF2E323B)),
                ),
                child: const Row(
                  children: [
                    Text(
                      'Steam',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(width: 6),
                    Icon(
                      Icons.keyboard_arrow_down,
                      size: 16,
                      color: AppColors.textSub,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                _selectedTab == 0 ? '동접 TOP 5' : '급상승 TOP 5',
                style: const TextStyle(color: AppColors.textSub, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // 게임 리스트
          Expanded(
            child: ListView.separated(
              itemCount: _games.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final game = _games[index];
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      // 썸네일 플레이스홀더
                      Container(
                        width: 84,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Color(int.parse(game['color']!)),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.sports_esports,
                          color: Colors.white54,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    game['title']!,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Text(
                                  game['rank']!,
                                  style: const TextStyle(
                                    color: AppColors.textSub,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              game['price']!,
                              style: const TextStyle(
                                color: AppColors.textSub,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.greenDark,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.circle,
                                    size: 7,
                                    color: AppColors.green,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '동접 ${game['players']}',
                                    style: const TextStyle(
                                      color: AppColors.green,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabItem(String title, int index) {
    final isSelected = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isSelected ? AppColors.green : Colors.transparent,
                width: 2.5,
              ),
            ),
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? AppColors.green : AppColors.textSub,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// 02. 맞춤 조건 필터 검색 화면
// ==========================================
class FilterScreen extends StatefulWidget {
  final VoidCallback onApply;
  const FilterScreen({super.key, required this.onApply});

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  final Set<String> _selectedPlayModes = {'온라인 멀티', '협동(Co-op)'};
  final Set<String> _selectedGenres = {'액션', 'FPS'};
  String _selectedPlayers = '전체';
  String _selectedPrice = '전체';
  String _selectedTime = '전체';

  int get _activeFilterCount {
    int count = 1; // 플랫폼 PC(Steam) 기본 포함
    count += _selectedPlayModes.length;
    count += _selectedGenres.length;
    if (_selectedPlayers != '전체') count++;
    if (_selectedPrice != '전체') count++;
    if (_selectedTime != '전체') count++;
    return count;
  }

  void _resetFilters() {
    setState(() {
      _selectedPlayModes.clear();
      _selectedGenres.clear();
      _selectedPlayers = '전체';
      _selectedPrice = '전체';
      _selectedTime = '전체';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // 상단 바
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.arrow_back_ios_new, size: 18),
                  SizedBox(width: 8),
                  Text(
                    '맞춤 조건 필터',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              TextButton(
                onPressed: _resetFilters,
                child: const Text(
                  '초기화',
                  style: TextStyle(color: AppColors.textSub),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: Color(0xFF252830)),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 플랫폼
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '플랫폼',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.greenDark,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.green),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.check, size: 16, color: AppColors.green),
                          SizedBox(width: 6),
                          Text(
                            'PC (Steam)',
                            style: TextStyle(
                              color: AppColors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 6),
                          Icon(
                            Icons.keyboard_arrow_down,
                            size: 16,
                            color: AppColors.green,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _buildMultiSection(
                  '플레이 방식',
                  '중복 선택 가능',
                  ['온라인 멀티', '협동(Co-op)', '싱글 플레이', '로컬 멀티'],
                  _selectedPlayModes,
                  2,
                ),
                const SizedBox(height: 24),
                _buildMultiSection(
                  '장르',
                  '',
                  ['액션', 'FPS', 'RPG', '전략', '어드벤처', '시뮬레이션'],
                  _selectedGenres,
                  3,
                ),
                const SizedBox(height: 24),
                _buildSingleSection(
                  '함께할 인원',
                  '함께 플레이할 인원',
                  ['전체', '2인', '3~4인', '5인 이상'],
                  _selectedPlayers,
                  (v) => setState(() => _selectedPlayers = v),
                ),
                const SizedBox(height: 24),
                _buildSingleSection(
                  '가격',
                  '게임 구매 예산',
                  ['전체', '무료', '3만원 이하', '3만원 초과'],
                  _selectedPrice,
                  (v) => setState(() => _selectedPrice = v),
                ),
                const SizedBox(height: 24),
                _buildSingleSection(
                  '한 번에 즐길 시간',
                  '1회 플레이 기준',
                  ['전체', '30분 이내', '1시간 내외', '2시간 이상'],
                  _selectedTime,
                  (v) => setState(() => _selectedTime = v),
                ),
              ],
            ),
          ),
        ),
        // 하단 적용 버튼
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: AppColors.bg,
            border: Border(top: BorderSide(color: Color(0xFF22252A))),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$_activeFilterCount개 조건 선택됨',
                style: const TextStyle(color: AppColors.textSub, fontSize: 12),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: widget.onApply,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.green,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    '선택한 조건으로 ${_activeFilterCount * 8 + 2}개 게임 보기',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMultiSection(
    String title,
    String sub,
    List<String> items,
    Set<String> selectedSet,
    int crossAxisCount,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            if (sub.isNotEmpty)
              Text(
                sub,
                style: const TextStyle(color: AppColors.textSub, fontSize: 11),
              ),
          ],
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: crossAxisCount == 2 ? 4.0 : 2.6,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            final isSelected = selectedSet.contains(item);
            return GestureDetector(
              onTap: () {
                setState(() {
                  isSelected ? selectedSet.remove(item) : selectedSet.add(item);
                });
              },
              child: Container(
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.greenDark : AppColors.chipBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isSelected ? AppColors.green : Colors.transparent,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (isSelected) ...[
                      const Icon(Icons.check, size: 14, color: AppColors.green),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      item,
                      style: TextStyle(
                        color: isSelected ? AppColors.green : AppColors.textSub,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSingleSection(
    String title,
    String sub,
    List<String> items,
    String current,
    ValueChanged<String> onSelect,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            Text(
              sub,
              style: const TextStyle(color: AppColors.textSub, fontSize: 11),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: items.map((item) {
            final isSelected = current == item;
            return Expanded(
              child: GestureDetector(
                onTap: () => onSelect(item),
                child: Container(
                  margin: EdgeInsets.only(right: item == items.last ? 0 : 6),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.greenDark : AppColors.chipBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected ? AppColors.green : Colors.transparent,
                    ),
                  ),
                  child: Text(
                    item,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: isSelected ? AppColors.green : AppColors.textSub,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

// ==========================================
// 03. AI 프롬프트 추천 화면
// ==========================================
class _ChatTurn {
  const _ChatTurn({
    required this.prompt,
    required this.response,
    this.isLoading = false,
  });

  final String prompt;
  final String response;
  final bool isLoading;
}

class AiCuratorScreen extends StatefulWidget {
  const AiCuratorScreen({super.key});

  @override
  State<AiCuratorScreen> createState() => _AiCuratorScreenState();
}

class _AiCuratorScreenState extends State<AiCuratorScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<_ChatTurn> _turns = [];
  bool _isLoading = false;

  static const _historyKey = 'ai_curator_history';
  static const _apiKey = String.fromEnvironment('GEMINI_API_KEY');
  static const _model = 'gemini-2.5-flash';

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_historyKey);
    if (stored == null) return;

    final decoded = jsonDecode(stored);
    if (decoded is! List) return;

    setState(() {
      _turns.addAll(
        decoded.whereType<Map>().map(
          (item) => _ChatTurn(
            prompt: item['prompt']?.toString() ?? '',
            response: item['response']?.toString() ?? '',
          ),
        ),
      );
    });
  }

  Future<void> _saveHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _historyKey,
      jsonEncode(
        _turns
            .map((turn) => {'prompt': turn.prompt, 'response': turn.response})
            .toList(),
      ),
    );
  }

  Future<void> _sendMessage() async {
    final prompt = _controller.text.trim();
    if (prompt.isEmpty || _isLoading) return;

    setState(() {
      _turns.add(_ChatTurn(prompt: prompt, response: '', isLoading: true));
      _isLoading = true;
      _controller.clear();
    });
    _scrollToBottom();

    if (_apiKey.isEmpty) {
      _finishTurn(
        'GEMINI_API_KEY가 설정되지 않았습니다.\n'
        '--dart-define=GEMINI_API_KEY=발급받은키 로 앱을 실행하세요.',
      );
      return;
    }

    try {
      final uri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/'
        '$_model:generateContent',
      );
      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'x-goog-api-key': _apiKey,
        },
        body: jsonEncode({
          'systemInstruction': {
            'parts': [
              {
                'text':
                    '당신은 한국어 게임 큐레이터입니다. 사용자의 상황과 취향에 맞는 Steam 또는 PC 게임을 추천하세요. '
                    '최대 3개의 게임을 추천하고 각 게임의 추천 이유를 간단히 설명하세요.',
              },
            ],
          },
          'contents': [
            {
              'role': 'user',
              'parts': [
                {'text': prompt},
              ],
            },
          ],
          'generationConfig': {'temperature': 0.8, 'maxOutputTokens': 600},
        }),
      );

      if (response.statusCode != 200) {
        _finishTurn(
          'AI 요청에 실패했습니다 (${response.statusCode}).\n${response.body}',
        );
        return;
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final candidates = data['candidates'] as List<dynamic>?;
      final firstCandidate = candidates?.isNotEmpty == true
          ? candidates!.first as Map<String, dynamic>?
          : null;
      final content = firstCandidate?['content'] as Map<String, dynamic>?;
      final parts = content?['parts'] as List<dynamic>?;
      final text = parts
          ?.whereType<Map>()
          .map((part) => part['text']?.toString())
          .whereType<String>()
          .join('\n');

      _finishTurn(
        text?.trim().isNotEmpty == true ? text!.trim() : '추천 결과를 받지 못했습니다.',
      );
    } catch (error) {
      _finishTurn('AI 서버 연결 중 오류가 발생했습니다.\n$error');
    }
  }

  void _finishTurn(String response) {
    if (!mounted) return;
    setState(() {
      _turns[_turns.length - 1] = _ChatTurn(
        prompt: _turns[_turns.length - 1].prompt,
        response: response,
      );
      _isLoading = false;
    });
    _saveHistory();
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // 상단 헤더
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            children: [
              Icon(Icons.auto_awesome, color: AppColors.purple, size: 22),
              SizedBox(width: 8),
              Text(
                'AI 게임 큐레이터',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: Color(0xFF252830)),
        // 채팅 및 추천 카드 영역
        Expanded(
          child: ListView(
            controller: _scrollController,
            padding: const EdgeInsets.all(20),
            children: [
              if (_turns.isEmpty)
                const Text(
                  '원하는 분위기, 장르, 함께할 인원을 자유롭게 입력해보세요.',
                  style: TextStyle(color: AppColors.textSub),
                ),
              for (final turn in _turns) ...[
                Align(
                  alignment: Alignment.centerRight,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        constraints: const BoxConstraints(maxWidth: 260),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.purple,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          turn.prompt,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            height: 1.4,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        '나 · 방금',
                        style: TextStyle(
                          color: AppColors.textSub,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const Row(
                  children: [
                    Icon(Icons.auto_awesome, color: AppColors.purple, size: 16),
                    SizedBox(width: 6),
                    Text(
                      'AI 추천',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: turn.isLoading
                      ? const Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.purple,
                              ),
                            ),
                            SizedBox(width: 10),
                            Text(
                              '추천을 생성하는 중...',
                              style: TextStyle(color: AppColors.textSub),
                            ),
                          ],
                        )
                      : Text(
                          turn.response,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                            height: 1.5,
                          ),
                        ),
                ),
                const SizedBox(height: 24),
              ],
            ],
          ),
        ),
        // 하단 프롬프트 입력창
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            color: AppColors.bg,
            border: Border(top: BorderSide(color: Color(0xFF22252A))),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  onSubmitted: (_) => _sendMessage(),
                  decoration: InputDecoration(
                    hintText: '원하는 게임을 이야기해보세요',
                    hintStyle: const TextStyle(
                      color: AppColors.textSub,
                      fontSize: 14,
                    ),
                    filled: true,
                    fillColor: AppColors.card,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: _sendMessage,
                child: Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.purple,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.arrow_upward, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAiGameCard({
    required String title,
    required String tags,
    required String reason,
    required Color thumbColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 64,
                height: 42,
                decoration: BoxDecoration(
                  color: thumbColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.videogame_asset, color: Colors.white60),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      tags,
                      style: const TextStyle(
                        color: AppColors.textSub,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.textSub),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.purpleDark,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'AI 추천 사유',
                  style: TextStyle(
                    color: AppColors.purple,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  reason,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
