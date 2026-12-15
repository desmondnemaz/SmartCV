import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:smartcv_builder/features/editor/presentation/providers/cv_provider.dart';
import 'package:smartcv_builder/features/editor/presentation/screens/editor_screen.dart';
import 'package:smartcv_builder/features/cover_letter/presentation/providers/cover_letter_provider.dart';
import 'package:smartcv_builder/features/cover_letter/presentation/screens/cover_letter_editor_screen.dart';
import 'package:smartcv_builder/core/utils/responsive.dart';
import 'package:smartcv_builder/core/models/cv_data.dart';
import 'package:smartcv_builder/core/models/cover_letter_data.dart';
import 'package:smartcv_builder/features/settings/presentation/screens/settings_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;
  int _documentTypeTab = 0; // 0 = Resumes/CVs, 1 = Cover Letters

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final provider = context.watch<CVProvider>();
    final clProvider = context.watch<CoverLetterProvider>();

    final savedCVs = provider.savedCVs;
    final savedCoverLetters = clProvider.savedCoverLetters;
    final isDesktop = Responsive.isDesktop(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldExit = await _showExitConfirmationDialog(context);
        if (shouldExit && context.mounted) {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: !isDesktop ? AppBar(title: const Text('Dashboard')) : null,
        drawer: !isDesktop ? _buildMobileDrawer(colorScheme) : null,
        bottomNavigationBar: !isDesktop ? _buildBottomNav(colorScheme) : null,
        body: Row(
          children: [
            if (isDesktop) _buildSidebar(colorScheme),
            Expanded(
              child: IndexedStack(
                index: _selectedIndex,
                children: [
                  _buildHomeTab(
                    context,
                    provider,
                    clProvider,
                    theme,
                    colorScheme,
                    savedCVs,
                    savedCoverLetters,
                  ),
                  _buildNewTab(
                    context,
                    provider,
                    clProvider,
                    theme,
                    colorScheme,
                  ),
                  _buildOpenTab(
                    context,
                    provider,
                    clProvider,
                    theme,
                    colorScheme,
                    savedCVs,
                    savedCoverLetters,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeTab(
    BuildContext context,
    CVProvider provider,
    CoverLetterProvider clProvider,
    ThemeData theme,
    ColorScheme colorScheme,
    List<CVData> savedCVs,
    List<CoverLetterData> savedCoverLetters,
  ) {
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      color: isDark ? const Color(0xFF14161B) : const Color(0xFFF4F6FA),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _getGreeting(),
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Create a standout resume or cover letter',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            _buildTemplatesSection(
              context,
              provider,
              clProvider,
              theme,
              fullHeight: true,
            ),
            const SizedBox(height: 28),
            Text(
              'Recent Documents',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 12),
            _buildRecentTabs(
              theme,
              colorScheme,
              resumeCount: savedCVs.length,
              coverLetterCount: savedCoverLetters.length,
            ),
            const SizedBox(height: 14),
            if (_documentTypeTab == 0) ...[
              if (savedCVs.isEmpty)
                _buildEmptyState(colorScheme, provider)
              else
                _buildRecentList(savedCVs, provider, theme, colorScheme),
            ] else ...[
              if (savedCoverLetters.isEmpty)
                _buildEmptyCoverLetterState(colorScheme, clProvider)
              else
                _buildRecentCoverLetterList(
                  savedCoverLetters,
                  clProvider,
                  theme,
                  colorScheme,
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildNewTab(
    BuildContext context,
    CVProvider provider,
    CoverLetterProvider clProvider,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      color: isDark ? const Color(0xFF14161B) : const Color(0xFFF4F6FA),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'New Document',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Start from scratch or choose a template below',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            _buildTemplatesSection(
              context,
              provider,
              clProvider,
              theme,
              fullHeight: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOpenTab(
    BuildContext context,
    CVProvider provider,
    CoverLetterProvider clProvider,
    ThemeData theme,
    ColorScheme colorScheme,
    List<CVData> savedCVs,
    List<CoverLetterData> savedCoverLetters,
  ) {
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      color: isDark ? const Color(0xFF14161B) : const Color(0xFFF4F6FA),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'My Documents',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Access and manage your saved resumes and cover letters',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            _buildRecentTabs(
              theme,
              colorScheme,
              resumeCount: savedCVs.length,
              coverLetterCount: savedCoverLetters.length,
            ),
            const SizedBox(height: 16),
            if (_documentTypeTab == 0) ...[
              if (savedCVs.isEmpty)
                _buildEmptyState(colorScheme, provider)
              else
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _buildRecentList(
                      savedCVs,
                      provider,
                      theme,
                      colorScheme,
                    ),
                  ),
                ),
            ] else ...[
              if (savedCoverLetters.isEmpty)
                _buildEmptyCoverLetterState(colorScheme, clProvider)
              else
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _buildRecentCoverLetterList(
                      savedCoverLetters,
                      clProvider,
                      theme,
                      colorScheme,
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSidebar(ColorScheme colorScheme) {
    return Container(
      width: 80,
      color: Theme.of(context).appBarTheme.backgroundColor,
      child: Column(
        children: [
          const SizedBox(height: 32),
          _buildSidebarItem(Icons.home_outlined, Icons.home, 'Home', 0, colorScheme),
          _buildSidebarItem(
            Icons.add_circle_outline,
            Icons.add_circle,
            'New',
            1,
            colorScheme,
          ),
          _buildSidebarItem(
            Icons.folder_open_outlined,
            Icons.folder_open,
            'My Docs',
            2,
            colorScheme,
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.white70),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildSidebarItem(
    IconData icon,
    IconData activeIcon,
    String label,
    int index,
    ColorScheme colorScheme,
  ) {
    final isSelected = _selectedIndex == index;
    return InkWell(
      onTap: () => setState(() => _selectedIndex = index),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: isSelected
                  ? Colors.white.withValues(alpha: 0.15)
                  : Colors.transparent,
            border: isSelected
                ? const Border(left: BorderSide(color: Colors.white, width: 4))
                : null,
          ),
        child: Column(
          children: [
            Icon(
              isSelected ? activeIcon : icon,
              color: isSelected ? Colors.white : Colors.white70,
              size: 28,
            ),
            const SizedBox(height: 4),
            Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: isSelected ? Colors.white : Colors.white70,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileDrawer(ColorScheme colorScheme) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            child: Center(
              child: Text(
                'SmartCV',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('Home'),
            selected: _selectedIndex == 0,
            onTap: () => _onTabTapped(0),
          ),
          ListTile(
            leading: const Icon(Icons.add_circle),
            title: const Text('New'),
            selected: _selectedIndex == 1,
            onTap: () => _onTabTapped(1),
          ),
          ListTile(
            leading: const Icon(Icons.folder_open),
            title: const Text('My Documents'),
            selected: _selectedIndex == 2,
            onTap: () => _onTabTapped(2),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Settings'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav(ColorScheme colorScheme) {
    return BottomNavigationBar(
      currentIndex: _selectedIndex,
      onTap: (index) => setState(() => _selectedIndex = index),
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          activeIcon: Icon(Icons.home),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.add_circle_outline),
          activeIcon: Icon(Icons.add_circle),
          label: 'New',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.folder_open_outlined),
          activeIcon: Icon(Icons.folder_open),
          label: 'My Docs',
        ),
      ],
    );
  }

  void _onTabTapped(int index) {
    setState(() => _selectedIndex = index);
    Navigator.pop(context); // Close drawer
  }

  Future<bool> _showExitConfirmationDialog(BuildContext context) async {
  final colorScheme = Theme.of(context).colorScheme;
  return await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      icon: Icon(
        Icons.exit_to_app_rounded,
        size: 40,
        color: colorScheme.onSurfaceVariant,
      ),
      title: const Text(
        'Exit SmartCV?',
        textAlign: TextAlign.center,
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      content: Text(
        'Are you sure you want to exit the app?\nAll your work is saved automatically.',
        textAlign: TextAlign.center,
        style: TextStyle(color: colorScheme.onSurfaceVariant),
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Stay'),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          style: ElevatedButton.styleFrom(
            backgroundColor: colorScheme.error,
            foregroundColor: Colors.white,
          ),
          child: const Text('Exit'),
        ),
      ],
    ),
  ) ?? false;
}

  Widget _buildRecentTabs(
    ThemeData theme,
    ColorScheme colorScheme, {
    int? resumeCount,
    int? coverLetterCount,
  }) {
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF23262F) : const Color(0xFFE9EDF4),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildTabItem(
            resumeCount != null ? 'Resumes ($resumeCount)' : 'Resumes',
            _documentTypeTab == 0,
            theme,
            colorScheme,
            () => setState(() => _documentTypeTab = 0),
          ),
          const SizedBox(width: 4),
          _buildTabItem(
            coverLetterCount != null
                ? 'Cover Letters ($coverLetterCount)'
                : 'Cover Letters',
            _documentTypeTab == 1,
            theme,
            colorScheme,
            () => setState(() => _documentTypeTab = 1),
          ),
        ],
      ),
    );
  }

  Widget _buildTabItem(
    String label,
    bool isSelected,
    ThemeData theme,
    ColorScheme colorScheme,
    VoidCallback onTap,
  ) {
    final isDark = theme.brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? const Color(0xFF1E2128) : Colors.white)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          boxShadow: isSelected && !isDark
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 6,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected
                ? colorScheme.primary
                : colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  Widget _buildTemplatesSection(
    BuildContext context,
    CVProvider provider,
    CoverLetterProvider clProvider,
    ThemeData theme, {
    bool fullHeight = false,
  }) {
    final cvTemplates = [
      {'id': 'blank', 'name': 'Blank Resume', 'icon': Icons.add},
      {'id': 'default', 'name': 'Simple CV', 'icon': Icons.article},
      {'id': 'modern', 'name': 'Modern Resume', 'icon': Icons.dashboard},
      {'id': 'executive', 'name': 'Executive', 'icon': Icons.business_center},
      {'id': 'creative', 'name': 'Creative', 'icon': Icons.palette},
      {'id': 'metro', 'name': 'Metro Style', 'icon': Icons.grid_view},
    ];

    final clTemplates = [
      {'id': 'blank', 'name': 'Blank Letter', 'icon': Icons.add},
      {'id': 'default', 'name': 'Simple Layout', 'icon': Icons.article},
      {'id': 'modern', 'name': 'Modern Layout', 'icon': Icons.dashboard},
      {
        'id': 'executive',
        'name': 'Executive Layout',
        'icon': Icons.business_center,
      },
      {'id': 'creative', 'name': 'Creative Layout', 'icon': Icons.palette},
      {'id': 'metro', 'name': 'Metro Layout', 'icon': Icons.grid_view},
    ];

    if (fullHeight) {
      final colorScheme = theme.colorScheme;
      final resumeTemplatesOnly =
          cvTemplates.where((t) => t['id'] != 'blank').toList();
      final clTemplatesOnly =
          clTemplates.where((t) => t['id'] != 'blank').toList();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Row(
              children: [
                Expanded(
                  child: _buildQuickCreateCard(
                    context: context,
                    icon: Icons.description_outlined,
                    title: 'Create Resume',
                    subtitle: 'Start blank CV',
                    accentColor: colorScheme.primary,
                    onTap: () {
                      provider.createNewCV();
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const CVEditorScreen()),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildQuickCreateCard(
                    context: context,
                    icon: Icons.mail_outline_rounded,
                    title: 'Create Cover Letter',
                    subtitle: 'Start blank letter',
                    accentColor: const Color(0xFF0F766E),
                    onTap: () {
                      clProvider.createNewCoverLetter();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CoverLetterEditorScreen(),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Row(
            children: [
              Icon(Icons.description_outlined, size: 18, color: colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                'Resume Templates',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 190,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: resumeTemplatesOnly.length,
              separatorBuilder: (_, _) => const SizedBox(width: 14),
              itemBuilder: (context, index) => _buildTemplateCard(
                context,
                provider,
                clProvider,
                resumeTemplatesOnly[index],
                false,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              const Icon(Icons.mail_outline_rounded, size: 18, color: Color(0xFF0F766E)),
              const SizedBox(width: 8),
              Text(
                'Cover Letter Templates',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 190,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: clTemplatesOnly.length,
              separatorBuilder: (_, _) => const SizedBox(width: 14),
              itemBuilder: (context, index) => _buildTemplateCard(
                context,
                provider,
                clProvider,
                clTemplatesOnly[index],
                true,
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.keyboard_arrow_down, size: 20),
            const SizedBox(width: 4),
            Text(
              'Quick Document Creator',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'Resumes:',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 200,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: cvTemplates.length,
            separatorBuilder: (_, _) => const SizedBox(width: 16),
            itemBuilder: (context, index) => _buildTemplateCard(
              context,
              provider,
              clProvider,
              cvTemplates[index],
              false,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Cover Letters:',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 200,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: clTemplates.length,
            separatorBuilder: (_, _) => const SizedBox(width: 16),
            itemBuilder: (context, index) => _buildTemplateCard(
              context,
              provider,
              clProvider,
              clTemplates[index],
              true,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickCreateCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Material(
      color: isDark ? const Color(0xFF1E2128) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isDark ? Colors.grey.shade800 : const Color(0xFFE4E8F0),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, color: accentColor, size: 22),
                  ),
                  Icon(
                    Icons.add_circle_outline_rounded,
                    color: accentColor,
                    size: 20,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 12,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTemplateCard(
    BuildContext context,
    CVProvider provider,
    CoverLetterProvider clProvider,
    Map<String, dynamic> template,
    bool isCoverLetter,
  ) {
    final isBlank = template['id'] == 'blank';
    return GestureDetector(
      onTap: () {
        if (isCoverLetter) {
          clProvider.createNewCoverLetter();
          if (!isBlank) {
            clProvider.updateStyling(templateId: template['id'] as String);
          }
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CoverLetterEditorScreen()),
          );
        } else {
          if (isBlank) {
            provider.createNewCV();
          } else {
            provider.changeTemplate(template['id'] as String);
          }
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CVEditorScreen()),
          );
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 130,
            height: 150,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: isBlank
                ? Center(
                    child: Icon(
                      Icons.add,
                      size: 48,
                      color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.3),
                    ),
                  )
                : _buildTemplateMiniPreview(
                    template['id'] as String,
                    isCoverLetter: isCoverLetter,
                  ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: 130,
            child: Text(
              template['name'] as String,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTemplateMiniPreview(String id, {bool isCoverLetter = false}) {
    final primary = Theme.of(context).colorScheme.primary;
    final darkText = Colors.grey.shade700;
    final bodyLine = Colors.grey.shade300;
    final lightTint = primary.withValues(alpha: 0.10);

    Widget line(double height, double width, Color color, {double bottom = 3}) {
      return Container(
        height: height,
        width: width,
        margin: EdgeInsets.only(bottom: bottom),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(1.5),
        ),
      );
    }

    Widget paragraph({int count = 4, double bottom = 5}) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(
          count,
          (i) => line(
            2.5,
            i == count - 1 ? 42 : double.infinity,
            bodyLine,
            bottom: i == count - 1 ? bottom : 3,
          ),
        ),
      );
    }

    if (isCoverLetter) {
      const clAccent = Color(0xFF0F766E);
      switch (id) {
        case 'modern':
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
                color: clAccent,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    line(5, 58, Colors.white, bottom: 3),
                    line(2.5, 40, Colors.white.withValues(alpha: 0.75), bottom: 4),
                    line(2, 76, Colors.white.withValues(alpha: 0.65), bottom: 0),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      line(3, 34, darkText.withValues(alpha: 0.5), bottom: 7),
                      paragraph(count: 4, bottom: 7),
                      paragraph(count: 3, bottom: 0),
                      const Spacer(),
                      line(3, 28, darkText.withValues(alpha: 0.6), bottom: 0),
                    ],
                  ),
                ),
              ),
            ],
          );

        case 'executive':
          return Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 2),
                line(5, 62, clAccent, bottom: 3),
                line(2.5, 42, darkText.withValues(alpha: 0.55), bottom: 4),
                Container(height: 1, width: 52, color: Colors.grey.shade400),
                const SizedBox(height: 3),
                line(2, 74, Colors.grey.shade400, bottom: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: line(3, 36, darkText.withValues(alpha: 0.55), bottom: 6),
                ),
                paragraph(count: 4, bottom: 6),
                paragraph(count: 3, bottom: 0),
                const Spacer(),
                Align(
                  alignment: Alignment.centerLeft,
                  child: line(3, 28, darkText.withValues(alpha: 0.6), bottom: 0),
                ),
              ],
            ),
          );

        case 'creative':
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(10, 9, 10, 8),
                color: clAccent,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    line(5, 56, Colors.white, bottom: 3),
                    line(2.5, 38, Colors.white.withValues(alpha: 0.8), bottom: 0),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(9),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 30,
                        padding: const EdgeInsets.only(right: 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(height: 1.5, width: 16, color: clAccent),
                            const SizedBox(height: 4),
                            line(2.5, 22, darkText.withValues(alpha: 0.55), bottom: 2),
                            line(2, 24, bodyLine, bottom: 5),
                            line(2.5, 20, darkText.withValues(alpha: 0.55), bottom: 2),
                            line(2, 24, bodyLine, bottom: 5),
                            line(2.5, 22, darkText.withValues(alpha: 0.55), bottom: 2),
                            line(2, 24, bodyLine, bottom: 0),
                          ],
                        ),
                      ),
                      Container(width: 0.8, color: Colors.grey.shade200),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            line(3, 30, darkText.withValues(alpha: 0.5), bottom: 6),
                            paragraph(count: 4, bottom: 6),
                            paragraph(count: 3, bottom: 0),
                            const Spacer(),
                            line(3, 24, darkText.withValues(alpha: 0.6), bottom: 0),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );

        case 'metro':
          return Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 3.5,
                      height: 22,
                      decoration: BoxDecoration(
                        color: clAccent,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          line(5, 56, darkText, bottom: 3),
                          line(2.5, 42, clAccent, bottom: 3),
                          line(2, 68, Colors.grey.shade400, bottom: 0),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                line(3, 34, darkText.withValues(alpha: 0.55), bottom: 6),
                paragraph(count: 4, bottom: 6),
                paragraph(count: 3, bottom: 0),
                const Spacer(),
                line(3, 26, clAccent.withValues(alpha: 0.7), bottom: 0),
              ],
            ),
          );

        case 'default':
        default:
          return Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                line(5, 58, clAccent, bottom: 3),
                line(2.5, 42, darkText.withValues(alpha: 0.55), bottom: 3),
                line(2, 78, Colors.grey.shade400, bottom: 4),
                Container(height: 1.5, color: clAccent),
                const SizedBox(height: 8),
                line(3, 32, darkText.withValues(alpha: 0.55), bottom: 6),
                paragraph(count: 4, bottom: 6),
                paragraph(count: 3, bottom: 0),
                const Spacer(),
                line(3, 26, darkText.withValues(alpha: 0.6), bottom: 0),
              ],
            ),
          );
      }
    }

    // Resume Template Mini-Previews
    switch (id) {
      case 'modern':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(10, 9, 10, 8),
              color: primary,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  line(5, 62, Colors.white, bottom: 3),
                  line(2.5, 42, Colors.white.withValues(alpha: 0.8), bottom: 0),
                ],
              ),
            ),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 40,
                    color: lightTint,
                    padding: const EdgeInsets.all(7),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        line(3, 20, primary, bottom: 4),
                        line(2, 24, bodyLine, bottom: 3),
                        line(2, 20, bodyLine, bottom: 7),
                        line(3, 18, primary, bottom: 4),
                        line(2, 22, bodyLine, bottom: 3),
                        line(2, 24, bodyLine, bottom: 3),
                        line(2, 18, bodyLine, bottom: 0),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          line(3, 30, primary, bottom: 4),
                          paragraph(count: 3, bottom: 7),
                          line(3, 34, primary, bottom: 4),
                          paragraph(count: 3, bottom: 7),
                          line(3, 26, primary, bottom: 4),
                          paragraph(count: 2, bottom: 0),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );

      case 'executive':
        return Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              line(5, 64, primary, bottom: 3),
              line(2.5, 44, darkText.withValues(alpha: 0.6), bottom: 4),
              line(2, 78, Colors.grey.shade400, bottom: 4),
              Container(height: 1.2, color: primary),
              const SizedBox(height: 7),
              Align(
                alignment: Alignment.centerLeft,
                child: line(3, 38, primary, bottom: 4),
              ),
              paragraph(count: 3, bottom: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: line(3, 34, primary, bottom: 4),
              ),
              paragraph(count: 3, bottom: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: line(3, 28, primary, bottom: 4),
              ),
              paragraph(count: 2, bottom: 0),
            ],
          ),
        );

      case 'creative':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
              color: primary,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        line(5, 52, Colors.white, bottom: 3),
                        line(2.5, 36, Colors.white.withValues(alpha: 0.8), bottom: 0),
                      ],
                    ),
                  ),
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.25),
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          line(3, 32, primary, bottom: 4),
                          paragraph(count: 3, bottom: 7),
                          line(3, 36, primary, bottom: 4),
                          paragraph(count: 3, bottom: 7),
                          line(3, 28, primary, bottom: 4),
                          paragraph(count: 2, bottom: 0),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    width: 38,
                    color: lightTint,
                    padding: const EdgeInsets.all(7),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        line(3, 20, primary, bottom: 4),
                        line(2, 22, bodyLine, bottom: 3),
                        line(2, 18, bodyLine, bottom: 7),
                        line(3, 18, primary, bottom: 4),
                        line(2, 22, bodyLine, bottom: 3),
                        line(2, 20, bodyLine, bottom: 0),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );

      case 'metro':
        return Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 4,
                    height: 20,
                    decoration: BoxDecoration(
                      color: primary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      line(5, 58, darkText, bottom: 3),
                      line(2.5, 40, primary, bottom: 0),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                color: lightTint,
                child: line(3, 34, primary, bottom: 0),
              ),
              const SizedBox(height: 4),
              paragraph(count: 3, bottom: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                color: lightTint,
                child: line(3, 30, primary, bottom: 0),
              ),
              const SizedBox(height: 4),
              paragraph(count: 3, bottom: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                color: lightTint,
                child: line(3, 24, primary, bottom: 0),
              ),
              const SizedBox(height: 4),
              paragraph(count: 2, bottom: 0),
            ],
          ),
        );

      case 'default':
      default:
        return Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              line(5, 62, primary, bottom: 3),
              line(2.5, 42, darkText.withValues(alpha: 0.6), bottom: 4),
              Container(height: 1.5, color: primary),
              const SizedBox(height: 7),
              line(3, 34, primary, bottom: 4),
              paragraph(count: 3, bottom: 6),
              line(3, 32, primary, bottom: 4),
              paragraph(count: 3, bottom: 6),
              line(3, 26, primary, bottom: 4),
              paragraph(count: 2, bottom: 0),
            ],
          ),
        );
    }
  }

  Widget _buildRecentList(
    List<CVData> savedCVs,
    CVProvider provider,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    final isDark = theme.brightness == Brightness.dark;
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: savedCVs.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final cv = savedCVs[index];
        final title = cv.pdfFileName.isNotEmpty
            ? cv.pdfFileName
            : (cv.personalInfo.fullName.isEmpty
                ? 'Untitled CV'
                : cv.personalInfo.fullName);

        return Material(
          color: isDark ? const Color(0xFF1E2128) : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: isDark ? Colors.grey.shade800 : const Color(0xFFE4E8F0),
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () {
              provider.loadCV(cv.id);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CVEditorScreen()),
              );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.description_outlined,
                      color: colorScheme.primary,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: 14.5,
                            color: colorScheme.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.access_time_rounded,
                              size: 13,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                'Edited ${cv.lastModifiedFormatted}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontSize: 12,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: Icon(
                      Icons.more_vert_rounded,
                      color: colorScheme.onSurfaceVariant,
                      size: 20,
                    ),
                    onSelected: (value) {
                      if (value == 'edit') {
                        provider.loadCV(cv.id);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CVEditorScreen(),
                          ),
                        );
                      } else if (value == 'delete') {
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Delete CV'),
                            content: const Text(
                              'Are you sure you want to delete this CV? This action cannot be undone.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () {
                                  provider.deleteCV(cv.id);
                                  Navigator.pop(ctx);
                                },
                                child: const Text(
                                  'Delete',
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit_outlined, size: 20),
                            SizedBox(width: 12),
                            Text('Edit'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline, size: 20, color: Colors.red),
                            SizedBox(width: 12),
                            Text('Delete', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRecentCoverLetterList(
    List<CoverLetterData> savedCoverLetters,
    CoverLetterProvider clProvider,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    final cvProv = context.read<CVProvider>();
    final isDark = theme.brightness == Brightness.dark;
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: savedCoverLetters.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final cl = savedCoverLetters[index];
        final linkedCv = cl.linkedCvId != null
            ? cvProv.savedCVs.firstWhere(
                (cv) => cv.id == cl.linkedCvId,
                orElse: () => CVData(id: ''),
              )
            : null;
        final isLinked = linkedCv != null && linkedCv.id.isNotEmpty;

        return Material(
          color: isDark ? const Color(0xFF1E2128) : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: isDark ? Colors.grey.shade800 : const Color(0xFFE4E8F0),
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () {
              clProvider.loadCoverLetter(cl.id);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const CoverLetterEditorScreen(),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F766E).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.mail_outline_rounded,
                      color: Color(0xFF0F766E),
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                cl.pdfFileName.isNotEmpty
                                    ? cl.pdfFileName
                                    : 'Untitled Cover Letter',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14.5,
                                  color: colorScheme.onSurface,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (isLinked) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: colorScheme.primary
                                      .withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.link_rounded,
                                      size: 11,
                                      color: colorScheme.primary,
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      'Linked',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: colorScheme.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.access_time_rounded,
                              size: 13,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                'Edited ${cl.lastModifiedFormatted}${isLinked ? " • Synced: ${linkedCv.pdfFileName}" : ""}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontSize: 12,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: Icon(
                      Icons.more_vert_rounded,
                      color: colorScheme.onSurfaceVariant,
                      size: 20,
                    ),
                onSelected: (value) {
                  if (value == 'edit') {
                    clProvider.loadCoverLetter(cl.id);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CoverLetterEditorScreen(),
                      ),
                    );
                  } else if (value == 'delete') {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Delete Cover Letter'),
                        content: const Text(
                          'Are you sure you want to delete this Cover Letter? This action cannot be undone.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () {
                              clProvider.deleteCoverLetter(cl.id);
                              Navigator.pop(ctx);
                            },
                            child: const Text(
                              'Delete',
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                },
                itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit_outlined, size: 20),
                            SizedBox(width: 12),
                            Text('Edit'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline, size: 20, color: Colors.red),
                            SizedBox(width: 12),
                            Text('Delete', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(ColorScheme colorScheme, CVProvider provider) {
    return Center(
      child: Column(
        children: [
          const SizedBox(height: 48),
          Icon(
            Icons.description_outlined,
            size: 64,
            color: colorScheme.onSurfaceVariant.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          const Text('No recent documents'),
          const SizedBox(height: 24),
          OutlinedButton(
            onPressed: () => provider.loadCV('example_john_doe'),
            child: const Text('Load Example CV'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyCoverLetterState(
    ColorScheme colorScheme,
    CoverLetterProvider clProvider,
  ) {
    return Center(
      child: Column(
        children: [
          const SizedBox(height: 48),
          Icon(Icons.mail_outline, size: 64, color: colorScheme.onSurfaceVariant.withValues(alpha: 0.3),),
          const SizedBox(height: 16),
          const Text('No recent cover letters'),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              clProvider.createNewCoverLetter();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const CoverLetterEditorScreen(),
                ),
              );
            },
            child: const Text('Create Cover Letter'),
          ),
        ],
      ),
    );
  }
}
