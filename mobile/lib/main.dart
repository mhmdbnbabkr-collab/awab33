import 'package:flutter/material.dart';
import 'core/config/app_theme.dart';
import 'core/network/nexus_api_client.dart';
import 'core/storage/flutter_secure_session_storage.dart';
import 'features/auth/data/auth_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NexusApp());
}

class NexusApp extends StatelessWidget {
  const NexusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NEXUS Messenger',
      debugShowCheckedModeBanner: false,
      theme: NexusTheme.lightTheme,
      darkTheme: NexusTheme.darkTheme,
      themeMode: ThemeMode.system,
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: const WelcomeScreen(),
    );
  }
}

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isRegister = true;
  bool _busy = false;
  late final FlutterSecureSessionStorage _session;
  late final AuthRepository _auth;

  @override
  void initState() {
    super.initState();
    _session = FlutterSecureSessionStorage();
    _auth = AuthRepository(NexusApiClient(_session), _session);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final password = _passwordController.text;
    if ((_isRegister && name.isEmpty) || phone.isEmpty || password.length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أدخل البيانات المطلوبة، وكلمة مرور من 8 أحرف على الأقل')),
      );
      return;
    }
    setState(() => _busy = true);
    try {
      final result = _isRegister
          ? await _auth.register(
              username: phone.replaceAll(RegExp(r'[^0-9]'), ''),
              displayName: name,
              phone: phone,
              password: password,
              deviceName: 'Android device',
            )
          : await _auth.login(
              identifier: phone,
              password: password,
              deviceName: 'Android device',
            );
      final user = result['user'];
      final displayName = user is Map && user['displayName'] is String
          ? user['displayName'] as String
          : (_isRegister ? name : phone);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(
        builder: (_) => NexusHome(displayName: displayName),
      ));
    } catch (error) {
      if (!mounted) return;
      final message = error.toString().replaceFirst('Exception: ', '');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر ${_isRegister ? 'إنشاء الحساب' : 'تسجيل الدخول'}: $message')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 18),
                  Container(
                    height: 104,
                    width: 104,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [NexusColors.navyBlue, NexusColors.royalBlue],
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                      ),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [BoxShadow(
                        color: NexusColors.navyBlue.withValues(alpha: .18),
                        blurRadius: 28,
                        offset: const Offset(0, 12),
                      )],
                    ),
                    child: const Icon(Icons.hub_rounded, size: 56, color: NexusColors.cyanSoft),
                  ),
                  const SizedBox(height: 22),
                  const Text('NEXUS', textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900, letterSpacing: 2)),
                  const SizedBox(height: 5),
                  Text('تواصل يتجاوز حدود الشبكات', textAlign: TextAlign.center,
                    style: TextStyle(color: Theme.of(context).colorScheme.secondary, fontSize: 15, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 38),
                  const Text('أهلاً بيك 👋', style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('خلينا نجهّز حسابك عشان تبدأ التواصل.',
                    style: TextStyle(color: Theme.of(context).hintColor, fontSize: 14)),
                  const SizedBox(height: 24),
                  if (_isRegister) ...[
                    TextField(
                      controller: _nameController,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(labelText: 'الاسم الظاهر', prefixIcon: Icon(Icons.person_outline)),
                    ),
                    const SizedBox(height: 14),
                  ],
                  TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'رقم الهاتف', prefixIcon: Icon(Icons.phone_outlined), hintText: '09XXXXXXXX'),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _passwordController,
                    obscureText: true,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _continue(),
                    decoration: const InputDecoration(labelText: 'كلمة المرور (8 أحرف على الأقل)', prefixIcon: Icon(Icons.lock_outline)),
                  ),
                  const SizedBox(height: 22),
                  FilledButton(
                    onPressed: _busy ? null : _continue,
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54), backgroundColor: NexusColors.navyBlue, foregroundColor: Colors.white),
                    child: _busy
                        ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : Text(_isRegister ? 'إنشاء الحساب' : 'تسجيل الدخول', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                  TextButton(
                    onPressed: _busy ? null : () => setState(() => _isRegister = !_isRegister),
                    child: Text(_isRegister ? 'عندك حساب؟ سجّل الدخول' : 'مستخدم جديد؟ أنشئ حساب'),
                  ),
                  const SizedBox(height: 18),
                  const _LocalModeNotice(),
                  const SizedBox(height: 26),
                  Text('تسجيل الدخول وإنشاء الحساب متصلان بخادم NEXUS',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11, color: Theme.of(context).hintColor)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LocalModeNotice extends StatelessWidget {
  const _LocalModeNotice();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(color: NexusColors.cyan.withValues(alpha: .08), borderRadius: BorderRadius.circular(14), border: Border.all(color: NexusColors.cyan.withValues(alpha: .22))),
    child: const Row(children: [
      Icon(Icons.wifi_tethering_rounded, color: NexusColors.royalBlue),
      SizedBox(width: 10),
      Expanded(child: Text('مصمّم لدعم التواصل عبر الإنترنت والاتصال المحلي المباشر.', style: TextStyle(fontSize: 12, height: 1.5))),
    ]),
  );
}

