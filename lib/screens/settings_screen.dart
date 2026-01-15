import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifications = true;
  bool _darkMode = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F2),
      appBar: AppBar(
        title: const Text("الإعدادات", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: ListView(
        padding: const EdgeInsets.only(top: 16, left: 16, right: 16, bottom: 100),
        children: [
          _buildSectionTitle("العام"),
          _buildSettingTile(
            icon: Icons.language_rounded,
            title: "لغة التطبيق",
            trailing: const Text("العربية", style: TextStyle(color: Colors.grey)),
            onTap: () {},
          ),
          
          const SizedBox(height: 10),
          _buildSectionTitle("التنبيهات والمظهر"),
          _buildSwitchTile(
            icon: Icons.notifications_active_outlined,
            title: "إشعارات الطلبات",
            value: _notifications,
            onChanged: (val) => setState(() => _notifications = val),
          ),
          _buildSwitchTile(
            icon: Icons.dark_mode_outlined,
            title: "الوضع الليلي",
            value: _darkMode,
            onChanged: (val) => setState(() => _darkMode = val),
          ),

          const SizedBox(height: 30),
          _buildSectionTitle("حول المطور والمشروع"),
          
          _buildDeveloperCard(),
        ],
      ),
    );
  }

Widget _buildDeveloperCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        color: Colors.white,
        border: Border.all(color: Colors.orange.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.school_rounded, color: Colors.orange, size: 24),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    "بيانات المشروع الأكاديمي",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ],
              ),
              const Text("MWS", style: TextStyle(color: Colors.orange, fontWeight: FontWeight.w900, fontSize: 12)),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 15),
            child: Divider(thickness: 0.5),
          ),
          const Text("Developed by:", style: TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 4),
          const Text(
            "كامل ديب",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFFE65100)),
          ),
          const SizedBox(height: 16),
          _buildInfoRow(Icons.auto_awesome_mosaic_rounded, "ماجستير علوم الويب (MWS)"),
          const SizedBox(height: 8),
          _buildInfoRow(Icons.account_balance_rounded, "الجامعة الافتراضية السورية"),
          const SizedBox(height: 8),
          _buildInfoRow(Icons.terminal_rounded, "مشروع لمقرر (Mobile Web)"),
          const SizedBox(height: 20),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                onTap: () async {
                  final Uri url = Uri.parse('https://github.com/kameldeeb/');
                  if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("تعذر فتح الرابط")),
                    );
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black, 
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 5)
                    ],
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.code, color: Colors.white, size: 16),
                      SizedBox(width: 8),
                      Text(
                        "GitHub",
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
              
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  "ID: kamel_348202",
                  style: TextStyle(color: Colors.grey[700], fontWeight: FontWeight.bold, fontSize: 11),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.orange[300]),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.black54,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Text(
        title,
        style: TextStyle(color: Colors.orange[900], fontWeight: FontWeight.bold, fontSize: 14),
      ),
    );
  }

  Widget _buildSettingTile({required IconData icon, required String title, Widget? trailing, required VoidCallback onTap}) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        leading: Icon(icon, color: Colors.orange[800]),
        title: Text(title, style: const TextStyle(fontSize: 15)),
        trailing: trailing ?? const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }

  Widget _buildSwitchTile({required IconData icon, required String title, required bool value, required ValueChanged<bool> onChanged}) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: SwitchListTile(
        secondary: Icon(icon, color: Colors.orange[800]),
        title: Text(title, style: const TextStyle(fontSize: 15)),
        activeColor: Colors.orange[800],
        value: value,
        onChanged: onChanged,
      ),
    );
  }
}