class _ChatPreview {
  const _ChatPreview(this.name, this.message, this.time, this.color, {this.unread = 0, this.online = false});
  final String name, message, time;
  final Color color;
  final int unread;
  final bool online;
}

class NexusHome extends StatefulWidget {
  const NexusHome({super.key, required this.displayName});
  final String displayName;
  @override
  State<NexusHome> createState() => _NexusHomeState();
}

class _NexusHomeState extends State<NexusHome> {
  int _tab = 0;
  final _search = TextEditingController();
  final List<_ChatPreview> _chats = const [
    _ChatPreview('أحمد محمد', 'تمام، نتلاقى بكرة إن شاء الله', '٢:٣٥ م', Color(0xFF2878B5), unread: 2, online: true),
    _ChatPreview('مجموعة الشباب', 'محمد: أرسلت الملف في القروب', '١:٥٨ م', Color(0xFF8B5CF6), unread: 5),
    _ChatPreview('سارة', 'شكراً شديد ❤️', '١٢:٤٠ م', Color(0xFFDB6B91), online: true),
    _ChatPreview('فريق المشروع', 'أنت: خلونا نراجع الخطة', 'أمس', Color(0xFF0F9D83)),
    _ChatPreview('مصطفى علي', 'مكالمة فائتة', 'أمس', Color(0xFFB7791F')),
  ];

  @override
  void dispose() { _search.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _ChatsPage(
        chats: _chats,
        search: _search,
        onOpen: _openChat,
        onSearchChanged: () => setState(() {}),
      ),
      const _ContactsPage(),
      const _CallsPage(),
      _ProfilePage(name: widget.displayName),
    ];
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 18,
        title: Row(children: [
          const Icon(Icons.hub_rounded, color: NexusColors.cyanSoft, size: 25),
          const SizedBox(width: 9),
          const Text('NEXUS', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2)),
          const SizedBox(width: 9),
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: NexusColors.cyan.withValues(alpha: .18), borderRadius: BorderRadius.circular(20)), child: const Text('BETA', style: TextStyle(fontSize: 9, color: NexusColors.cyanSoft, fontWeight: FontWeight.bold))),
        ]),
        actions: [IconButton(tooltip: 'الإعدادات', onPressed: () => _showSettings(context), icon: const Icon(Icons.settings_outlined)), const SizedBox(width: 5)],
      ),
      body: IndexedStack(index: _tab, children: pages),
      floatingActionButton: _tab == 0 ? FloatingActionButton.extended(
        onPressed: () => _showNewMessage(context),
        backgroundColor: NexusColors.cyan,
        foregroundColor: NexusColors.navyBlue,
        icon: const Icon(Icons.edit_rounded), label: const Text('رسالة جديدة', style: TextStyle(fontWeight: FontWeight.bold)),
      ) : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (value) => setState(() => _tab = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), selectedIcon: Icon(Icons.chat_bubble), label: 'المحادثات'),
          NavigationDestination(icon: Icon(Icons.people_outline), selectedIcon: Icon(Icons.people), label: 'جهات الاتصال'),
          NavigationDestination(icon: Icon(Icons.call_outlined), selectedIcon: Icon(Icons.call), label: 'المكالمات'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'حسابي'),
        ],
      ),
    );
  }

  void _openChat(_ChatPreview chat) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChatScreen(chat: chat)));

  void _showNewMessage(BuildContext context) => showModalBottomSheet<void>(
    context: context, showDragHandle: true,
    builder: (context) => SafeArea(child: Padding(padding: const EdgeInsets.all(22), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Text('ابدأ محادثة', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      const SizedBox(height: 14),
      ListTile(leading: const CircleAvatar(child: Icon(Icons.person_add_alt_1)), title: const Text('إضافة جهة اتصال'), subtitle: const Text('ابحث عن شخص برقم الهاتف'), onTap: () { Navigator.pop(context); setState(() => _tab = 1); }),
      ListTile(leading: const CircleAvatar(child: Icon(Icons.group_add_outlined)), title: const Text('إنشاء مجموعة'), subtitle: const Text('اجمع أصحابك في محادثة واحدة'), onTap: () { Navigator.pop(context); _comingSoon(context); }),
    ]))),
  );

  void _showSettings(BuildContext context) => showModalBottomSheet<void>(context: context, showDragHandle: true, builder: (context) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [const ListTile(title: Text('الإعدادات', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20))), const ListTile(leading: Icon(Icons.lock_outline), title: Text('الخصوصية والأمان')), const ListTile(leading: Icon(Icons.notifications_outlined), title: Text('الإشعارات')), const ListTile(leading: Icon(Icons.devices_outlined), title: Text('الأجهزة والاتصال المحلي')), const SizedBox(height: 12)])));

  void _comingSoon(BuildContext context) => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('الميزة دي حنفعّلها في المرحلة الجاية')));
}

class _ChatsPage extends StatelessWidget {
  const _ChatsPage({
    required this.chats,
    required this.search,
    required this.onOpen,
    required this.onSearchChanged,
  });
  final List<_ChatPreview> chats;
  final TextEditingController search;
  final ValueChanged<_ChatPreview> onOpen;
  final VoidCallback onSearchChanged;
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.fromLTRB(16, 18, 16, 100), children: [
    const Text('محادثاتك', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
    const SizedBox(height: 4),
    Text('خليك قريب من الناس البتهمك', style: TextStyle(color: Theme.of(context).hintColor)),
    const SizedBox(height: 18),
    TextField(
      controller: search,
      onChanged: (_) => onSearchChanged(),
      decoration: const InputDecoration(
        hintText: 'ابحث في المحادثات',
        prefixIcon: Icon(Icons.search),
        suffixIcon: Icon(Icons.tune),
      ),
    ),
    const SizedBox(height: 18),
    const _ConnectionBanner(),
    const SizedBox(height: 20),
    Row(children: [const Text('كل الرسائل', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)), const Spacer(), Text('${chats.length} محادثات', style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12))]),
    const SizedBox(height: 8),
    ...chats.where((chat) => chat.name.contains(search.text) || chat.message.contains(search.text)).map((chat) => _ChatTile(chat: chat, onTap: () => onOpen(chat))),
  ]);
}

class _ConnectionBanner extends StatelessWidget {
  const _ConnectionBanner();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(gradient: const LinearGradient(colors: [NexusColors.navyBlue, NexusColors.royalBlue]), borderRadius: BorderRadius.circular(18)),
    child: const Row(children: [
      Icon(Icons.wifi_tethering, color: NexusColors.cyanSoft, size: 30), SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('NEXUS LOCAL', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: .8)), SizedBox(height: 3), Text('الاتصال القريب بدون إنترنت قيد التطوير', style: TextStyle(color: Colors.white70, fontSize: 11))])),
      Icon(Icons.chevron_left, color: Colors.white70),
    ]),
  );
}

class _ChatTile extends StatelessWidget {
  const _ChatTile({required this.chat, required this.onTap});
  final _ChatPreview chat;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(vertical: 5, horizontal: 2),
    onTap: onTap,
    leading: Stack(children: [CircleAvatar(radius: 26, backgroundColor: chat.color.withValues(alpha: .15), child: Text(chat.name.substring(0, 1), style: TextStyle(color: chat.color, fontSize: 20, fontWeight: FontWeight.bold))), if (chat.online) Positioned(bottom: 0, left: 0, child: Container(width: 12, height: 12, decoration: BoxDecoration(color: NexusColors.success, shape: BoxShape.circle, border: Border.all(color: Theme.of(context).scaffoldBackgroundColor, width: 2))))]),
    title: Text(chat.name, style: const TextStyle(fontWeight: FontWeight.bold)),
    subtitle: Padding(padding: const EdgeInsets.only(top: 5), child: Text(chat.message, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12))),
    trailing: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text(chat.time, style: TextStyle(color: Theme.of(context).hintColor, fontSize: 10)), const SizedBox(height: 6), if (chat.unread > 0) Container(padding: const EdgeInsets.all(5), decoration: const BoxDecoration(color: NexusColors.cyan, shape: BoxShape.circle), child: Text('${chat.unread}', style: const TextStyle(fontSize: 10, color: NexusColors.navyBlue, fontWeight: FontWeight.bold)))]),
  );
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.chat});
  final _ChatPreview chat;
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _message = TextEditingController();
  final List<String> _sent = [];
  @override
  void dispose() { _message.dispose(); super.dispose(); }
  void _send() { final value = _message.text.trim(); if (value.isEmpty) return; setState(() => _sent.add(value)); _message.clear(); }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Row(children: [CircleAvatar(backgroundColor: widget.chat.color.withValues(alpha: .2), child: Text(widget.chat.name.substring(0, 1), style: TextStyle(color: widget.chat.color))), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(widget.chat.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)), Text(widget.chat.online ? 'متصل الآن' : 'آخر ظهور مؤخراً', style: const TextStyle(fontSize: 10, color: Colors.white70))]))]), actions: [IconButton(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('المكالمات قيد الربط'))), icon: const Icon(Icons.call_outlined)), IconButton(onPressed: () {}, icon: const Icon(Icons.more_vert))]),
    body: Column(children: [Expanded(child: ListView(padding: const EdgeInsets.all(16), children: [Center(child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(20)), child: Text('اليوم', style: TextStyle(color: Theme.of(context).hintColor, fontSize: 11)))), const SizedBox(height: 18), _Bubble(text: widget.chat.message, time: widget.chat.time, mine: false), ..._sent.map((text) => _Bubble(text: text, time: 'الآن', mine: true))])),
      SafeArea(top: false, child: Padding(padding: const EdgeInsets.fromLTRB(10, 8, 10, 10), child: Row(children: [IconButton(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('إرفاق الملفات حيتفعل لاحقاً'))), icon: const Icon(Icons.add_circle_outline)), Expanded(child: TextField(controller: _message, minLines: 1, maxLines: 4, textInputAction: TextInputAction.send, onSubmitted: (_) => _send(), decoration: const InputDecoration(hintText: 'اكتب رسالة...', contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12)))), const SizedBox(width: 8), CircleAvatar(backgroundColor: NexusColors.cyan, child: IconButton(onPressed: _send, icon: const Icon(Icons.send_rounded, color: NexusColors.navyBlue)))]))),
    ]),
  );
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.text, required this.time, required this.mine});
  final String text, time;
  final bool mine;
  @override
  Widget build(BuildContext context) => Align(alignment: mine ? Alignment.centerLeft : Alignment.centerRight, child: Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.fromLTRB(14, 10, 14, 7), constraints: const BoxConstraints(maxWidth: 290), decoration: BoxDecoration(color: mine ? NexusColors.navyBlue : Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.only(topLeft: const Radius.circular(16), topRight: const Radius.circular(16), bottomLeft: Radius.circular(mine ? 16 : 4), bottomRight: Radius.circular(mine ? 4 : 16))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(text, style: TextStyle(color: mine ? Colors.white : Theme.of(context).colorScheme.onSurface)), const SizedBox(height: 4), Text(time, style: TextStyle(color: mine ? Colors.white60 : Theme.of(context).hintColor, fontSize: 9))])));
}

class _ContactsPage extends StatelessWidget {
  const _ContactsPage();
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [const Text('جهات الاتصال', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900)), const SizedBox(height: 5), Text('الأشخاص القريبين منك', style: TextStyle(color: Theme.of(context).hintColor)), const SizedBox(height: 18), const TextField(decoration: InputDecoration(hintText: 'ابحث بالاسم أو رقم الهاتف', prefixIcon: Icon(Icons.search))), const SizedBox(height: 24), const Icon(Icons.people_alt_outlined, size: 62, color: NexusColors.cyan), const SizedBox(height: 12), const Text('جهات اتصالك حتظهر هنا', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)), const SizedBox(height: 5), Text('لسه ما ربطنا دفتر الهاتف بالحساب.', textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12))]);
}

class _CallsPage extends StatelessWidget {
  const _CallsPage();
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [const Text('المكالمات', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900)), const SizedBox(height: 5), Text('سجل مكالماتك الصوتية والمرئية', style: TextStyle(color: Theme.of(context).hintColor)), const SizedBox(height: 55), const Icon(Icons.call_outlined, size: 64, color: NexusColors.cyan), const SizedBox(height: 14), const Text('ما عندك مكالمات لسه', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)), const SizedBox(height: 6), Text('ميزة المكالمات حتكون متاحة بعد ربط خدمة الاتصال.', textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12))]);
}

class _ProfilePage extends StatelessWidget {
  const _ProfilePage({required this.name});
  final String name;
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [const Text('حسابي', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900)), const SizedBox(height: 25), Center(child: CircleAvatar(radius: 42, backgroundColor: NexusColors.navyBlue, child: Text(name.substring(0, 1), style: const TextStyle(color: NexusColors.cyanSoft, fontSize: 32, fontWeight: FontWeight.bold)))), const SizedBox(height: 12), Text(name, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 19)), const SizedBox(height: 4), Text('عضو في NEXUS', textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12)), const SizedBox(height: 28), const Card(child: Column(children: [ListTile(leading: Icon(Icons.edit_outlined), title: Text('تعديل الملف الشخصي'), trailing: Icon(Icons.chevron_left)), Divider(height: 1), ListTile(leading: Icon(Icons.qr_code_2), title: Text('رمز QR الخاص بي'), trailing: Icon(Icons.chevron_left)), Divider(height: 1), ListTile(leading: Icon(Icons.devices_outlined), title: Text('الأجهزة المرتبطة'), trailing: Icon(Icons.chevron_left))]))]);
}
